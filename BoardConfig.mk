#
# Copyright (C) 2022 The TWRP Open Source Project
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#

DEVICE_PATH := device/xiaomi/xaga

# Build Hack
BUILD_BROKEN_DUP_RULES := true
# Android 14+ 对预编译 ELF/脚本文件的产品级 copy 校验更严格，
# recovery/root 下的 busybox、teei_daemon 等预编译文件需要此开关
BUILD_BROKEN_ELF_PREBUILT_PRODUCT_COPY_FILES := true

# For building with minimal manifest
ALLOW_MISSING_DEPENDENCIES := true

# Architecture
TARGET_ARCH := arm64
TARGET_ARCH_VARIANT := armv8-a
TARGET_CPU_ABI := arm64-v8a
TARGET_CPU_ABI2 :=
TARGET_CPU_VARIANT := generic
TARGET_CPU_VARIANT_RUNTIME := cortex-a78

TARGET_2ND_ARCH := arm
TARGET_2ND_ARCH_VARIANT := armv8-2a
TARGET_2ND_CPU_ABI := armeabi-v7a
TARGET_2ND_CPU_ABI2 := armeabi
TARGET_CPU_VARIANT := generic
TARGET_CPU_VARIANT_RUNTIME := cortex-a55

# TARGET_USES_64_BIT_BINDER 已在 Android 14 起弃用（所有设备默认 64 位 binder），此处不再设置

TARGET_SUPPORTS_32_BIT_APPS := true
TARGET_SUPPORTS_64_BIT_APPS := true

ENABLE_CPUSETS := true
ENABLE_SCHEDBOOST := true

# Assertation
TARGET_OTA_ASSERT_DEVICE := xaga

# Bootloader
TARGET_BOOTLOADER_BOARD_NAME := xaga
TARGET_NO_BOOTLOADER := true

# Platform
TARGET_BOARD_PLATFORM := mt6895

# Kernel
TARGET_KERNEL_ARCH := arm64
TARGET_KERNEL_HEADER_ARCH := arm64

TARGET_PREBUILT_DTB := $(DEVICE_PATH)/prebuilt/dtb

BOARD_VENDOR_CMDLINE := bootopt=64S3,32N2,64N2
BOARD_KERNEL_BASE := 0x3fff8000
BOARD_PAGE_SIZE := 4096
BOARD_KERNEL_OFFSET := 0x00008000
BOARD_RAMDISK_OFFSET := 0x26f08000
BOARD_TAGS_OFFSET := 0x07c88000
BOARD_BOOT_HEADER_VERSION := 4
BOARD_HEADER_SIZE := 2128
BOARD_DTB_SIZE := 327372
BOARD_DTB_OFFSET := 0x07c88000
BOARD_FLASH_BLOCK_SIZE := 262144

BOARD_MKBOOTIMG_ARGS += --dtb $(TARGET_PREBUILT_DTB)
BOARD_MKBOOTIMG_ARGS += --vendor_cmdline $(BOARD_VENDOR_CMDLINE)
BOARD_MKBOOTIMG_ARGS += --pagesize $(BOARD_PAGE_SIZE) --board ""
BOARD_MKBOOTIMG_ARGS += --kernel_offset $(BOARD_KERNEL_OFFSET)
BOARD_MKBOOTIMG_ARGS += --ramdisk_offset $(BOARD_RAMDISK_OFFSET)
BOARD_MKBOOTIMG_ARGS += --tags_offset $(BOARD_TAGS_OFFSET)
BOARD_MKBOOTIMG_ARGS += --header_version $(BOARD_BOOT_HEADER_VERSION)
BOARD_MKBOOTIMG_ARGS += --dtb_offset $(BOARD_DTB_OFFSET)

BOARD_KERNEL_SEPARATED_DTBO := true
# 本机 LK 把 boot ramdisk + vendor_boot ramdisk 首尾拼成一个 initrd 交给内核，
# 再整体对照 64MiB 静态缓冲区检查 (LK_RAMDISK_SIZE=0x4000000，
# 断言见 app/mt_boot/mt_boot.c:775)。
# 注意：内核只按“第一个成员”的 magic 选解压器，而原厂 boot.img 的 ramdisk 是
# LZ4，所以 vendor ramdisk 必须同样用 LZ4。改成 gzip 后内核 LZ4 解压器读到
# gzip 数据直接失败 -> initramfs 不完整 -> 没有 /init，开机即死（表现为
# 静默重启 + AP Watchdog，且 AEE 抓不到内核异常）。
# 体积问题改为删掉 TWRP 用不到的指纹 TA 解决（见 vendor/thh/ta）：
# 保留 modules 与其余 TA 后 LZ4 = 58.2MB，加 boot ramdisk 共 59.5MB < 64MB。
BOARD_RAMDISK_USE_LZ4 := true
TARGET_NO_KERNEL := true

