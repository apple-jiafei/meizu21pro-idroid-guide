# 魅族 21 Pro 运行 iOS 完全指南（iDroid 实战记录）

> 📱 **一句话结论**：魅族 21 Pro（骁龙 8 Gen 3）可以跑起 iOS，桌面流畅、全屏铺满、可侧载 App。
> 但它是 **iDroid（App 方案）**，不是刷机双系统——跑的是 iOS 27.2.1，不能打电话、无 App Store。
>
> 本仓库记录完整折腾过程，重点解决两个国产 ROM 专属坑：**子进程被杀导致起不来** + **上下黑边**。

---

## 📸 效果展示

<div align="center">
<img src="images/idroid-meizu21pro-home.jpg" width="360" alt="魅族21 Pro 上运行 iDroid 的 iOS 桌面，全屏铺满无黑边">
</div>

<p align="center">
实机截图 · 1368×3192 全屏铺满 · 顶部状态栏 / 底部 Dock / 小组件全部正常
</p>

---

## 📑 目录

1. [先搞懂：两条「安卓装 iOS」路线](#一先搞懂两条安卓装-ios-路线)
2. [为什么魅族 21 Pro 值得试](#二为什么魅族-21-pro-值得试)
3. [完整实操步骤](#三完整实操步骤)
4. [坑 1：iOS 起不来（子进程被杀）](#四坑-1ios-起不来子进程被杀)
5. [坑 2：上下黑边](#五坑-2上下黑边)
6. [最终配置与验证结果](#六最终配置与验证结果)
7. [已知限制（必读）](#七已知限制必读)
8. [常见问题](#八常见问题)
9. [参考与致谢](#九参考与致谢)

---

## 一、先搞懂：两条「安卓装 iOS」路线

网上流传的「红米刷 iOS 26」其实是两条完全不同的技术路线，别搞混：

| 对比项 | 路线 A：真·刷机（XNU 内核移植） | 路线 B：App 方案（iDroid）✅ 本文 |
|---|---|---|
| 代表项目 | `iola1999/hackios-redmi-k90-annibale` | `tiann/iDroid` |
| 原理 | 把 XNU 内核 + iOS 用户态移植到手机，与 Android 双分区启动 | 普通 App，用 seccomp 拦截系统调用扮演 XNU，Metal 经 Vulkan 走 GPU |
| 系统版本 | 原生 iOS 26.6.2 | iOS 27.2.1 |
| 是否刷机 | 要解 BL、改 GPT 分区，有变砖风险 | **不刷机、不解 BL、不动分区**，卸载即恢复 |
| 已验证机型 | 仅 REDMI K90 一台（骁龙 8 至尊版） | 众多机型，含骁龙 8 Gen 3 |
| 通话/短信 | 开发中 | ❌ 不支持 |
| App Store | 明确不列入目标 | ❌ 无，只能侧载未加密 IPA |
| 上手难度 | 极难，需数周至数月移植 | ⭐ 装个 APK 即可 |

**本文结论**：魅族 21 Pro 走**路线 B**。路线 A 目前社区没有魅族/8 Gen 3 分支，现成镜像刷不进去，理论上能移植但需要大佬投入大量工程，短期内不现实。

---

## 二、为什么魅族 21 Pro 值得试

魅族 21 Pro 的硬件几乎命中 iDroid 全部兼容项：

| 条件 | 魅族 21 Pro | 判定 |
|---|---|---|
| 处理器 | 骁龙 8 Gen 3（SM8650），ARMv9 支持 LSE 原子指令 | ✅ |
| 内存 | 12GB / 16GB（要求 ≥6GB，推荐 8GB） | ✅ |
| 空闲存储 | 256GB 起步（要求 ≥50GB） | ✅ |
| GPU | Adreno 750（官方明确支持，首启问题 v0.2 已修） | ✅ |
| 内核 | 6.1.25 GKI（要求 ≥5.13 或带 PAC 回移的 5.10） | ✅ |
| 系统 | Flyme 12.7 / Android 16（API 36） | ⚠️ 有坑，见下文 |

注意最后一行：**Flyme 砍掉了开发者选项里的「暂停执行后台程序」开关**，这正是最大的坑。但好消息是——有办法绕过。

---

## 三、完整实操步骤

### Step 1：安装 iDroid

需要 **beta 版**（正式版 0.8 有黑边 bug，见[坑 2](#五坑-2上下黑边)）。

- Beta 版下载：<https://github.com/tiann/iDroid/releases/tag/beta>
  （资产 `iDroid-beta.apk`，约 27MB，版本 `0.8-144-g4e391bb`）
- 正式版下载：<https://github.com/tiann/iDroid/releases/latest>

> ⚠️ Beta 是自动构建、未经人工测试的版本；正式版无法覆盖安装更旧的 APK，但 beta 可覆盖正式版。

直接把 APK 传到手机安装即可（数据线、微信文件传输、局域网均可）。

### Step 2：走首次向导

打开 App，按提示走：

1. **Check device（检查设备）**：处理器 / 内核 / 内存 / 存储 / GPU 全部通过（魅族 21 Pro 全绿）。
2. **Allow processes（允许进程）**：这一步要解除安卓子进程限制——**魅族开发者选项里没有对应开关，这是坑 1，见下文**。
3. **Get firmware（获取固件）**：下载约 11GB iOS 固件，可断点续传，建议 Wi-Fi + 留 50GB 空间。
4. **Prepare（准备）**：解压准备固件，约两分钟。

### Step 3：解除子进程限制（关键）

见 [坑 1](#四坑-1ios-起不来子进程被杀)。用数据线 + ADB 执行一次即可。

### Step 4：启动 iOS

点「启动」，首次启动约几分钟（类似新 iPhone 恢复后首次开机），之后启动不到一分钟，直接进桌面，无锁屏。

### Step 5：验证全屏

如果按上面步骤用了 beta 版，应该全屏铺满、无黑边。若仍有黑边，见 [坑 2](#五坑-2上下黑边)。

---

## 四、坑 1：iOS 起不来（子进程被杀）

### 现象

启动后 App 报 **「iOS did not start / iOS 没有启动日志在 files/ikernel.log」**。

### 诊断过程

导出日志（长按图标 → 设置 → 分享日志），分析发现：

- 硬件全部达标，内核 6.1.25、内存 11.8GB、GPU 正常；
- 第二次启动时 **SpringBoard 桌面、几十个 iOS 小组件全都加载了，GPU 也已出画面**，说明已经启动到非常后期；
- 但日志里出现两条 `ended without notice: host signal 9`——**iOS 子进程被 Android 宿主强杀**；
- 负责上报「启动成功」的 `idroid-installd` 守护进程没能运行，`home-ready` 标志文件始终没写出，App 因此判定失败。

读 iDroid 源码确认：App 判定成功的**唯一标准**是 iOS 客体写出 `/private/var/idroid/home-ready` 文件，而这个文件只在 SpringBoard 完全启动后才生成。

### 根因

iDroid 官方 README 明确写着，首次向导的 **Allow processes** 步骤要解除安卓的「phantom process（子进程）数量限制」：

- Android 13+ 靠**开发者选项里的开关**；
- Android 12 靠 ADB 命令。

**而 Flyme 的开发者选项里根本没有这个开关**（只有「标准限制 / 不允许后台进程 / 限制 1-4 个进程」，都不是也解不了 phantom 限制）。于是子进程被系统杀掉。

> 同类案例：GitHub issue **#1993**（小米 HyperOS 2 / Android 15 卡在同一关）、**#597**、**#1843**（signal 9 杀子进程）。

### 解决：用 ADB 命令绕过缺失的开关（无需 root）

**1. 开启 USB 调试**

- 设置 → 关于手机 → 连点「版本号」7 次，开启开发者选项；
- 开发者选项 → 打开「USB 调试」；
- 数据线连电脑，手机弹窗点「允许」，勾选「一律允许」。

**2. 执行解除命令**

本仓库提供了双击脚本 [`scripts/解除子进程限制-Windows.bat`](scripts/解除子进程限制-Windows.bat)（已内置 Google 官方 adb.exe 的调用），双击即可自动执行并验证。等价命令如下：

```bash
adb shell settings put global settings_enable_monitor_phantom_procs false
adb shell device_config set_sync_disabled_for_tests persistent
adb shell device_config put activity_manager max_phantom_processes 2147483647
```

**3. 验证**

```bash
adb shell settings get global settings_enable_monitor_phantom_procs
adb shell dumpsys activity settings | grep max_phantom_processes
```

两项应分别返回 `false` 和 `2147483647`。

**4. 重新启动 iOS**

执行完回到手机重新打开 iDroid 启动即可，这次子进程不会再被杀。

> 💡 不想连电脑？可以装 **Shizuku**（免 root），激活后用支持 Shizuku 的终端 App 执行同样的命令。

---

## 五、坑 2：上下黑边

### 现象

iOS 画面在屏幕中间，**左右贴边、上下各留一条黑边**。

### 根因

魅族 21 Pro 屏幕是 **1368×3192，比例正好 21:9（2.3333）**，比 iPhone 的 2.16:1 更修长。

iDroid v0.8 的 `PhoneDisplay.java` 有一段适配逻辑：把客体 iOS 拉高以适配高屏比手机，但上限锁死在 21:9：

```java
float ratio = (float) longSide / shortSide;
if (ratio < 844f/390 || ratio > 21f/9) ratio = 844f/390;
```

魅族屏幕比例正好压在这条临界线上，实际取值又受状态栏等因素影响，很容易回退到 iPhone 标准 2.16:1，于是上下留黑边。

> 这是 v0.8 的已知缺陷：GitHub issue **#429** 至今 open，OPPO Find X9、vivo X300 Pro 等多台高屏比国产机在 v0.8 上都有相同黑边。

### 解决：升级到 beta 版

最新 beta（`0.8-144`）新增 **pixel-perfect 1:1 显示模式 + 406pt 界面宽度**（issue #1896），专门修复高屏比适配。升级后黑边完全消失，全屏铺满。

安装方式见 [Step 1](#step-1安装-idroid)：直接下载 beta APK 覆盖安装即可（保留数据）。

---

## 六、最终配置与验证结果

| 项目 | 结果 |
|---|---|
| 设备 | 魅族 21 Pro / SM8650 / Adreno 750 / 11.8GB / Android 16 / Flyme 12.7 |
| iDroid 版本 | `0.8-144-g4e391bb`（beta） |
| 子进程限制 | 已解除（phantom 监控 false，上限 2147483647） |
| iOS 启动 | ✅ 正常进入桌面 |
| 全屏显示 | ✅ 截图 1368×3192，顶部/底部纯黑行均为 0，四角均有画面 |
| 可用功能 | 桌面、小组件、控制中心、Safari、相机、侧载 IPA、Wi-Fi、音频 |
| 不可用 | 蜂窝通话、短信、移动数据、Apple ID、App Store |

---

## 七、已知限制（必读）

- ❌ **不能打电话、发短信、用移动数据**：iDroid 不是完整的备用机系统，是「能跑 iOS 桌面和 App 的 App」。
- ❌ **无 Apple ID、无 App Store**：只能侧载未加密的 IPA。
- ⚠️ **版本是 iOS 27.2.1，不是 iOS 26**。
- ⚠️ **实验性项目，稳定性一般**：部分 App、GPU 渲染可能有兼容问题。
- ⚠️ **无法回退正式版**：Android 不允许旧 APK 覆盖新版本，除非卸载重装（丢数据）。
- ⚠️ **固件约 11GB** 从苹果服务器下载，许可合规性由使用者自行负责。

---

## 八、常见问题

**Q：装完 beta 想换回正式版怎么办？**
A：Android 不允许版本回退，只能卸载 iDroid 重装正式版（会丢 iOS 内数据）。

**Q：重启手机后子进程限制会被重置吗？**
A：`device_config` 设置是持久的，一般不用重复执行；若发现又起不来，重新双击一次脚本即可。

**Q：iDroid 会不会影响我的 Android 系统？**
A：不会。全程不刷机、不解 BL、不动分区，卸载 App 即干净恢复。

**Q：能双卡双待 / 打电话吗？**
A：不能。这是 iDroid 的机制限制，与机型无关，短期内不会有。

**Q：其他魅族机型能用吗？**
A：只要满足硬件门槛（骁龙 8 Gen 3 级别、≥6GB 内存、≥50GB 空间、内核 ≥5.13）大概率可行，核心坑（子进程限制 + 黑边）的解法通用。

---

## 九、参考与致谢

- iDroid 官方仓库：<https://github.com/tiann/iDroid>（GPL-3.0）
- 关键 issue：#1896（pixel-perfect 模式）、#1086 / #1860（高屏比适配）、#1993（子进程限制检测）、#429（黑边）
- Beta 版下载：<https://github.com/tiann/iDroid/releases/tag/beta>

> ⚠️ **免责声明**：本文为个人技术折腾记录，仅供学习交流，不构成任何刷机或操作建议。
> iDroid 为实验性项目，使用前请自行备份重要数据；iOS 固件受苹果许可协议约束，请自行了解并遵守相关法律法规。
> 作者与本项目不对任何设备损坏、数据丢失或许可纠纷承担责任。
