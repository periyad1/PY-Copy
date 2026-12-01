import Foundation

/// Fase 6 — pengaturan auto-copy & gerbang ukuran.
final class AutoSettings {

    private let enabledKey = "autoCopyEnabled"
    private let maxBytesKey = "autoMaxBytes"
    private let defaults = UserDefaults.standard

    var enabled: Bool {
        get { defaults.bool(forKey: enabledKey) }
        set { defaults.set(newValue, forKey: enabledKey) }
    }

    /// Batas total ukuran per auto-copy. 0 = tanpa batas.
    var maxBytes: Int64 {
        get { Int64(defaults.integer(forKey: maxBytesKey)) }
        set { defaults.set(Int(newValue), forKey: maxBytesKey) }
    }
}
