# 来源与致谢

[返回项目](README.md)

## 从哪里得到思路

- Dipan Saha，Backdash，[Installing macOS on the ROG Ally](https://thebackdash.com/tech/installing-macos-on-the-rog-ally/)，2025-07-09。初代 Ally 的 USB、MMIO、触控和 Ventura 安装经验。本文的 XHC3 两项属性、Wi-Fi 在线恢复和 Metal 结果来自另一次实机实验。
- [国光的黑苹果安装教程](https://github.com/sqlsec/Hackintosh)与 [Dortania OpenCore Install Guide](https://dortania.github.io/OpenCore-Install-Guide/)：OpenCore 配置结构与排障背景，不是本机 EFI 的发布来源。
- [RapidEFI-Tool](https://github.com/JeoJay127/RapidEFI-Tool)：早期 EFI 和硬件报告对照。[Hackintosh-skill](https://github.com/zxmls-ai/Hackintosh-skill)：使用其中的只读审计工具辅助比对，不把静态检查当成实机通过。

## 引导与外设

- [Acidanthera OpenCorePkg 1.0.8](https://github.com/acidanthera/OpenCorePkg/releases/tag/1.0.8)：引导器和 ocvalidate。[AMD Vanilla](https://github.com/AMD-OSX/AMD_Vanilla)：AMD 内核补丁参考。
- [USBToolBox 工具](https://github.com/USBToolBox/tool)与[内核扩展](https://github.com/USBToolBox/kext)：USB 端口映射和匹配。
- [jlobue10 / UsbXbox360Dxe v1.8.2](https://github.com/jlobue10/UsbXbox360Dxe/releases/tag/v1.8.2)：仅指引导阶段的手柄选择。
- [Arxusion / AirportMtkWlan v2.4.8](https://github.com/Arxusion/AirportMtkWlan/releases/tag/v2.4.8)：MT7922 Wi-Fi。
- [VoodooI2C](https://github.com/VoodooI2C/VoodooI2C) 与 [VoodooI2CHID](https://github.com/VoodooI2C/VoodooI2CHID)：触控输入。[AppleALC](https://github.com/acidanthera/AppleALC)：已加载，未通过声音输出验收。

## 显卡

核心工作来自 **[luuumi-dev / nullarc](https://github.com/luuumi-dev/nullarc)** 及其上游贡献者。使用 [v0.4.0-alpha 发布包](https://github.com/luuumi-dev/nullarc/releases/tag/v0.4.0-alpha) 的组件，源码核对固定在 [e1bbe9d](https://github.com/luuumi-dev/nullarc/tree/e1bbe9d0bd872786c25cec5cfe0c41432ed5e4c7)。详细行号见[显卡测试](graphics.md)。

- [架构与参考平台](https://github.com/luuumi-dev/nullarc/blob/e1bbe9d0bd872786c25cec5cfe0c41432ed5e4c7/README.md#L29-L69)：Firebat U6C 的数据不作为 Ally 成绩。
- [驱动已知问题](https://github.com/luuumi-dev/nullarc/blob/e1bbe9d0bd872786c25cec5cfe0c41432ed5e4c7/KNOWN_ISSUES.md)：记录上游边界，不替代本机测试。
- [组件许可](https://github.com/luuumi-dev/nullarc/blob/e1bbe9d0bd872786c25cec5cfe0c41432ed5e4c7/LICENSE)与[第三方声明](https://github.com/luuumi-dev/nullarc/blob/e1bbe9d0bd872786c25cec5cfe0c41432ed5e4c7/THIRD_PARTY_NOTICES.md)：不同组件许可不同。[EFI 整包](EFI.md) 带有从上述提交构建的 PhxBringup，随包附 MIT 许可及 UsbXbox360Dxe 声明。没有打包系统端 PhxAccel、NVMTL、RADV、GPU 固件或 macOS 安装镜像。

## 本机记录

安装过程由实机反馈、USB 拓扑、EFI 文件差异、安装卷校验结果整理。性能数据来自一台 RC71L 的一次 A/B/A 采样。除脱敏 EFI 外，仓库保留[分段增量](panel.csv)、[复算工具](panel.awk)、[绘制探针](Draw.m)与必要摘录。未上传硬件报告原件、屏幕照片、个人标识或远程访问资料。
