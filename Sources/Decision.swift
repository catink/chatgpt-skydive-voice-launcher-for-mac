import Foundation

let skyID = "com.openai.sky.dive"
struct Instance {
  let id: String?
  let name: String?
  let url: URL?
  let ready: Bool
}

enum Route: Equatable { case reject, launch, reopen, visible }
func route(_ urls: [URL], _ apps: [Instance], showing: Bool?) -> Route {
  guard urls.count == 1, let url = urls.first, url.isFileURL,
    url.lastPathComponent == "Skydive.app"
  else { return .reject }
  if apps.isEmpty { return .launch }
  guard apps.count == 1, let app = apps.first, app.id == skyID, app.name == "Skydive",
    app.ready, app.url == url, let showing
  else { return .reject }
  return showing ? .visible : .reopen
}

struct MenuState {
  let visible: Bool
  let start: [Bool]
  let stop: [Bool]
  var mayStart: Bool { visible && start == [true] && stop == [false] }
}

// Accept English homophones and punctuation, but not a bare "Sky" or a substring.
struct WakeWord {
  var lastWake = -Double.infinity
  var pendingHey = -Double.infinity
  var consumedThrough = -Double.infinity

  mutating func accept(_ text: String, now: Double, end: Double) -> Bool {
    let words = text.lowercased().split { !$0.isLetter }
    guard let last = words.last else { return false }
    let hey = ["hey", "hay"]
    let sky = ["sky", "skye"]
    let previous = words.dropLast().last.map(String.init)
    let started = previous.map(hey.contains) == true || (words.count == 1 && now - pendingHey < 1.4)
    let matches = (sky.contains(String(last)) && started) || last == "heysky"
    pendingHey = hey.contains(String(last)) ? now : -Double.infinity
    guard matches, now - lastWake >= 6, end.isFinite, end > consumedThrough + 0.3 else {
      return false
    }
    lastWake = now
    consumedThrough = end
    return true
  }
}
