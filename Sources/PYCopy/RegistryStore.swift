import Foundation

/// Fase 2 — penyimpanan daftar drive "terdaftar" (dikecualikan dari auto-copy).
/// Kunci identitas = Volume UUID; nama terakhir disimpan agar bisa ditampilkan
/// walau drive sedang tidak tercolok. Persisten via UserDefaults.
final class RegistryStore {

    private let key = "registeredVolumes"   // [uuid: lastKnownName]
    private let defaults = UserDefaults.standard

    private(set) var entries: [String: String]

    init() {
        entries = (defaults.dictionary(forKey: key) as? [String: String]) ?? [:]
    }

    func isRegistered(_ uuid: String) -> Bool {
        entries[uuid] != nil
    }

    func toggle(_ uuid: String, name: String) {
        if entries[uuid] != nil {
            entries.removeValue(forKey: uuid)
        } else {
            entries[uuid] = name
        }
        persist()
    }

    func remove(_ uuid: String) {
        entries.removeValue(forKey: uuid)
        persist()
    }

    private func persist() {
        defaults.set(entries, forKey: key)
    }
}
