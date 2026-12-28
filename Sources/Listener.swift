import AVFoundation
import AppKit
import Speech

func localModule() -> DictationTranscriber {
  DictationTranscriber(
    locale: Locale(identifier: "en_US"), contentHints: [.farField],
    transcriptionOptions: [], reportingOptions: [.volatileResults, .frequentFinalization],
    attributeOptions: [])
}

@MainActor final class Listener: NSObject, NSApplicationDelegate {
  var item: NSStatusItem!
  let info = NSMenuItem(title: "Preparing…", action: nil, keyEquivalent: "")
  let toggle = NSMenuItem(
    title: "Pause listening", action: #selector(toggleListening), keyEquivalent: "")
  var capture: CaptureInputSequenceProvider?
  var analyzer: SpeechAnalyzer?
  var job: Task<Void, Never>?
  var generation = 0
  var count = 0
  var matcher = WakeWord()

  func applicationDidFinishLaunching(_ notification: Notification) {
    item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    let menu = NSMenu()
    menu.addItem(info)
    menu.addItem(.separator())
    toggle.target = self
    menu.addItem(toggle)
    let quit = NSMenuItem(
      title: "Quit Hey Sky Listen", action: #selector(quitApp), keyEquivalent: "q")
    quit.target = self
    menu.addItem(quit)
    item.menu = menu
    DistributedNotificationCenter.default().addObserver(
      self, selector: #selector(pause),
      name: Configuration.pause, object: nil)
    DistributedNotificationCenter.default().addObserver(
      self, selector: #selector(quitApp),
      name: Configuration.quit, object: nil)
    start()
  }

  func status(_ title: String, _ message: String) {
    item.button?.title = title
    info.title = message
    item.button?.toolTip = message
  }
  @objc func toggleListening() {
    if job == nil { start() } else { pause() }
  }
  @objc func pause() {
    generation += 1
    job?.cancel()
    job = nil
    if let session = capture?.captureSession, session.isRunning { session.stopRunning() }
    capture = nil
    if let old = analyzer { Task { await old.cancelAndFinishNow() } }
    analyzer = nil
    toggle.title = "Resume listening"
    status("Sky Ⅱ", "Paused · microphone released")
  }
  @objc func quitApp() {
    pause()
    NSApp.terminate(nil)
  }
  func start() {
    guard job == nil else { return }
    generation += 1
    let token = generation
    matcher = WakeWord()
    toggle.title = "Pause listening"
    status("Sky …", "Preparing on-device speech recognition")
    job = Task { [weak self] in await self?.listen(token) }
  }
  func fail(_ text: String) {
    pause()
    status("Sky !", text)
    let alert = NSAlert()
    alert.messageText = "Hey Sky is paused"
    alert.informativeText = text + "\nThen choose Sky → Resume listening from the menu bar."
    NSApp.activate(ignoringOtherApps: true)
    alert.runModal()
  }
  func listen(_ token: Int) async {
    guard Configuration.enabled else {
      fail("Run ./hey-sky start in the build folder first.")
      return
    }
    let module = localModule()
    // On this Mac the aggregate asset status is "supported" even though
    // installedLocales and prepareToAnalyze both confirm the on-device model.
    guard await DictationTranscriber.installedLocales.contains(where: { $0.identifier == "en_US" })
    else {
      if token == generation {
        fail("The en_US dictation model is unavailable. Nothing was downloaded.")
      }
      return
    }
    guard token == generation else { return }
    if AVCaptureDevice.authorizationStatus(for: .audio) == .notDetermined {
      let alert = NSAlert()
      alert.messageText = "Allow Hey Sky Listen to use the microphone"
      alert.informativeText =
        "Click Continue, then Allow in the macOS prompt.\n\nIf there is no prompt, enable Hey Sky Listen in System Settings → Privacy & Security → Microphone.\n\nWhen Sky ● appears in the menu bar, say Hey Sky. Click Sky to pause or quit. Recognition runs on this Mac."
      alert.addButton(withTitle: "Continue")
      alert.addButton(withTitle: "Not now")
      NSApp.activate(ignoringOtherApps: true)
      guard alert.runModal() == .alertFirstButtonReturn else {
        pause()
        return
      }
    }
    let granted = await AVCaptureDevice.requestAccess(for: .audio)
    guard token == generation else { return }
    guard granted else {
      fail("Allow Hey Sky Listen in System Settings → Privacy & Security → Microphone.")
      return
    }
    guard let input = AVCaptureDevice.default(for: .audio) else {
      fail("Check System Settings → Sound → Input.")
      return
    }
    let engine = SpeechAnalyzer(modules: [module])
    analyzer = engine
    do {
      let context = AnalysisContext()
      context.contextualStrings[.general] = ["Hey Sky", "Sky"]
      try await engine.setContext(context)
      let format = await SpeechAnalyzer.bestAvailableAudioFormat(compatibleWith: [module])
      try await engine.prepareToAnalyze(in: format)
      guard token == generation else { return }
      let source = try await CaptureInputSequenceProvider.providerWithSession(
        from: input, compatibleWith: [module], priority: .userInitiated)
      guard token == generation else { return }
      capture = source
      let session = source.captureSession
      try await engine.start(inputSequence: source.analyzerInputs)
      guard token == generation else { return }
      if !session.isRunning { session.startRunning() }
      guard session.isRunning else {
        fail("The microphone did not start. Check System Settings → Sound → Input.")
        return
      }
      status("Sky ●", "Listening on this Mac · Hey Sky")
      for try await result in module.results {
        guard token == generation, !Task.isCancelled else { return }
        if matcher.accept(
          String(result.text.characters), now: ProcessInfo.processInfo.systemUptime,
          end: result.range.end.seconds)
        {
          wake()
        }
      }
      if token == generation { fail("Recognition stopped. Check the microphone connection.") }
    } catch {
      if token == generation {
        fail("On-device speech failed (error \((error as NSError).code)). No cloud fallback.")
      }
    }
  }
  func wake() {
    guard Configuration.enabled, let project = Configuration.root else {
      pause()
      return
    }
    count += 1
    let token = generation
    let message = "Heard Hey Sky · count \(count)"
    status("Sky ✓", message)
    let options = NSWorkspace.OpenConfiguration()
    options.addsToRecentItems = false
    options.promptsUserIfNeeded = false
    options.activates = false
    options.allowsRunningApplicationSubstitution = false
    let url = project.appendingPathComponent("Hey Sky.app")
    guard Bundle(url: url)?.bundleIdentifier == "io.github.catink.heysky.launcher" else {
      fail("Build the launcher in the same folder first.")
      return
    }
    NSWorkspace.shared.openApplication(at: url, configuration: options) { _, error in
      if error != nil {
        Task { @MainActor in
          if self.generation == token { self.status("Sky !", "Could not open Hey Sky.app") }
        }
      }
    }
    Task {
      try? await Task.sleep(nanoseconds: 2_000_000_000)
      if generation == token && item.button?.title == "Sky ✓" { item.button?.title = "Sky ●" }
    }
  }
}

@main struct Main {
  @MainActor static func main() {
    if let command = CommandLine.arguments.dropFirst().first,
      ["--pause", "--quit"].contains(command)
    {
      DistributedNotificationCenter.default().postNotificationName(
        command == "--pause" ? Configuration.pause : Configuration.quit, object: nil, userInfo: nil,
        deliverImmediately: true)
      return
    }
    guard CommandLine.arguments.count == 1 else { exit(64) }
    let app = NSApplication.shared
    app.setActivationPolicy(.accessory)
    let delegate = Listener()
    app.delegate = delegate
    withExtendedLifetime(delegate) { app.run() }
  }
}
