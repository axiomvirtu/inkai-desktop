# GitHub Releases & Auto-Update Setup

Panduan untuk setup Tauri auto-update dengan GitHub Releases.

## Langkah 1: Update tauri.conf.json dengan Repository Info

Edit `src-tauri/tauri.conf.json` dan ganti `{OWNER}` dan `{REPO}` dengan GitHub username dan nama repository:

```json
"updater": {
  "active": true,
  "endpoints": [
    "https://github.com/USERNAME/REPO-NAME/releases/latest/download/latest.json"
  ],
  "dialog": true,
  "pubkey": ""
}
```

Contoh:
```json
"endpoints": [
  "https://github.com/kimhariyono/inkai-desktop/releases/latest/download/latest.json"
]
```

## Langkah 2: Update Version di Kode

Setiap kali rilis, update:
1. `src-tauri/tauri.conf.json` — field `"version"`
2. Tag git dengan format `v{VERSION}` (contoh: `v0.2.0`)

```bash
# Edit tauri.conf.json: "version": "0.2.0"
git add src-tauri/tauri.conf.json
git commit -m "Bump version to 0.2.0"
git tag v0.2.0
git push origin main v0.2.0
```

## Langkah 3: GitHub Actions akan Auto-Publish

Workflow `.github/workflows/release.yml` akan:
1. Trigger saat push tag `v*`
2. Build desktop app
3. Inject `TAURI_PORTAL_KEY` dari GitHub Secrets
4. Generate `latest.json` metadata
5. Create GitHub Release dengan installer files (MSI + NSIS)

**Pastikan GitHub secret tersedia:**
- Di GitHub repo → Settings → Secrets and variables → Actions
- Tambahkan secret `TAURI_PORTAL_KEY` dengan nilai portal key yang sama dengan Cloudflare

## Langkah 4: User akan Auto-Update

Saat user buka app:
1. App cek update dari `latest.json` di GitHub
2. Jika versi baru tersedia, dialog muncul
3. User klik "Update" → app download & install versi baru

## Catatan Keamanan

- `latest.json` di-download dari GitHub (public, aman)
- Installer files (MSI/NSIS) di-download dari GitHub Releases (public, sudah ada signature)
- Cloudflare Worker tetap validasi `X-Portal-Key` header pada setiap request

Tidak ada secret yang ter-expose di installer atau GitHub Releases.
