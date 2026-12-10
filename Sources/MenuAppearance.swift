import AppKit

enum MenuAppearance {
  private static let previewLength = 60
  private static let numberedShortcutCount = 9

  static func icon(_ symbol: String, description: String? = nil) -> NSImage? {
    let image = NSImage(systemSymbolName: symbol, accessibilityDescription: description)
    image?.isTemplate = true
    return image
  }

  static func preview(of text: String) -> String {
    let firstLine = text.split(whereSeparator: { $0.isNewline }).first.map(String.init) ?? text
    guard firstLine.count > previewLength else { return firstLine }
    return String(firstLine.prefix(previewLength)) + "…"
  }

  static func shortcut(for index: Int) -> String {
    index < numberedShortcutCount ? String(index + 1) : ""
  }
}
