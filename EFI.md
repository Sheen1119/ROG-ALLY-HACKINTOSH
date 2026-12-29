# ROG Ally RC71L · EFI 整包

[返回项目](README.md) · [下载 ZIP](ROG-Ally-RC71L-Tahoe-25G450-OC108-EFI.zip) · [外置盘排查](bringup.md) · [组件来源](SOURCES.md)

SHA-256：`2bef04a4f14e19a6f5c14ac723d76bfa212c10a902084638cd2b2a8a38de8be9`

这是从已验证的 RC71L 引导文件、桌面测试配置和配套扩展重新组装的 OpenCore 1.0.8 副本。ZIP 中的 `EFI` 目录含 BOOT、OC、Xbox360。已检查压缩包完整性、路径和身份字段，通过 ocvalidate 1.0.8；清空身份后的副本尚未在实机上重新启动。

## 启动前必读

1. 解压后在 `EFI/OC/config.plist → PlatformInfo → Generic` 填写**自己的** SystemSerialNumber、MLB、SystemUUID 和 ROM（6 字节 Data）。前三项留空，ROM 为六个零字节。机型保留 MacBookPro16,1，不是个人序列号。
2. 保留可启动备份，先在单独的外置测试盘验证。分区根目录应有 `EFI/BOOT/BOOTx64.efi`、`EFI/OC/config.plist` 和 `EFI/Xbox360/config.ini`；不要套两层 EFI 或覆盖 Windows 引导。
3. 这份实验配置关闭了 OpenCore 的 SecureBootModel，并放宽了 SIP 和 AMFI 相关限制。先核对自己需要的系统保护设置。不要上传填入个人信息后的配置。
4. ZIP 包含 PhxBringup，不包含装在 macOS 系统中的 PhxAccel、NVMTL、RADV 或 GPU 固件。仅复制 EFI 不会启用 Metal 或桌面接管，B 模式也没有写进 EFI。详见[显卡实测](graphics.md)。

[XHC3.plist](XHC3.plist) 只是方便比对的两项属性，整包中已包含，不需另行合并。

| 层 | 本机配置 | 验收边界 |
| --- | --- | --- |
| 引导 | OpenCore 1.0.8，MacBookPro16,1，Z1 Extreme 8 核 | 完成 Tahoe 25G450 安装及桌面启动 |
| USB | USBToolBox、UTBMap、AllyUSBStorage，XHC3 路径见上 | 外接安装盘在本机通过，未遍历所有扩展坞 |
| Wi-Fi | MT7922，AirportMtkWlan 2.4.8 | 联网可用，不包含蓝牙 |
| GPU 引导 | PhxBringup，build 34 | 只完成初始化，不足以让系统获得 Metal |
| GPU 系统组件 | PhxAccel、NVMTL、RADV；NMXAccel 和 PhxAMDFB 为运行时服务 | 通过基础绘制和桌面送帧，详见[实测](graphics.md) |
| 输入 | VoodooI2C 2.9.1、VoodooI2CHID；UsbXbox360Dxe 1.8.2 | UEFI 手柄选择可用，系统内手柄未驱动 |
| 声音、蓝牙 | AppleALC 1.9.8 已加载；当前未启用蓝牙扩展 | 两项均未打通 |

### 怎么读这份记录

核对的是配置文件里启用的项目，以及关机前系统报告、加载列表和 I/O Registry 的状态。三者作用不同：配置有条目，不代表系统实际加载；扩展已加载，也不代表硬件能用。声卡就是现成的例子。

显卡尤其需要区分 EFI 和系统组件。只复制 PhxBringup 或只改设备名称，无法复现实测的 Metal 渲染结果。此处没有把上游驱动当作本项目原创代码重新发布。
