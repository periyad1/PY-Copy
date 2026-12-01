import Foundation
import CryptoKit

/// Satu file hasil scan.
struct FileEntry {
    let url: URL
    let size: Int64
    let ext: String
    let modDate: Date
}

/// Pilihan saat terjadi konflik (nama sama, isi beda).
enum ConflictChoice {
    case replace
    case rename
    case skip
}

/// Statistik hasil copy.
struct CopyStats {
    var copied = 0            // file baru
    var replaced = 0          // ditimpa
    var renamed = 0           // disimpan dengan nama baru
    var skippedIdentical = 0  // dilewati karena hash sama
    var skipped = 0           // dilewati atas pilihan user
    var failed = 0            // gagal
    var bytesCopied: Int64 = 0
}

/// Format ukuran byte → string manusiawi.
enum ByteFormat {
    static func string(_ bytes: Int64) -> String {
        ByteCountFormatter.string(fromByteCount: bytes, countStyle: .file)
    }
}

/// SHA-256 streaming (hemat memori untuk file besar).
enum FileHasher {
    static func sha256(_ url: URL) -> String? {
        guard let handle = try? FileHandle(forReadingFrom: url) else { return nil }
        defer { try? handle.close() }
        var hasher = SHA256()
        while let chunk = try? handle.read(upToCount: 1 << 20), !chunk.isEmpty {
            hasher.update(data: chunk)
        }
        return hasher.finalize().map { String(format: "%02x", $0) }.joined()
    }
}

/// Scan drive: enumerasi file sesuai filter ekstensi.
enum Scanner {
    static func scan(mountPath: String, exts: Set<String>) -> [FileEntry] {
        guard !exts.isEmpty else { return [] }
        var result: [FileEntry] = []
        let root = URL(fileURLWithPath: mountPath)
        let fm = FileManager.default
        let keys: [URLResourceKey] = [.isRegularFileKey, .fileSizeKey, .contentModificationDateKey]
        guard let en = fm.enumerator(at: root,
                                     includingPropertiesForKeys: keys,
                                     options: [.skipsHiddenFiles],
                                     errorHandler: { _, _ in true }) else { return result }
        for case let fileURL as URL in en {
            let ext = fileURL.pathExtension.lowercased()
            guard !ext.isEmpty, exts.contains(ext) else { continue }
            guard let vals = try? fileURL.resourceValues(forKeys: Set(keys)),
                  vals.isRegularFile == true else { continue }
            let size = Int64(vals.fileSize ?? 0)
            let mod = vals.contentModificationDate ?? Date()
            result.append(FileEntry(url: fileURL, size: size, ext: ext, modDate: mod))
        }
        return result
    }
}

/// Mesin copy: struktur folder + dedup hash + resolusi konflik.
final class CopyEngine {

    private let fm = FileManager.default

    /// Ditanyakan ke UI saat konflik; kembalikan (pilihan, terapkanKeSemua).
    var resolveConflict: ((_ fileName: String) -> (ConflictChoice, Bool))?
    /// Dipakai saat tidak ada resolver (mis. auto-copy tanpa pengawasan).
    var defaultChoice: ConflictChoice = .skip
    private var stickyChoice: ConflictChoice?

    func copy(entries: [FileEntry], to destRoot: URL, order: FolderOrder) -> CopyStats {
        var stats = CopyStats()
        stickyChoice = nil

        for e in entries {
            let cat = FilterCatalog.category(forExt: e.ext)
            let ds = CopyEngine.dateFormatter.string(from: e.modDate)
            let rel = (order == .typeThenDate) ? "\(cat)/\(ds)" : "\(ds)/\(cat)"
            let destDir = destRoot.appendingPathComponent(rel, isDirectory: true)

            do {
                try fm.createDirectory(at: destDir, withIntermediateDirectories: true)
            } catch {
                stats.failed += 1
                continue
            }

            let destURL = destDir.appendingPathComponent(e.url.lastPathComponent)

            if fm.fileExists(atPath: destURL.path) {
                if filesIdentical(e.url, destURL, sourceSize: e.size) {
                    stats.skippedIdentical += 1
                    continue
                }
                let choice = stickyChoice ?? askChoice(e.url.lastPathComponent)
                switch choice {
                case .skip:
                    stats.skipped += 1
                case .replace:
                    try? fm.removeItem(at: destURL)
                    if copyItem(e.url, destURL) { stats.replaced += 1; stats.bytesCopied += e.size }
                    else { stats.failed += 1 }
                case .rename:
                    let unique = uniqueURL(destURL)
                    if copyItem(e.url, unique) { stats.renamed += 1; stats.bytesCopied += e.size }
                    else { stats.failed += 1 }
                }
            } else {
                if copyItem(e.url, destURL) { stats.copied += 1; stats.bytesCopied += e.size }
                else { stats.failed += 1 }
            }
        }
        return stats
    }

    // MARK: - Private

    private func askChoice(_ fileName: String) -> ConflictChoice {
        guard let resolver = resolveConflict else { return defaultChoice }
        let (choice, applyAll) = resolver(fileName)
        if applyAll { stickyChoice = choice }
        return choice
    }

    private func copyItem(_ src: URL, _ dst: URL) -> Bool {
        do { try fm.copyItem(at: src, to: dst); return true }
        catch { NSLog("PY-Copy: gagal copy \(src.path): \(error)"); return false }
    }

    /// Nama sama → cek ukuran dulu, baru hash SHA-256.
    private func filesIdentical(_ a: URL, _ b: URL, sourceSize: Int64) -> Bool {
        let bSize = Int64((try? b.resourceValues(forKeys: [.fileSizeKey]).fileSize ?? 0) ?? 0)
        if bSize != sourceSize { return false }
        guard let ha = FileHasher.sha256(a), let hb = FileHasher.sha256(b) else { return false }
        return ha == hb
    }

    private func uniqueURL(_ url: URL) -> URL {
        let dir = url.deletingLastPathComponent()
        let base = url.deletingPathExtension().lastPathComponent
        let ext = url.pathExtension
        var n = 1
        var candidate = url
        while fm.fileExists(atPath: candidate.path) {
            let name = ext.isEmpty ? "\(base) (\(n))" : "\(base) (\(n)).\(ext)"
            candidate = dir.appendingPathComponent(name)
            n += 1
        }
        return candidate
    }

    private static let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()
}
