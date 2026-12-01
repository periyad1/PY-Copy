import Foundation

enum Lang: String {
    case id
    case en
}

/// Lokalisasi dwibahasa (Indonesia / English) tanpa resource bundle.
final class L10n {

    static let shared = L10n()

    private let key = "appLanguage"
    private let defaults = UserDefaults.standard

    var lang: Lang {
        get { Lang(rawValue: defaults.string(forKey: key) ?? "") ?? systemDefault() }
        set { defaults.set(newValue.rawValue, forKey: key) }
    }

    private func systemDefault() -> Lang {
        let pref = Locale.preferredLanguages.first ?? "en"
        return pref.hasPrefix("id") ? .id : .en
    }

    func t(_ key: String, _ args: CVarArg...) -> String {
        let template = table[key]?[lang] ?? table[key]?[.en] ?? key
        return args.isEmpty ? template : String(format: template, arguments: args)
    }

    private let table: [String: [Lang: String]] = [
        "drives.header": [.id: "Drive eksternal (klik untuk daftar/lepas):", .en: "External drives (click to register/exclude):"],
        "drives.none":   [.id: "   (tidak ada)", .en: "   (none)"],
        "drive.noUUID":  [.id: "   %@ — (tanpa UUID, tak bisa didaftarkan)", .en: "   %@ — (no UUID, can't be registered)"],
        "drive.excluded":[.id: "  — dikecualikan", .en: "  — excluded"],
        "drive.tooltip": [.id: "UUID: %@\nMount: %@\nBSD: %@\n✓ = terdaftar (dikecualikan dari auto-copy)",
                          .en: "UUID: %@\nMount: %@\nBSD: %@\n✓ = registered (excluded from auto-copy)"],

        "registered.title":   [.id: "Daftar terdaftar (%d)", .en: "Registered list (%d)"],
        "empty":              [.id: "(kosong)", .en: "(empty)"],
        "registered.tooltip": [.id: "UUID: %@\nKlik untuk lepas dari daftar", .en: "UUID: %@\nClick to remove from list"],

        "types.title":     [.id: "Jenis file (%d dipilih)", .en: "File types (%d selected)"],
        "types.selectAll": [.id: "Pilih semua %@", .en: "Select all %@"],
        "custom.title":    [.id: "Ekstensi custom (%d)", .en: "Custom extensions (%d)"],
        "custom.add":      [.id: "Tambah ekstensi…", .en: "Add extension…"],
        "custom.clear":    [.id: "Hapus semua custom", .en: "Remove all custom"],
        "types.clear":     [.id: "Kosongkan semua pilihan", .en: "Clear all selections"],

        "dest.set":    [.id: "Tujuan: %@", .en: "Destination: %@"],
        "dest.none":   [.id: "Tujuan: (belum dipilih)", .en: "Destination: (not set)"],
        "dest.choose": [.id: "Pilih folder tujuan…", .en: "Choose destination folder…"],
        "dest.change": [.id: "Ubah folder tujuan…", .en: "Change destination folder…"],
        "dest.open":   [.id: "Buka folder tujuan di Finder", .en: "Open destination in Finder"],
        "dest.clear":  [.id: "Hapus tujuan", .en: "Clear destination"],

        "struct.title":    [.id: "Struktur folder", .en: "Folder structure"],
        "struct.typeDate": [.id: "Jenis → Tanggal   (mis. Video/2026-12-02)", .en: "Type → Date   (e.g. Video/2026-12-02)"],
        "struct.dateType": [.id: "Tanggal → Jenis   (mis. 2026-12-02/Video)", .en: "Date → Type   (e.g. 2026-12-02/Video)"],

        "copyNow":    [.id: "Salin Sekarang", .en: "Copy Now"],
        "scan":       [.id: "Pindai Drive…", .en: "Scan Drive…"],
        "automation": [.id: "Otomasi", .en: "Automation"],
        "auto.toggle":[.id: "Auto-copy saat drive dicolok", .en: "Auto-copy when a drive is connected"],
        "limit.title":[.id: "Batas ukuran: %@", .en: "Size limit: %@"],
        "limit.none": [.id: "Tanpa batas", .en: "No limit"],
        "limit.custom":[.id: "Custom (GB)…", .en: "Custom (GB)…"],
        "login":      [.id: "Jalankan saat login", .en: "Launch at login"],

        "language": [.id: "Bahasa / Language", .en: "Language / Bahasa"],
        "lang.id":  [.id: "Indonesia", .en: "Indonesian"],
        "lang.en":  [.id: "Inggris", .en: "English"],

        "about":      [.id: "Tentang PY-Copy", .en: "About PY-Copy"],
        "quit":       [.id: "Keluar PY-Copy", .en: "Quit PY-Copy"],
        "about.body": [.id: "Auto-copy file dari drive eksternal berdasarkan jenis file.\nVersi %@ — bagian dari keluarga aplikasi PY.",
                       .en: "Auto-copy files from external drives by file type.\nVersion %@ — part of the PY app family."],
        "about.version":[.id: "Versi %@", .en: "Version %@"],
        "about.author": [.id: "oleh Periyadi", .en: "by Periyadi"],
        "about.desc":   [.id: "Auto-copy file dari drive eksternal berdasarkan jenis file.",
                         .en: "Auto-copy files from external drives by file type."],
        "about.support":[.id: "Dukung PY-Copy lewat QRIS", .en: "Support PY-Copy via QRIS"],
        "ok":         [.id: "OK", .en: "OK"],

        // Scan
        "scan.needType": [.id: "Pilih minimal satu jenis file dulu.", .en: "Select at least one file type first."],
        "scan.noDrive":  [.id: "Tidak ada drive eksternal yang bisa dipindai (tidak tercolok atau dikecualikan).",
                          .en: "No external drive to scan (not connected or excluded)."],
        "scan.titleWord":[.id: "Pindai", .en: "Scan"],
        "scan.resultTitle":[.id: "Hasil Pindai", .en: "Scan Result"],
        "scan.line":     [.id: "• %@: %d file, %@", .en: "• %@: %d files, %@"],
        "scan.total":    [.id: "Total: %d file, %@", .en: "Total: %d files, %@"],

        // Copy
        "copy.titleWord":[.id: "Salin", .en: "Copy"],
        "copy.needDest": [.id: "Pilih folder tujuan dulu.", .en: "Choose a destination folder first."],
        "copy.noDrive":  [.id: "Tidak ada drive eksternal yang bisa disalin.", .en: "No external drive to copy."],
        "copy.nothing":  [.id: "Tidak ada file cocok untuk disalin.", .en: "No matching files to copy."],
        "copy.confirm":  [.id: "Salin %d file (%@) ke:\n%@?", .en: "Copy %d files (%@) to:\n%@?"],

        "confirm.title":  [.id: "Konfirmasi", .en: "Confirm"],
        "confirm.proceed":[.id: "Lanjut", .en: "Proceed"],
        "confirm.cancel": [.id: "Batal", .en: "Cancel"],

        "conflict.title":   [.id: "File sudah ada (isi berbeda)", .en: "File already exists (different content)"],
        "conflict.info":    [.id: "%@\nPilih tindakan:", .en: "%@\nChoose an action:"],
        "conflict.replace": [.id: "Timpa", .en: "Replace"],
        "conflict.rename":  [.id: "Ganti nama", .en: "Rename"],
        "conflict.skip":    [.id: "Lewati", .en: "Skip"],
        "conflict.applyAll":[.id: "Terapkan ke semua", .en: "Apply to all"],

        "copy.doneTitle": [.id: "Salin selesai", .en: "Copy done"],
        "sum.new":          [.id: "Baru", .en: "New"],
        "sum.replace":      [.id: "Timpa", .en: "Replaced"],
        "sum.rename":       [.id: "Ganti nama", .en: "Renamed"],
        "sum.skipIdentical":[.id: "Lewati (identik)", .en: "Skip (identical)"],
        "sum.skipChosen":   [.id: "Lewati (pilihan)", .en: "Skip (chosen)"],
        "sum.failed":       [.id: "Gagal", .en: "Failed"],
        "sum.total":        [.id: "Total tersalin", .en: "Total copied"],

        "custom.prompt.title":[.id: "Tambah ekstensi", .en: "Add extension"],
        "custom.prompt.info": [.id: "Masukkan ekstensi (mis. psd, zip). Tanda titik opsional.", .en: "Enter an extension (e.g. psd, zip). Dot optional."],
        "btn.add":  [.id: "Tambah", .en: "Add"],
        "btn.save": [.id: "Simpan", .en: "Save"],

        "limit.prompt.title":[.id: "Batas ukuran auto-copy (GB)", .en: "Auto-copy size limit (GB)"],
        "limit.prompt.info": [.id: "Masukkan batas dalam GB (0 = tanpa batas).", .en: "Enter limit in GB (0 = no limit)."],

        // Notifikasi auto-copy
        "auto.held.title": [.id: "PY-Copy — auto-copy ditahan", .en: "PY-Copy — auto-copy held"],
        "auto.held.body":  [.id: "%@: %d file (%@) melebihi batas %@. Naikkan batas atau pakai Salin Sekarang.",
                            .en: "%@: %d files (%@) exceed the %@ limit. Raise the limit or use Copy Now."],
        "auto.done.title": [.id: "PY-Copy — auto-copy selesai", .en: "PY-Copy — auto-copy done"],
        "auto.done.body":  [.id: "%@: baru %d, ganti nama %d, identik %d, gagal %d.",
                            .en: "%@: new %d, renamed %d, identical %d, failed %d."],
    ]
}
