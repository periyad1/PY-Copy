import AppKit

// PY-Copy — entry point
// Aplikasi menu bar (tanpa ikon Dock). Lihat roadmap di project "MAC Tools".

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)   // menu bar only, tidak muncul di Dock
app.run()
