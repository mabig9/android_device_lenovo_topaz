/*
 * SPDX-FileCopyrightText: 2026 The LineageOS Project
 * SPDX-License-Identifier: Apache-2.0
 */

/*
 * Postinstall step: refuses an update whose vendor_boot dtb is for the other
 * region of the board.
 *
 * The Lenovo bootloader compares the region_country property of the dtb
 * ("PRC" or "ROW") with the region of the board and powers the device off when
 * they differ. The recovery boots with that dtb too and the bootloader is
 * locked, so a package of the other region would leave a slot that cannot be
 * started. The builds come as PRC and -ROW packages; the running dtb has been
 * accepted by the bootloader, so every dtb in the new vendor_boot must carry
 * its region. Nothing is written.
 *
 * Any failure exits non-zero: update_engine then keeps the current slot active.
 *
 * The fdt and vendor_boot parsing follows Buffersolve/android_device_lenovo_TB710FU
 * f0e92ca (postinstall/tb520fu_region_postinstall.cpp), which rewrites the
 * region instead; that breaks the vbmeta hash, which only an unlocked
 * bootloader allows.
 */

#include <errno.h>
#include <fcntl.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>

#include <string>
#include <vector>

namespace {

constexpr char kTag[] = "topaz_region_check";
constexpr char kRunningFdt[] = "/sys/firmware/fdt";
constexpr char kVendorBoot[] = "/dev/block/by-name/vendor_boot";

constexpr uint32_t kFdtMagic = 0xd00dfeed;
constexpr uint32_t kFdtHeaderSize = 40;
constexpr uint32_t kFdtBeginNode = 1;
constexpr uint32_t kFdtProp = 3;
constexpr uint32_t kFdtNop = 4;
constexpr char kRegionProp[] = "region_country";
// "PRC\0" or "ROW\0"
constexpr uint32_t kRegionSize = 4;

// vendor_boot_img_hdr v3/v4, see system/tools/mkbootimg
constexpr char kVendorBootMagic[] = "VNDRBOOT";
constexpr size_t kVendorBootHeaderSize = 2112;
constexpr size_t kOffHeaderVersion = 8;
constexpr size_t kOffPageSize = 12;
constexpr size_t kOffVendorRamdiskSize = 24;
constexpr size_t kOffHeaderSize = 2096;
constexpr size_t kOffDtbSize = 2100;

uint32_t Be32(const uint8_t* p) {
    return uint32_t(p[0]) << 24 | uint32_t(p[1]) << 16 | uint32_t(p[2]) << 8 | p[3];
}

uint32_t Le32(const uint8_t* p) {
    return uint32_t(p[3]) << 24 | uint32_t(p[2]) << 16 | uint32_t(p[1]) << 8 | p[0];
}

uint64_t AlignUp(uint64_t value, uint64_t align) {
    return (value + align - 1) / align * align;
}

bool IsKnownRegion(const std::string& region) {
    return region == "PRC" || region == "ROW";
}

bool ReadFile(const char* path, std::vector<uint8_t>* out) {
    int fd = open(path, O_RDONLY | O_CLOEXEC);
    if (fd < 0) {
        fprintf(stderr, "%s: open %s: %s\n", kTag, path, strerror(errno));
        return false;
    }
    out->clear();
    uint8_t buf[64 * 1024];
    while (true) {
        ssize_t n = TEMP_FAILURE_RETRY(read(fd, buf, sizeof(buf)));
        if (n < 0) {
            fprintf(stderr, "%s: read %s: %s\n", kTag, path, strerror(errno));
            close(fd);
            return false;
        }
        if (n == 0) break;
        out->insert(out->end(), buf, buf + n);
    }
    close(fd);
    return true;
}

bool PreadFully(int fd, void* buf, size_t size, off64_t offset) {
    auto* p = static_cast<uint8_t*>(buf);
    while (size > 0) {
        ssize_t n = TEMP_FAILURE_RETRY(pread64(fd, p, size, offset));
        if (n <= 0) return false;
        p += n;
        size -= n;
        offset += n;
    }
    return true;
}

// Finds the region_country property of the root node of the fdt at |base| in
// |data|. Sets |*total| to the size of the fdt and |*region| to the value.
bool FindRegion(const std::vector<uint8_t>& data, size_t base, size_t* total,
                std::string* region) {
    if (data.size() < base || data.size() - base < kFdtHeaderSize) return false;
    const uint8_t* fdt = data.data() + base;
    if (Be32(fdt) != kFdtMagic) return false;
    uint32_t size = Be32(fdt + 4);
    uint32_t off_struct = Be32(fdt + 8);
    uint32_t off_strings = Be32(fdt + 12);
    uint32_t size_strings = Be32(fdt + 32);
    uint32_t size_struct = Be32(fdt + 36);
    if (size < kFdtHeaderSize || size > data.size() - base) return false;
    if (off_struct > size || size_struct > size - off_struct) return false;
    if (off_strings > size || size_strings > size - off_strings) return false;
    *total = size;

    const uint8_t* strings = fdt + off_strings;
    size_t pos = off_struct;
    size_t end = off_struct + size_struct;
    auto token_at = [&](size_t p, uint32_t* token) {
        if (p > end || end - p < 4) return false;
        *token = Be32(fdt + p);
        return true;
    };

    uint32_t token;
    // Root node: FDT_BEGIN_NODE with an empty name, padded to 4 bytes
    while (token_at(pos, &token) && token == kFdtNop) pos += 4;
    if (!token_at(pos, &token) || token != kFdtBeginNode) return false;
    pos += 4;
    while (pos < end && fdt[pos] != 0) pos++;
    pos = AlignUp(pos + 1, 4);

    // Its properties come before its subnodes
    while (token_at(pos, &token)) {
        if (token == kFdtNop) {
            pos += 4;
            continue;
        }
        if (token != kFdtProp) break;
        if (end - pos < 12) return false;
        uint32_t len = Be32(fdt + pos + 4);
        uint32_t nameoff = Be32(fdt + pos + 8);
        size_t value = pos + 12;
        if (len > end - value || nameoff >= size_strings) return false;
        const char* name = reinterpret_cast<const char*>(strings + nameoff);
        size_t name_max = size_strings - nameoff;
        if (strnlen(name, name_max) == name_max) return false;
        if (strcmp(name, kRegionProp) == 0) {
            if (len != kRegionSize || fdt[value + kRegionSize - 1] != 0) return false;
            region->assign(reinterpret_cast<const char*>(fdt + value), kRegionSize - 1);
            return true;
        }
        pos = AlignUp(value + len, 4);
    }
    return false;
}

// Regions of all the fdts concatenated in the dtb section of |vendor_boot|
bool VendorBootRegions(const char* vendor_boot, std::vector<std::string>* regions) {
    int fd = open(vendor_boot, O_RDONLY | O_CLOEXEC);
    if (fd < 0) {
        fprintf(stderr, "%s: open %s: %s\n", kTag, vendor_boot, strerror(errno));
        return false;
    }
    bool ok = false;
    do {
        off64_t image_size = lseek64(fd, 0, SEEK_END);
        uint8_t hdr[kVendorBootHeaderSize];
        if (image_size < off64_t(sizeof(hdr)) || !PreadFully(fd, hdr, sizeof(hdr), 0)) {
            fprintf(stderr, "%s: read %s header failed\n", kTag, vendor_boot);
            break;
        }
        uint32_t version = Le32(hdr + kOffHeaderVersion);
        uint32_t page_size = Le32(hdr + kOffPageSize);
        if (memcmp(hdr, kVendorBootMagic, strlen(kVendorBootMagic)) != 0 || version < 3 ||
            page_size == 0 || (page_size & (page_size - 1)) != 0) {
            fprintf(stderr, "%s: %s is not a vendor_boot image\n", kTag, vendor_boot);
            break;
        }
        uint64_t dtb_offset = AlignUp(Le32(hdr + kOffHeaderSize), page_size) +
                              AlignUp(Le32(hdr + kOffVendorRamdiskSize), page_size);
        uint32_t dtb_size = Le32(hdr + kOffDtbSize);
        if (dtb_size == 0 || dtb_offset + dtb_size > uint64_t(image_size)) {
            fprintf(stderr, "%s: bad dtb section in %s\n", kTag, vendor_boot);
            break;
        }
        std::vector<uint8_t> dtb(dtb_size);
        if (!PreadFully(fd, dtb.data(), dtb_size, dtb_offset)) {
            fprintf(stderr, "%s: read dtb: %s\n", kTag, strerror(errno));
            break;
        }
        regions->clear();
        size_t base = 0;
        bool bad = false;
        while (dtb.size() - base >= kFdtHeaderSize && Be32(dtb.data() + base) == kFdtMagic) {
            size_t total;
            std::string region;
            if (!FindRegion(dtb, base, &total, &region)) {
                fprintf(stderr, "%s: no %s in the dtb at 0x%zx\n", kTag, kRegionProp, base);
                bad = true;
                break;
            }
            regions->push_back(region);
            base += total;
        }
        if (bad) break;
        if (regions->empty()) {
            fprintf(stderr, "%s: no dtb in %s\n", kTag, vendor_boot);
            break;
        }
        ok = true;
    } while (false);
    close(fd);
    return ok;
}

}  // namespace

