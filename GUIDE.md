# PY-Copy — Panduan Pengguna / User Guide

Aplikasi menu bar macOS untuk **menyalin file dari drive eksternal secara otomatis** berdasarkan jenis file, ke folder tujuan (lokal atau cloud), dengan daftar drive yang dikecualikan, scan ukuran, dan dedup hash.

Bagian dari keluarga aplikasi **PY** (sejajar PY-Sys & PY-Surf).

---

# 🇮🇩 Bahasa Indonesia

## Instalasi

Butuh macOS 11+ dan Xcode Command Line Tools.

```bash
cd PY-Copy
./build.sh
open ./PY-Copy.app
```

`build.sh` membangun universal binary (Intel + Apple Silicon), merakit `PY-Copy.app`, memasang ikon, dan menandatangani ad-hoc.

### Menjalankan pertama kali
Karena app belum di-notarize, macOS mungkin menolak. **Klik kanan `PY-Copy.app` → Open → Open**. Setelah itu bisa dibuka normal.

### Izin macOS (penting)
Agar bisa membaca isi drive eksternal, beri izin:
**System Settings → Privacy & Security → Full Disk Access** → tambahkan `PY-Copy`.
Saat pertama membaca drive, macOS juga bisa menampilkan prompt izin removable volume — pilih **Allow**.

## Cara pakai

Ikon PY-Copy muncul di menu bar (simbol dua-dokumen). Klik untuk membuka menu.

1. **Drive eksternal** — drive yang tercolok tampil otomatis. Klik sebuah drive untuk **mendaftarkannya** (✓ = *dikecualikan* dari auto-copy). Berguna untuk drive yang tidak ingin disalin (mis. backup). Tersimpan permanen via Volume UUID.
2. **Jenis file** — pilih preset (Gambar / Video / Dokumen / Audio) atau ekstensi satuan; bisa tambah **ekstensi custom**. Multi-pilih.
3. **Tujuan** — pilih folder tujuan (lokal atau folder sync cloud di `~/Library/CloudStorage/...`). Atur **Struktur folder**: `Jenis → Tanggal` atau `Tanggal → Jenis`.
4. **Pindai Drive** — lihat jumlah file & total ukuran sesuai filter.
5. **Salin Sekarang** — scan lalu salin. File disusun per jenis/tanggal.
6. **Otomasi**:
   - **Auto-copy saat drive dicolok** — otomatis menyalin saat drive (yang tidak dikecualikan) dicolok.
   - **Batas ukuran** — jika total melebihi batas, auto-copy **ditahan** dan muncul notifikasi; naikkan batas atau pakai Salin Sekarang.
   - **Jalankan saat login** (macOS 13+).
7. **Bahasa / Language** — ganti Indonesia / English.
8. **Tentang** — info app, link GitHub, dan QRIS dukungan.

## Penanganan file sama (dedup)
File tujuan dengan nama sama → dicek ukuran, lalu **hash SHA-256**:
- **Hash sama** → dilewati (identik, tidak disalin ulang).
- **Hash beda** → dialog **Timpa / Ganti nama / Lewati** (+ "Terapkan ke semua").
- Auto-copy memakai **Ganti nama** otomatis (tidak pernah menimpa).

## FAQ
- **Scan 0 padahal ada file / banyak "Gagal"** → biasanya izin. Beri **Full Disk Access**.
- **Drive tidak muncul** → pastikan ter-mount; drive internal & volume jaringan sengaja disembunyikan.
- **Pengaturan hilang?** → tidak, semua tersimpan (UserDefaults).

---

# 🇬🇧 English

## Installation

Requires macOS 11+ and Xcode Command Line Tools.

```bash
cd PY-Copy
./build.sh
open ./PY-Copy.app
```

`build.sh` builds a universal binary (Intel + Apple Silicon), assembles `PY-Copy.app`, sets the icon, and ad-hoc signs it.

### First launch
The app is not notarized, so macOS may block it. **Right-click `PY-Copy.app` → Open → Open**. After that it opens normally.

### macOS permissions (important)
To read external drives, grant:
**System Settings → Privacy & Security → Full Disk Access** → add `PY-Copy`.
On first read macOS may also prompt for removable-volume access — choose **Allow**.

## Usage

The PY-Copy icon appears in the menu bar (two-documents symbol). Click to open the menu.

1. **External drives** — connected drives show automatically. Click a drive to **register** it (✓ = *excluded* from auto-copy). Useful for drives you don't want copied (e.g. backups). Stored permanently by Volume UUID.
2. **File types** — choose presets (Images / Video / Documents / Audio) or single extensions; add **custom extensions**. Multi-select.
3. **Destination** — choose a destination folder (local or a cloud sync folder in `~/Library/CloudStorage/...`). Set **Folder structure**: `Type → Date` or `Date → Type`.
4. **Scan Drive** — see file count & total size matching your filters.
5. **Copy Now** — scan then copy. Files are organized by type/date.
6. **Automation**:
   - **Auto-copy when a drive is connected** — copies automatically when a non-excluded drive is plugged in.
   - **Size limit** — if the total exceeds the limit, auto-copy is **held** with a notification; raise the limit or use Copy Now.
   - **Launch at login** (macOS 13+).
7. **Language / Bahasa** — switch Indonesian / English.
8. **About** — app info, GitHub link, and support QRIS.

## Duplicate handling (dedup)
A destination file with the same name → size is checked, then **SHA-256 hash**:
- **Same hash** → skipped (identical, not re-copied).
- **Different hash** → dialog **Replace / Rename / Skip** (+ "Apply to all").
- Auto-copy uses **Rename** automatically (never overwrites).

## FAQ
- **Scan shows 0 but files exist / many "Failed"** → usually permissions. Grant **Full Disk Access**.
- **Drive not showing** → ensure it's mounted; internal drives and network volumes are intentionally hidden.
- **Settings lost?** → no, everything is persisted (UserDefaults).

---

© 2026 Periyadi — PY app family.
