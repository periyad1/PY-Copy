import Foundation

/// Kategori preset jenis file.
struct FilterCategory {
    let name: String
    let exts: [String]
}

enum FilterCatalog {
    /// Nama kategori untuk sebuah ekstensi (untuk struktur folder per-jenis).
    static func category(forExt ext: String) -> String {
        let e = ext.lowercased()
        for c in presets where c.exts.contains(e) { return c.name }
        return "Lainnya"
    }

    static let presets: [FilterCategory] = [
        FilterCategory(name: "Gambar",
                       exts: ["jpg","jpeg","png","gif","heic","heif","bmp","tiff","webp","raw","cr2","nef","arw","dng"]),
        FilterCategory(name: "Video",
                       exts: ["mp4","mov","m4v","avi","mkv","wmv","flv","webm","mpg","mpeg","3gp"]),
        FilterCategory(name: "Dokumen",
                       exts: ["pdf","doc","docx","ppt","pptx","xls","xlsx","txt","csv","rtf","pages","key","numbers","odt"]),
        FilterCategory(name: "Audio",
                       exts: ["mp3","wav","aac","flac","m4a","aiff","ogg"]),
    ]
}

/// Fase 3 — pilihan jenis file yang akan dicopy (ekstensi), persisten via UserDefaults.
final class FilterStore {

    private let selKey = "selectedExtensions"
    private let customKey = "customExtensions"
    private let defaults = UserDefaults.standard

    private(set) var selected: Set<String>   // ekstensi terpilih (tanpa titik, lowercase)
    private(set) var custom: Set<String>      // ekstensi custom yang ditambah user

    init() {
        selected = Set(defaults.stringArray(forKey: selKey) ?? [])
        custom = Set(defaults.stringArray(forKey: customKey) ?? [])
    }

    func isSelected(_ ext: String) -> Bool { selected.contains(ext) }

    func toggle(_ ext: String) {
        if selected.contains(ext) { selected.remove(ext) } else { selected.insert(ext) }
        persist()
    }

    func setSelected(_ exts: [String], _ on: Bool) {
        if on { exts.forEach { selected.insert($0) } }
        else  { exts.forEach { selected.remove($0) } }
        persist()
    }

    func addCustom(_ raw: String) {
        let e = FilterStore.normalize(raw)
        guard !e.isEmpty else { return }
        custom.insert(e)
        selected.insert(e)
        persist()
    }

    func clearAllCustom() {
        for e in custom { selected.remove(e) }
        custom.removeAll()
        persist()
    }

    func clearAll() {
        selected.removeAll()
        persist()
    }

    static func normalize(_ raw: String) -> String {
        var s = raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        while s.hasPrefix(".") { s.removeFirst() }
        return s
    }

    private func persist() {
        defaults.set(Array(selected), forKey: selKey)
        defaults.set(Array(custom), forKey: customKey)
    }
}
