# Hey Sky · ChatGPT Skydive Voice Launcher for Mac

**Apple silicon Mac only · macOS 27.3+ · [简体中文](README.zh-CN.md)**

> **“Hey Siri, run Hey Sky.”**

Bring up the floating **ChatGPT Skydive** panel and start talking, even when your hotkey is set to **None**. If the panel is already open but voice has disconnected, the same phrase can start voice again. After setup, you can do both hands-free.

**[Copy the AI setup prompt](#set-up-with-an-ai-assistant)** · [Set it up yourself](#quick-start-with-siri)

## Why I chose Siri

I wanted to open Skydive by voice without giving another app continuous access to the microphone. **For me, that’s a privacy decision.** Even a wake-word detector that keeps everything on the Mac has to process sound from the room while it waits to hear “Hey Sky.”

With **Siri → Apple Shortcuts → Hey Sky → Skydive**, macOS handles the wake phrase. The shortcut has a single action, **Open File**, which launches Hey Sky.app. It passes no audio or transcript to the launcher. **The launcher never requests microphone access.** It opens Skydive or requests Start Voice, then exits. Between requests, no Hey Sky process needs to run.

| What you say | What Hey Sky does while it waits |
| --- | --- |
| **“Hey Siri, run Hey Sky”** · Recommended | Nothing. Siri handles voice activation. You can skip building the listener entirely. |
| **“Hey Sky”** · Optional | [Hey Sky Listen](#optional-local-listener) continuously processes microphone audio on the Mac until you pause or quit it. |

Siri and Skydive have their own privacy settings. [Siri may send requests to Apple](https://www.apple.com/legal/privacy/data/en/ask-siri-dictation/). Once connected, [Skydive can send voice and screen content to OpenAI](https://openai.com/index/meet-skydive/). **When you finish, mute or disconnect voice in Skydive.** On Mac, clicking × only minimizes the panel.

[OpenAI documents a configurable Skydive hotkey](https://help.openai.com/en/articles/20001745-using-skydive-on-mac-and-windows). Hey Sky works independently of it. It never sends a simulated keystroke or falls back to opening the main ChatGPT window.

## Set up with an AI assistant

Use the copy button on the block below and paste it into an assistant that can run commands and operate apps on your Mac. No edits needed. You'll handle system approvals and speak the test phrases yourself.

```text
Set up Hey Sky on this Mac so I can say “Hey Siri, run Hey Sky” to bring up
ChatGPT's floating Skydive panel or resume voice if the panel is open but disconnected.
Use https://github.com/catink/chatgpt-skydive-voice-launcher-for-mac

Use the Siri path only. Leave the optional listener unbuilt and stopped. Give the
launcher no microphone access. Do not add login items or modify ChatGPT.
If you cannot operate my Mac, guide me step by step. Check for Apple silicon, macOS 27.3+,
the macOS 27.3+ SDK, Siri voice activation and working Skydive access.

Preserve existing work. Clone into a stable folder and review the README and
build script. Run ./hey-sky test, ./hey-sky build and ./hey-sky check in order.
Resolve any failed checks before proceeding.
Explain and ask before installing dependencies, changing settings or requesting
permissions. With my approval, run ./hey-sky voice-access and use Choose Apps
to allow control of Skydive alone. If only full control is offered, skip that
permission and tell me. Run ./hey-sky start. In Apple Shortcuts, create
or reuse “Hey Sky” with one Open File action targeting the built Hey Sky.app.

When I need to act, show a pop-up with the exact location, steps and success
signal. Wait for my OK before starting a live voice session. Have me say the
phrase with the panel minimized, then with it open and voice disconnected.
Opening the main ChatGPT window alone does not count. Report simulations and
live results separately, note any gaps and explain pause, disconnect and removal.
```

## Quick start with Siri

You need an **Apple silicon Mac running macOS 27.3 or later**, Apple Command Line Tools or Xcode with the macOS 27.3+ SDK, and access to Skydive in the ChatGPT Mac app. The current build is for macOS only. It cannot run on iPhone, iPad, Windows, or Linux.

### 1. Check the target and build locally

Open Skydive once from ChatGPT, complete its own setup and make sure you can talk to it. Leave Skydive running. Pick a folder you intend to keep, then run the following in Terminal.

```sh
git clone https://github.com/catink/chatgpt-skydive-voice-launcher-for-mac.git
cd chatgpt-skydive-voice-launcher-for-mac
./hey-sky test
./hey-sky build
./hey-sky check
```

The launcher starts **paused**. Check for one Skydive registration and a route of `visible` or `reopen`. If you see `reject`, open Skydive manually and check again. Keep the folder in place. The build records its location inside the local app so the launcher can find its settings even when macOS runs it from a temporary location.

### 2. Enable voice recovery

If you only want to bring up the panel, skip the permission request and run `./hey-sky start`. To let Hey Sky select **Session → Start Voice** when Skydive is idle, run the following.

```sh
./hey-sky voice-access
```

In **System Settings → Privacy & Security → System & App Protection Override**, select **Hey Sky → Choose Apps**. Choose **Skydive** as the only app it may control. If needed, add Hey Sky via **+** first. Verify that only Skydive is listed. Skip this step if your Mac only offers unrestricted access. [Apple explains the difference](https://support.apple.com/en-us/149699).

**Can't find Skydive in Applications?** Run `./hey-sky target-path`, press **⌘⇧G** in the file picker, and paste the result. Keep this path private. It can contain your account name. Once you are ready, enable the launcher.

```sh
./hey-sky start
```

This enables future launches. It does not start a listener. Opening Hey Sky.app while enabled can now start a real Skydive session.

### 3. Make a one-action shortcut

1. Open **Shortcuts** on the Mac, click **+**, and name the shortcut **Hey Sky**.
2. Add **Open File**. Click **File** and choose **Hey Sky.app** inside the cloned folder. Leave the default opener selected. In the file picker, press **⌘⇧G** to enter the folder path if necessary.
3. With no ongoing task or sensitive content on screen, minimize the Skydive panel. Click **Run** once. Look for the floating panel at the top of the screen.
4. On your unlocked Mac, say **“Hey Siri, run Hey Sky.”** Wait for Skydive to listen before speaking your request. Disconnect voice while leaving the panel open and repeat to test reconnection.

The local build may be missing from the **Open App** picker. **Open File** lets you select the exact app. The shortcut name can be changed to suit your Siri language. [Siri runs shortcuts by name](https://support.apple.com/guide/shortcuts-mac/run-shortcuts-with-siri-apd07c25bb38/mac).

## What happens on each invocation

| State | Action |
| --- | --- |
| Panel minimized | Ask macOS to reopen the registered Skydive app, then check the voice menu. |
| Panel visible, voice disconnected | Inspect the Session menu directly. Press Start Voice once if the idle state is unambiguous. |
| Already listening, busy, or unknown menu state | Leave voice controls untouched. |
| Skydive quit | Attempt a launch only if the system still has exactly one matching registration. Cold start is unverified. |

The launcher reads window ownership and visibility metadata and checks Skydive’s public menu through macOS Accessibility. It expects the observed bundle ID `com.openai.sky.dive`, the app name `Skydive.app`, and English menu labels **Session**, **Hide Composer**, **Start Voice**, and **Stop Skydive**. Voice recovery requires an enabled Start Voice and a disabled Stop Skydive. App updates, other languages and slow startup can prevent recovery. This is an independent utility with no affiliation with Apple or OpenAI.

## Optional local listener

To skip the Siri prefix, use this separate menu bar app. It uses Apple’s [on-device speech framework](https://developer.apple.com/videos/play/wwdc2025/277/) with an existing `en_US` dictation model. It does not request model downloads.

```sh
./hey-sky build-listener
./hey-sky listen
```

Grant microphone access to **Hey Sky Listen**. Wait for **Sky ●**, then say **“Hey Sky”**. **Sky ✓** confirms a match. The listener checks temporary speech text in memory, accepts a few English spelling variants, and suppresses duplicate matches for six seconds. It does not authenticate the speaker. Other people, media and similar phrases can trigger it.

**The microphone stays in use while this listener is active.** Click **Sky → Pause listening** or **Quit Hey Sky Listen** to release it. macOS shows its microphone indicator during capture. The app saves no audio or transcripts and has no cloud recognition fallback. Neither app installs a login item or service.

## Everyday use

- Shortcuts may sync its configuration via iCloud. Hey Sky needs no API key or server.
- Pausing the optional listener leaves an active Skydive session running. [Background listening can count toward your usage limits](https://help.openai.com/en/articles/20001745-using-skydive-on-mac-and-windows).
- If an [iPhone answers first](https://support.apple.com/en-us/105077), try placing it face down. For button-only Siri on the phone, disable voice activation under iPhone **Settings → Siri → Requests** and keep **Press Side Button for Siri** enabled. Leave Mac voice activation on.

## Controls and removal

| Command | Purpose |
| --- | --- |
| `./hey-sky check` | Read the target state without opening Skydive. |
| `./hey-sky once` | Real panel test, even while paused. Skips Start Voice. Skydive can still react to opening. |
| `./hey-sky quiet` | Pause the optional local listener and keep Siri available. |
| `./hey-sky pause` | Disable normal launches and request listener exit. |
| `./hey-sky start` | Re-enable launches without starting the local listener. |

**Upgrade or move** — Pause first. Move the generated apps out of the folder before rebuilding. Use the same shortcut steps to reselect the new launcher and recheck app permissions. Builds are signed locally and contain your build path. Keep generated apps private.

**Uninstall** — Run `./hey-sky pause`, end any active Skydive session, delete your Hey Sky shortcut, revoke the launcher’s Skydive access and the optional listener’s microphone permission, then remove the project folder. Your ChatGPT installation is unchanged.

## Verification

The original implementation was tested on Apple silicon with macOS 27.3. Real speech invoked the local listener in both panel states. With the listener paused, Siri ran the shortcut and voice resumed. The portable source build was checked separately for compilation, registration lookup, enable/pause and overwrite protection. It has not been voice-tested across machines.

`./hey-sky test` runs 63 simulated checks covering target selection, menu conditions and wake-phrase matching. It uses no microphone and opens no apps. To verify your machine, test both states in step 3. A successful command exit alone does not confirm a working voice session.

[MIT License](LICENSE)
