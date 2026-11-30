#
# SPDX-FileCopyrightText: 2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#
# TB710FU bring-up builds (TOPAZ_DEBUG=true, userdebug): ADB without
# authentication and as root from early boot and boot logs in
# /metadata/topaz_bootlog. SELinux stays enforcing (TOPAZ_PERMISSIVE=true for
# permissive, see BoardConfig.mk). Not for daily builds.

PRODUCT_PACKAGES += \
    topaz_bootlog.rc \
    topaz_bootlog.sh

# PixelOS init (SetSafetyNetProps) forces ro.debuggable=0, ro.adb.secure=1 and
# ro.build.type=user on every non-recovery boot; LoadDebugProperties then
# turns ro.debuggable and service.adb.root back on from persist.sys.debug_enabled.
# ro.adb.secure stays 1, so the first adb connection still needs the on-screen
# authorization (seen on the first boot, 2026-11-22).
PRODUCT_SYSTEM_PROPERTIES += \
    persist.sys.debug_enabled=1 \
    persist.sys.usb.config=mtp,adb \
    ro.adb.secure=0 \
    service.adb.root=1
