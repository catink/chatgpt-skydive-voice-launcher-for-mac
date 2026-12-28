import Foundation

enum Configuration {
  // Launch Services can run an app from a randomized, read-only mount.
  // The build script writes the destination into the local product only.
  static let root: URL? = {
    guard let value = Bundle.main.object(forInfoDictionaryKey: "HeySkyProjectRoot") as? String,
      value.hasPrefix("/"), value != "/"
    else { return nil }
    return URL(fileURLWithPath: value, isDirectory: true)
  }()

  static var enabled: Bool {
    guard let flag = root?.appendingPathComponent(".hey-sky-enabled"),
      let info = try? flag.resourceValues(forKeys: [
        .isRegularFileKey, .isSymbolicLinkKey, .fileSizeKey,
      ]),
      info.isRegularFile == true, info.isSymbolicLink == false, info.fileSize == 11
    else { return false }
    return (try? String(contentsOf: flag, encoding: .utf8)) == "Hey-Sky on\n"
  }

  static let pause = Notification.Name("io.github.catink.heysky.pause")
  static let quit = Notification.Name("io.github.catink.heysky.quit")
}
