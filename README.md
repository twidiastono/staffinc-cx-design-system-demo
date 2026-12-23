# Staffinc CX Design System — Bootstrap Template v1.4.2

Reusable UI Design System untuk seluruh aplikasi internal **Staffinc CX**, dibangun di atas
[Material Dashboard 2 Free (Creative Tim, MIT)](https://www.creative-tim.com/product/material-dashboard)
dengan branding resmi Staffinc CX.

> **ONE BRAND. ONE DESIGN SYSTEM. MULTIPLE APPLICATIONS.**
> Template ini adalah fondasi UI/UX resmi — bukan sekadar demo dashboard. Project baru
> (Workplace Workflow, Merchant Mapping, Employee Lifecycle, Deployment Management, CCTV
> Monitoring, dsb.) cukup mengambil template ini dan mengembangkan fitur bisnis di atasnya.

- **Versi:** 1.4.2
- **Stack:** HTML + Bootstrap 5 + CSS + vanilla JS (tanpa build step, tanpa dependency)
- **License:** MIT (source template Creative Tim) + branding Staffinc CX
- **Online demo:** <https://twidiastono.github.io/staffinc-cx-design-system-demo/> (GitHub Pages)

**Yang baru di v1.4.2 (patch — FIX geometri header mobile):**
- **Navbar satu baris di mobile** (≤991px): `.navbar-collapse` Bootstrap memaksa
  `flex-basis:100%` sehingga ikon+toggle turun ke baris kedua → band navbar dobel
  tinggi (95px) dan breadcrumb menempel di atas ("terlalu tinggi, kurang turun").
  Override: `flex-basis:auto; margin-left:auto` → ikon & hamburger tetap di kanan
  breadcrumb pada baris yang sama. tinggi band 95 → **60px**, konten terpusat
  vertikal (cy ratio 0.50).
- **<768px breadcrumb diringkas** ke item aktif saja (+ separator menggantung
  disembunyikan) agar tidak wrap 2 baris.
- Desktop tetap: band 62px, teks 6px, hamburger bare, navbar transparent.

**Yang baru di v1.4.1 (patch — FIX feedback v1.4.0):**
- **Header/navbar menyatu dengan latar page**: "kotak" yang tersisa ternyata adalah
  **kartu navbar putih** (background putih + border + shadow + radius). Kini
  `.staffinc-navbar` jadi **transparent** — menyatu dengan abu-abu muda page
  (`#F4F5F6`) tanpa border/shadow/radius. Saat scroll, navbar memakai lapisan abu
  semi-transparan `rgba(244,245,246,0.92)` (bukan putih) agar konten yang lewat
  di bawah tetap terbaca.
- Hasil v1.4.0 dipertahankan: hamburger **bare**, teks breadcrumb tetap turun 6px,
  Action menu tombol footer kuning.
- **Cache-busting**: referensi `staffinc-theme.css` & `staffinc-layout.js` dipasangi
  `?v=<versi>` di semua halaman — setiap bump versi otomatis Invalidate cache browser
  (fix kasus "sudah deploy tapi browser masih menampilkan versi lama").

**Yang baru di v1.4.0 (minor — additif; pola komponen baru):**
- **Header/navbar**: hamburger sidebar jadi **bare** (tanpa kotak/wrapper tombol — guard
  CSS `.staffinc-navbar .nav-link`), dan teks judul/breadcrumb **turun sedikit**
  (`padding-top` 0.25rem → 0.375rem, center optik vertikal).
- **Pola komponen baru `Action menu`** (`.staffinc-action-menu`): kartu popover putih —
  title + icon chip gelap, item aksi berikon, divider, dan **tombol footer Staffinc
  Yellow full-width** (bukan gelap). Demo: `pages/components.html` §Feedback.

**Yang baru di v1.3.1 (patch — tanpa rebuild):**
- Sidebar menu **aktif** → background Staffinc Yellow `#FCB900` + teks/ikon `#212121`
  (sebelumnya kuning-soft `#FEF4D6` + ikon `#B8860B`).
- **Kontras seluruh varian tombol** diperbaiki (audit semua halaman): secondary/white
  tidak lagi berisi teks putih, hover primary `#E0A500` (bukan pink MD2), success/info/
  warning/light/dark mengikuti spesifikasi brand, state default/hover/active/focus/disabled
  konsisten, paginasi disabled terbaca, `.btn-close` grey.
- Token baru `--staffinc-primary-hover: #E0A500`; gradient pink MD2 pada **alert** dan
  badge primary dimatikan/diganti gradient kuning brand.
- Detail lengkap: `DESIGN-SYSTEM.md` §2.2, §5.2, §6, §15 + `QA-REPORT.md`.

---

## 1. Quick Start

Tidak ada instalasi dependency. Yang dibutuhkan hanya **static file server**.

```bash
# Masuk ke folder project
cd staffinc-cx-design-system

# Cara utama: skrip server (lihat §6 — launchd + health check)
./start-demo.sh          # lalu buka http://localhost:8090

# Alternatif manual (tanpa skrip):
python3 serve-demo.py 8090 .     # server + cache policy (no-cache HTML, asset berversi 7 hari)
npm start                # sama dengan python3 serve-demo.py 8090 .
npm run serve:8091       # fallback ke 8091
```

Lalu buka: **http://localhost:8090** — `index.html` adalah **demo navigation hub** dengan
kartu tautan ke semua halaman demo (Dashboard, Components, Forms, Tables, Notifications,
Login, Profile, 404).

> Kebijakan port: **8090** adalah target utama (8080 dipakai project lain). Jika 8090
> sedang digunakan, jalankan di **8091** tanpa menghentikan proses yang berjalan.
> Port yang dipakai selalu dilaporkan saat menjalankan server.

---

## 1b. Online Demo (GitHub Pages)

Demo publik dapat dicoba lewat browser tanpa menjalankan server lokal:

| Item | Nilai |
|---|---|
| URL | <https://twidiastono.github.io/staffinc-cx-design-system-demo/> |
| Hosting | GitHub Pages (free tier, static) |
| Repository | `github.com/twidiastono/staffinc-cx-design-system-demo` (public) |
| Branch / path | `main`, root `/` (legacy Pages build) |

**Cara memperbarui demo:**

```bash
cd staffinc-cx-design-system
git add -A && git commit -m "update: <deskripsi>"
git push origin main
# GitHub Pages build ulang otomatis (~30-60 detik), lalu cek URL di atas
```

**Alternatif Cloudflare Pages (preferensi #1, butuh autentikasi pemilik akun):**

```bash
npx wrangler login                                        # sekali, via browser
npx wrangler pages project create staffinc-cx-design-system-demo
npx wrangler pages deploy . --project-name=staffinc-cx-design-system-demo
```

Tanpa `CLOUDFLARE_API_TOKEN` / `wrangler login`, Cloudflare Pages belum bisa dipakai —
itu sebabnya demo dipublikasikan via GitHub Pages (preferensi #2).

---

## 2. Halaman yang Tersedia

| # | Halaman | Path | Isi utama |
|---|---------|------|-----------|
| 1 | Dashboard | `pages/dashboard.html` | KPI cards (CountUp), Chart.js line & doughnut, activity timeline, recent activities, team summary |
| 2 | Components | `pages/components.html` | **Katalog utama** — warna, tipografi, tombol, badge, alert, progress, card, form, tabel, feedback, ikon, navigasi |
| 3 | Forms | `pages/forms.html` | Semua tipe input, multi-select, date, file dropzone, toggle, validasi |
| 4 | Tables | `pages/tables.html` | Data table lengkap: search, filter, sort, pagination, bulk select, export CSV |
| 5 | Notifications | `pages/notifications.html` | Toast, alert, modal, confirm dialog, loading state, skeleton, empty/error/success |
| 6 | Authentication | `pages/login.html`, `forgot-password.html`, `reset-password.html` | Login, lupa password, reset password (+ strength meter) |
| 7 | Profile | `pages/profile.html` | Profile header, form info, activity, security toggles, danger zone |
| 8 | Error 404 | `pages/404.html` | Halaman error dengan ilustrasi |

Demo credentials (halaman login): `admin@staffinc.co.id` / `demo123`.

---

## 3. Folder Structure

```text
staffinc-cx-design-system/
│
├── assets/
│   ├── css/
│   │   ├── material-dashboard.css      # Core CSS (source, tidak diubah)
│   │   ├── nucleo-icons.css            # Nucleo icon fonts (source)
│   │   ├── nucleo-svg.css              # Nucleo SVG helpers (source)
│   │   └── staffinc-theme.css          # ★ THEME UTAMA — semua branding & komponen Staffinc
│   │
│   ├── js/
│   │   ├── core/
│   │   │   └── bootstrap.bundle.min.js # Bootstrap 5 (source)
│   │   ├── material-dashboard.js       # Logic template (source; bind id di load time)
│   │   ├── staffinc-layout.js          # ★ Shared layout: sidenav/navbar/footer/toast
│   │   └── plugins/
│   │       ├── chartjs.min.js          # Chart.js v4.4.5
│   │       ├── countup.min.js          # CountUp v2 (animasi angka KPI)
│   │       └── perfect-scrollbar.min.js
│   │
│   ├── img/
│   │   ├── staffinc-cx.png             # Logo (1200×251, rasio asli dipertahankan)
│   │   ├── staffinc-cx.webp            # Logo WebP q92 (fallback ringan)
│   │   ├── staffinc-icon.png           # Favicon 32×32
│   │   └── error-404.png               # Ilustrasi 404 (source)
│   │
│   └── fonts/
│       ├── roboto-latin.woff2          # Roboto variable (lokal, semua weight)
│       ├── material-icons-round.woff2  # Material Icons Round (lokal)
│       └── nucleo*                     # Nucleo icon fonts (source)
│
├── pages/                              # 10 halaman demo (lihat tabel di atas)
├── index.html                          # ★ Demo navigation hub → tautan 8 halaman demo
├── screenshots/                        # 16 screenshot hasil QA (desktop + mobile)
├── QA-REPORT.md                        # Laporan 22 acceptance criteria
├── DESIGN-SYSTEM.md                    # ★ Dokumentasi design system lengkap
├── README.md                           # File ini
└── package.json                        # Skrip serve; zero dependencies
```

**Aturan layer CSS (urutan muat wajib):**

1. `material-dashboard.css` → 2. `nucleo-icons.css` / `nucleo-svg.css` → 3. `staffinc-theme.css`

Theme selalu dimuat **terakhir** agar override token (`--bs-*`, warna, radius, shadow) menang
tanpa `!important` yang berlebihan.

**Aturan urutan script di tiap halaman (jika ada `<script>` di bawah body):**

1. `core/bootstrap.bundle.min.js`
2. `staffinc-layout.js` ← inject sidenav/navbar/footer **sebelum** MD script
3. `material-dashboard.js` ← bind elemen layout by id saat load
4. plugin halaman (chartjs, countup, …)

---

## 4. Konfigurasi Halaman (data attributes)

Shared layout dikonfigurasi lewat atribut `<body>` — tidak ada duplikasi markup di tiap halaman:

```html
<body data-staffinc-page="tables"
      data-staffinc-breadcrumb='["Data Management","Employee Tables"]'
      data-staffinc-layout="app">   <!-- "auth" untuk halaman tanpa sidenav/navbar -->
```

| Attribute | Fungsi |
|---|---|
| `data-staffinc-page` | ID menu aktif (`dashboard`, `components`, `forms`, `tables`, `notifications`, `profile`, `login`, `404`) |
| `data-staffinc-breadcrumb` | JSON array breadcrumb, contoh `["Home","Forms"]` |
| `data-staffinc-layout` | `app` (default, full chrome) atau `auth` (halaman login tanpa sidebar/navbar) |

---

## 5. Asset Management

- **Semua asset lokal** — tidak ada CDN untuk komponen inti (Google Fonts & Font Awesome dari
  source template sudah dilokalkan/dihapus).
- **Logo**: `staffinc-cx.png` dipakai default; `staffinc-cx.webp` otomatis dipakai jika PNG
  gagal load (fallback `onerror` di `staffinc-layout.js` dan halaman auth). Rasio logo asli
  (2127×445 ≈ 4.78:1) dipertahankan — jangan stretch.
- **Favicon**: `assets/img/staffinc-icon.png` di-`<link rel="icon">` di semua halaman.
- **Font**: Roboto variable + Material Icons Round dilokalisasi di `assets/fonts/`.
  Ikon standar = **Material Icons Round** (`<i class="material-icons-round">name</i>`);
  Nucleo tetap tersedia untuk kompatibilitas.
- **Mengganti logo**: timpa `assets/img/staffinc-cx.png` (pertahankan rasio), atau ubah path
  `BRAND.logo` di `assets/js/staffinc-layout.js`.
- **Mengubah menu sidebar / user**: edit `NAV_GROUPS` dan `USER` di `assets/js/staffinc-layout.js`.

---

## 6. Development Server

Empat skrip siap pakai (tanpa dependency — macOS `launchd` + Python stdlib):

```bash
./start-demo.sh    # jalankan server; cek dulu apakah sudah jalan (tanpa duplikat)
./stop-demo.sh     # hentikan HANYA server milik project ini
./status-demo.sh   # status: mode, PID, port, URL, HTTP response, lokasi log
./restart-demo.sh  # stop → start → status
```

Server = `serve-demo.py` (subclass `http.server` + **cache policy**):
- HTML → `Cache-Control: no-cache` → browser selalu revalidate (304), sehingga
  navigasi antar menu tidak pernah menyajikan halaman basi dari cache (fix kasus
  "dashboard berubah, menu lain belum").
- Asset berversi (`?v=x.y.z`) → `max-age=604800` (7 hari); URL berubah tiap bump
  versi → cache busting otomatis.
- Asset vendor/gambar tanpa versi → revalidate murah via 304.

Perilaku `start-demo.sh`:
- **Port 8090** target utama; bila dipakai proses lain → dilaporkan + otomatis **8091**
  (pemilik port tidak dimatikan). Kedua port dipakai asing → error.
- Document root = folder project (`--directory`), `index.html` reachable di `/`.
- Bind ke `127.0.0.1`; state di `.local/` (`server.pid`, `server.port`, `server.mode`,
  `server.log`) — dikecualikan dari ZIP & GitHub Pages.

Persistensi (macOS):
- Skrip menulis LaunchAgent `com.staffinc.cx-demo` ke `~/Library/LaunchAgents/`
  (`RunAtLoad` + `KeepAlive`) → server **auto-start saat login** dan **pulih otomatis**
  bila proses mati.
- Bila `launchctl bootstrap` tidak tersedia di konteks berjalan (mis. sandbox/izin),
  fallback `nohup + setsid` (tetap independen dari terminal); LaunchAgent mengambil
  alih di login berikutnya. `status-demo.sh` menampilkan mode aktif.

Tidak ada watcher/build — perubahan file langsung terlihat dengan refresh browser.

---

## 7. Troubleshooting

| Gejala | Penyebab & solusi |
|---|---|
| Sidebar/navbar kosong | `staffinc-layout.js` harus dimuat **sebelum** `material-dashboard.js`. Cek urutan script. |
| Sidebar tidak bisa ditutup/buka di mobile | Pastikan `material-dashboard.js` tetap ter-load (ia bind `#iconNavbarSidenav`, `#sidenav-main` saat parse). |
| Warna masih pink/orange (warna default template) | `staffinc-theme.css` tidak ter-link, atau posisinya sebelum `material-dashboard.css`. |
| Ikon kotak/teks muncul | Font Material Icons Round tidak ter-load — cek path `assets/fonts/material-icons-round.woff2`. |
| Scroll utama tidak jalan, konten terpotong | `material-dashboard.js` menginisialisasi PerfectScrollbar pada `.main-content` — normal; scroll terjadi di dalam main content. |
| Chart kosong | Chart.js hanya dibutuhkan di dashboard (`chartjs.min.js`). Pastikan bukan 404. |
| Port 8090 dipakai proses lain | `./start-demo.sh` otomatis melaporkan konflik dan pindah ke 8091 (proses lain tidak dimatikan). |
| Toast tidak muncul | Gunakan `StaffincUI.showToast({...})` dari `staffinc-layout.js` (Bootstrap 5 toast; plugin notify bawaan template sudah dilepas karena butuh jQuery). |

---

## 8. Browser Support

Chrome/Edge/Safari/Firefox modern (last 2 versions). Mobile-first responsive:
sidenav menjadi off-canvas di bawah **1200px** (perilaku template MD2), hamburger di navbar.

---

## 9. Credits & License

- Dibangun di atas **Material Dashboard 2 Free v3.0.0** — Creative Tim (MIT License).
- Branding, theme, layout system, dan dokumentasi: **Staffinc CX**.
- Chart.js v4.4.5 (MIT), CountUp.js v2 (MIT), PerfectScrollbar (MIT), Bootstrap 5 (MIT).