# TWRP device tree for Redmi Note 11T Pro (xaga) —— twrp-16.0
本 tree 同时支持 Redmi Note 11T Pro (xaga) 和 Redmi Note 11T pro+ (xagapro)

> 当前分支已从 **twrp-12.1 移植到 TWRP 16（twrp-16.0，基于 Android 16 / AOSP android-16.0.0_r1）**  
> 本项目基于github.com/dimensity-twrp-dev/device_xiaomi_xaga-TWRP 使用DeepSeek-V4-Flash移植
## 编译

TWRP 16.0 源码清单（`TWRP-Test` 组织的 AOSP 16 分支，内含 TWRP 自己的 recovery / build / vold 等仓库）：

```bash
repo init --depth=1 -u https://github.com/TWRP-Test/platform_manifest_twrp_aosp.git -b twrp-16.0
repo sync -j$(nproc --all) --force-sync --no-clone-bundle --no-tags

# 放入设备树（本仓库）
git clone https://github.com/hty0712/xaga_twrp16 -b twrp-16.0_5.10.66 device/xiaomi/xaga

source build/envsetup.sh
lunch twrp_xaga-bp2a-eng
mka vendorbootimage -j$(nproc --all)
```

> **lunch 写法（AOSP 16 变更）**：必须用 `<product>-<release>-<variant>` 三段式。
> `lunch twrp_xaga-eng` 会报 `Invalid lunch combo`（旧的两段式只适用于 twrp-12.1 及更早）。
> 等价写法：`lunch twrp_xaga`（release 默认 `bp2a`、variant 默认 `eng`）、
> `lunch twrp_xaga bp2a eng`，或 `breakfast xaga`（TWRP 自带包装，
> 展开为 `lunch twrp_xaga-bp2a-userdebug`）。

产物是 `out/target/product/xaga/vendor_boot.img`：

- recovery 被打包进 `vendor_boot`（`BOARD_INCLUDE_RECOVERY_RAMDISK_IN_VENDOR_BOOT`），
  内核仍由 ROM 的 `boot.img` 提供（`TARGET_NO_KERNEL := true`），因此 TWRP 与 ROM 内核版本必须匹配；
- 本分支的 `prebuilt/dtb` 已替换为安卓 16 ROM `vendor_boot.img` 中的 dtb（327372 字节），
  `BOARD_DTB_SIZE` 同步更新，请勿混用旧 ROM 的 dtb。

### 刷入镜像

- 使用 releases 中压缩包的 bat 文件 (推荐)

```
-- 压缩包内包含了 TWRP 和官方的 Recovery 文件，

-- 下载并解压，双击打开bat文件，按照提示操作即可 (仅能在 bootloader 状态下使用)
```

- 使用 fastboot 命令手动刷入

## 适用范围 / 版本要求
目前分支能引导版本:
5.10.269 内核版本(最新系统)


## 移植说明（twrp-12.1 → twrp-16.0）

