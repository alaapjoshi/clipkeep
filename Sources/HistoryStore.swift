import Foundation

enum HistoryStore {
  private static var file: URL {
    let directory = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
      .appendingPathComponent("Clipkeep")
    try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    return directory.appendingPathComponent("history.json")
  }

  static func load() -> History {
    (try? JSONDecoder().decode(History.self, from: Data(contentsOf: file))) ?? History()
  }

  static func save(_ history: History) {
    guard let data = try? JSONEncoder().encode(history) else { return }
    try? data.write(to: file, options: .atomic)
  }

  static func remove() {
    try? FileManager.default.removeItem(at: file)
  }
}