# AVB
BOARD_AVB_ENABLE := true
BOARD_AVB_MAKE_VBMETA_IMAGE_ARGS += --flags 3
BOARD_AVB_ROLLBACK_INDEX := $(PLATFORM_SECURITY_PATCH_TIMESTAMP)
BOARD_AVB_RECOVERY_ALGORITHM := SHA256_RSA4096
BOARD_AVB_RECOVERY_KEY_PATH := external/avb/test/data/testkey_rsa4096.pem
BOARD_AVB_RECOVERY_ROLLBACK_INDEX := $(PLATFORM_SECURITY_PATCH_TIMESTAMP)
BOARD_AVB_RECOVERY_ROLLBACK_INDEX_LOCATION := 1

# Partitions
BOARD_VENDOR_BOOTIMAGE_PARTITION_SIZE := 67108864

BOARD_SUPER_PARTITION_SIZE := 9126805504
BOARD_SUPER_PARTITION_GROUPS := main
BOARD_MAIN_SIZE := 9122611200 # (BOARD_SUPER_PARTITION_SIZE - 4194304) 4MiB
# Android 16 ROM 在 super 内新增了 system_ext / vendor_dlkm / odm_dlkm / mi_ext，
# 但 AOSP 16 的 soong fsgen 只支持一组固定的 super 子分区，白名单见
# build/soong/filesystem/super_image.go，mi_ext 不在其中；而且本树没有任何模块
# 产出 mi_ext 镜像（AOSP 没有 mi_ext image 类型），列在这里还会触发
# "mi_ext image listed in partition groups, but its module was not specified"。
# 本次只构建 vendor_boot（不会生成 super.img），因此这里不列入 mi_ext；
# mi_ext 在 fstab / twrp.flags 中保留，运行时可正常挂载和刷写。
BOARD_MAIN_PARTITION_LIST := system system_ext product vendor odm vendor_dlkm odm_dlkm

TARGET_COPY_OUT_ODM := odm
TARGET_COPY_OUT_PRODUCT := product
TARGET_COPY_OUT_SYSTEM := system
TARGET_COPY_OUT_SYSTEM_EXT := system_ext
TARGET_COPY_OUT_VENDOR := vendor
TARGET_COPY_OUT_VENDOR_DLKM := vendor_dlkm
TARGET_COPY_OUT_ODM_DLKM := odm_dlkm

BOARD_PRODUCTIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_SYSTEM_EXTIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_ODMIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_VENDOR_DLKMIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_ODM_DLKMIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_USERDATAIMAGE_FILE_SYSTEM_TYPE := f2fs

BOARD_USES_VENDOR_DLKMIMAGE := true

TARGET_USERIMAGES_USE_EXT4 := true
TARGET_USERIMAGES_USE_F2FS := true

# Properties
TARGET_SYSTEM_PROP += $(DEVICE_PATH)/system.prop

# System as root
# BOARD_BUILD_SYSTEM_ROOT_IMAGE 在 AOSP 11 起已废弃、AOSP 16 中直接报错：
# 所有设备都是 system-as-root，无需（也不能）再声明。

# Screen density
TARGET_SCREEN_DENSITY := 480

# Resolution
TARGET_SCREEN_HEIGHT := 2460
TARGET_SCREEN_WIDTH := 1080

# Treble
BOARD_VNDK_VERSION := current

# Recovery
TARGET_NO_RECOVERY := true
BOARD_HAS_LARGE_FILESYSTEM := true
BOARD_HAS_NO_SELECT_BUTTON := true
BOARD_SUPPRESS_SECURE_ERASE := true
BOARD_EXCLUDE_KERNEL_FROM_RECOVERY_IMAGE := true
BOARD_MOVE_RECOVERY_RESOURCES_TO_VENDOR_BOOT := true
BOARD_INCLUDE_RECOVERY_RAMDISK_IN_VENDOR_BOOT := true
TARGET_RECOVERY_PIXEL_FORMAT := RGBX_8888