| 项目 | 改动 |
| --- | --- |
| `BoardConfig.mk` | `PLATFORM_VERSION` 改为 TWRP16 约定的 `99.87.36`（A16 下 REL 代号会校验版本号），新增 `BOOT_SECURITY_PATCH`、`BUILD_BROKEN_ELF_PREBUILT_PRODUCT_COPY_FILES` |
| 动态分区 | `BOARD_MAIN_PARTITION_LIST` 增加 `system_ext` / `vendor_dlkm` / `odm_dlkm`（安卓 16 ROM 的 super 布局），并补充 erofs 文件系统类型。**`mi_ext` 不能列入**：AOSP 16 的 soong fsgen 只支持固定的 super 子分区白名单（`build/soong/filesystem/super_image.go`），且没有任何模块产出 mi_ext 镜像 |
| `device.mk` | 新增 `PRODUCT_SOONG_NAMESPACES`（A16 下设备树内 `Android.bp` 模块必须显式声明命名空间）；`virtual_ab_ota.mk`、`emulated_storage.mk` 改用 `inherit-product-if-exists`；`AB_OTA_PARTITIONS` 补齐新分区；修正 `TARGET_RECOVERY_DEVICE_MODULES` 被 `:=` 覆盖的写法 |
| `twrp_xaga.mk` | `aosp_base.mk`（A16 已移除）改为 `base.mk`，`gsi_keys.mk` 改为按存在继承 |
| fstab | `first_stage_ramdisk/fstab.mt6895`、`system/etc/recovery.fstab` 按安卓 16 ROM 同步：新增 `mi_ext` / `system_ext` / `vendor_dlkm` / `odm_dlkm`，`/data` 补上 `compress_mode=user,compress_cache,atgc,age_extent_cache` |
| `twrp.flags` | 新增 `super` / `cust` / `mcf_ota` / `gpueb` / `vcp` / `apusys` / `ccu` / `mvpu_algo` / `odmdtbo` 等可刷写分区；修正 `nvdata`/`nvcfg`/`protect_f`/`protect_s` 的设备路径与 `sspm_2`、`md1img` 的显示名 |
| 加密 | 新增 `TW_USE_FSCRYPT_POLICY := 2`，与 ROM 的 `fileencryption=...:v2+inlinecrypt_optimized` 一致 |
| 模块加载 | 新增 `TW_LOAD_PREBUILT_MODULES_AT_FIRST`、`TW_LOAD_VENDOR_MODULES_EXCLUDE_GKI`、`TW_SUPPORT_INPUT_AIDL_HAPTICS_FIX_OFF` |
| 振动 | 用 `recovery/root/vendor/bin/vibrator-hal.sh` 启动小米振动 HAL：`libthreadfix.so` 修复 `Thread::run` 崩溃，HAL 就绪后复位 awinic 驱动的 `activate/activate_mode/effect_id`（HAL 探测会残留 RTP 模式与 state=1，导致后续振动全部无效） |
| CI | 新增 `.github/workflows/Make twrp-16.0.yml` |

### TWRP 设置保存（persist）

TWRP 16（twrp-16.0）把设置文件写死在 `TW_PERSIST_DIR = /mnt/vendor/persist/TWRP`
（`bootable/recovery/variables.h`），而 `TWFunc::GetRootPath()` 只会保留路径的第一级，
`/mnt/vendor/persist/TWRP` 被截成 `/mnt`，所以 TWRP 的 `MountByPath()` / `FindPartitionByPath()`
永远找不到这个嵌套挂载点。结果是：persist 从没被挂载，设置被写进 `/mnt` 的 tmpfs，
重启后直接消失（`twrp mount /mnt/vendor/persist` 会报“找不到分区路径 /mnt”，可直接复现）。

另外 `TWPartition::MountPersistRootIfNeeded()`（`partition.cpp`，处理 twrp.flags 中
`/mnt/vendor/persist` 那一行时调用）会“挂载后立刻卸载”，所以即使 init 事先挂好 persist，
只要 twrp.flags 里还留着该条目也会被它卸掉。

因此（不改 TWRP 源码的前提下）：

- `init.recovery.mt6895.rc` 在 `on fs` 里把 persist 挂到 `/mnt/vendor/persist`（早于 TWRP 启动）；
- `twrp.flags` **不能**再把 `/mnt/vendor/persist` 声明为可挂载分区，persist 的备份/刷写改用
  `/persist_image`（`emmc`，整分区镜像）。

仍需真机验证的点：解密（fscrypt v2 + 元数据加密）、OTG，以及 `TW_CUSTOM_CPU_TEMP_PATH`
（`thermal_zone54` 在安卓 16 内核中的编号可能变化）。

===================================================================================<br>
The Redmi Note 11T Pro (codenamed _"xaga"_) is a high-end, mid-range smartphone from Xiaomi.

It was released in May 2022.

## Device specifications

|                   Basic | Spec Sheet                                                |
| ----------------------: | :-------------------------------------------------------- |
|                     CPU | Octa-core CPU with 4x Arm Cortex-A78 up to 2.85GHz        |
|                 Chipset | Mediatek Dimensity 8100                                   |
|                     GPU | Mali-G610 MC6                                             |
|                  Memory | 6/8 GB RAM (LPDDR5 6400Mbps)                              |
| Shipped Android Version | 12                                                        |
|                 Storage | 128/256 (UFS 3.1)                                         |
|                 Battery | 5080 mAh                                                  |
|                 Display | 1080 x 2460 pixels, 6.6 inches, 30/48/50/60/90/120/144 hz |

![Redmi Note 11T Pro](https://cdn.cnbj0.fds.api.mi-img.com/b2c-shopapi-pms/pms_1653384568.5698588.png)
