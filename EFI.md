# 当前配置摘录

[返回项目](README.md) · [外置盘排查](bringup.md) · [组件来源](SOURCES.md)

这是当前桌面配置的选摘，供 RC71L 用户核对差异。没有完整 EFI、设备专属 ACPI、身份字段、固件或第三方驱动二进制。[XHC3.plist](XHC3.plist) 只含该控制器的两项属性，不可作为完整的 OpenCore config.plist 使用。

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
