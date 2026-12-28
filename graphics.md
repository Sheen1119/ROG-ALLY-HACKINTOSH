# 780M：能画出来，和能流畅上屏，是两件事

[返回项目](README.md) · [数据](panel.csv) · [复算](panel.awk) · [上游与引用](SOURCES.md)

## 一次只验收一层

**第一层：设备初始化。** 最早的探测记录里，PhxBringup 已加载，build 34，`NMXAccel=0`、`PhxAMDFB=0`，Metal 枚举设备数是 0。所以 EFI 里出现了显卡扩展，并不等于应用能用 Metal。

**第二层：应用渲染。** 基于 [nullarc 0.4.0-alpha](https://github.com/luuumi-dev/nullarc/releases/tag/v0.4.0-alpha) 的用户态组件，用固定提交的源码重新编译 PhxBringup 和 PhxAccel。上游的 [PhxBringup 匹配表](https://github.com/luuumi-dev/nullarc/blob/e1bbe9d0bd872786c25cec5cfe0c41432ed5e4c7/src/phxbringup/Info.plist#L32) 和 [PhxAccel / PhxFB 匹配表](https://github.com/luuumi-dev/nullarc/blob/e1bbe9d0bd872786c25cec5cfe0c41432ed5e4c7/src/phxaccel/Info.plist#L35-L45) 已包含 `0x15bf1002`。这里做的是整合、构建和实测，显卡驱动本身由上游开发。

先不让新驱动接管内屏。探针沿 I/O Registry 找到实际 PCI 设备，确认是 `1002:15bf`，再把 64 × 64 的私有纹理清成红色，绘制绿色三角形，复制到共享缓冲区，检查颜色计数、角落和中心点。实机输出摘录：

```text
metal_device_count=1
device=AMD Radeon 780M Graphics (RADV PHOENIX) (NVMTL over AMD Radeon 780M Graphics (RADV PHOENIX))
pci=1002:15bf
draw=submitting
red=2944 green=1152
render=PASS
```

两种颜色共 4,096 像素。这证明该设备完成了这次基础绘制和读回，不能由此推出所有 Metal 3 特性或视频编解码都可用。这里的 Metal 经过 [NVMTL、着色器翻译和 Mesa RADV](https://github.com/luuumi-dev/nullarc/blob/e1bbe9d0bd872786c25cec5cfe0c41432ed5e4c7/README.md#L49-L69)，并非 Apple 为 780M 提供的原生驱动。

**第三层：桌面。** 先保留应用模式的回退点，只试一次内屏接管。确认 PhxAMDFB 和 NMXAccel 活跃、WindowServer 允许使用加速、拖动窗口时送帧计数增加、独立绘制仍通过，再保留桌面模式。启动日志里有一次 `frames on the panel 75`，是当时的累计帧数，不是 75 FPS。关机前系统报告为 1920 × 1080 @ 120.00 Hz，Metal 3。

## 复现探针

在已有驱动的 macOS 环境中，从仓库根目录执行。程序不安装驱动，也不更改 EFI。

```sh
xcrun clang -fobjc-arc -Wall -framework Foundation -framework Metal -framework IOKit Draw.m -o mtlprobe
./mtlprobe
```

返回码 0 表示通过，1 表示绘制失败，2 表示没找到目标 PCI 设备。用 `./mtlprobe --host-selftest` 可以在另一台 Mac 检查探针本身；它会跳过 PCI 身份核对，输出带有 `HOST_SELFTEST_ONLY`，不能替代 Ally 成绩。

## 为什么拖动访达窗口会卡

本机接电、不接外屏，继续拖动同一个窗口。保持 SSE 开启，在同一次启动中对比 `debug.phxfb_alias` 的 1 → 0 → 1。各段先等约 0.5 秒再采样约 6 秒，用单调时钟计时。A 优先用系统内存别名，找不到匹配时仍可回退到 BAR；B 明确走 BAR。参见 [参数定义](https://github.com/luuumi-dev/nullarc/blob/e1bbe9d0bd872786c25cec5cfe0c41432ed5e4c7/src/phxaccel/accel/phxfb.cpp#L34-L37) 和 [实际选路](https://github.com/luuumi-dev/nullarc/blob/e1bbe9d0bd872786c25cec5cfe0c41432ed5e4c7/src/phxaccel/accel/phxfb.cpp#L631-L640)。

[CSV](panel.csv) 里的计数都是结束读数减起始读数，去掉了时间戳、主机名和本地路径。用系统自带的 awk 就能复算，不需要显卡或管理员权限。

```sh
LC_ALL=C awk -f panel.awk panel.csv
```

| 阶段 | 毫秒 | 拷贝数 | 累计拷贝耗时 (µs) | iop_ok | late | VBL |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| A1 | 6020 | 109 | 6021499 | 109 | 109 | 722 |
| B | 6030 | 254 | 3559037 | 253 | 0 | 723 |
| A2 | 6018 | 110 | 6028966 | 110 | 110 | 723 |

- 拷贝数 = `src_surf + src_res`；单次毫秒 = `copy_us_sum / 拷贝数 / 1000`；每秒拷贝次数 = `拷贝数 × 1000 / elapsed_ms`。合并 A 时先加总分子、分母再相除。
- 以 B 为例：3,559,037 ÷ 254 ÷ 1,000 ≈ **14.012 ms**，254 ÷ 6.030 ≈ **42.1 次/秒**。B 比合并的 A 平均单次耗时低约 **74.5%**。
- [计数器定义](https://github.com/luuumi-dev/nullarc/blob/e1bbe9d0bd872786c25cec5cfe0c41432ed5e4c7/src/phxaccel/accel/nvrm-accel.cpp#L1480-L1502)里，`late` 在等待跨过两个刷新周期仍未见对应 tick 时计数。它不是丢帧数。三轮 `flips`、`fail` 和 `vm_refused` 增量均为零。
- 多项计数按顺序读取，不是原子快照。B 组的拷贝数比 `iop_ok` 多 1；A 组累计拷贝耗时略大于采样时长。采样边界可能跨过正在处理的帧，保留差异，不手动修正。
- 120 Hz 对应约 8.33 ms 的刷新间隔。这里的 VBL 有[软件计时逻辑](https://github.com/luuumi-dev/nullarc/blob/e1bbe9d0bd872786c25cec5cfe0c41432ed5e4c7/src/phxaccel/accel/phxfb.cpp#L39-L52)，不能把它当成光学测量。B 的单次拷贝平均仍超过这个间隔。[这个版本的直接翻转分支](https://github.com/luuumi-dev/nullarc/blob/e1bbe9d0bd872786c25cec5cfe0c41432ed5e4c7/src/phxaccel/accel/nvrm-accel.cpp#L2253-L2258)检查的是另一种 framebuffer，实测也没有记录到直接翻转。

**结论：** 改变显示缓冲区写入路径后，短测有可逆的改善。手动拖动没有恒定负载，只有一轮 A/B/A；还需要重复测量窗口帧时间、CPU、功耗和长时间稳定性。默认路径在上游参考机上的表现不能拿来代替本机结果。

测试工具结束后恢复 A，再按实际使用需要手动选 B，关机前读回为 0。**桌面接管已保留，B 没有持久化。** 两者是独立设置。

## 还没解决的部分

- [当前内屏实现](https://github.com/luuumi-dev/nullarc/blob/e1bbe9d0bd872786c25cec5cfe0c41432ed5e4c7/src/phxaccel/accel/phxfb.cpp#L403-L429)只列出一个模式。系统显示 120 Hz 但没有切换菜单，符合这个实现。亮度调零会[关闭背光](https://github.com/luuumi-dev/nullarc/blob/e1bbe9d0bd872786c25cec5cfe0c41432ed5e4c7/src/phxaccel/accel/phxfb.cpp#L328-L348)，本机发生过一次，后来已恢复。
- 上游列出的 [UMA、复杂计算和睡眠问题](https://github.com/luuumi-dev/nullarc/blob/e1bbe9d0bd872786c25cec5cfe0c41432ed5e4c7/KNOWN_ISSUES.md#L10-L40)及[视频编解码、外接屏问题](https://github.com/luuumi-dev/nullarc/blob/e1bbe9d0bd872786c25cec5cfe0c41432ed5e4c7/KNOWN_ISSUES.md#L75-L82)是后续测试清单，并非这台机器全部复现过的故障。
