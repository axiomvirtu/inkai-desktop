# Keamanan Secret (Portal Key) — Panduan Singkat

Tujuan dokumen singkat ini adalah menjelaskan langkah-langkah yang harus kamu lakukan agar kunci sensitif (portal key) tidak bocor dan aplikasi desktop tetap aman.

1) Jangan simpan kunci rahasia di file frontend
- Jangan letakkan `PORTAL_KEY` atau `TAURI_PORTAL_KEY` yang nyata di file `.env` pada root proyek yang dibundel oleh Vite.
- File `.env` root hanya boleh memuat konfigurasi non-sensitif (mis. `VITE_API_BASE`).

2) Simpan secret di Cloudflare Worker
- Di dashboard Cloudflare → Workers → Worker yang menjalankan API kamu → Secrets/Environment Variables.
- Tambahkan secret bernama `PORTAL_KEY` dan isi nilai rahasia.
- Worker harus memverifikasi header `X-Portal-Key` dengan nilai secret tersebut.

3) Simpan secret untuk Tauri desktop secara lokal
- Buat file `src-tauri/.env` pada mesin pengembang atau pada mesin build server (JANGAN commit file ini ke Git).
- Isi:
  TAURI_PORTAL_KEY=<nilai-portal-key-rahasiamu>
  TAURI_API_BASE=https://inkai-api.sneppec97.workers.dev

4) Pastikan `.gitignore` melindungi file env
- `src-tauri/.env` dan `.env` root harus ada di `.gitignore`.

5) Jalur akses ke API sensitif
- Frontend harus memanggil fungsi wrapper `portalRequest` yang akan: 
  - di Tauri: invoke ke command Rust `portal_request` yang menambahkan header `X-Portal-Key` (dari `TAURI_PORTAL_KEY`) lalu meneruskan ke API
  - di browser: tidak mengizinkan panggilan langsung ke endpoint sensitif (saat produksi)

6) Deployment & build
- Untuk membuat paket desktop (release), pastikan `src-tauri/.env` diisi di mesin build (CI atau lokal) tetapi tidak di-commit.
- Untuk worker, secret `PORTAL_KEY` sudah diset di Cloudflare.

7) Saran tambahan
- Gunakan kunci cukup panjang dan acak untuk `PORTAL_KEY`.
- Rotasi kunci secara berkala jika memungkinkan.
- Implementasikan logging dan monitoring di Cloudflare Worker untuk melacak akses gagal (bila ada percobaan akses tanpa header/with wrong key).

---
Ringkasan: simpan secret hanya di Cloudflare (untuk worker) dan di `src-tauri/.env` (untuk desktop). Jangan pernah menaruh secret asli di `.env` frontend atau di kode sumber yang dibundle.

## CI / Build server injection

Untuk rilis desktop, jangan commit `src-tauri/.env` ke repo. Sebagai gantinya, suntikkan `TAURI_PORTAL_KEY` pada tahap build di CI.

Contoh (Linux / macOS runner):

```bash
# pada konfigurasi CI set environment variable TAURI_PORTAL_KEY dan (opsional) TAURI_API_BASE
export TAURI_PORTAL_KEY="your-very-secret-key"
export TAURI_API_BASE="https://inkai-api.sneppec97.workers.dev"

# jalankan helper untuk membuat src-tauri/.env
./scripts/ci-inject.sh

# lalu build frontend dan tauri
npm ci
npm run build
# build tauri (di runner yang mendukung Rust toolchain/tauri CLI)
npm run tauri build
```

Contoh (Windows PowerShell runner):

```powershell
# set pipeline variables TAURI_PORTAL_KEY dan TAURI_API_BASE
$env:TAURI_PORTAL_KEY = "your-very-secret-key"
$env:TAURI_API_BASE = "https://inkai-api.sneppec97.workers.dev"

# jalankan helper
.\scripts\ci-inject.ps1

npm ci
npm run build
npm run tauri build
```

Helper ini membuat file `src-tauri/.env` yang hanya hidup selama proses build di runner. Pastikan runner tidak menyimpan artifacts yang mengekspose file tersebut secara publik.

## Contoh GitHub Actions (opsional)

Jika kamu memilih GitHub sebagai platform build, workflow contoh ini dapat dipakai:

- simpan `TAURI_PORTAL_KEY` sebagai secret di GitHub repository settings
- jangan commit `src-tauri/.env`
- jalankan `./scripts/ci-inject.sh` dan kemudian `npm run build` serta `npm run tauri build`

File contoh: `.github/workflows/desktop-build.yml`

> GitHub Actions hanya contoh; gunakan platform CI lain jika lebih nyaman.
