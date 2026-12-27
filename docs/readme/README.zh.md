<div align="center">

<img src="../../assets/icon/hop-icon-app.svg" width="96" alt="Hop 应用图标 – 四线星号">

# Hop

**2.6.3**

- 剪贴板：展开的列表随时可以重新收起。
- 监视器：在 Apple Silicon 上，处理器温度取自核心传感器，与散热窗口一致；图形处理器有单独的读数。
- 监视器：磁盘一行可以显示可用空间，而不是已用空间。

**2.6.2**

- 首次启动向导：点“跳过”会进入一个汇总页，列出所有已开启的内容；新的快捷键步骤带有总开关，面板快捷键可以关闭。
- 设置 → 自动化可连接 AI 智能体（Claude Code、Codex、Cursor、VS Code 等程序）：Hop 会给出现成的命令或配置块，之后智能体就能设置计时器、添加任务、开启追踪器。它通过 MCP 服务器 hopctl mcp 工作。
- 追踪器：历史记录可导出为 CSV 或 JSON。
- 设置和手册新增搜索，还有命令面板。
- 小改进：货架上的名称能放进图标下方，智能体桥接占用的 CPU 更少。

**2.6.1**

- 即使其他应用重新允许睡眠，合盖模式也会让 Mac 保持唤醒。
- 监控会显示有多少个 CPU 核心正忙，例如 8/10。
- 计时器：结束时可在通知中再加 5 分钟。追踪器会显示你连续活跃的天数。
- Shift-点按可打开剪贴板条目，架子可以放文件和文件夹，隐藏的模块会回到原来的位置。 截屏时，模糊设置栏始终保持在屏幕内。

**2.6.0**

- 新模块提词器：直播或演示时在屏幕上方显示供朗读的文字。
- 修复了合盖和散热的问题。
- 卸载功能可以移除 App Store 应用：会请求管理员密码，而不是完全磁盘访问权限。
- 修复了其他小问题。

**2.5.10**

- 无论合盖多久，再次打开时合盖模式仍保持开启。

**2.5.9**

- 合盖模式会一直开启，直到你将其关闭、时间结束，或 Mac 睡眠或关机。
- 删除种子的菜单只占一行。散热提示只在手动风扇模式结束后出现。

**2.5.8**

- 即使旁边安装了 Hop 测试版，AI 代理发出的命令也始终送达 Hop。

**2.5.7**

- 合上盖子、屏幕熄灭后，Awake 和合盖开关不再在约一分半钟后自动关闭。安全保护关闭合盖开关时，Awake 继续运行。

**2.5.6**

- 启动音频混音器和停止 Hop Mix 不再让 Hop 卡住。点击后混音器会立即显示正在启动。

**2.5.5**

- 控件点击即响应：合盖按钮、散热模式、VPN、网络过滤、键盘锁定、登录时启动以及停止网速测试。被拒绝的更改会恢复原状并显示原因。
- 卸载应用、清倒废纸篓、安装更新和排列窗口不再让 Hop 卡住。

**2.5.3**

- 个人插件：在设置中导入自己的文件。每个插件初始均为关闭状态，运行前会请求访问权限。
- 选择散热模式后即会应用，监控面板显示已确认的模式。没有风扇的 Mac 会明确提示。
- 合盖开关与 Awake 定时器独立工作。
- 将鼠标悬停在剪贴板条目上可预览文字或图片。快捷键默认关闭。

[SDK](../plugins/sdk-v1.md) · [创建自己的插件](../plugins/authoring.md)

**macOS 菜单栏里的小巧全能助手：计时器、时间跟踪、待办、防休眠、
系统监控、剪贴板历史、文件转换器、窗口管理器、轻量 BT 客户端、
截屏、屏幕绘制、文字识别等等。
你只打开需要的，再分布到图标上多达四个标签里。轻轻一点––你需要的一切都在眼前。**

