#!/usr/bin/env -S PYTHONPATH=../../../tools/extract-utils python3
#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

from extract_utils.fixups_blob import (
    blob_fixup,
    blob_fixups_user_type,
)
from extract_utils.fixups_lib import (
    lib_fixups,
    lib_fixups_user_type,
)
from extract_utils.main import (
    ExtractUtils,
    ExtractUtilsModule,
)

namespace_imports = [
    'device/lenovo/topaz',
    'vendor/lenovo/sm8650-common',
    'hardware/qcom-caf/sm8650',
    'hardware/qcom-caf/wlan',
    'vendor/qcom/opensource/commonsys/display',
    'vendor/qcom/opensource/commonsys-intf/display',
    'vendor/qcom/opensource/dataservices',
]



def lib_fixup_vendor_suffix(lib: str, partition: str, *args, **kwargs):
    return f'{lib}_{partition}' if partition == 'vendor' else None


# Interface libraries of the stock vendor that the source tree also builds for
# the system side under the same name: the vendor copies get a _vendor suffix.
lib_fixups: lib_fixups_user_type = {
    **lib_fixups,
    (
        'com.qualcomm.qti.dpm.api@1.0',
        'vendor.qti.diaghal@1.0',
        'vendor.qti.hardware.dpmaidlservice-V1-ndk',
        'vendor.qti.hardware.dpmservice@1.0',
        'vendor.qti.hardware.qccsyshal@1.0',
        'vendor.qti.hardware.qccsyshal@1.1',
        'vendor.qti.hardware.qccsyshal@1.2',
        'vendor.qti.hardware.wifidisplaysession@1.0',
        'vendor.qti.qccvndhal_aidl-V1-ndk',
    ): lib_fixup_vendor_suffix,
}


CODEC2_V34_LIBS = (
    'android.hardware.media.c2@1.0',
    'android.hardware.media.c2@1.1',
    'android.hardware.media.c2@1.2',
    'libcodec2',
    'libcodec2_hidl@1.0',
    'libcodec2_hidl@1.1',
    'libcodec2_hidl@1.2',
    'libcodec2_hidl_plugin',
    'libcodec2_soft_common',
    'libcodec2_vndk',
    'libsfplugin_ccodec_utils',
    'libstagefright_aidl_bufferpool2',
    'libstagefright_bufferpool@2.0.1',
    'libstagefright_bufferqueue_helper',
    'libstagefright_foundation',
    'libui',
)


def codec2_v34(fixup):
    # The stock Dolby Codec2 blobs use the stock Codec2 libraries, shipped as
    # <name>-v34.so next to the ones built from source, and the libui of
    # Android 14 (libui-v34 of hardware/lineage/compat): the GraphicBuffer
    # layout differs from the source one.
    for lib in CODEC2_V34_LIBS:
        fixup = fixup.replace_needed(f'{lib}.so', f'{lib}-v34.so')
    return fixup


