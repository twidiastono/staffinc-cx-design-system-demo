# QA / Verification Report — Staffinc CX Design System v1.4.2

- **Tanggal:** 19 Desember 2026 (v1.3.1) · 23 Desember 2026 (v1.4.0, v1.4.1, v1.4.2)
- **Versi:** v1.4.2 (re-verifikasi di atas v1.4.1 — bagian "Re-verification v1.4.2" terbaru)
- **Lingkup:** 10 halaman demo + index, desktop 1440×900 & mobile 390×844
- **Metode:** Playwright (chromium) headless — capture console error, page error, failed
  request, HTTP ≥400 per halaman; screenshot 16 file; pixel sampling (PIL) untuk verifikasi
  warna; functional probe (search/filter/sort/pagination/bulk/dropdown/modal/toast/nav/auth);
  audit referensi asset.
- **Server:** `python3 -m http.server 8090` (port 8090 diverifikasi bebas sebelum dipakai;
  fallback 8091 tersedia via `npm run serve:8091`).
- **Catatan alat:** inspeksi visual langsung (view image) tidak tersedia di sesi ini, sehingga
  verifikasi visual dilakukan via screenshot tersimpan + sampling piksel + computed style.
  Seluruh screenshot disimpan di `screenshots/` untuk review manual.

## Hasil ringkas

| Grup | Lulus |
|---|---|
| Visual QA (1–10) | 10/10 |
| Functional QA (11–18) | 8/8 |
| Documentation QA (19–22) | 4/4 |
| **Total** | **22/22 PASS** |

Probe fungsional: **12/12 passed** (tables 7, nav 2, feedback 2, auth 1) + probe forms
(5 field invalid + 5 pesan error saat submit kosong; dropzone, multi-select, counter ada).

---

## Re-verification v1.4.2 (23 Desember 2026) — geometri header mobile (satu baris)

Lingkup v1.4.2: FIX feedback user "terlalu tinggi & kurang turun" — di ≤991px
`navbar-collapse` memaksa baris kedua (band 95px, breadcrumb menempel atas).
Override single-row + ringkas breadcrumb <768px. Bump 1.4.1 → 1.4.2 (patch).

| Check | Sebelum (v1.4.1) | Sesudah (v1.4.2) | Bukti |
|---|---|---|---|
| tinggi navbar mobile 390px | 95px (2 baris) | **60px (1 baris)** | DOM rect probe `geo2.js` + `screenshots/local-v142-header-mobile.png` |
| posisi toggle/hamburger | cy 68% baris ke-2 | **cy 50%** satu baris dengan breadcrumb | probe `toggleCyRatio` |
| breadcrumb mobile | wrap 2 baris | item aktif saja, 1 baris | probe rect LI |
| desktop (regresi) | 62px, teks 6px, cy 0.55 | tetap ✓ | probe `geo-v142.js` |
| Sweep penuh 11 halaman | 0 issues | 0 issues — `sweep-local.js` | sweep log |

**Kesimpulan v1.4.2: PASS.**

---

## Re-verification v1.4.1 (23 Desember 2026) — navbar menyatu dengan latar page

Lingkup v1.4.1: FIX feedback v1.4.0 — "kotak" yang masih terlihat setelah hamburger
dibuat bare ternyata adalah **kartu navbar putih** (`.staffinc-navbar` background
putih + border + shadow + radius). Patch: navbar jadi **transparent** sehingga
menyatu dengan latar page abu-abu muda `#F4F5F6`; state scroll memakai lapisan
abu semi-transparan (lawan rule `.blur` MD yang `!important`). Bump versi
1.4.0 → 1.4.1 (patch — bugfix, sesuai SemVer §15).

| Check | Sebelum (v1.4.0) | Sesudah (v1.4.1) | Bukti |
|---|---|---|---|
| Background navbar (top of page) | kartu putih `rgb(255,255,255)` + shadow + radius | **transparent** — menyatu dengan page `#F4F5F6` | computed probe `#navbarBlur` + `screenshots/local-v141-header-mobile.png` |
| Background navbar saat scroll | putih `rgba(255,255,255,.9) !important` | **abu semi-transparan** `rgba(244,245,246,.92) !important` | computed probe setelah `scrollY>5` (class `.blur` aktif) |
| Hamburger bare + teks 6px | ✓ (v1.4.0) | tetap ✓ | computed probe (regresi) |
| Sweep penuh 11 halaman | 0 issues | 0 issues — `sweep-local.js` | sweep log |
| Cache-busting | tanpa param | `?v=1.4.1` pada theme.css + layout.js di 12 file HTML (HTTP 200 dgn param) | curl + grep |