[![Latest release](https://img.shields.io/github/v/release/antonyshakirov/hop)](https://github.com/antonyshakirov/hop/releases/latest)
[![Downloads](https://img.shields.io/endpoint?url=https%3A%2F%2Fhop.tools%2Fapi%2Fhop%2Fdownloads&color=ffd60a)](https://hop.tools/api/hop/downloads)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue)](../../LICENSE)
![Platform](https://img.shields.io/badge/macOS-14%2B-black)
[![Stars](https://img.shields.io/github/stars/antonyshakirov/hop?style=social)](https://github.com/antonyshakirov/hop/stargazers)

[Local verification](../local-verification/README.md)

<a href="https://trendshift.io/repositories/213776"><img src="https://trendshift.io/api/badge/trendshift/repositories/213776/daily?language=Swift" alt="Trendshift: Swift repository of the day" width="250" height="55"></a>

⭐ Hop 需要 225 颗星才能进入 Homebrew 官方目录，每一颗星都让它离目标更近一步。

📣 在 [Instagram](https://www.instagram.com/hop.tools/) 和 [X](https://x.com/hoptools) 上关注 Hop。

[![Support the project](https://img.shields.io/badge/support%20the%20project-555?logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0iI0ZGNDUzQSI%2BPHBhdGggZD0iTTEyIDIxLjM1bC0xLjQ1LTEuMzJDNS40IDE1LjM2IDIgMTIuMjggMiA4LjUgMiA1LjQyIDQuNDIgMyA3LjUgM2MxLjc0IDAgMy40MS44MSA0LjUgMi4wOUMxMy4wOSAzLjgxIDE0Ljc2IDMgMTYuNSAzIDE5LjU4IDMgMjIgNS40MiAyMiA4LjVjMCAzLjc4LTMuNCA2Ljg2LTguNTUgMTEuNTRMMTIgMjEuMzV6Ii8%2BPC9zdmc%2B)](https://web.tribute.tg/d/Nvk)

[Bahasa Indonesia](README.id.md) · [Deutsch](README.de.md) · [English](../../README.md) · [Español](README.es.md) · [Français](README.fr.md) · [Italiano](README.it.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Português](README.pt.md) · [Türkçe](README.tr.md) · [Tiếng Việt](README.vi.md) · [Русский](README.ru.md) · [Српски](README.sr.md) · [עברית](README.he.md) · [العربية](README.ar.md) · [فارسی](README.fa.md) · [اردو](README.ur.md) · [हिन्दी](README.hi.md) · [ไทย](README.th.md) · [한국어](README.ko.md) · **中文** · [日本語](README.ja.md)

<img src="https://hop.tools/screens/zh/overview.webp" width="360" alt="Hop 面板 – 菜单栏计时器，点阵显示屏、预设与工作-休息循环">

</div>

Hop 常驻在 Mac 的菜单栏中，一个应用顶替一把小工具：
番茄钟式计时器、带待办清单的时间跟踪、caffeinate 式防休眠、系统监控、
剪贴板管理器、拖放式文件转换器、窗口吸附、应用防火墙和轻量 BT 客户端––
一个轻量的原生应用，把你常用的模块分布在图标上多达四个标签里。


## 下载

- **[Hop.dmg](https://github.com/antonyshakirov/hop/releases/latest/download/Hop.dmg)** – 打开后把 `Hop.app` 拖入「应用程序」即可（推荐）
- Homebrew: `brew install --cask antonyshakirov/tap/hop`
- `Hop-x.y.z.zip` – 同一应用的普通压缩包（供内置更新器使用）；见[最新版本](https://github.com/antonyshakirov/hop/releases/latest)
- 高速镜像：[hop-dl.b-cdn.net/products/hop/Hop.dmg](https://hop-dl.b-cdn.net/products/hop/Hop.dmg)

Hop 使用 Apple Developer ID 签名并通过 Apple 公证，macOS 会像打开任何其他应用一样打开它。源代码公开，内置更新使用
Ed25519 验证。需要 macOS 14 或更高版本。

### 2.4.6

### 2.4.5

- 菜单栏：选择显示磁盘空间、内存、电池等数据
- 设置：模块按用途分组
- 面板：切换标签页时正确调整高度

### 2.4.4

- 时间追踪：修复了已记录时长的键盘编辑。
- 时间字段仅接受数字和冒号，提示文字与输入值保持相同对齐。

### 2.4.3

- 种子下载：不再创建或修改未选中的文件。
- 时间追踪：修改会话时长时保留精确的开始时间。

### 2.4.1

- 再次点击菜单栏图标即可隐藏面板。
- 切换设置时，数字输入框会保留已输入的内容。
- 只有一个标签页时，隐藏设置和退出按钮栏。这两个操作仍可通过右键点击图标使用。

### 2.3.2

- 系统监视器：内存和图形负载会点亮菜单栏问题提醒，图形负载有自己的阈值。
- 防休眠：更新后，会话和合盖继续运行都会恢复。

### 2.3.1

- 使用两台显示器时，即使内容高于屏幕，面板也停留在菜单栏下方。

### 2.3.0

- Hop 会找到并清除未完全删除的应用留下的残留。
- macOS 27：兼容性改进。
- 剪贴板：右键点击条目即可存为文件。
- 种子：可以移除种子中的单个文件，右键点击一行会打开菜单。
- 流量拦截：窗口里新增过滤器开关。
- 其他错误修复与改进。

### 2.2.1

- “流量拦截”模块在过滤器重启时不再弹出提示。

### 2.2.0

- 新模块“流量拦截”：看清哪些程序在联网、连到哪里，一键就能拦截整个程序，也能只拦截它的某一个地址。
- Hop 已适配 macOS 27。
- 文字识别：更新后的第一次识别也很快，并可设置识别后是否打开窗口。
- 网速测试可以提前停止。

### 2.1.8

- 问题修复

## 功能

### 空间

图标上最多可放四个标签，你可以把每个模块拖到想要的标签里：计时器放一个，
监控放另一个，不常用的收到一旁。模块旁的电源按钮可以关闭它：它保留原位，但不再运行 –– 没有快捷键、没有标记，后台也不再收集任何东西。

### 计时器与循环

点阵倒计时，一个手势即可设定：拖动数字、像微波炉那样直接输入时间，
或选一个预设。工作-休息循环（25/5 番茄钟、52/17、90/15––也可以自定义）、
秒表、可在试用另一个计时器时暂存正在运行的那个，
以及结束提醒––还能顺便帮你暂停正在播放的媒体。倒计时结束时会响一声，
数字会一直闪烁，直到你复位。

<div align="center">
<img src="https://hop.tools/screens/zh/timer.webp" width="420" alt="Hop – 计时器与循环">
</div>

→ [Pomodoro timer for Mac](https://hop.tools/features/pomodoro-timer/)

### 时间跟踪与待办

任务可以归进项目，每个项目带着自己的合计，列表上方的开关切换今天、
本周或全部。任务运行时，行里数的是正在进行的这一段，从零开始；
旁边的✓结束这一段，行里重新显示区间合计。展开任务就能看到它的每一段时间：
改时长、改时刻、补一段没人按开始的工作，或删掉某条；手动修正也在同一个列表里，
所以每行加起来始终等于上面的总计。若某项跑得太久，满八小时会有横幅提醒。
旁边还有一份独立的待办清单，完成的项目会沉到底部。

多个任务可以同时计时，菜单栏显示最后启动的那一个。

点按任务即可展开：第一行是完整标题，下面是描述，星标表示收藏。待办事项还可以设置提醒––
选择日期、时间，以及任意重复的星期几––到点时 Hop 会提示你：带「稍后提醒」和「完成」的横幅、
声音、菜单栏标记，三者可分别开关。

**你的 AI 助手也能添加任务。** 列表就是一个普通的 JSON 文件，Hop 在运行时会实时读取它的改动，
所以助手、脚本，或者打开文本编辑器的你，都可以往里加一个任务，看着它出现。
Hop 还会执行命令文件并支持 `hop://` 链接：同一个助手，或者围绕这些链接做的快捷指令，
都可以启动计时器、添加带提醒的任务，或读取当前运行状态。详见
[docs/automation.md](../automation.md)。

<div align="center">
<img src="https://hop.tools/screens/zh/tracker.webp" width="420" alt="Hop – 时间跟踪与待办">
</div>

→ [Time tracker for Mac](https://hop.tools/features/time-tracker/)

### 防休眠

让 Mac 保持唤醒 15 分钟至无限。“屏幕常亮”也会保持屏幕开启。

盖子按钮独立于 Awake 开关合盖模式，不会选择 ∞ 或更改计时器。琥珀色表示已开启。

合盖时，若没有应用阻止睡眠，模式会在系统空闲睡眠时限后关闭。随后由 macOS 决定何时睡眠；风扇模式保持不变。

该模式通过一项后台服务运行，只需在系统设置中允许一次。服务会自行恢复睡眠和风扇控制：未接电源且电量降到 10% 时、macOS 报告过热时、Hop 退出或崩溃后立即，以及 Hop 90 秒无响应时。

更新会等到合盖模式和手动风扇控制关闭。请将 Mac 放在坚固、通风的表面上。

<div align="center">
<img src="https://hop.tools/screens/zh/awake.webp" width="420" alt="Hop – 防休眠">
</div>

→ [Keep your Mac awake](https://hop.tools/features/keep-mac-awake/)

### 系统监控

CPU 与 GPU 的负载和温度、内存与交换分区、网络、磁盘、电池健康度 和功耗––实时数值配迷你曲线图，颜
色阈值由你自己设定，支持 °C/°F， 还有一行开机时长。数据直接来自 macOS，且仅在标签页打开时更新。
内存这一行在大量内存被换到硬盘时也会提醒，而不只是在 macOS 自己报告吃紧的时候。

<div align="center">
<img src="https://hop.tools/screens/zh/system.webp" width="420" alt="Hop – 系统监控">
</div>

→ [System monitor for Mac](https://hop.tools/features/system-monitor/)

散热: 自动 / 最大转速 / 固定转速 / 按温度调节. 手动控制适用于配备风扇的兼容 Mac。

经管理员授权的服务控制风扇并保护合盖运行。

更新会等到合盖模式和手动风扇控制关闭。请将 Mac 放在坚固、通风的表面上。

### 剪贴板历史

最近复制的 100 条（最多 300 条）内容––文字、图片和文件，一键复制回来，
或直接粘贴到上一个应用。复制的文件会按文件名记住（多个文件显示为
「名称 +N」），粘贴时会还原文件本身。密码等隐藏输入绝不会被记录。

打开历史记录的快捷键默认关闭。可在设置 → 快捷键中指定。⌘1–⌘9 复制对应结果；方向键选择，回车键复制。escape 关闭窗口。

<div align="center">
<img src="https://hop.tools/screens/zh/clipboard.webp" width="420" alt="Hop – 剪贴板历史">
</div>

→ [Clipboard history for Mac](https://hop.tools/features/clipboard-history/)

### 文件转换器

把一批图片、PDF、视频或音频拖到面板上：输出 JPEG、PNG、 HEIC、AVIF 和 WebP；压缩 PDF；HEVC 视频瘦身，转换前就能看到 实时且诚实的体积预估。所有处理均在本地完成。 视频还能在转换时重新构图 –– 9:16、4:5、正方形或 16:9，可裁切、加黑边，或叠在自身的模糊副本上 –– 压缩也有了自己的级别，转换前承诺的大小就是得到的大小。

一个按钮就把片子调成投放地要的样子– reels、feed、
tiktok、shorts 或 youtube –按平台自己的建议设定画幅、
分辨率和压缩强度，滑块旁写着对应的比特率。MKV 和 WebM 会先被重新封装成
 MP4（macOS 两个都打不开），由一个很小的辅助程序完成，
只下载一次。Pages、Numbers 和 Keynote 的文稿由这些应用自己
批量导出：PDF，或 docx、xlsx 和 pptx。

网页同样可以转换：粘贴一个网址或拖入一份保存的网页，输出为 PDF、docx、
Markdown、RTF 或纯文本。

<div align="center">
<img src="https://hop.tools/screens/zh/converter.webp" width="480" alt="Hop – 文件转换器">
</div>

→ [File converter for Mac](https://hop.tools/features/file-converter/)

### 窗口管理器

点击区域图标或按 ⌃⌥ 快捷键，即可把窗口吸附到二分之一、四分之一、
三分之一或居中––无需额外安装任何应用。

<div align="center">
<img src="https://hop.tools/screens/zh/windows.webp" width="420" alt="Hop – 窗口管理器">
</div>

→ [Window manager for Mac](https://hop.tools/features/window-manager/)

### 种子下载

同一面板里的轻量 BT 客户端：拖入 .torrent 文件或粘贴 magnet 链接，
精确挑选要下载的文件––下载开始前甚至进行中都可以––支持暂停、
恢复和做种，还可选择在分享率达到 1.0 时自动停止。该模块默认关闭；
启用后会单独下载开源引擎（约 26 MB，经签名校验），它只通过本地
端口与 Hop 通信。Hop 还可以成为 .torrent 文件和 magnet 链接的
默认应用。

<div align="center">
<img src="https://hop.tools/screens/zh/torrents.webp" width="420" alt="Hop 种子下载 – 菜单栏面板中的轻量 BT 客户端">
</div>

→ [Lightweight torrent client for Mac](https://hop.tools/features/torrent-client/)

### 文件压缩包

模块那一行会打开一个窗口，拖放就在那个窗口里进行 –– ⌘V 也可以，一次多个文件。加进来的文件会先排成
一份列表，直到你按下按钮：压缩包会被解压，其余文件会打包成一个压缩包。结果默认放到桌面，也可以放在
原件旁边或任何你选择的文件夹。支持 zip、rar、7z、tar、tar.gz、tar.bz2、tar.xz 和 gz；遇到 rar 和 7z
时会在第一次下载一个约 6 MB 的小助手，并校验签名。Hop 能解 rar，但从不创建它 –– 这个格式是专有的。
设置里的「Hop 作为压缩包的默认程序」只会在没有 Apple 应用接管时提供 rar，并可从第三方应用手里收回 rar；
zip、7z 和原生格式仍留给「归档实用工具」。模块隐藏时同样有效，卡片显示的是真实状态，所以绝不会把访达已经交给别的应用的默认设置说成还归自己。 在访达里双击压缩包，会就地在文件旁边解压，并单独弹出一个小的进度窗口；即使失败也不会留下任何隐藏的东西。由 Hop 打开的文件都带有自己的图标，上面写着格式，一整个文件夹一眼就能看清。

<div align="center">
<img src="https://hop.tools/screens/zh/archives.webp" width="480" alt="Hop – 文件压缩包">
</div>

→ [Unzip rar, 7z and zip on your Mac](https://hop.tools/features/archive-manager/)

### 文档

转换器学会了文档：markdown → PDF 由 Hop 自己排版，Word 文件（.docx、.doc、.rtf）
→ PDF 或 markdown，以及把 PDF 里的文字提取成 markdown––扫描页由 Apple 的 Vision
识别。全部原生、离线，不捆绑办公套件，也不需要下载。

→ [Document conversion on Mac](https://hop.tools/features/file-converter/)

### 颜色取色器

用系统放大镜取屏幕上的任意颜色，它会留在列表里：每一行的 hex、rgb 和 hsl 各占一列，点哪一个就复制
哪一种写法。顺序不会在光标下变动，保留多少颜色、显示几行都可设置，也不需要录屏权限：放大镜只返回
一个颜色。

<div align="center">
<img src="https://hop.tools/screens/zh/colors.webp" width="420" alt="Hop – 颜色取色器">
</div>

→ [Color picker for Mac](https://hop.tools/features/color-picker/)

### 文字识别

框选屏幕上的一块区域，或者把图片拖进窗口、用 ⌘V 粘贴：其中的文字和二维码会出现在一个可阅读、可
编辑、可复制的窗口里，同时进入剪贴板历史。换行会保留，表格或代码片段依然可读。识别用的是 Apple 的 Vision，
全部在这台 Mac 上完成。

如果识别结果里有网址，会出现「打开链接」按钮：账单二维码里的链接直接在浏览器中打开，不用再掏手机
。只认网址：扫来的码是外来输入，所以电话号码、Wi-Fi 密码或名片仍然只是普通文本。

<div align="center">
<img src="https://hop.tools/screens/zh/recognition.webp" width="480" alt="Hop – 文字识别">
</div>

→ [Text recognition for Mac](https://hop.tools/features/text-recognition/)

→ [Scan a QR code on your Mac](https://hop.tools/features/scan-qr-code-on-mac/)

### 截屏

框选一块区域、拍下指针所在的窗口或整块屏幕，编辑器会带着画面直接打开。用铅笔、荧光笔、箭头、图形、编号步骤和文字标注，把不该看到的内容藏进模糊或马赛克里，也可以把除了你所指之处以外的一切都模糊掉。然后保存文件或复制到剪贴板。

同一块区域可以按一个键再拍一次，这正是同屏系列截图所需要的。画面还能为页面打扮：背景、四周留白、圆角、阴影、浏览器窗框，以及你自己的水印，文字或图片皆可。

<div align="center">
<img src="https://hop.tools/screens/zh/shot.webp" width="480" alt="Hop – 截屏编辑器">
</div>

→ [Screenshots on Mac](https://hop.tools/features/screenshots/)

### 在屏幕上绘制

在通话、录制或评审时直接在屏幕上画：铅笔、不遮挡下方文字的宽荧光笔、箭头、图形和编号步骤。会消失的墨迹在你抬起指针几秒后自行淡去，不必在讲话中途擦除。放大镜和模糊在实时画面上同样可用：把细节放大给通话里的所有人看，或者遮住不该出现的名字。

一个开关把点击交还给下面的应用，而标注仍留在屏幕上，你可以对着自己的笔记继续工作。「保存」和「复制」会把屏幕连同绘制一起拍下。共享整块屏幕时对方能看到标注；只共享单个窗口时由 macOS 自行合成，图层无法加入。

<div align="center">
<img src="https://hop.tools/screens/zh/annotate.webp" width="480" alt="Hop – 在屏幕上绘制">
</div>

→ [Draw on your screen](https://hop.tools/features/draw-on-screen/)

### 键盘锁定

点 1、5 或 15 分钟 –– 或者 ∞ –– 整块键盘就不再响应，方便擦拭，而不必关机或合盖。一层遮罩会说明
正在发生什么，菜单栏图标也会变成键盘。四种解除方式：遮罩上的按钮、面板里的按钮、打开面板，或者
长按 esc + shift 五秒。电源键的短按同样被吞掉；长按仍会强制关机，因为那是硬件负责的。

<div align="center">
<img src="https://hop.tools/screens/zh/keyboard.webp" width="480" alt="Hop – 键盘锁定">
</div>

→ [Lock your Mac keyboard](https://hop.tools/features/keyboard-lock/)

### 网速测试

一次点按就用 macOS 自带的 networkQuality 对着 Apple 的服务器测一遍––下行、上行和响应，最后一次结果留在这一行里。

<div align="center">
<img src="https://hop.tools/screens/zh/speed.webp" width="420" alt="Hop – 网速测试">
</div>

→ [Internet speed test for Mac](https://hop.tools/features/internet-speed-test/)

### 菜单栏图标

图标上带着小小的标记：正在走的时间、防休眠、响过的提醒、VPN 连着时的圆点（什么都不通时变橙），以及torrent 传输时的箭头––彩色或单色，每个都能单独关掉。Hop 自己的窗口在打开时会出现在程序坞里，点一下就把窗口叫回来，而不是先打开面板；最后一个窗口关掉，图标也随之离开。

### 主题、快捷键与安全模式

深色与浅色主题，带胶片颗粒质感；全局快捷键；登录时启动；还有把应用从崩溃循环里救出来的安全模式––全都在同一个设置窗口里。

<div align="center">
<img src="https://hop.tools/screens/zh/settings.webp" width="480" alt="Hop – 设置">
</div>

### VPN

你的 Mac 知道的所有 VPN，每个一个开关，不论出自哪家。Hop 直接从系统设置读取这份列表：
昨天装的客户端会自动出现，卸载的会消失。这里没有什么要添加，也不用等待对某一家的适配。

不用打开任何窗口就能连上或断开。只要有一条隧道在跑，菜单栏图标一角就会亮起一个小圆点，和其他指示灯并排，面板关着也看得见。有东西在通时是绿色；隧道开着却什么也回不来时变成橙色，悄悄断掉的连接不再看着像正常的，面板还会标出是哪一行。点一下名称，就会打开那个 VPN 自己的窗口，供你需要时用––选个国家、改个设置；
窗口一关，Hop 就再把它退出，所以它不会为了一个你一周才碰两次的开关一直待在程序坞和菜单栏里。
连接不会断––隧道由系统维持，而不是应用。

这一行显示的是客户端自己报告的内容：它的名字，以及括号里配置附加的信息，通常是国家。
Hop 从不根据服务器地址猜测国家：地址注册表说明的是号段在哪里注册，而不是机器在哪里；言之凿凿地报错国家，比什么都不报更糟。

这个绿点可以在设置里关掉，模块和开关照常工作。

<div align="center">
<img src="https://hop.tools/screens/zh/vpn.webp" width="420" alt="Hop – VPN 开关">
</div>

→ [VPN switcher for Mac](https://hop.tools/features/vpn-switcher/)

### 流量拦截

查看你 Mac 上哪些程序联网，联到了哪里——并拦截其中任何一个。每个联网的程序都会连同它连过的地址一起出现。点一下它的名称就能切断整个程序的网络；打开它，还能单独拦截一个地址——比如一次许可证验证，其余流量照常通过。规则可以在程序第一次联网之前就设好：所有已安装的应用都列在其中，而从文件载入的地址列表（每行一个，或 hosts 文件）会一次性对所有程序生效。面板中的这一行会统计拦截数；背后的窗口保存其余内容，行的位置在你改动时保持不变。

Hop 借助 macOS 专为这项工作提供的网络过滤器来做到这一点，与 LuLu 和 Little Snitch 用的是同一类技术。第一次使用时，macOS 会请你在系统设置里允许它。过滤器在连接的第一个数据包就做出判断，从不查看内容：它拦截的是整台服务器，而不是其中一页，Hop 也不解密任何内容。如果过滤器停止运行，网络仍然可用——在它恢复之前不会拦截任何东西——关闭这个模块只会停止你设的拦截，不会影响网络本身。

模块默认开启，并且保持安静：没有规则时，一切照常通过。询问新连接是一项设置——开启后，屏幕右上角的卡片会为没有规则覆盖的连接询问你，可以选择只针对该地址还是整个程序。

<div align="center">
<img src="https://hop.tools/screens/zh/network.webp" width="560" alt="Hop – 流量拦截：程序、它们的地址、已允许与已拦截">
</div>

→ [App firewall for Mac](https://hop.tools/features/app-firewall/)

### 应用

一整天都在开的程序摆成网格，一键可达，不必再去应用程序文件夹。按 + 挑选，或从访达拖进来；每行九个，最多八行。

拖动图标即可挪位：黄色竖线显示它将插入到哪两个图标之间，其余图标自动让位，就像主屏幕一样。编辑按钮启动轻轻摇摆，每个图标带一个 ✕，网格也可以自己命名；如果你本来就认得这些应用，还可以在那里关掉图标下方的名称。网格想要几个就有几个––工作放一个空间，其余放另一个，各有各的应用。

网格在你排列模块的地方创建和删除：设置里，或者模块表格本身––表格里网格方块上的 ✕ 会把它彻底删掉。新网格一开始是空的，在你填满之前会这样写着。

<div align="center">
<img src="https://hop.tools/screens/zh/apps.webp" width="420" alt="Hop – 应用格子">
</div>

→ [App launcher for Mac](https://hop.tools/features/app-launcher/)

### 卸载应用

把应用拖到这一行，或者从已安装列表里挑一个，它会连同散落在大约三十处的东西一起离开：application support、缓存、偏好设置、容器、launch agents、插件、安装回执等等。列表里每个应用都标着它有多大，应用本体和数据分开列出。已经进了废纸篓的应用同样能认出来：标识符从废纸篓里的包中读取，或者从写着它名字的残留里推断。

什么都不会被直接删除。一切先进废纸篓，所以出错的代价是恢复一次，而不是丢一个文件；macOS 不肯交出的部分会连同原因一起点名，而不是悄悄跳过。

<div align="center">
<img src="https://hop.tools/screens/zh/uninstall.webp" width="480" alt="Hop – 连同应用留下的一切一起卸载">
</div>

同一个模块也能只整理、不卸载：所有占着缓存的应用，大的在前；留在下载、桌面和文稿里的安装包；多年前删掉的应用留下的数据；还有废纸篓和它的大小。一个勾选拿走一整节。它有意不碰的东西也列在那里––缓存和数据挤在同一个文件夹里的容器，比如某个即时通讯的二十多 GB：哪一半可以丢，只有那个应用自己的清理功能知道。

<div align="center">
<img src="https://hop.tools/screens/zh/clean.webp" width="480" alt="Hop – 清理缓存、安装包、残留和废纸篓">
</div>

→ [Uninstall apps on your Mac](https://hop.tools/features/app-uninstaller/)

### 声音

选择音频设备并控制音量. 仅将此麦克风静音；使用其他麦克风的应用不受影响

最多录音10秒，停止后可试听。录音仅保存在内存中，关闭窗口后删除。 系统默认会使用macOS中选择的设备。

启动混音器以单独控制每个应用。每个输入均可设置最高 200% 增益、降噪和低音。在应用中选择 Hop Input 以使用处理后的混音。关闭窗口后混音器仍然运行；停止混音器可释放输入。

## 语言

Bahasa Indonesia, Deutsch, English, Español, Français, Italiano, Nederlands, Polski, Português, Türkçe, Tiếng Việt, Русский, Српски, עברית, العربية, فارسی, اردو, हिन्दी, ไทย, 한국어, 中文, 日本語 – 应用开箱即用，自动跟随系统语言。

## 支持这个项目

Hop 是免费的，而且会一直免费。如果它在你的菜单栏里挣到了一个位置，自愿的一点支持能帮助
继续做新功能、把已有的打磨得更好 –– 它买的是时间，别无他用。

**[→ 支持 Hop](https://web.tribute.tg/d/Nvk)**

## 隐私 –– 以及为什么这些权限可以放心给

**Hop 不收集任何东西。现在不会，以后也不会。** 没有自己的服务器，没有分析统计，没有遥测，
没有账号，不上报崩溃。下面的每一项权限，都只有在你真正使用需要它的功能时才由 macOS 询问，
而且它存在的唯一目的就是让那个功能能用 –– 不会顺手收集任何数据。这一点不用你信我的话：
应用是开源的，那种用来收集数据的代码根本不存在。在这个仓库里搜一搜追踪 SDK 或分析调用，
你找不到。

一切都在本地运行：没有服务器、没有分析统计、没有账号。
应用仅在检查更新、运行内置测速，以及启用 BT 模块后一次性下载引擎
和传输 BT 流量本身时才会访问网络。检查更新时只会发送你正在使用的
版本，不包含任何能识别你或你的 Mac 的信息。更新和 BT 引擎均以签名
压缩包形式分发，安装前会用 Ed25519 签名进行校验。

顶部的 `downloads` 徽章把每个发行版每个文件的下载次数加在一起——Apple Silicon 和
Intel 的磁盘映像，连同 zip 构建。每一次下载都算数，所以手动下载了五个版本的
Mac 就记五次：应用在那台机器上出现了五回。自动更新不在这个数里，更新程序从 hop.tools 取，
从不碰发行版的文件；随 zip 一起下载的签名文件也不算。计数由 GitHub 自己按文件保存，
因此得出这个数字不会测量你的任何信息：应用不发送任何标识，本站的日志也不会进入这个数字。

## 权限

只有当你真正使用某个功能时，Hop 才会申请它需要的权限；应用的设置窗口里列出了全部
权限及其当前状态：

- **麦克风** – 请在 macOS 设置中允许访问麦克风以测试电平

- **网络 – hop.tools** – 检查并下载更新，以及两个可选辅助程序（torrent
  引擎与 7-Zip 压缩工具）
- **网络 – torrent、测速** – 开启 torrent 模块时与其他用户的流量；测速使用 macOS
  自带的 networkQuality，对 Apple 的服务器进行
- **辅助功能** – 粘贴到下面那个应用、窗口管理器和键盘锁定
- **录屏** – 框选区域时的文字识别、屏幕截图，以及绘制图层上的放大镜和模糊；颜色取色器不需要
- **通知** – 计时结束提醒和 torrent 完成提示
- **网络过滤器** – 一次，用于流量拦截：macOS 会请你在系统设置中允许 Hop 的过滤器；它看到的内容留在这台 Mac 上
- **管理员密码** – 一次，用于合盖模式（pmset 需要 root）
- **登录时启动** – 默认关闭，你可以自行打开

不会为你没有打开的模块申请权限。启动时唯一可能出现的请求是网络过滤器，只有一次，出现在带来流量拦截的更新之后：这个模块默认开启。没有分析统计、没有遥测、没有账号、不上报崩溃：
访问 hop.tools 只是为了询问是否有新版本 –– 以及在你同意时下载它，或下载两个可选小助手之一。
其余一切都留在这台 Mac 上：剪贴板历史、记录的时间、待办清单、识别出的文字和取到的颜色。

上面每一项权限都只是为了让某个功能能用，没有别的用途。这一点不用你信我的话：Hop 是开源的，
那种用来收集数据的代码根本不存在 –– 就在这个仓库里读它。应用的设置窗口里有「应用权限」页面，
列着同样的清单和每项权限的当前状态。

升级到 1.10.0 会把所有权限清空一次并重新申请。权限绑定在代码签名上，而 Hop 的签名在
Apple 为它签名时变了：授予旧签名的权限仍留在列表里，却已经不起作用。从 1.10.0 起，
权限能挺过更新。

官网：[hop.tools](https://hop.tools)

## 为什么免费

Hop 完全免费：没有试用期，没有专业版，没有内购。没有广告，不收集数据，没有账户––没有什么可变现的，也没有什么可出售的。这是一个个人项目：我为自己做了 Hop，每天都在用，只是分享出来而已。如果它对你有用，就分享给别人吧。如果你愿意出一份力，现在也可以支持 Hop––纯粹是一份心意，没有任何附加回报。

## 从源码构建

Swift Package Manager，macOS 14+，零外部依赖：

```bash
git clone https://github.com/antonyshakirov/hop.git
cd hop
swift build
./scripts/build-app.sh
```

开发流程、发布流水线和行为规范见
[docs/development.md](../development.md) 和 [docs/spec.md](../spec.md)。

## 支持这个项目

三种方式，每一种都欢迎：

- **[用一份支持帮助 Hop](https://web.tribute.tg/d/Nvk)** –– 它会直接变成新功能和
  修复。完全自愿，没有回报档位，也没有任何付费内容：每个模块对所有人都一样。
- **[给仓库点个 star](https://github.com/antonyshakirov/hop/stargazers)** –– 别人
  正是通过 star 找到它的。
- **[提一个 issue](https://github.com/antonyshakirov/hop/issues)** –– 一份缺陷
  报告或一个想法，价值同样不小。

## 作者与许可

由 [Anton Shakirov](https://www.antonshakirov.com/en) 打造。基于
[MIT 许可证](../../LICENSE)发布：可自由使用和修改，但需保留版权声明––
把这个应用冒充为你自己的作品即违反许可证。
