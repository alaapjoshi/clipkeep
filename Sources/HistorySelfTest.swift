func runHistorySelfTest() {
  var history = History(limit: 3)
  ["a", "b", "c"].forEach { history.add($0) }
  assert(history.items == ["c", "b", "a"], "newest first")

  history.add("a")
  assert(history.items == ["a", "c", "b"], "repeat moves to top")

  history.add("d")
  assert(history.items == ["d", "a", "c"], "cap drops oldest")

  history.add("   \n")
  assert(history.items.count == 3, "blank ignored")

  history.clear()
  assert(history.items.isEmpty, "clear")
  print("selftest ok")
}
