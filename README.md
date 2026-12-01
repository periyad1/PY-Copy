# PY-Copy

Aplikasi menu bar macOS untuk **auto-copy file dari drive eksternal milik sendiri** ke folder tujuan (lokal/cloud), disaring berdasarkan jenis file, dengan scan ukuran sebelum menyalin. Bagian dari keluarga aplikasi **PY** (sejajar PY-Sys & PY-Surf).

Status: **Fitur lengkap + dwibahasa (ID/EN) + ikon + About/QRIS**. Siap rilis. Bahasa bisa diganti di menu **Bahasa / Language** (default ikut bahasa sistem). Panduan lengkap: [`GUIDE.md`](GUIDE.md). Roadmap ada di project **MAC Tools** (`PY-Copy/roadmap.md`).

## Build

Butuh macOS + Swift toolchain (Xcode Command Line Tools).

```bash
chmod +x build.sh
./build.sh
open "PY-Copy.app"
```

Pertama kali buka: klik kanan `PY-Copy.app` → **Open** (belum di-notarize, tanpa Apple Developer ID).

## Struktur

```
PY-Copy/
├── Package.swift            # SwiftPM, target universal (arm64 + x86_64)
├── build.sh                # build + rakit .app
├── Info.plist              # LSUIElement = menu bar only
└── Sources/PYCopy/
    ├── main.swift          # entry point (.accessory policy)
    ├── AppDelegate.swift   # lifecycle + wiring DriveWatcher → menu
    ├── DriveWatcher.swift  # deteksi mount/unmount via DiskArbitration + Volume UUID
    ├── RegistryStore.swift # daftar drive terdaftar (dikecualikan), persisten UserDefaults
    ├── FilterStore.swift   # filter jenis file: preset (Gambar/Video/Dokumen/Audio) + custom
    ├── DestinationStore.swift # folder tujuan (bookmark) + struktur per jenis/tanggal
    ├── CopyEngine.swift    # scan, hash SHA-256, mesin copy + resolusi konflik
    ├── AutoSettings.swift  # toggle auto-copy + batas ukuran (persisten)
    ├── LoginItem.swift     # launch at login (SMAppService, macOS 13+)
    ├── Notifier.swift      # notifikasi sistem hasil auto-copy
    ├── Localization.swift  # teks dwibahasa (Indonesia / English) + toggle bahasa
    └── MenuBarController.swift  # menu bar + drive + daftar + filter + tujuan + otomasi

Branding & ikon:
    branding/py-copy-icon.svg       # master ikon (SVG)
    branding/py-copy-icon-*.png     # PNG 64–1024
    Resources/AppIcon.icns          # ikon app bundle (dipasang build.sh)
    Resources/AppIcon.iconset/      # PNG per ukuran (untuk iconutil)
    build-icon.sh                   # regen AppIcon.icns native (macOS, opsional)
```

## Langkah berikutnya

- ~~**Fase 1** — deteksi mount/unmount drive + Volume UUID.~~ ✅
- ~~**Fase 2** — daftar drive terdaftar (dikecualikan).~~ ✅
- ~~**Fase 3** — filter jenis file.~~ ✅
- ~~**Fase 4** — folder tujuan + struktur per jenis/tanggal.~~ ✅
- ~~**Fase 5** — scan + mesin copy (dedup hash).~~ ✅
- ~~**Fase 6** — gerbang ukuran + otomasi.~~ ✅
- **Fase 7** — tujuan cloud (folder sync; API menyusul).
- **Fase 8** — packaging & rilis.
