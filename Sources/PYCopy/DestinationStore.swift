import Foundation

enum FolderOrder: String {
    case typeThenDate    // <Jenis>/<YYYY-MM-DD>/
    case dateThenType    // <YYYY-MM-DD>/<Jenis>/
}

/// Fase 4 — folder tujuan copy + preferensi struktur subfolder.
/// Folder disimpan sebagai bookmark (persisten walau dipindah/rename).
final class DestinationStore {

    private let bookmarkKey = "destinationBookmark"
    private let orderKey = "folderOrder"
    private let defaults = UserDefaults.standard

    private(set) var url: URL?

    init() {
        url = resolveBookmark()
    }

    var order: FolderOrder {
        get { FolderOrder(rawValue: defaults.string(forKey: orderKey) ?? "") ?? .typeThenDate }
        set { defaults.set(newValue.rawValue, forKey: orderKey) }
    }

    func setDestination(_ url: URL) {
        do {
            let data = try url.bookmarkData(options: [],
                                            includingResourceValuesForKeys: nil,
                                            relativeTo: nil)
            defaults.set(data, forKey: bookmarkKey)
            self.url = url
        } catch {
            NSLog("PY-Copy: gagal menyimpan bookmark tujuan: \(error)")
        }
    }

    func clear() {
        defaults.removeObject(forKey: bookmarkKey)
        url = nil
    }

    /// Jalankan block dengan akses ke folder tujuan (aman untuk sandbox & non-sandbox).
    func withAccess(_ block: (URL) -> Void) {
        guard let url = url else { return }
        let started = url.startAccessingSecurityScopedResource()
        defer { if started { url.stopAccessingSecurityScopedResource() } }
        block(url)
    }

    /// Subfolder relatif untuk sebuah file, berdasar jenis & tanggal.
    func subfolder(forExt ext: String, date: Date = Date()) -> String {
        let cat = FilterCatalog.category(forExt: ext)
        let ds = DestinationStore.dateFormatter.string(from: date)
        switch order {
        case .typeThenDate: return "\(cat)/\(ds)"
        case .dateThenType: return "\(ds)/\(cat)"
        }
    }

    private func resolveBookmark() -> URL? {
        guard let data = defaults.data(forKey: bookmarkKey) else { return nil }
        var stale = false
        return try? URL(resolvingBookmarkData: data, options: [],
                        relativeTo: nil, bookmarkDataIsStale: &stale)
    }

    private static let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()
}
