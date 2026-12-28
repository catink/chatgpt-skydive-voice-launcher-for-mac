# Hey Sky · 用语音唤出 Mac 上的 ChatGPT Skydive

**仅适用于搭载 Apple 芯片的 Mac · macOS 27.3 及以上 · [English](README.md)**

> **“嘿 Siri，运行 Hey Sky。”**

即使快捷键显示 **None**，说出这句话也能唤出 ChatGPT 的 **Skydive 浮窗**。如果浮窗已经打开，但语音断开了，同一句话还能让启动器尝试恢复语音。等 Skydive 开始听取后，直接说出你的问题。

**[复制提示词，让 AI 帮你配置](#让-ai-帮你配置)** · [自己动手配置](#第一次配置)

## 我为什么选择 Siri

**我选择 Siri，首先是出于隐私考虑。** 我想随时开口就能用 Skydive，但不想为了等一句“Hey Sky”，让另一个程序整天开着麦克风。即使语音识别完全在本机完成，独立监听器在等待唤醒时也得持续采集和处理周围的声音。

所以我把唤醒交给了 Mac 自带的 Siri。苹果「快捷指令」只负责用**「打开文件」**启动 Hey Sky.app，不会把录音或转写传给它。**启动器无需麦克风权限**，唤出浮窗或请求恢复语音后就退出。两次调用之间，Hey Sky 无需在后台运行。

| 你想怎么喊 | 等待唤醒时，Hey Sky 在做什么 |
| --- | --- |
| **嘿 Siri，运行 Hey Sky**（推荐） | 启动器无需运行。由系统识别唤醒词，可以完全不构建本地监听器 |
| **Hey Sky**（可选） | 独立的 Hey Sky Listen 会持续使用麦克风，在本机识别声音，直到暂停或退出 |

Siri 和 Skydive 各自有独立的隐私设置。[Siri 可能将请求发送给苹果](https://www.apple.com/legal/privacy/data/zh-cn/ask-siri-dictation/)。接通后，[Skydive 可能向 OpenAI 传输语音和屏幕画面](https://openai.com/index/meet-skydive/)。**用完后，请在 Skydive 里静音或断开语音。** 在 Mac 上点 × 只会收起浮窗。

首次配置完成后，日常唤出和恢复语音都可以不碰键盘、鼠标。[OpenAI 官方说明](https://help.openai.com/en/articles/20001745-using-skydive-on-mac-and-windows)列出了可配置的 Skydive 快捷键。本项目无需绑定快捷键，也不会模拟按键或回退到打开 ChatGPT 主窗口。

## 让 AI 帮你配置

点下方代码框右上角的复制按钮，把整段发给能在你这台 Mac 上运行命令、操作应用的 AI 助手。无需修改内容。系统授权和最后的语音测试需要你本人参与。

```text
请在我的 Mac 上实际配置 Hey Sky，让我说“嘿 Siri，运行 Hey Sky”
就能直接唤出 ChatGPT 的 Skydive 浮窗，或在浮窗已打开但语音断开时恢复语音。
项目地址 https://github.com/catink/chatgpt-skydive-voice-launcher-for-mac

只用 Siri 方案。不要安装或启动常驻监听器，不给启动器麦克风权限，
不开登录自启，不修改 ChatGPT。如果你无法操作我的 Mac，请改为逐步指导我。
先确认是 Apple 芯片 Mac，macOS 和 macOS SDK 均为 27.3 或更高版本，
并检查 Siri 语音唤醒和 Skydive 是否可用。

先检查已有配置，避免覆盖。将仓库克隆到可长期保留的目录，阅读
README.zh-CN.md 和构建脚本，依次运行 ./hey-sky test、./hey-sky build、
./hey-sky check。检查未通过时先排查原因。
需要安装依赖、改系统设置或请求权限时，先说明并等我确认。
经我同意后运行 ./hey-sky voice-access，选择 Choose Apps，只允许控制 Skydive。
若只能授权整机，跳过授权，保留浮窗功能并告知我。
运行 ./hey-sky start，在苹果“快捷指令”中新建或复用名为 Hey Sky 的指令，
唯一动作是“打开文件”，指向刚构建的 Hey Sky.app。

遇到必须由我操作的步骤，请弹窗写明入口、操作和成功标志。
等我确认可以接通语音后，请我分别在浮窗收起和语音断开时说出口令。
只打开 ChatGPT 主窗口不算成功。请分开报告模拟测试和真人验证结果，
列出尚未完成的步骤，并告诉我如何暂停、断开语音和卸载。
```

## 第一次配置

需要 Apple 芯片 Mac、macOS 27.3 或更高版本，以及带 macOS 27.3 或更高版本 SDK 的 Apple 命令行工具或 Xcode。当前程序只支持 Mac，不能在 iPhone、iPad、Windows 或 Linux 上独立运行。请先确认自己的 ChatGPT Mac 客户端已提供 Skydive。

### 1. 构建并检查

先从 ChatGPT 侧栏打开 Skydive，完成其首次设置，确认可以手动进行语音对话。让 Skydive 保持运行。选择打算长期保留的目录，在终端执行以下命令。

```sh
git clone https://github.com/catink/chatgpt-skydive-voice-launcher-for-mac.git
cd chatgpt-skydive-voice-launcher-for-mac
./hey-sky test
./hey-sky build
./hey-sky check
```

此时启动器默认暂停。检查结果应有一个注册项和一个运行实例。看到 `visible` 表示有可见窗口，`reopen` 表示可重新打开。如果看到 `reject`，请先手动打开 Skydive，再检查是否存在多个版本。构建时会把本地目录写进生成的应用包，以便系统从临时位置运行应用时仍能读取正确的开关。

### 2. 允许恢复语音

只需要唤出浮窗时，可跳过权限请求，直接执行本节最后的 `./hey-sky start`。希望断开后还能直接恢复语音时，先运行以下命令。

```sh
./hey-sky voice-access
```

1. 打开「系统设置 → 隐私与安全性 → System & App Protection Override」。找到 Hey Sky，必要时用 **＋** 添加刚构建的 Hey Sky.app。
2. 选择 **Choose Apps**，只添加 **Skydive**。如果在「应用程序」目录里找不到它，在终端运行 `./hey-sky target-path`，在选择窗口按 **⌘⇧G** 并粘贴输出的路径。路径可能包含用户名，请勿公开。
3. 按系统提示验证身份，检查 Hey Sky 的控制范围里只有 Skydive。若系统只提供整机控制，请跳过语音恢复，保留浮窗功能。[苹果权限说明](https://support.apple.com/en-us/149699)

```sh
./hey-sky start
```

这条命令只允许后续触发，不会启动监听器。此后双击 Hey Sky.app 或运行快捷指令都可能接通 Skydive 语音。

### 3. 用 Siri 调用

1. 在 Mac 上打开苹果「快捷指令」，点 **＋** 新建，命名为 **Hey Sky**。
2. 添加唯一一个动作 **打开文件（Open File）**。点击「文件」，选择刚才生成的 **Hey Sky.app**，保留默认打开方式。项目内的应用不一定出现在「打开 App」列表中，使用文件选择器可以明确选中它。
3. 确认屏幕上没有敏感内容，也没有进行中的任务。收起 Skydive 浮窗，点快捷指令的运行按钮。看到屏幕顶部重新出现 Skydive 浮窗后，再测试语音。
4. 在已解锁的 Mac 上说 **“嘿 Siri，运行 Hey Sky”**。等 Skydive 开始听取，再说出请求。然后断开语音，保持浮窗可见，再说一次，验证能否恢复。

[Siri 可以按名字运行快捷指令](https://support.apple.com/zh-cn/guide/shortcuts-mac/apd07c25bb38/mac)。如果 [iPhone 抢先响应](https://support.apple.com/zh-cn/105077)，可以先将手机屏幕朝下。也可以在 iPhone「设置 → Siri → 请求」里关闭语音唤醒，保留「按下侧边按钮使用 Siri」，Mac 的语音唤醒保持开启。

## 可选的独立唤醒词

希望直接说 **“Hey Sky”** 时，可以在同一目录中运行以下命令。

```sh
./hey-sky build-listener
./hey-sky listen
```

仅为 **Hey Sky Listen** 允许麦克风访问。菜单栏显示 **Sky ●** 后，说出唤醒词。短暂显示 **Sky ✓** 表示识别命中。点 **Sky → Pause listening** 暂停，点 **Resume listening** 恢复，点 **Quit Hey Sky Listen** 退出。应用不会设置登录自启。

监听器依赖本机已经安装的美式英语 `en_US` 听写模型，使用[苹果设备端语音识别](https://developer.apple.com/videos/play/wwdc2025/277/)。它只在内存中匹配临时文字，接受几种近似拼写，六秒内不会重复触发。不会保存录音或转写，不会请求下载模型或切换云端识别。它不能辨别说话人，其他人、视频和近似发音都可能误唤醒。**启用期间会持续使用麦克风。**

## 工作原理和限制

- 启动器通过 macOS 公开接口查找独立注册的 Skydive，检查窗口所属进程及可见性。当前识别的应用名是 `Skydive.app`，标识为 `com.openai.sky.dive`。若目标不唯一则停止。
- 浮窗可见时会检查英文菜单 **Session**。只有存在 **Hide Composer**、**Start Voice** 可用且 **Stop Skydive** 明确不可用时，才点击一次 Start Voice。菜单改变、应用语言不同、任务正在运行或状态不明时会跳过。启动较慢时可能只出现浮窗。
- 快捷指令可能经 iCloud 同步。暂停可选的本地监听器不会结束已有的 Skydive 会话。[后台听取也可能消耗账户额度](https://help.openai.com/en/articles/20001745-using-skydive-on-mac-and-windows)。
- 本项目独立开发，与 Apple 和 OpenAI 没有隶属关系。

## 暂停、更新和卸载

| 命令 | 用途 |
| --- | --- |
| `./hey-sky check` | 只读检查，不唤出应用 |
| `./hey-sky once` | 真实测试浮窗，即使暂停也执行，跳过 Start Voice。Skydive 自己仍可能响应打开动作 |
| `./hey-sky quiet` | 暂停本地监听，保留 Siri |
| `./hey-sky pause` | 停用启动器，并请求本地监听器退出 |
| `./hey-sky start` | 重新启用启动器，不打开本地监听 |

更新或移动前先暂停，把旧应用包移出项目文件夹，再重新构建、重新选择快捷指令目标并核对权限。应用只在本地签名，包含构建目录，请勿上传。

卸载时先暂停，手动断开现有对话，删除本次创建的 Hey Sky 快捷指令，撤销 Hey Sky 对 Skydive 的控制权限及可选监听器的麦克风权限。最后删除项目目录即可，无需修改 ChatGPT。

## 验证范围

原始实现已在 Apple 芯片 Mac、macOS 27.3 上实际验证。真人喊出 Hey Sky 时，本地监听器分别在浮窗收起和语音断开的情况下触发。暂停监听后，通过 Siri 运行快捷指令也成功恢复了语音。开源版另行检查了编译、应用查找、启停和防覆盖行为。尚未跨设备做真人语音测试，也未验证彻底退出 Skydive 进程后的冷启动。

`./hey-sky test` 包含 63 项模拟检查，覆盖应用选择、菜单条件和唤醒词匹配。测试不会使用麦克风或打开应用。真实效果请用第三步的两种情形核对。

[MIT 许可证](LICENSE)