blob_fixups: blob_fixups_user_type = {
    (
        'vendor/bin/hw/vendor.dolby.media.c2@1.0-service-vision',
        'vendor/lib64/c2.dolby.client.so',
        'vendor/lib64/c2.dolby.hevc.dec.so',
        'vendor/lib64/c2.dolby.hevc.sec.dec.so',
        'vendor/lib64/c2.dolby.store.so',
        'vendor/lib64/libdolbydecoderprocessor.so',
        'vendor/lib64/libdolbyeglcore.so',
        'vendor/bin/hw/vendor.dolby.media.c2-default-service-dax',
        'vendor/lib64/libcodec2_soft_ac4dec.so',
        'vendor/lib64/libcodec2_soft_ddpdec.so',
        'vendor/lib64/libcodec2_store_dolby.so',
    ): codec2_v34(blob_fixup()),
    (
        'vendor/lib64/android.hardware.media.c2@1.0-v34.so',
        'vendor/lib64/android.hardware.media.c2@1.1-v34.so',
        'vendor/lib64/android.hardware.media.c2@1.2-v34.so',
        'vendor/lib64/libcodec2-v34.so',
        'vendor/lib64/libcodec2_hidl@1.0-v34.so',
        'vendor/lib64/libcodec2_hidl@1.1-v34.so',
        'vendor/lib64/libcodec2_hidl@1.2-v34.so',
        'vendor/lib64/libcodec2_hidl_plugin-v34.so',
        'vendor/lib64/libcodec2_soft_common-v34.so',
        'vendor/lib64/libcodec2_vndk-v34.so',
        'vendor/lib64/libsfplugin_ccodec_utils-v34.so',
        'vendor/lib64/libstagefright_aidl_bufferpool2-v34.so',
        'vendor/lib64/libstagefright_bufferpool@2.0.1-v34.so',
        'vendor/lib64/libstagefright_bufferqueue_helper-v34.so',
        'vendor/lib64/libstagefright_foundation-v34.so',
    ): codec2_v34(blob_fixup().fix_soname()),
    # Built against the libbinder of the Android 14 vendor, which still
    # exported the atrace helpers (hardware/lineage/compat libbinder_shim).
    (
        'vendor/bin/qms',
        'vendor/bin/xtra-daemon',
        'vendor/lib64/libcne.so',
        'vendor/lib64/libqms_client.so',
    ): blob_fixup()
        .add_needed('libbinder_shim.so'),
    # The SPU KeyMint links KeyMint V3; its provisioning library still names
    # V2 (a subset of V3), and both versions cannot be linked into one module.
    'vendor/lib64/libspukeymintprovision.so': blob_fixup()
        .replace_needed('android.hardware.security.keymint-V2-ndk.so',
                        'android.hardware.security.keymint-V3-ndk.so'),
    # They also name the sharedsecret V2 of their build, unfrozen here; every
    # symbol they take from it is in the frozen V1.
    (
        'vendor/bin/hw/android.hardware.security.keymint-service-spu-qti',
        'vendor/lib64/libspukeymint.so',
    ): blob_fixup()
        .replace_needed('android.hardware.security.sharedsecret-V2-ndk.so',
                        'android.hardware.security.sharedsecret-V1-ndk.so'),
    # The Google software codecs come from the media swcodec apex of this
    # release; the vendor list must not include the old Google xml files.
    (
        'vendor/etc/media_codecs_pineapple.xml',
    ): blob_fixup()
        .regex_replace('.*media_codecs_(google_audio|google_c2|google_telephony|google_video|vendor_audio).*\n', ''),
    # Quick notes open ZUI Notes, which is not part of the build: keep both
    # PenService quick note switches off until the user turns them on.
    'system/etc/pen/pen_config.xml': blob_fixup()
        .regex_replace(
            r'(name="pen_set_quick_create_(?:click|screenoff)_notes">)1<',
            r'\g<1>0<',
        ),
    # WiFi Display: the 082 WFD libraries are built against the Android 16
    # libgui and libinput (hardware/lineage/compat shims); AudioSystem moved to
    # libaudiobase; libwfdcommonutils uses nothing of libheif.
    'system_ext/lib64/libwfdcommonutils.so': blob_fixup()
        .remove_needed('libheif.so'),
    'system_ext/lib64/libwfdmmsrc_system.so': blob_fixup()
        .add_needed('libgui_shim.so')
        .add_needed('libaudiobase.so'),
    'system_ext/lib64/libwfdnative.so': blob_fixup()
        .add_needed('libinput_shim.so'),
    'system_ext/lib64/libwfdservice.so': blob_fixup()
        .replace_needed('android.media.audio.common.types-V4-cpp.so', 'android.media.audio.common.types-V5-cpp.so')
        .add_needed('libaudiobase.so'),
}  # fmt: skip

module = ExtractUtilsModule(
    'topaz',
    'lenovo',
    blob_fixups=blob_fixups,
    lib_fixups=lib_fixups,
    namespace_imports=namespace_imports,
    add_firmware_proprietary_file=True,
)

if __name__ == '__main__':
    utils = ExtractUtils.device_with_common(module, 'sm8650-common', module.vendor)
    utils.run()
