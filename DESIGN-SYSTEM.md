# DESIGN-SYSTEM.md — Staffinc CX Design System v1.4.2

Dokumen ini adalah standar desain resmi untuk seluruh aplikasi internal Staffinc CX.
Ditulis agar developer baru dapat menggunakan template **tanpa harus bertanya kembali**.

> **ONE BRAND. ONE DESIGN SYSTEM. MULTIPLE APPLICATIONS.**

Isi dokumen:

1. [Brand Identity](#1-brand-identity)
2. [Color Palette](#2-color-palette)
3. [Typography](#3-typography)
4. [CSS Variables](#4-css-variables)
5. [Layout Guidelines](#5-layout-guidelines)
6. [Button Guidelines](#6-button-guidelines)
7. [Form Guidelines](#7-form-guidelines)
8. [Table Guidelines](#8-table-guidelines)
9. [Dashboard & Feedback Components](#9-dashboard--feedback-components)
10. [Responsive Guidelines](#10-responsive-guidelines)
11. [Component Usage (katalog cepat)](#11-component-usage)
12. [Bootstrap Component Reference](#12-bootstrap-component-reference)
13. [Integrasi Next.js / React](#13-integrasi-nextjs--react)
14. [Cara Mengadopsi ke Project Baru](#14-cara-mengadopsi-ke-project-baru)
15. [Versioning & Maintenance](#15-versioning--maintenance)
16. [Accessibility](#16-accessibility)

---

## 1. Brand Identity

**Staffinc CX** adalah payung seluruh aplikasi internal Staffinc. Design system ini menjamin
setiap aplikasi memiliki identitas visual yang konsisten namun tetap fleksibel mengikuti
kebutuhan masing-masing project.

Karakter desain:

- **Modern corporate dashboard** — enterprise, bukan marketing page.
- **Clean & minimalis** — usability di atas dekorasi; shadow minimal, gradient hampir nol.
- **White sebagai permukaan utama** — card, sidebar; **navbar menyatu dengan latar page**
  (transparent — v1.4.1); **Pale Grey (#F4F5F6) sebagai
  background aplikasi**; **Ivory hanya accent**; yellow hanya sebagai **accent**, bukan warna halaman.
- **Soft grey sebagai netral** — ikon, secondary text, elemen non-aktif.
- **Dark text untuk keterbacaan** — hitam/abu gelap boleh dan disukai untuk heading & body.

Yang **dilarang** (hasil keputusan desain v1.2):

- Dark dashboard / black background / charcoal dominan.
- Halaman seluruhnya berwarna kuning.
- Gradient berlebihan dan shadow tebal ala Material klasik.
- Semua teks dipaksa grey (keterbacaan kalah).
- Bentuk logo digambar ulang/distorsi.

Aplikasi contoh pengguna design system ini:
Workplace Workflow · Merchant Mapping · Employee Lifecycle Management ·
Deployment Management · CCTV Monitoring · aplikasi internal lainnya.

---

## 2. Color Palette

### 2.1 Palette resmi (9 warna)

| Token | HEX | Penggunaan |
|---|---|---|
| `--staffinc-primary` | `#FCB900` | Primary button, active menu, highlight, chart utama |
| `--staffinc-background` | `#F4F5F6` | **Main application background (Pale Grey)** — v1.3 |
| `--staffinc-surface` | `#FFFFFF` | Card, sidebar (sama dengan `--staffinc-white`); **bukan navbar sejak v1.4.1** — navbar transparent menyatu dengan latar |
| `--staffinc-white` | `#FFFFFF` | Card, sidebar; **navbar** transparent sejak v1.4.1 (menyatu dengan Pale Grey) |
| `--staffinc-ivory` | `#FFFFF0` | **Accent only** — highlight panel, badge, soft info (bukan background utama) |
| `--staffinc-grey` | `#8A929D` | Neutral elements (ikon non-aktif, dashed line) |
| `--staffinc-grey-text` | `#68717D` | Secondary text & icon, sidebar section label |
| `--staffinc-pale-grey` | `#F4F5F6` | Background sekunder, hover row & hover menu |
| `--staffinc-border` | `#E5E7EB` | Border & separator |
| `--staffinc-text` | `#212121` | Heading, teks utama, **sidebar menu text** |
| `--staffinc-text-secondary` | `#333333` | Teks pendukung |

### 2.2 Token turunan (derived — hasil keputusan desain, dipakai konsisten)

| Token | HEX | Fungsi |
|---|---|---|
| `--staffinc-primary-hover` | `#E0A500` | **Hover state tombol primary (v1.3.1 — nama kanonik)** |
| `--staffinc-primary-dark` | `#E0A500` | Alias `primary-hover` (dipertahankan untuk kompatibilitas v1.2) |
| `--staffinc-primary-deep` | `#B8860B` | Emas yang *readable* untuk teks/ikon di atas latar terang (mis. link/badge aksen) |
| `--staffinc-primary-soft` | `#FEF4D6` | Permukaan kuning lembut (soft chip/badge, alert-primary, bulk action bar) |

Aturan: `#FCB900` terlalu terang untuk dibaca sebagai teks di atas putih → pakai
`--staffinc-primary-deep` untuk teks/ikon aksen; `#FCB900` untuk fill tombol & highlight.

### 2.3 Status colors (semantik)

| Status | Main | Soft bg | Text |
|---|---|---|---|
| Success | `#43A047` | `#E8F5E9` | `#1B5E20` |
| Info | `#1E88E5` | `#E3F2FD` | `#0D47A1` |
| Warning | `#FB8C00` | `#FFF3E0` | `#E65100` |
| Danger | `#E53935` | `#FFEBEE` | `#B71C1C` |

Pola pemakaian: badge/alert = *soft background* + *status text* (bukan warna solid besar),
kecuali tombol aksi.

### 2.4 Alokasi warna per elemen (UI Element Color Policy)

| Elemen | Warna |
|---|---|
| Sidebar | White (border grey tipis) |
| **Sidebar menu text** | **#212121** (v1.3 standard) |
| **Sidebar inactive icon** | **#8A929D** |
| **Sidebar active text / icon** | **#212121 / #212121** (v1.3.1 — sebelumnya `#212121`/`#B8860B`) |
| **Sidebar hover background** | **#F4F5F6** |
| **Sidebar active background** | **#FCB900** (v1.3.1 — Staffinc Yellow identity; sebelumnya `#FEF4D6`) |
| **Sidebar section label / divider** | **#68717D** / **#E5E7EB** |
| Navbar | **Transparent / menyatu dengan Pale Grey** (v1.4.1 — sebelumnya white card); scroll state `rgba(244,245,246,.92)` |
| **Main application background** | **Pale Grey `#F4F5F6`** (v1.3 — sebelumnya Ivory) |
| Card | White |
| Button primary | Yellow `#FCB900` + teks `#212121` (hover `#E0A500`) |
| Button secondary | White + teks `#212121` + border `#E5E7EB` (hover `#F4F5F6`) |
| Border | `#E5E7EB` |
| Ikon | Soft Grey `#8A929D` (default) / `#212121` (ikon sidebar aktif, v1.3.1) |
| Active navigation | **Yellow `#FCB900` bg + teks `#212121`** (v1.3.1) |
| Disabled | Grey (`#8A929D` link paginasi; tombol `opacity .6`) |
| **Ivory `#FFFFF0`** | **Accent only** — highlight informasi, soft accent background, badge, small information panel |

---

## 3. Typography

### 3.1 Font

- **Text:** Roboto (variable font, dilokalisasi di `assets/fonts/roboto-latin.woff2`).
  Weight 300–700 didefinisikan via 5 `@font-face` yang semuanya merujuk satu file variable.
- **Icon:** Material Icons Round (variable, `assets/fonts/material-icons-round.woff2`) —
  dipakai lewat `<i class="material-icons-round">nama_ikon</i>`.
  Nucleo (source template) tetap tersedia untuk kompatibilitas lama.
- **Stack fallback:** `Roboto, -apple-system, "Segoe UI", Arial, sans-serif`.

### 3.2 Typography color policy (PENTING)

1. Heading & page title: `#212121` (`--staffinc-text`).
2. Body text: `#212121` atau `#333333` (`--staffinc-text-secondary`).
3. Table text, form label, input text, navigation text: **boleh gelap**.
4. Prioritas: keterbacaan & kontras.
5. Secondary information (caption, meta, hint): `#68717D` (`--staffinc-grey-text`).
6. Jangan memaksa semua teks jadi grey.
7. Tidak ada CSS global yang "membunuh" warna hitam.

### 3.3 Hierarki (pola yang dipakai di halaman demo)

| Unsur | Kelas / pola | Berat | Ukuran |
|---|---|---|---|
| Page title | `.staffinc-page-head h3/h4` | 600 | 1.25–1.5rem, `#212121` |
| Section heading | `h5`–`h6` / `.card-header` | 600 | 0.95–1.1rem |
| Body | default | 400 | 1rem, `#333` |
| Secondary | `.text-muted` / `.staffinc-page-head p` | 400 | 0.875rem, `#68717D` |
| Table header | uppercase, letter-spacing | 600 | 0.72rem, `#68717D` |
| KPI value | `.kpi-value` | 700 | 1.75rem, `#212121` |

---

## 4. CSS Variables

Semua token terpusat di `assets/css/staffinc-theme.css` bagian `:root`.

### 4.1 Token Staffinc

```css
:root {
  /* Palette resmi */
  --staffinc-primary: #FCB900;
  --staffinc-primary-hover: #E0A500;  /* v1.3.1 — hover state tombol primary */
  --staffinc-primary-dark: #E0A500;   /* alias primary-hover (kompatibilitas v1.2) */
  --staffinc-primary-deep: #B8860B;
  --staffinc-primary-soft: #FEF4D6;
  --staffinc-white: #FFFFFF;
  --staffinc-ivory: #FFFFF0;

  /* v1.3 background & surface policy */
  --staffinc-background: #F4F5F6;   /* Main application background */
  --staffinc-surface: #FFFFFF;      /* Cards, sidebar, navbar */
  --staffinc-grey: #8A929D;
  --staffinc-grey-text: #68717D;
  --staffinc-pale-grey: #F4F5F6;
  --staffinc-border: #E5E7EB;
  --staffinc-text: #212121;
  --staffinc-text-secondary: #333333;

  /* Status */
  --staffinc-success / -soft / -text;   /* #43A047 / #E8F5E9 / #1B5E20 */
  --staffinc-info    / -soft / -text;   /* #1E88E5 / #E3F2FD / #0D47A1 */
  --staffinc-warning / -soft / -text;   /* #FB8C00 / #FFF3E0 / #E65100 */
  --staffinc-danger  / -soft / -text;   /* #E53935 / #FFEBEE / #B71C1C */

  /* Geometry & elevation */
  --staffinc-radius-lg: 0.75rem;   /* card, panel, navbar */
  --staffinc-radius-md: 0.5rem;    /* input, button, nav link */
  --staffinc-radius-sm: 0.375rem;  /* badge, chip kecil */
  --staffinc-shadow-card: 0 1px 2px rgba(33,33,33,.05), 0 1px 3px rgba(33,33,33,.08);
  --staffinc-shadow-hover: 0 2px 4px rgba(33,33,33,.06), 0 4px 8px rgba(33,33,33,.08);
  --staffinc-shadow-dropdown: 0 8px 24px rgba(33,33,33,.12);
  --staffinc-sidebar-width: 15.5rem;

  /* Motion */
  --staffinc-transition: 0.2s ease;
}
```

### 4.2 Remapping Bootstrap 5

Theme tidak meng-copy Bootstrap — ia **menyetel ulang variable `--bs-*`** agar seluruh
komponen Bootstrap/MD2 otomatis ikut branding:

| Bootstrap variable | Nilai Staffinc |
|---|---|
| `--bs-primary` | `#FCB900` |
| `--bs-secondary` | `#68717D` |
| `--bs-body-bg` | `#F4F5F6` (pale grey — v1.3) |
| `--bs-body-color` | `#333333` |
| `--bs-border-color` | `#E5E7EB` |
| `--bs-link-color` | `#9A7B00` (emas gelap, kontras di atas putih) |
| `--bs-font-sans-serif` | Roboto stack |
| `--bs-card-border-*`, `--bs-card-cap-*` | radius & border card → token Staffinc |
| `--bs-btn-*` (primary) | bg `#FCB900`, teks `#212121`, hover `#E0A500` |
| `--bs-btn-*` (semua varian) | **v1.3.1:** remapping variable saja TIDAK cukup — MD2 core mendeklarasikan `color`/`background`/`background-image` **langsung** per varian (gradient section). Theme karena itu mendeklarasikan ulang color/border/state per varian dengan specificity setara (dimuat setelah core → menang). Lihat §6. |

**Aturan emas:** jika butuh warna baru, tambahkan token `--staffinc-*` di `:root` lalu pakai
variable-nya. Hindari hardcoded hex di komponen — itu sumber inkonsistensi.

---

## 5. Layout Guidelines

### 5.1 Struktur layout (di-inject `staffinc-layout.js`)

```text
body.g-sidenav-show
├── nav#sidenav-main.staffinc-sidenav   (sidebar, lebar 15.5rem)
│   ├── .staffinc-sidenav-brand  → logo staffinc-cx.png/.webp
│   ├── .nav-item × N            → menu (NAV_GROUPS)
│   └── .staffinc-sidenav-footer → user block (avatar inisial AU)
└── main.main-content
    ├── nav.navbar-main.staffinc-navbar → hamburger + breadcrumb + search + notifikasi + user dropdown
    ├── .container-fluid.py-3            → konten halaman
    └── footer                           → © 2026 Staffinc CX — Design System v1.4.2
```

- Konfigurasi: `NAV_GROUPS` (menu) dan `USER` (footer sidebar) di `staffinc-layout.js`.
- Halaman auth memakai `data-staffinc-layout="auth"` → tanpa sidenav/navbar/footer.

### 5.2 Sidebar

- Latar **white**, border kanan `--staffinc-border`, tanpa shadow berat.
- Menu section dipisahkan label `.nav-heading` (uppercase kecil, grey).
- Link non-aktif: ikon `#8A929D`, teks gelap.
- Link **aktif**: bg `--staffinc-primary` (`#FCB900`), teks **dan** ikon `#212121`, font-weight 600 (v1.3.1).
- Hover: bg `--staffinc-pale-grey`.
- Footer sidebar: kartu user (avatar inisial kuning-soft + nama + role).

**Sidebar typography standard (v1.3.1):**

| State | Text | Icon | Background |
|---|---|---|---|
| Inactive | `#212121` (weight 500, 0.875rem) | `#8A929D` | transparent |
| Hover | `#212121` | `#68717D` | `#F4F5F6` |
| **Active** | **`#212121` (weight 600)** | **`#212121`** | **`#FCB900`** (v1.3.1 — sebelumnya `#FEF4D6`/`#B8860B`) |
| Section label | `#68717D` (uppercase, 0.6875rem) | — | — |
| Divider | — | — | `#E5E7EB` |

Selector yang berlaku: `.staffinc-sidenav.navbar-vertical .navbar-nav .nav-link.active`
dan `[aria-current="page"]` (di-set `staffinc-layout.js`) — specificity 0,4,0+ agar
mengalahkan aturan core `.navbar-vertical .navbar-nav .nav-link` (0,3,0).

> **Root cause white-text (diperbaiki v1.3):** core MD2 memiliki
> `.navbar-vertical .navbar-nav .nav-link { color:#fff; font-size:.75rem }` (specificity
> 0,3,0) yang mengasumsikan sidenav berwarna. Di sidenav putih Staffinc, aturan itu
> menang atas selector theme lama (0,2,0) → teks putih di atas putih. Solusi: theme
> menaikkan specificity selector sidebar menjadi `.staffinc-sidenav.navbar-vertical
> .navbar-nav .nav-link` (0,4,0+) tanpa global override. **Jangan turunkan specificity
> selector sidebar ini di maintenance berikutnya.**

### 5.3 Navbar

- **v1.4.1 — menyatu dengan latar page**: `.staffinc-navbar` transparent (tanpa border,
  shadow, radius) sehingga header satu permukaan dengan Pale Grey `#F4F5F6`. Tanpa
  kartu putih. Saat scroll (`scrollY > 5`, class `.blur` dari MD), navbar memakai
  lapisan abu semi-transparan `rgba(244,245,246,.92) !important` (lawan `.blur` MD
  yang putih `!important`) + backdrop blur, tanpa shadow.
- v1.4.0 dipertahankan: hamburger **bare** (tanpa wrapper tombol), breadcrumb
  `padding-top` 6px (optical drop).
- Breadcrumb di kiri; search pill; dropdown notifikasi (dot kuning `#FCB900` untuk unread);
  dropdown user (avatar inisial).
- Hamburger `#iconNavbarSidenav` muncul di bawah 1200px.
- **v1.4.2 — mobile satu baris**: ≤991px `.navbar-collapse` di-override
  `flex-basis:auto; margin-left:auto` (ikon+hamburger di kanan breadcrumb, baris
  sama; band 60px). <768px breadcrumb hanya item aktif.

### 5.4 Spacing & radius

- Padding konten: `py-3 px-3 px-md-4` (Bootstrap spacing).
- Gap antar card: `mb-4` / g-classes.
- Radius konsisten: card `--staffinc-radius-lg`, kontrol `--staffinc-radius-md`,
  badge `--staffinc-radius-sm`. **Jangan** mencampur radius arbitrer.

---

## 6. Button Guidelines

### 6.1 Spesifikasi varian (v1.3.1 — sumber kebenaran warna tombol)

| Varian | Default | Hover | Active (pressed) | Teks |
|---|---|---|---|---|
| **A. `.btn-primary`** | bg `#FCB900`, border `#FCB900` | bg `#E0A500` (`--staffinc-primary-hover`) | bg `#CC9900` | `#212121` |
| **B. `.btn-secondary`** | bg `#FFFFFF`, border `#E5E7EB` | bg `#F4F5F6`, border `#D4D8DD` | bg `#E9EAEC` | `#212121` (**bukan putih**) |
| **C. `.btn-outline-*`** | transparent, border `#8A929D` | bg `#F4F5F6` (opacity 1) | bg `#E9EAEC` | `#212121` |
| **D. `.btn-success`** | bg `#198754` | bg `#157347` | bg `#136A40` | `#FFFFFF` |
| **E. `.btn-info`** | bg `#0D6EFD` | bg `#0B5ED7` | bg `#0A58CA` | `#FFFFFF` |
| **F. `.btn-warning`** | bg `#F59E0B` | bg `#DD8E09` | bg `#C98008` | `#212121` |
| **G. `.btn-danger`** | bg `#DC3545` | bg `#BB2D3B` | bg `#B02A37` | `#FFFFFF` |
| **H. `.btn-dark`** | bg `#333333` | bg `#2B2B2B` | bg `#262626` | `#FFFFFF` |
| **I. `.btn-light`** | bg `#F4F5F6`, border `#E5E7EB` | bg `#E9EAEC` | bg `#DDDFE2` | `#212121` |
| `.btn-link` | teks `#9A7B00` | `#6F5900` | — | emas gelap (kontras di atas putih) |
| `.btn-soft-*` | soft bg + status text (tonal) | sedikit lebih gelap | — | status text |

### 6.2 State consistency (semua varian)

- **Default/hover/active/focus/disabled** didefinisikan per varian di §6.1; disabled =
  warna varian dipertahankan + `opacity .6` + teks `rgba(33,33,33,.45–.55)`.
- **Tombol putih tidak boleh berisi teks putih** — secondary/warning/light pakai `#212121`.
- **Focus** → ring `box-shadow 0 0 0 .25rem rgba(252,185,0,.3)` (primary) / ring Bootstrap
  varian lain; `:focus-visible` konsisten.
- **Ikon** di dalam tombol mengikuti `color` tombol (currentColor); `.btn-close` →
  `#68717D` (hover `#212121`), bukan putih core.
- Paginasi: link aktif `#212121` di atas `#FCB900`; disabled `#8A929D` (ratio ≥ 3).
- Ukuran & jarak mengikuti Bootstrap (`.btn-sm` di dalam tabel, `.btn-lg` untuk CTA);
  `.btn-icon` kotak 2.375rem.

### 6.3 Root cause putih-di-putih (diperbaiki v1.3.1)

MD2 core (gradient section) mendeklarasikan **langsung** `.btn-primary, .btn.bg-gradient-primary
{ color:#fff }` dan varian `:hover/:focus/:active`-nya, plus `.btn:not([class*=btn-outline-])
{ border:0 }` yang mencabut border, plus `.btn-secondary { --bs-btn-bg:#737373 }` dan
`.btn-light { --bs-btn-bg:#e5e5e5 }`, `.btn-success { --bs-btn-bg:#4CAF50 }` (Material).
Deklarasi langsung mengalahkan remapping variable `--bs-btn-*` → theme **mendeklarasikan
ulang** color/border/state per varian di `staffinc-theme.css` §9 (dimuat setelah core →
specificity setara menang). **Jangan andalkan variable saja untuk tombol — selalu cek
computed style di browser.**

### 6.4 Pemakaian

| Kelas | Pemakaian |
|---|---|
| `.btn.btn-primary` | Aksi utama 1 per area (Save, Submit, Export) |
| `.btn.btn-secondary` | Aksi sekunder (Cancel, Clear) |
| `.btn-soft-primary` / `-success` / `-danger` / `-info` / `-grey` | Aksi sekunder berwarna tanpa dominasi |
| `.btn-outline-primary` dll. | Alternatif ringan |
| `.btn-sm` / `.btn-lg` | Ukuran — dalam tabel pakai `btn-sm` |
| `.btn-icon` | Kotak ikon saja — toolbar, aksi baris |

Aturan:

1. Satu tombol primary per section; sisanya secondary/soft.
2. Teks tombol primary selalu gelap (`#212121`) — putih kurang kontras di atas kuning.
3. Hover primary → `--staffinc-primary-hover` (`#E0A500`); fokus → ring kuning.
4. Loading state: tombol + spinner (lihat halaman Notifications).
5. Shadow tombol minimal (`0 1px 2px rgba(33,33,33,.10)`) — elevation dari shadow card saja.

---

## 7. Form Guidelines

- **Label:** selalu tampil (bukan placeholder-only), weight 500, `#333`.
- **Input:** white bg, border `--staffinc-border`, radius md; fokus → border kuning + ring.
- **Validasi:** `.is-invalid` + `.invalid-feedback` (Bootstrap 5) — pola dipakai di
  `pages/forms.html` (regex nama/email, required, multi-select, terms checkbox).
- **Multi-select:** `<select multiple>` dengan hint + pesan error terpisah.
- **File upload:** pola `.file-drop` (dropzone drag & drop, tampilkan nama file + ukuran).
- **Textarea:** counter karakter (maks 200 pada demo).
- **Toggle switch:** `.form-check-switch` (Bootstrap) — untuk preferensi/setting.
- **Search:** `.search-input` pill dengan ikon.
- **Disabled/readonly:** grey (pola `.form-control[disabled]` Bootstrap).
- Tanggal: pakai `type="date"` (native) — cukup untuk kebutuhan internal.

---

## 8. Table Guidelines

Pola lengkap ada di `pages/tables.html` (client-side, tanpa framework):

- **Header:** uppercase kecil, `#68717D`, bg putih/pale-grey, border bawah.
- **Row:** hover `--staffinc-pale-grey`; identitas orang memakai avatar inisial + nama gelap.
- **Status:** badge soft (`badge-soft-success` / `-warning` / `-danger` / `-info` / `-grey`)
  + opsional `.badge-dot`.
- **Sorting:** klik header `.sortable` (data-sort), ikon panah naik/turun.
- **Search:** debounce 200ms; **Filter:** dropdown department & status.
- **Pagination:** 6 baris/halaman, tombol aktif kuning.
- **Bulk selection:** checkbox kolom pertama + bulk bar (aksi: activate/deactivate/export).
- **Row action:** dropdown `⋮` (View / Edit / Delete).
- **Export:** tombol CSV (Blob download `staffinc-employees.csv`).
- **Empty state:** `.state-block` di tengah tabel saat hasil filter kosong.

---

## 9. Dashboard & Feedback Components

### 9.1 Dashboard

- **KPI card:** `.kpi-card` + `.icon-chip-*` (ikon soft) + `.kpi-value` + `.kpi-delta`
  (naik hijau / turun merah, panah ikon) + animasi CountUp (`animateCount(id, endVal)`).
- **Chart.js v4:** garis utama = `#FCB900` (fill gradient lembut), target = `#8A929D` dashed;
  doughnut = `#FCB900` / `#68717D` / `#212121` / `#E5E7EB`.
  Grid & tick colour: `#E5E7EB` / `#68717D`.
- **Timeline:** `.timeline.timeline-one-side` + `.timeline-step.step-success/-warning/-danger/-info`.
- **Recent activities:** `.list-group` + avatar inisial + timestamp grey.
- **Summary:** progress bar (track pale-grey, fill kuning/hijau).

### 9.2 Feedback

- **Alert:** `.alert` varian soft (`alert-primary` = kuning-soft `#FEF4D6` + teks `#6B5300`,
  `alert-success/-info/-warning/-danger` = soft bg + status text) dengan ikon + heading
  opsional. **v1.3.1:** MD2 core menempelkan gradient vivid sebagai `background-image`
  di atas warna soft theme (alert-primary sempat tampil pink) → theme mematikan gradient
  (`background-image: none`) sehingga permukaan soft tampil sebagaimana designed.
- **Toast:** helper `StaffincUI.showToast({ title, message, type, delay })` —
  type: `success | info | warning | danger`; posisi fixed bottom-right.
- **Modal & confirm:** pola Bootstrap 5 (`data-bs-toggle="modal"`), footer kanan
  (Cancel + Confirm).
- **Loading:** spinner Bootstrap + `.btn` loading; overlay demo di Notifications.
- **Skeleton:** `.skeleton` shimmer (tombol demo "Toggle skeleton").
- **State blocks:** `.state-block` untuk empty / error / success (ikon + judul + aksi).

---

## 10. Responsive Guidelines

| Breakpoint | Perilaku |
|---|---|
| ≥ 1200px | Sidenav pinned (terbuka permanen), konten full |
| < 1200px | Sidenav off-canvas (`translateX(-15.5rem)`), hamburger `#iconNavbarSidenav` toggle; overlay |
| < 992px | Kolom card menumpuk (stack); KPI 1 kolom |
| < 768px | Navbar collapse; breadcrumb diringkas; tabel → horizontal scroll (`.table-responsive`) |
| < 576px | Tombol full-width bila perlu; form vertical (default) |

Aturan:

- Screenshot mobile resmi: `screenshots/12-dashboard-mobile.png`,
  `13-dashboard-mobile-sidebar.png` (390×844).
- Jangan membuat layout baru per aplikasi — pakai grid Bootstrap + utilitas spacing.
- Tabel selalu dalam `.table-responsive` agar aman di layar kecil.
- Touch target minimal 40px (btn default sudah memenuhi; `.btn-sm` hanya di dalam tabel).

---

## 11. Component Usage

Katalog lengkap & interaktif: **`pages/components.html`** (anchor nav sticky).

| Butuh | Buka section | Kelas kunci |
|---|---|---|
| Warna | #colors | `.swatch` |
| Tipografi | #typography | `h1–h6`, `.text-muted` |
| Tombol | #buttons | `.btn-*`, `.btn-soft-*`, `.btn-icon` |
| Badge | #badges | `.badge`, `.badge-soft-*`, `.badge-dot` |
| Alert | #alerts | `.alert`, `.alert-soft-*` |
| Progress | #progress | `.progress`, `.progress-bar` |
| Card | #cards | `.card`, `.kpi-card`, `.icon-chip-*` |
| Form | #forms | `.form-control`, `.form-check`, `.file-drop` |
| Tabel | #table | `.table`, `.sortable`, `.bulk-bar` |
| Feedback | #feedback | modal/tooltip/popover/action menu/skeleton/state |
| Ikon | #icons | `.material-icons-round` (klik = copy nama) |
| Navigasi | #navigation | breadcrumb, pagination, tabs, pills, dropdown |

Halaman demo lainnya: dashboard (KPI/chart/timeline), forms (validasi), tables
(data table penuh), notifications (toast/modal/loading), login/forgot/reset (auth),
profile, 404.

---

## 12. Bootstrap Component Reference

Semua komponen standar Bootstrap 5 dipakai apa adanya dan **hanya** di-theme lewat
`--bs-*` + selector di `staffinc-theme.css`:

| Bootstrap | Dipakai di | Themed oleh |
|---|---|---|
| `.card` | semua halaman | radius/border/shadow via `--bs-card-*` |
| `.btn` | semua | `--bs-btn-*` (primary kuning, teks gelap) |
| `.form-control/.form-select` | forms, navbar search | focus ring kuning, checkbox kuning |
| `.table` | tables, profile | header uppercase, hover pale-grey |
| `.badge` | tables, profile | varian soft + dot |
| `.alert` | notifications, forms | varian soft |
| `.modal` | notifications, profile, tables | shadow dropdown |
| `.toast` | StaffincUI | posisi & style |
| `.progress` | dashboard, profile | fill kuning/hijau |
| `.dropdown` | navbar, tabel, profile | shadow dropdown |
| `.nav-tabs/.nav-pills` | components | active kuning-soft |
| `.pagination` | tables, components | active kuning |
| `.breadcrumb` | navbar | grey + separator |
| `.list-group` | dashboard, components | row hover |
| `.timeline` (MD2) | dashboard | step warna status |
| `.navbar-vertical/.sidenav` (MD2) | layout | putih + border + active soft-yellow |
| Toggle/switch `.form-switch` | profile, forms | checked kuning |

Kelas utilitas yang **dinarahkan ulang** oleh theme (bukan dihapus):
`.text-gradient` → flat; `.bg-gradient-*` → flat; `.bg-gray-200` → pale-grey.

---

## 13. Integrasi Next.js / React

Design system ini **class-based** (Bootstrap + CSS tokens), sehingga migrasi ke React/Next.js
bersifat *port markup*, bukan rebuild framework.

### 13.1 Peta komponen HTML → React

| HTML / kelas | React/Next.js |
|---|---|
| `<body data-staffinc-page data-staffinc-breadcrumb>` | `<StaffincLayout activePage breadcrumb>` — port `staffinc-layout.js` (NAV_GROUPS/USER jadi config/props) |
| `.staffinc-sidenav` + nav items | `<StaffincSidenav items={NAV_GROUPS} active={...} user={USER} />` |
| `.staffinc-navbar` | `<StaffincNavbar breadcrumb search onToggleSidenav />` |
| `.card` + `.kpi-card` | `<Card>` / `<KpiCard icon value delta />` (wrapper tipis, kelas sama) |
| `.btn.btn-primary` | `<button className="btn btn-primary">` — kelas identik, tidak perlu library |
| Table + search/filter/pagination | `<DataTable>` (port logika `pages/tables.html` ke hook/state React) |
| `StaffincUI.showToast` | Toast context (`useToast().show({...})`) yang render container Bootstrap toast |
| Chart.js dashboard | `react-chartjs-2` dengan warna sama (`#FCB900`, `#8A929D`, …) |
| CountUp | `react-countup` |
| `.file-drop` | `<FileDropzone>` (drag events, kelas sama) |
| `.state-block` | `<EmptyState/ErrorState/SuccessState>` |
| `.skeleton` | `<Skeleton />` (kelas shimmer sama) |
| Modal/confirm | `react-bootstrap/Modal` atau headless + kelas `modal` sama |

### 13.2 Cara pakai CSS di Next.js

1. Salin `assets/css/staffinc-theme.css` ke project (mis. `styles/staffinc-theme.css`).
2. Import **setelah** CSS dasar (globals) di `app/layout.tsx`:
   ```ts
   import "@/styles/material-dashboard.css"; // atau padanannya
   import "@/styles/staffinc-theme.css";
   ```
3. Font: salin `@font-face` ke globals (roboto + material-icons-round woff2 dari `assets/fonts/`).
4. Komponen React cukup memakai kelas yang sama (`btn btn-primary`, `card`, `badge-soft-success`, …).
5. Warna baru → tambah token `--staffinc-*` di `:root` (file CSS yang sama).

### 13.3 Yang tidak perlu di-port

- `material-dashboard.js` (binding DOM & PerfectScrollbar) → di React diganti perilaku
  komponen (state untuk buka/tutup sidenav).
- `Chart.extension.js` & `bootstrap-notify.js` → sudah dilepas di v1.2 (rounded bar opsional;
  toast via React).
- jQuery (dulu dibutuhkan bootstrap-notify) → tidak dipakai.

---

## 14. Cara Mengadopsi ke Project Baru

Checklist (mis. project "Workplace Workflow"):

1. **Salin** folder `staffinc-cx-design-system/` (atau minimal `assets/` + pola halaman).
2. **Import CSS** sesuai urutan: material-dashboard → nucleo → staffinc-theme.
3. **Buat halaman baru** dengan kerangka:
   ```html
   <body data-staffinc-page="dashboard"
         data-staffinc-breadcrumb='["Workplace Workflow","Dashboard"]'>
     <main class="main-content position-relative max-height-vh-100 h-100">
       <div class="container-fluid py-3 px-3 px-md-4"> ... </div>
     </main>
     <script src="assets/js/core/bootstrap.bundle.min.js"></script>
     <script src="assets/js/staffinc-layout.js"></script>
     <script src="assets/js/material-dashboard.js"></script>
     <!-- plugin halaman -->
   </body>
   ```
4. **Sesuaikan `NAV_GROUPS` & `USER`** di `staffinc-layout.js` dengan menu aplikasi.
5. **Ganti konten** pakai komponen dari katalog (`pages/components.html`) — jangan tambah
   warna/radius baru tanpa token.
6. **Halaman auth** → set `data-staffinc-layout="auth"`.
7. QA: cek console bersih, port dev 8090/8091, screenshot sebelum review.

Larangan ringkas: dark mode paksa, gradient besar, warna di luar palette tanpa token,
 jQuery, CDN untuk komponen inti.

---

## 15. Versioning & Maintenance

- **Skema:** SemVer — `major.minor.patch` di `package.json` dan footer sidebar
  ("Design System v1.4.2").
- **Aturan bump:**
  - patch = perbaikan bug/koreksi token;
  - minor = komponen/halaman baru (additif);
  - major = perubahan token/geometry yang memengaruhi semua aplikasi.
- **Changelog:** tambahkan entri di bagian ini saat rilis:

| Versi | Tanggal | Perubahan |
|---|---|---|
| 1.3.1 | 2026-12-19 | **Sidebar active** → bg `#FCB900` + teks/ikon `#212121` (sebelumnya `#FEF4D6`/`#B8860B`); **kontras tombol** semua varian (root cause: deklarasi langsung MD2 gradient section — `.btn-primary` hover pink `#e91e63`, secondary `#737373`, light `#e5e5e5`, success Material `#4CAF50`, teks putih di atas putih/kuning); token `--staffinc-primary-hover`; paginasi disabled `#8A929D`; `.btn-close` grey; **alert gradient dimatikan** (soft tonal tampil); badge primary → gradient kuning brand |
| 1.3.0 | 2026-12-19 | Fix sidebar text (root cause: MD2 `color:#fff` specificity); background utama Ivory → **Pale Grey #F4F5F6** (`--staffinc-background`/`--staffinc-surface`); Ivory jadi accent-only; sidebar typography standard; `index.html` → demo navigation hub; deploy online via GitHub Pages |
| 1.2.0 | 2026-12-19 | Branding penuh Staffinc CX; shared layout inject; katalog Components; 10 halaman demo; lokalisasi font; hapus Chart.extension & bootstrap-notify (butuh jQuery / tak kompatibel Chart.js v4) |
| 1.1.x | — | (baseline v1.1 tidak ditemukan — dibangun dari source original) |
| 1.0.0 | — | Source: Material Dashboard 2 Free v3.0.0 (Creative Tim) |

- **Aturan maintenance:**
  1. Perubahan visual **selalu** lewat `staffinc-theme.css` / token — jangan mengedit
     `material-dashboard.css` kecuali memang bug core.
  2. Komponen baru → tambah section di `pages/components.html` + baris di katalog §11.
  3. Jalankan QA (10 halaman, console bersih) sebelum rilis.
  4. Update footer version bila bump minor/major.

---

## 16. Accessibility

- `:focus-visible` outline kuning-soft di seluruh kontrol interaktif.
- Kontras: teks utama `#212121`/`#333` di atas putih/pale-grey (AA+); secondary `#68717D`;
  teks tombol primary gelap di atas `#FCB900`.
- `prefers-reduced-motion: reduce` → animasi CountUp/shimmer/transisi dimelemahkan.
- Ikon dekoratif diberi `aria-hidden="true"`; label form selalu eksplisit.
- Tabel: `scope` header + tombol sort yang bisa keyboard.

---

*Dokumen ini adalah source of truth desain. Jika implementasi dan dokumen berbeda,
dokumen yang benar — perbaiki implementasinya.*