**Kesimpulan v1.4.1: PASS.** Demo online diverifikasi ulang setelah push.

---

## Re-verification v1.4.0 (23 Desember 2026) — header & action menu

Lingkup v1.4.0: FIX header (hamburger **bare** tanpa kotak; teks judul/breadcrumb turun
2px), pola komponen baru **Action menu** (tombol footer Staffinc Yellow), bump versi
1.3.1 → 1.4.0 (minor — additif, sesuai aturan SemVer §15 DESIGN-SYSTEM.md).

| Check | Sebelum | Sesudah | Bukti |
|---|---|---|---|
| Background hamburger | kotak putih (wrapper tombol) | transparent, tanpa shadow | computed probe `#iconNavbarSidenav` + `screenshots/local-v140-header-mobile.png` |
| `padding-top` breadcrumb/judul | 4px (`pt-1`) | **6px** (0.375rem, optical drop) | computed probe; root cause: utility `.pt-1 !important` Bootstrap → rule theme diberi `!important` + `pt-1` dilepas dari `staffinc-layout.js` |
| Tombol footer Action menu | gelap | **`rgb(252, 185, 0)`** (#FCB900) | computed probe + `screenshots/local-v140-action-menu.png` |
| Sweep penuh 11 halaman | — | 0 issues (console/pageerror/reqfail/HTTP≥400) — `sweep-local.js` |

**Kesimpulan v1.4.0: PASS.** Demo online diverifikasi ulang setelah push.

---

## Re-verification v1.3.1 (19 Desember 2026) — sidebar active & button contrast

Lingkup v1.3.1: FIX #1 sidebar active color, FIX #2 kontras semua varian tombol,
+ temuan tambahan (alert gradient, badge primary, paginasi disabled). Metode: computed
style probe (rig 24 tombol × state), audit kontras WCAG per halaman, pixel sampling
before/after (PIL), sweep 11 halaman + responsive 4 viewport + probe fungsional ulang.

### 1. FIX #1 — Sidebar active (PASS)

| Properti | Sebelum (v1.3) | Sesudah (v1.3.1) | Bukti |
|---|---|---|---|
| Active background | `#FEF4D6` (kuning-soft) | **`rgb(252,185,0)` = #FCB900** | computed style probe |
| Active text | #212121 | **#212121** (weight 600) ✓ | computed style |
| Active icon | #B8860B | **#212121** | computed style |
| `aria-current` | "page" | "page" ✓ (staffinc-layout.js) | DOM probe |
| Inactive | white bg / #212121 / #8A929D | tetap ✓ | computed style |
| Hover | #F4F5F6 | #F4F5F6 ✓ | hover probe `rgb(244,245,246)` |

Pixel evidence (area sidebar 0–260px, dashboard): piksel kuning `#FCB900` **0 → 6.883 px**;
soft-yellow `#FEF4D6` 10.811 → 3.910 px; piksel gelap (teks+ikon) 1.454 → 1.586 px.
Screenshot: `screenshots/v131-sidebar-active.png` (close-up) vs `v13-01-dashboard.png`.
Konsisten di semua halaman (selector `.staffinc-sidenav.navbar-vertical .navbar-nav
.nav-link.active` + `[aria-current="page"]`, specificity 0,4,0+ — tidak diubah turunannya).

### 2. FIX #2 — Kontras tombol (PASS)

**Root cause:** MD2 core mendeklarasikan langsung per varian — `.btn-primary,
.btn.bg-gradient-primary { color:#fff }` + `:hover` bg pink `#e91e63`, `.btn-secondary
{ --bs-btn-bg:#737373 }` + hover `#737373`, `.btn-light { --bs-btn-bg:#e5e5e5 }`,
`.btn-success { --bs-btn-bg:#4CAF50 }` (Material), `.btn:not([class*=btn-outline-])
{ border:0 }`, `.btn-close { --bs-btn-close-color:#fff }`. Deklarasi langsung ini
mengalahkan remapping variable `--bs-btn-*` → secondary tampil putih-di-putih (ratio 1.00),
primary white-on-yellow (1.74), btn-close tak terlihat (1.10).

**Hasil audit kontras WCAG (probe rig 24 state + sweep halaman):**

| Halaman | Low-contrast sebelum | Sesudah |
|---|---|---|
| components | 26 elemen | **0** |
| tables | (audit v1.3: row-action/page-link oke) | **0** |
| notifications | — | **0** |
| forms | — | **0** |

Rig 24/24 pass (≥3.0; disabled ≥1.8): primary 9.26 (#212121 di #FCB900) · secondary
16.10 · warning 7.50 · light 14.75 · outline 16.10 · link 4.03 (#9A7B00) · icon 9.26.

**State matrix (computed style, semua pass sesuai spesifikasi §6.1 DESIGN-SYSTEM):**

| State | Primary | Secondary | Outline | Catatan |
|---|---|---|---|---|
| Default | #FCB900/#212121 ✓ | #FFFFFF/#212121 + border #E5E7EB ✓ | transparent/#212121 + border #8A929D ✓ | |
| Hover | **#E0A500** ✓ (sebelum pink #e91e63) | **#F4F5F6** ✓ (sebelum #737373) | **#F4F5F6**, opacity 1 ✓ (sebelum transparent + opacity .75) | |
| Pressed (.active) | #CC9900 ✓ | #E9EAEC ✓ | #E9EAEC ✓ | |
| Focus | ring `rgba(252,185,0,.3)` 4px ✓ | ring varian ✓ | — | |
| Disabled | opacity .6, teks rgba(33,33,33,.55) ✓ | opacity .6 ✓ | — | tetap dikenali |

Tombol khusus terverifikasi: **table action** (Add employee #212121 di #FCB900, ratio 9.26;
row-action soft-grey #68717D di #F4F5F6, 4.53), **bulk toggle** (#6B5300 di #FEF4D6, 6.68),
**paginasi** (active #212121, ratio 9.26; **disabled #8A929D, ratio 3.14** — sebelum
#C9CDD3 ratio 1.60), **modal action** (probe modal 12/12), **form submit**, **dropdown**,
**btn-close** (#68717D → hover #212121, ratio pass), **icon button** (.btn-icon 9.26).

Pixel evidence crop `#buttons` (before v13 vs after v131, 1440×3200): 28.730 px berubah —
success #4CAF50→**#198754**, info #1A73E8→**#0D6EFD**, light #e5e5e5→**#F4F5F6**, teks
gelap 2.951→**4.381 px** (+48%), btn-close putih→grey, shadow pink MD2→calm shadow.

### 3. Temuan tambahan (documented, fixed)

| Temuan | Sebelum | Sesudah | Bukti |
|---|---|---|---|
| `.alert-primary` dst. — MD2 gradient vivid (pink/hijau/biru/orange/merah) digambar di atas soft tonal theme | alert-primary tampil **pink** (37.522 px pink; teks #6B5300 di atas pink ratio ≈ 1.48) | `background-image:none` → soft yellow #FEF4D6 (37.182 px; ratio ≈ 6.4) | probe computed + pixel band y2040–2300 |
| `.badge.bg-gradient-primary` | gradient pink MD2 | **gradient kuning brand** #FCB900→#E0A500 + teks #212121 | computed style probe |
| `.badge.bg-gradient-warning` | teks putih di gradient oranye (rendah kontras) | teks #212121 | computed style |
| Paginasi disabled | #C9CDD3 (ratio 1.60) | #8A929D (ratio 3.14) | computed style |

### 4. QA ulang penuh v1.3.1 — PASS

- **Sweep 11 halaman** @1440×900: 0 console error / pageerror / failed request / HTTP ≥400
  (index, dashboard, components, forms, tables, notifications, login, forgot, reset,
  profile, 404). Screenshot `screenshots/v131-*.png`.
- **Responsive:** 1366×768, 768×1024 (+ tables), 390×844 (+ sidebar off-canvas) —
  `v131-r-*.png`; card overflow 0, nav text truncation 0.
- **Fungsional:** probe 12/12 + forms probe ulang (5 invalid + 5 error visible; dropzone,
  multi-select, file input ada) — tidak ada regresi dari v1.3.
- **Interaksi:** modal, toast, search tabel — `v131-14-modal.png`, `v131-15-toast.png`,
  `v131-16-tables-search.png`.
- **Online demo:** diverifikasi setelah push — lihat §Deployment di bawah (v1.3.1).

### 5. Before/after screenshots (mapping)

| Sebelum (v1.3) | Sesudah (v1.3.1) |
|---|---|
| `v13-01-dashboard.png` | `v131-01-dashboard.png` + close-up `v131-sidebar-active.png` |
| `v13-02-components.png` / `v13-11-components-full.png` | `v131-02-components.png` / `v131-11-components-full.png` + close-up `v131-buttons.png`, `v131-badges.png` |
| `v13-r-*.png` (responsive) | `v131-r-*.png` |
| `v13-14/15/16-*.png` (interaksi) | `v131-14/15/16-*.png` |

**Kesimpulan v1.3.1: PASS.** Sidebar active = Staffinc Yellow identitas; seluruh varian
tombol terbaca di semua state; tidak ada regresi fungsional/responsive dari v1.3.

---

## Re-verification v1.3 (19 Desember 2026)

### Perbaikan yang diverifikasi

| Item | Sebelum (v1.2) | Sesudah (v1.3) | Bukti |
|---|---|---|---|
| Sidebar menu text | `rgb(255,255,255)` putih (tak terbaca) | `rgb(33,33,33)` = **#212121** | computed style probe |
| Sidebar inactive icon | #8A929D | #8A929D ✓ | computed style |
| Sidebar active | bg `rgba(199,199,199,.2)`, text putih | bg **#FEF4D6**, text #212121, ikon #B8860B | computed style + 865 px soft-yellow terdeteksi |
| Sidebar hover | `rgba(199,199,199,.2)` | **#F4F5F6** | hover probe `rgb(244,245,246)` |
| Section label | #8A929D | **#68717D** | computed style |
| Main background | Ivory `rgb(255,255,240)` (11.595 px) | **Pale Grey `rgb(244,245,246)`** (11.598 px; ivory 0 px) | pixel sampling before/after |
| Sidebar dark pixels (teks) | 16 px (hampir semua putih) | **149 px** (teks gelap terbaca) | pixel sampling |
| Ukuran font menu | 0.75rem (dicuri core MD2) | 0.875rem sesuai theme | computed style |

**Root cause:** `material-dashboard.css` baris 24912 —
`.navbar-vertical .navbar-nav .nav-link { color:#fff; font-size:.75rem }` specificity
(0,3,0) mengalahkan selector theme lama `.staffinc-sidenav .nav-link` (0,2,0). MD2
mengasumsikan sidenav berwarna. Fix: theme menaikkan specificity menjadi
`.staffinc-sidenav.navbar-vertical .navbar-nav .nav-link` (0,4,0) + varian hover/active,
tanpa global override. File yang diperbaiki: **`assets/css/staffinc-theme.css`**.

### A. Visual QA v1.3 — PASS
- Sidebar text terbaca (#212121); ikon tidak hilang; active punya distinct visual (#FEF4D6 + bold).
- Main background #F4F5F6 terverifikasi piksel; ivory 0 px di area konten (hanya accent:
  login footnote panel, radial dekorasi login).
- White tetap warna surfaces (39.706 px putih — card/sidebar/navbar).
- Yellow #FCB900 tetap (token + presence piksel).
- Typography dark text dipertahankan; tidak ada komponen kehilangan kontras.

### B. Functional QA v1.3 — PASS
- 11 halaman (termasuk index hub baru) dibuka: **zero** console error / pageerror /
  requestfailed / HTTP≥400.
- Probe fungsional diulang: **12/12 passed** (search, filter, sort, pagination, bulk,
  dropdown aksi, nav, breadcrumb, toast, modal, login validation).
- Chart tampil (dashboard), form validation berfungsi (5 invalid + 5 error saat kosong).
- Overflow check: 0 card overflow, 0 nav text truncation.

### C. Responsive QA v1.3 — PASS
| Viewport | Hasil |
|---|---|
| Desktop 1440×900 | OK — semua halaman bersih |
| Laptop 1366×768 | OK — sidenav pinned, konten tidak tertutup (`v13-r-laptop-dashboard.png`) |
| Tablet 768×1024 | OK — sidenav off-canvas (tidak menutupi konten), tabel accessible via `.table-responsive` (`v13-r-tablet-dashboard.png`, `v13-r-tablet-tables.png`) |
| Mobile 390×844 | OK — hamburger + off-canvas sidebar berfungsi (`v13-r-mobile-dashboard.png`, `v13-r-mobile-sidebar.png`) |

### D. Deployment QA — PASS
- **URL online:** <https://twidiastono.github.io/staffinc-cx-design-system-demo/> (GitHub
  Pages, repo `twidiastono/staffinc-cx-design-system-demo`, branch `main`).
- Sweep 11 halaman via URL online: **ALL CLEAN** (zero error, zero broken asset).
- Tidak ada dependency localhost (grep `localhost`/`127.0.0.1` di pages/index/layout: nol).
- Cloudflare Pages (preferensi #1) belum bisa: butuh `CLOUDFLARE_API_TOKEN` / `wrangler login`
  milik pemilik akun — instruksi disiapkan di README §1b.
- Screenshot before/after: `screenshots/01–16*.png` (sebelum, v1.2) vs
  `screenshots/v13-*.png` (sesudah, 20 file termasuk responsive set).

---

## Visual QA

| # | Kriteria | Status | Bukti |
|---|---|---|---|
| 1 | Semua halaman dapat dibuka | PASS | 10 halaman + index semua HTTP 200; zero failed request; screenshot `01`–`10` |
| 2 | Logo tampil dengan benar | PASS | Logo di sidenav (`staffinc-cx.png` → fallback `.webp` via `onerror`) dan kartu login; rasio asli dipertahankan (1200×251 dari 2127×445); tidak ada request gagal |
| 3 | Favicon berfungsi | PASS | `<link rel="icon">` ada di 11/11 file HTML; `assets/img/staffinc-icon.png` termuat tanpa 404 |
| 4 | Staffinc Yellow sesuai #FCB900 | PASS | Token `--staffinc-primary`/`--bs-primary` = `#FCB900`; sampling piksel menemukan 241–319 piksel keluarga kuning di dashboard & components |
| 5 | Background White dan Ivory | PASS | Body bg ivory `rgb(255,255,240)` terverifikasi di konten desktop (11.595 piksel) & mobile; card/navbar/sidebar putih `rgb(255,255,255)` (39.706 piksel) |
| 6 | Grey digunakan sesuai standar | PASS | Token `#8A929D`, `#68717D`, `#F4F5F6`, `#E5E7EB` terdefinisi & dipakai (nav-heading, teks sekunder, border, hover row, dashed target chart) |
| 7 | Black diperbolehkan untuk typography | PASS | Heading `#212121`, body `#333333`; tidak ada CSS global yang memaksa grey |
| 8 | Tidak ada dominasi black | PASS | Permukaan putih/ivory mendominasi; tanpa dark dashboard/gradient berat (gradien core di-flatten oleh theme) |
| 9 | Kontras teks mudah dibaca | PASS | `#212121`/`#333` di atas putih; teks tombol primary gelap di atas kuning; secondary `#68717D` |
| 10 | Layout responsive | PASS | Screenshot mobile 390×844 (`12`, `13`); sidenav off-canvas <1200px + hamburger; probe klik hamburger berhasil membuka sidenav |

## Functional QA

| # | Kriteria | Status | Bukti |
|---|---|---|---|
| 11 | Sidebar dan navbar berfungsi | PASS | 8 nav-link ter-render; klik link navigasi dashboard→tables (probe); breadcrumb ter-render per halaman; hamburger mobile berfungsi |
| 12 | Form dan tabel tampil dengan benar | PASS | Forms: submit kosong → 5 `.is-invalid` + 5 pesan error; dropzone file, multi-select, counter textarea (`#refTextarea`/`#taCount`) ada. Tables: 6 baris first-render dengan avatar inisial + badge status |
| 13 | Tombol dan interaksi utama berfungsi | PASS | Probe: toast buttons, modal trigger, bulk action, login submit, sort, select-all; console bersih di semua halaman |
| 14 | Modal dan notification berfungsi | PASS | Probe: `.modal.show` terbuka; toast muncul (screenshot `15`); `StaffincUI.showToast` helper terverifikasi |
| 15 | Pagination dan filtering berfungsi pada demo | PASS | Probe: search "wulan" → 1 baris; filter status → 2 baris; halaman 2 ≠ halaman 1; sort asc/desc bertukar; select-all → bulk bar; dropdown aksi baris terbuka. Screenshot `16` |
| 16 | Tidak ada broken asset | PASS | Zero `requestfailed` + HTTP ≥400 di 10 halaman; audit semua referensi `assets/...` resolve |
| 17 | Tidak ada error JavaScript yang diketahui | PASS | Setelah perbaikan: zero pageerror/console error. (Dua error awal diperbaiki — lihat §Perbaikan di bawah) |
| 18 | Tidak ada CSS conflict yang terlihat | PASS | Theme dimuat terakhir (override `--bs-*`); screenshot konsisten (radius/shadow/warna seragam); `.text-gradient`/`bg-gradient-*` di-flatten tanpa artefak |

## Documentation QA

| # | Kriteria | Status | Bukti |
|---|---|---|---|
| 19 | README lengkap | PASS | `README.md`: overview, quick start, halaman, struktur folder, konfigurasi data-attributes, asset management, dev server, troubleshooting (8 gejala), browser support, credits |
| 20 | DESIGN-SYSTEM.md lengkap | PASS | 16 seksi: brand identity, palette (9 resmi + derived + status), typography + color policy, CSS variables (tokens + remap `--bs-*`), button/form/table/layout guidelines, dashboard & feedback, responsive, katalog komponen, Bootstrap reference, React/Next mapping, adoption, versioning, a11y |
| 21 | Petunjuk penggunaan untuk project baru tersedia | PASS | `DESIGN-SYSTEM.md` §13 (peta HTML→React/Next.js + cara import CSS) dan §14 (checklist adopsi 7 langkah + kerangka HTML) |
| 22 | Source code dapat dijalankan secara lokal | PASS | Server aktif di port 8090; semua halaman 200; zero dependency; `npm start` / `python3 -m http.server 8090` |

---

## Perbaikan yang ditemukan saat QA (dan diselesaikan)

1. **`pages/dashboard.html` — `Cannot read properties of undefined (reading 'prototype')`**
   Penyebab: `Chart.extension.js` memakai API Chart.js v2 (`Chart.elements.Rectangle`),
   padahal bundle memakai Chart.js **v4.4.5** (kelas tidak ada). Dashboard juga tidak punya
   bar chart → plugin **dihapus** dari halaman & folder plugins.
2. **`pages/components.html` — `Identifier 'sections' has already been declared`**
   Penyebab: `material-dashboard.js` mendeklarasikan `const sections` di scope global;
   skrip inline halaman memakai `var sections` → konflik redeclaration.
   Solusi: rename menjadi `catalogSections`.
3. **Plugin mati ikut dibersihkan:** `bootstrap-notify.js` (butuh jQuery yang tidak dibundel;
   toast memakai Bootstrap 5 via `StaffincUI`) dan `Chart.extension.js` dihapus dari
   `assets/js/plugins/` agar package bersih.

## Catatan / batasan

- v1.1 tidak ditemukan di mesin → dibangun dari source original sesuai spec.
- ViewImage tidak tersedia di sesi ini → verifikasi visual via piksel + screenshot (review
  manual tetap bisa dilakukan lewat folder `screenshots/`).
- Font Awesome CDN (source template) dilepas; ikon distandarkan ke Material Icons Round.
- 5 file Roboto weight di source identik (variable font) → didedup jadi satu `roboto-latin.woff2`.
- Halaman 404 memakai full app layout (bukan auth) — sesuai spec "Error 404" sebagai demo page.

**Kesimpulan: 22/22 acceptance criteria PASS (baseline v1.2) + seluruh item re-verifikasi
v1.3 PASS (visual, functional, responsive 4 viewport, deployment online) pada 19 Desember 2026.**