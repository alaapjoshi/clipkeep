import AppKit

if CommandLine.arguments.contains("--selftest") {
  runHistorySelfTest()
  exit(0)
}

let application = NSApplication.shared
application.setActivationPolicy(.accessory)
let delegate = ClipkeepApp()
application.delegate = delegate
application.run()
