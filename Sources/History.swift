import Foundation

/// Ordered clipboard history: newest first, no duplicates, capped length.
struct History: Codable {
    private(set) var items: [String] = []
    let limit: Int

    init(limit: Int = 50) { self.limit = limit }

    /// Adds a copied string. Blank text is ignored; a repeat moves to the top.
    mutating func add(_ text: String) {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        items.removeAll { $0 == text }
        items.insert(text, at: 0)
        if items.count > limit { items.removeLast(items.count - limit) }
    }

    mutating func clear() { items.removeAll() }
}
