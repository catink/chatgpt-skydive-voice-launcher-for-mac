import AppKit
import ApplicationServices

// Limit the trust check and any explicit permission request to Skydive.
func canControlSky(prompt: Bool = false) -> Bool {
  let options: [String: Any] = [
    kAXTrustedCheckOptionTargetBundleIdentifier as String: skyID,
    kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: prompt,
  ]
  return AXIsProcessTrustedWithOptions(options as CFDictionary)
}

// Read only window ownership and visibility. No title, pixels or screen recording.
func visible(_ pid: pid_t) -> Bool? {
  guard
    let list = CGWindowListCopyWindowInfo(
      [.optionOnScreenOnly, .excludeDesktopElements],
      kCGNullWindowID) as? [[String: Any]], !list.isEmpty
  else { return nil }
  return list.contains {
    ($0[kCGWindowOwnerPID as String] as? NSNumber)?.int32Value == pid
      && ($0[kCGWindowAlpha as String] as? NSNumber)?.doubleValue ?? 0 > 0
  }
}
func attr(_ element: AXUIElement, _ key: String) -> CFTypeRef? {
  var result: CFTypeRef?
  guard AXUIElementCopyAttributeValue(element, key as CFString, &result) == .success else {
    return nil
  }
  return result
}
func children(_ element: AXUIElement) -> [AXUIElement] {
  attr(element, kAXChildrenAttribute) as? [AXUIElement] ?? []
}
func titled(_ items: [AXUIElement], _ title: String) -> [AXUIElement] {
  items.filter { attr($0, kAXTitleAttribute) as? String == title }
}

// Match the public Session menu observed on this Mac. Never press a toggle.
func startItem(_ app: NSRunningApplication) -> AXUIElement? {
  guard app.bundleIdentifier == skyID, !app.isTerminated, canControlSky() else { return nil }
  let target = AXUIElementCreateApplication(app.processIdentifier)
  AXUIElementSetMessagingTimeout(target, 0.6)
  guard let raw = attr(target, kAXMenuBarAttribute), CFGetTypeID(raw) == AXUIElementGetTypeID()
  else { return nil }
  let heads = titled(children(raw as! AXUIElement), "Session")
  guard heads.count == 1, let menu = children(heads[0]).first else { return nil }
  let rows = children(menu)
  let start = titled(rows, "Start Voice")
  let stop = titled(rows, "Stop Skydive")
  guard start.count == 1, stop.count == 1,
    let canStart = attr(start[0], kAXEnabledAttribute) as? Bool,
    let canStop = attr(stop[0], kAXEnabledAttribute) as? Bool
  else { return nil }
  let state = MenuState(
    visible: titled(rows, "Hide Composer").count == 1,
    start: [canStart], stop: [canStop])
  return state.mayStart ? start[0] : nil
}

@main struct HeySky {
  @MainActor static func main() async {
    let args = Array(CommandLine.arguments.dropFirst())
    let check = args == ["--check"]
    let once = args == ["--once"]
    let request = args == ["--voice-access"]
    let showPath = args == ["--target-path"]
    guard args.isEmpty || check || once || request || showPath else { exit(64) }
    guard let root = Configuration.root else {
      print("Missing build configuration.")
      exit(1)
    }
    if check || once {
      guard
        root.standardizedFileURL
          == Bundle.main.bundleURL.deletingLastPathComponent().standardizedFileURL
      else {
        print("This build was moved. Rebuild it at the final location.")
        exit(1)
      }
    }
    if args.isEmpty && !Configuration.enabled {
      print("Paused.")
      return
    }

    let ws = NSWorkspace.shared
    let urls = ws.urlsForApplications(withBundleIdentifier: skyID)
    let apps = NSRunningApplication.runningApplications(withBundleIdentifier: skyID)
    let models = apps.map {
      Instance(
        id: $0.bundleIdentifier, name: $0.localizedName, url: $0.bundleURL,
        ready: $0.isFinishedLaunching && !$0.isTerminated && $0.activationPolicy == .regular)
    }
    let decision = route(
      urls, models, showing: apps.first.flatMap { visible($0.processIdentifier) })
    if check {
      print(
        "Skydive registrations: \(urls.count) | processes: \(apps.count) | route: \(decision) | enabled: \(Configuration.enabled)"
      )
    }
    guard decision != .reject, let url = urls.first else {
      print("No unambiguous target. Open Skydive in ChatGPT and check again.")
      exit(1)
    }
    if check { return }
    if showPath {
      print(url.path)
      return
    }
    if request {
      guard !apps.isEmpty else {
        print("Start Skydive before requesting access.")
        exit(1)
      }
      _ = canControlSky(prompt: true)
      return
    }
    let app: NSRunningApplication
    if decision == .visible, let existing = apps.first {
      app = existing
    } else {
      guard once || Configuration.enabled, apps.first?.isTerminated != true else { return }
      let config = NSWorkspace.OpenConfiguration()
      config.activates = true
      config.createsNewApplicationInstance = false
      config.allowsRunningApplicationSubstitution = false
      config.addsToRecentItems = false
      config.promptsUserIfNeeded = false
      do {
        app = try await ws.openApplication(at: url, configuration: config)
      } catch {
        print("Skydive could not be opened.")
        exit(1)
      }
      guard apps.isEmpty || apps[0].processIdentifier == app.processIdentifier else { return }
    }
    guard app.bundleIdentifier == skyID, app.bundleURL == url, app.localizedName == "Skydive" else {
      return
    }
    if once {
      print("Panel only. Verify the floating panel visually.")
      return
    }
    guard canControlSky() else {
      print("Panel only. No access to the Skydive menu.")
      return
    }

    // Allow the panel to appear. Issue at most one press, never a toggle.
    if decision != .visible { try? await Task.sleep(nanoseconds: 750_000_000) }
    for _ in 0..<(decision == .visible ? 1 : 5) {
      guard Configuration.enabled, !app.isTerminated else { return }
      if visible(app.processIdentifier) == true, let item = startItem(app) {
        guard Configuration.enabled, !app.isTerminated,
          attr(item, kAXTitleAttribute) as? String == "Start Voice",
          attr(item, kAXEnabledAttribute) as? Bool == true
        else { return }
        let status = AXUIElementPerformAction(item, kAXPressAction as CFString)
        print(status == .success ? "Requested Start Voice." : "Menu action failed.")
        return
      }
      try? await Task.sleep(nanoseconds: 240_000_000)
    }
    print("No unambiguous idle Start Voice action. Left voice unchanged.")
  }
}