# USB Mounting
TARGET_USE_CUSTOM_LUN_FILE_PATH := /config/usb_gadget/g1/functions/mass_storage.usb0/lun.%d/file

# Debug
TARGET_USES_LOGD := true
TWRP_INCLUDE_LOGCAT := true

# Crypto
TW_INCLUDE_CRYPTO := true
TW_INCLUDE_CRYPTO_FBE := true
TW_INCLUDE_FBE_METADATA_DECRYPT := true
BOARD_USES_METADATA_PARTITION := true
# Android 16 ROM 的 /data 使用 fscrypt policy v2 (aes-256-xts/cts + inlinecrypt_optimized)
TW_USE_FSCRYPT_POLICY := 2

# Hack
# Android 16 (API 36) 在代号为 REL 时会校验 PLATFORM_VERSION 与 API 级别的对应关系，
# 这里沿用社区 twrp-16.0 设备树的写法：用一个高于正式发行版的版本号绕过该检查
PLATFORM_VERSION := 99.87.36
PLATFORM_VERSION_LAST_STABLE := $(PLATFORM_VERSION)
PLATFORM_SECURITY_PATCH := 2099-12-31
VENDOR_SECURITY_PATCH := $(PLATFORM_SECURITY_PATCH)
BOOT_SECURITY_PATCH := $(PLATFORM_SECURITY_PATCH)

# Tools
TW_INCLUDE_RESETPROP := true
TW_INCLUDE_LIBRESETPROP :=true
TW_INCLUDE_REPACKTOOLS := true

# Haptic
# TWRP talks to the Xiaomi vibratorfeature AIDL HAL, which drives the awinic
# haptic through /sys/class/leds/vibrator. Two problems had to be worked around:
#   * the HAL creates a DynamicEffectThread and calls Thread::run() on it, which
#     TWRP's libutils rejects (RefBase not owned yet) - libthreadfix.so pre-owns
#     the object before forwarding to the real Thread::run();
#   * HAL probing leaves the driver in RTP mode with state=1, so every later
#     playback is a no-op - the wrapper clears it after startup.
# See recovery/root/vendor/bin/vibrator-hal.sh and init.recovery.mt6895.rc.
# TW_SUPPORT_INPUT_AIDL_HAPTICS_FIX_OFF makes TWRP call off() after the timeout.
TW_SUPPORT_INPUT_AIDL_HAPTICS := true
TW_SUPPORT_INPUT_AIDL_HAPTICS_FQNAME := "IVibrator/vibratorfeature"
TW_SUPPORT_INPUT_AIDL_HAPTICS_FIX_OFF := true

# TWRP Configuration
TW_FRAMERATE := 120
TW_THEME := portrait_hdpi
TW_DEFAULT_LANGUAGE := zh_CN
TW_INPUT_BLACKLIST := hbtp_vm
TW_DEFAULT_BRIGHTNESS := 1000
TW_BRIGHTNESS_PATH := "/sys/devices/platform/soc/soc:mtk_leds/leds/lcd-backlight/brightness"
TW_DEVICE_VERSION := Redmi_Note_11T_Pro_twrp16
TW_LOAD_VENDOR_MODULES := "haptic.ko"
TW_CUSTOM_CPU_TEMP_PATH := /sys/class/thermal/thermal_zone54/temp
TW_EXCLUDE_APEX := true
TW_EXTRA_LANGUAGES := true
TW_INCLUDE_NTFS_3G := true
TARGET_USES_MKE2FS := true
TW_INCLUDE_FASTBOOTD := true
TW_INCLUDE_FUSE_EXFAT := true
TW_EXCLUDE_DEFAULT_USB_INIT := true
TW_ENABLE_ALL_PARTITION_TOOLS := true
TW_HAS_USB_OTG := true
# 优先加载 recovery ramdisk 中的预编译模块，并跳过 GKI 自带模块，避免与 ROM 的 vendor 模块冲突
TW_LOAD_PREBUILT_MODULES_AT_FIRST := true
TW_LOAD_VENDOR_MODULES_EXCLUDE_GKI := true
