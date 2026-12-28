import Foundation

@main struct DecisionTests {
  static func main() {
    let sky = URL(fileURLWithPath: "/mock/Skydive.app")
    let other = URL(fileURLWithPath: "/mock/ChatGPT.app")
    let ok = Instance(id: skyID, name: "Skydive", url: sky, ready: true)
    func expect(_ urls: [URL], _ apps: [Instance], _ showing: Bool?, _ expected: Route) {
      let result = route(urls, apps, showing: showing)
      precondition(result == expected, "expected \(expected), got \(result)")
    }
    expect([sky], [], nil, .launch)
    expect([sky], [ok], true, .visible)
    expect([sky], [ok], false, .reopen)
    expect([sky], [ok], nil, .reject)
    expect([], [], nil, .reject)
    expect([sky, other], [ok], true, .reject)
    expect([other], [], nil, .reject)
    expect([sky], [ok, ok], false, .reject)
    for item in [
      Instance(id: "other", name: "Skydive", url: sky, ready: true),
      Instance(id: skyID, name: "ChatGPT", url: sky, ready: true),
      Instance(id: skyID, name: "Skydive", url: other, ready: true),
      Instance(id: skyID, name: "Skydive", url: sky, ready: false),
    ] {
      expect([sky], [item], false, .reject)
    }

    // Across all 32 snapshots only one can authorize a press.
    let expected = MenuState(visible: true, start: [true], stop: [false])
    precondition(expected.mayStart)
    var mayStart = 0
    for shown in [true, false] {
      for start in [[], [false], [true], [true, true]] {
        for stop in [[], [true], [false], [false, false]] {
          if MenuState(visible: shown, start: start, stop: stop).mayStart { mayStart += 1 }
        }
      }
    }
    precondition(mayStart == 1)

    var word = WakeWord()
    for phrase in [
      "sky", "blue sky", "hey skype", "hey skier", "hey guys", "hey skylight", "yesterday", "",
    ] {
      precondition(!word.accept(phrase, now: 0, end: 1))
    }
    precondition(word.accept("Hey, Sky!", now: 1, end: 2))
    precondition(!word.accept("Hey sky", now: 2, end: 2.1))
    precondition(!word.accept("Hey sky", now: 9, end: 2))
    precondition(!word.accept("Hey", now: 11, end: 3))
    precondition(word.accept("Skye", now: 12, end: 4))
    precondition(!word.accept("Hey", now: 19, end: 7))
    precondition(!word.accept("Sky", now: 21, end: 8))
    precondition(word.accept("hey sky", now: 22, end: 9))
    precondition(!word.accept("Hey sky", now: 29, end: .nan))
    precondition(word.accept("hay skye", now: 29, end: 18))
    precondition(word.accept("HeySky", now: 40, end: 40))
    print("Passed 12 application routes, 32 menu states and 19 phrase checks.")
  }
}