int Run(const char* running_fdt, const char* vendor_boot) {
    std::vector<uint8_t> fdt;
    size_t total;
    std::string board;
    if (!ReadFile(running_fdt, &fdt)) return 1;
    if (!FindRegion(fdt, 0, &total, &board) || !IsKnownRegion(board)) {
        fprintf(stderr, "%s: no known %s in the running dtb\n", kTag, kRegionProp);
        return 1;
    }

    std::vector<std::string> regions;
    if (!VendorBootRegions(vendor_boot, &regions)) return 1;
    for (const std::string& region : regions) {
        if (region != board) {
            fprintf(stderr,
                    "%s: this package is for %s boards, this board takes %s: install the "
                    "%s package\n",
                    kTag, region.c_str(), board.c_str(), board == "ROW" ? "-ROW" : "PRC");
            return 1;
        }
    }
    printf("%s: %zu dtbs are %s like the board\n", kTag, regions.size(), board.c_str());
    return 0;
}

// update_engine runs it as: <program> <target slot> <status fd> [1]
// By hand: <program> <vendor_boot image or block device>
int main(int argc, char** argv) {
    setvbuf(stdout, nullptr, _IOLBF, 0);
    if (argc >= 2 && argv[1][0] == '/') return Run(kRunningFdt, argv[1]);
    if (argc < 2 || (strcmp(argv[1], "0") != 0 && strcmp(argv[1], "1") != 0)) {
        fprintf(stderr, "%s: bad target slot\n", kTag);
        return 1;
    }
    std::string vendor_boot = std::string(kVendorBoot) + (argv[1][0] == '0' ? "_a" : "_b");
    return Run(kRunningFdt, vendor_boot.c_str());
}
