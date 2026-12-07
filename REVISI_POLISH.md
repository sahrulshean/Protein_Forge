# REVISI_POLISH — ProteinFrorge 2.1.0 (Game Polish, Animasi & UI/UX)

Basis: source ProteinFrorge 2.0.0 (`ProteinForge.zip`, root `ProteinForge/Protein_Forge/`).
Engine uji: **Godot 4.7.1-stable (official)**, renderer GL Compatibility, di container Linux (Xvfb + llvmpipe).
Tanggal: 7 Desember 2026.

Nama resmi game tetap **ProteinFrorge**. Folder, path, `config/name`, dan nama file simpan **tidak** diubah agar save lama tetap terbaca (lihat §12).

---

## 1. Ringkasan hasil audit

Audit dilakukan dengan membaca seluruh script dan test, lalu menjalankan source asli 2.0.0 di Godot 4.7.1 **sebelum** perubahan (bukti: `evidence/polish_revision/before_v2.0.0/`).

| Prioritas | Temuan (source asli) | Bukti | Status |
|---|---|---|---|
| **P0** | Progres simpanan **tidak pernah dimuat**. `progress_store.gd` memeriksa `parsed.get("version") not in [1, 2]`; JSON memberi `2.0` (float) dan keanggotaan Array di Godot 4 membandingkan tipe secara ketat, sehingga `load_progress()` selalu keluar lebih awal. Bintang, level terbuka, pengaturan, dan asesmen hilang setiap game dibuka ulang. | Baseline: `run_tests` 117 lulus / **4 gagal**, `ui_checks` 41 lulus / **2 gagal** (semua akar sama). Uji `[1,2].has(2.0)` di Godot 4.7.1 → `false`. | Diperbaiki |
| P1 | Kargo digambar pada `ForgeRoute` yang berada **di bawah** kartu, sehingga tertutup ikon organel saat simulasi. | Urutan node di `create_route()` | Diperbaiki |
| P1 | Gerak kargo berupa beberapa Tween pendek (0,10–0,22 s) per segmen dengan easing terpisah → kecepatan putus-putus di belokan; Level 1 kargo muncul langsung (teleport) di slot. | `run_simulation()`, `animate_cargo_to()` | Diperbaiki |
| P1 | Waypoint Level 5 di-hardcode terpisah dari geometri jalur yang digambar (mudah tidak sinkron). | `Vector2(136,211)`, `(208,120)` dst. | Diperbaiki: jalur kargo dibentuk dari `route.connections` |
| P1 | Label di atas lantai board (mis. "mRNA", "Protein", "Badan Golgi", "Diagnosis:") berwarna gelap di atas ilustrasi gelap → hampir tidak terbaca. | Screenshot before/after Level 1, 5, 7 | Diperbaiki (plat kertas) |
| P2 | Menu: 7 tombol identik, tidak ada aksi utama; lencana menampilkan 3 bintang penuh walau progres 0. | `01_menu` before | Diperbaiki |
| P2 | Peta level: status hanya lewat warna; Level 1 selalu hijau walau belum selesai; tidak ada penanda "level berikutnya". | `02_map_locked` before | Diperbaiki |
| P2 | Modal & pergantian layar muncul instan (0 ms); ribbon error hanya dibedakan warna. | `show_modal()` | Diperbaiki |
| P2 | Kartu tidak punya hover, umpan balik target drop, atau konfirmasi penempatan; preview drag menempel di pojok kursor. | `component_card.gd` | Diperbaiki |
| P2 | Teks putih pada tombol hijau kontras 2,7:1 (gradien `#85d774→#3a913c`). | Perhitungan WCAG | Diperbaiki (gradien digelapkan) |
| P2 | Atlas organel 1254 px dan logo 1619 px diperkecil 3–4× tanpa mipmap → aliasing/shimmer. | File `.import` | Diperbaiki |
| P2 | `ForgeRoute._draw()` membuat `StyleBoxFlat` baru setiap redraw. | `route_canvas.gd` | Diperbaiki (cache) |
| P2 | Rangkuman belajar menampilkan "2.0 uji" setelah save dimuat (angka JSON float). Laten karena bug P0. | `show_report()` | Diperbaiki |
| — | `SPRITE_REGIONS` atlas: dicek alpha di tepi & 6 px di luar setiap region. Tidak ada sprite terpotong/bocor (maks alpha 1/255). | Skrip pemeriksaan PIL | Tidak perlu diubah |
| — | Tidak ditemukan parse error, path resource rusak, atau API deprecated pada import 4.7.1. | Log import | — |

## 2. Skill yang benar-benar digunakan

| Skill | Status | Cara dipakai |
|---|---|---|
| `ui-ux-pro-max` | **Dijalankan** | `--design-system` dan pencarian domain `ux` (fokus modal, focus state, durasi motion). Dipakai: aturan kontras 4.5:1, fokus terlihat, modal menjebak fokus & kembali ke pemicu, motion token per konteks, reduced motion. **Tidak** dipakai: palet indigo/oranye & font Baloo/Comic Neue hasil generator, karena generik web dan butuh font baru; palet tetap diturunkan dari ilustrasi asli dan font Roboto Condensed yang sudah dibundel. |
| `ponytail` (full) | **Aktif** sepanjang sesi | Perubahan terkecil yang lengkap, reuse `ForgeUI`/`ForgeRoute`, tanpa dependency atau abstraksi baru, perbaiki akar masalah (P0 di shared store, bukan di caller). |
| `ponytail-review` | **Dijalankan** setelah implementasi | Review diff; temuan sisa dicatat di §12. |
| `ponytail-audit` | Tidak dijalankan | Audit dilakukan manual (§1). |
| `frontend-design`, `impeccable`, `tdd`, `stop-slop` | Tersedia, **tidak dijalankan** | Prinsipnya diterapkan manual: test regresi baru untuk diagnosis salah, P0 ditangkap oleh test yang sudah ada. |
| Skill Godot/GDScript khusus | Tidak tersedia | — |

Tidak ada plugin, MCP server, atau dependency project baru. Binary Godot 4.7.1 resmi diunduh ke folder sementara **dengan persetujuan pengguna** hanya untuk menjalankan test; tidak disertakan dalam paket.

## 3. Daftar perubahan file

| File | Perubahan |
|---|---|
| `scripts/progress_store.gd` | Fix P0: versi save dibandingkan sebagai `int`. Skema save tidak berubah. |
| `scripts/ui_kit.gd` | Token desain (NAVY, MUTED, SUCCESS_TEXT, ERROR_TEXT, PAPER), token motion (`T_HOVER` 0,12 s, `T_SELECT` 0,15 s, `T_PLACE` 0,22 s, `T_MODAL` 0,22 s, `T_SCREEN` 0,24 s, `T_SUCCESS` 0,5 s, `CARGO_SPEED` 430 px/s); helper `motion_enabled()`, `reveal()`, `pop()`, `rounded_path()` (Curve2D bersudut bulat), `tag()` (label di atas plat kertas). |
| `scripts/route_canvas.gd` | `travel()` mengikuti Curve2D berbasis jarak (durasi = panjang/kecepatan, satu ease in-out); jejak kargo, membran vesikel, skala masuk; `chain_reveal` untuk rantai polipeptida Level 1; cache stylebox. |
| `scripts/main.gd` | Lapisan `CargoLayer` di atas kartu; `play_cargo()`, `stage_point()`, `branch_points()`, `grow_cargo()` menggantikan `animate_cargo_to()`; menu baru (aksi utama + grid 2×3 + lencana progres jujur); status peta (SELESAI / MAIN BERIKUTNYA / TERKUNCI); transisi layar & modal; simbol ✕ pada feedback salah; karakter bernapas + reaksi ucapan; plat label board; judul jendela "ProteinFrorge"; perbaikan angka rangkuman. |
| `scripts/component_card.gd` | State hover (angkat ikon 5 px, hitbox tetap), target drop valid (cyan) / tidak valid (redup) saat drag, hover pada target, pop saat kartu ditempatkan, preview drag terpusat & sedikit miring. |
| `assets/ui/button_green.svg` | Gradien digelapkan (`#4c9f47→#1f6427`) agar teks putih kontras ±4,9:1. |
| `assets/art/organelle_atlas.png.import`, `protein_forge_logo.png.import` | `mipmaps/generate=true`. |
| `project.godot` | `default_texture_filter=3` (linear + mipmap), deskripsi memakai "ProteinFrorge", versi 2.1.0. |
| `tests/run_tests.gd`, `tests/ui_checks.gd`, `tests/blueprint_ui_checks.gd` | Output bukti ke `evidence/polish_revision/`; batas tunggu simulasi diperpanjang (animasi kini berbasis jarak); **test baru**: diagnosis salah dengan motion aktif tidak menjalankan kargo dan tidak memakai hint. Tidak ada assertion yang dilonggarkan. |
| `tests/capture_evidence.gd` (baru) | Mengambil screenshot runtime dengan motion aktif + pengukuran monitor engine. |
| `tests/resolution_checks.gd` (baru, tahap 2) | Per ukuran jendela: kanvas tetap 1280×720, semua label muat, klik pada tombol yang diskalakan tepat sasaran, frame 16:9 tanpa distorsi (letterbox). Screenshot 8 layar per ukuran. |
| `tests/perf_probe.gd` (baru, tahap 2) | Frame time rata-rata & p95 per layar; dijalankan pada source asli dan revisi. |
| `assets/ui/toggle_on.svg`, `toggle_off.svg`, `slider_grabber.svg` (baru, tahap 2) | Switch & slider bertema; posisi kenop + simbol ✓/✕, bukan hanya warna. |
| `scripts/editor_preview.gd` (baru, tahap 3) + `scenes/main.tscn` | Node `EditorPreview` (`@tool`): gambar menu utama tampil di tab 2D editor sebelum F5. Saat game berjalan node ini menghapus dirinya sendiri, jadi UI asli dari `main.gd` tidak berubah. |
| `assets/art/ART_PROMPTS.md` | Catatan & prompt untuk logo "PROTEINFRORGE" di masa depan (§12). |
| Dokumentasi | `REVISI_POLISH.md` (baru), `MULAI_DI_SINI.md`, `dokumentasi/PENGUJIAN.md`, `evidence/README.md`, `MANIFEST.sha256`. |

Tidak ada file yang dihapus. (Tahap 2 menambah file di atas yang diberi tanda.) Kunci jawaban, ID token, data level, hint, skor, dan skema save tidak diubah (`game_data.gd`, `puzzle_model.gd`, `assessment_data.gd` tidak tersentuh).

## 4. Perbaikan animasi

- **Kargo mengikuti jalur.** Setiap perpindahan memakai `Curve2D` dengan sudut dibulatkan dan `sample_baked(jarak)`; durasi sebanding panjang lintasan, satu kurva ease in-out per tahap → mulai dan berhenti natural, tanpa lonjakan kecepatan di belokan. Bukan sekadar memperlambat durasi.
- **Tidak tertutup / tidak menembus panel.** Kargo dipindah ke `CargoLayer` di atas kartu; pada level konveyor kargo berjalan di garis sabuk (`belt_y`) dan berhenti di tengah setiap tahap. Hanya lapisan ini yang di-redraw saat bergerak; konveyor statis tidak.
- **Berhenti di titik kesalahan.** Simulasi berhenti pada slot yang salah, kargo tetap terlihat di sana, slot ditandai ✕.
- **Level 1:** kargo bergerak sepanjang mRNA ke ribosom (pembacaan), lalu bila benar keluar ke sisi Protein dan rantai polipeptida tersusun bertahap (`chain_reveal`). Bila salah, rantai tidak terbentuk.
- **Level 2–4, 6, 7:** setiap tahap mendapat highlight lembut 0,18 s saat kargo tiba. Saat melewati slot Vesikel kargo dibungkus membran (skema); membran lepas ketika tiba di kompartemen berikutnya (fusi/docking sederhana).
- **Level 5:** tiap kargo A/B/C berangkat **terpisah dari Golgi** dengan warna token masing-masing, berbalut vesikel, menuju cabangnya sendiri; tidak ada rantai antar-tujuan. Jalur dibentuk dari geometri cabang yang sama dengan yang digambar. Jawaban tidak terlihat sebelum pemain menekan Jalankan Simulasi.
- **Level 6/7:** diagnosis salah tidak menjalankan animasi kargo sama sekali (diuji otomatis, §9).
- **Karakter pemandu:** napas lembut (skala vertikal 1,5% dari kaki, rambut/wajah tidak terdistorsi); balon ucapan berganti dan "pop" saat salah ("Cek bukti kasus, lalu coba lagi!") dan berhasil ("Jalur pulih! Kerja bagus!"). Tidak ada kedip/skeletal karena sprite hanya satu layer.
- **UI motion:** layar fade 0,24 s; modal fade + skala 0,94→1 (0,22 s); bintang hasil "pop" 0,5 s; menu dan node peta masuk bertahap (stagger 30 ms); status "MAIN BERIKUTNYA" berdenyut pelan.
- **Keamanan:** semua Tween dibuat dari node yang dianimasikan (`node.create_tween()`), sehingga ikut hilang bersama node; guard `busy` dipertahankan; setelah setiap `await` dicek `is_instance_valid(cargo)` dan layar aktif; tidak ada timer/sinyal tambahan yang bocor.
- **Reduced motion:** semua `reveal/pop/napas/denyut/kargo` dimatikan lewat `ForgeUI.motion_enabled()`. Simulasi diganti umpan balik statis: penanda kargo diam di titik henti + slot ✕. Hasil gameplay identik (diuji di suite UI yang berjalan dengan reduced motion).

## 5. Perbaikan kualitas visual

- Mipmap untuk atlas organel & logo + filter `linear_with_mipmaps` → tepi organel tidak bergerigi saat diperkecil 3–4×.
- `SPRITE_REGIONS` diverifikasi bersih (tidak diubah).
- Label di atas ilustrasi lantai diberi plat kertas (`ForgeUI.tag`) sehingga terbaca.
- Kontras tombol hijau diperbaiki; judul error memakai warna `#a02e3c` + simbol ✕.
- Font tetap Roboto Condensed bundel; Godot 4 me-rasterisasi ulang font pada skala jendela (oversampling), tajam di 1920×1080 (lihat `21_menu_1080p.png`).
- **Keterbatasan:** tidak ada alat image-generation yang dipakai; aset baru hanya tiga SVG UI kecil (switch, slider). Background 1672×941 cukup untuk 1080p. Logo raster bertuliskan "PROTEIN FORGE" (bagian ilustrasi asli) tidak bisa diganti tanpa aset baru. Tekstur SVG UI di-import 1× sehingga sedikit lunak di 1080p; menaikkan `svg/scale` mengubah margin 9-slice dan tidak dilakukan.

## 6. Perbaikan UI/UX

- **Menu:** satu aksi utama hijau besar ("Mulai" / "Lanjutkan Level N" / "Pabrik Pulih — Rangkuman"), enam aksi pendukung dalam grid 2×3, "Keluar" bergaya sekunder. Lencana progres jujur: "x / 21 bintang" + "y dari 7 level selesai". Identitas pengembang dipertahankan.
- **Peta level:** status dengan teks + warna: ✓ SELESAI (hijau), ▶ MAIN BERIKUTNYA (emas), TERKUNCI (abu). Node hijau hanya untuk level selesai.
- **Gameplay:** metrik percobaan/petunjuk di atas pill gelap agar terbaca; label board terbaca; hierarki asli (header → kasus/bukti/misi → board → tray → aksi) dipertahankan.
- **Kartu & drag-drop:** default, hover (angkat + garis), fokus (emas), terpilih/✓, dragging (preview terpusat), target valid (cyan), target hover, target tidak valid (redup), terisi, kosong ("?"), tetap ("TETAP"), benar/salah (✕). Hitbox kartu tidak ikut bergerak.
- **Modal:** dimmed background, transisi, fokus langsung ke tombol pertama, fokus latar dikunci, Esc menutup; info (ribbon biru) vs salah (ribbon merah + ✕). Feedback gratis tetap tidak membuka hint berbayar (diuji).
- **Pengaturan (tahap 2):** switch dan slider bawaan Godot berwarna hampir putih sehingga status Bisukan/Kurangi gerakan **tidak terlihat** di panel krem. Diganti tema switch SVG (hijau + ✓ + kenop kanan = aktif; abu + ✕ + kenop kiri = nonaktif), slider biru dengan kenop jelas, angka volume "55%" ikut berubah, fokus keyboard bergaris biru.
- **Identitas nama (tahap 2):** panel menu kini berbunyi "ProteinFrorge · Game Edukasi Puzzle 2D".
- **Reduced motion (tahap 2):** penanda henti kargo hilang begitu pemain mengubah kartu/diagnosis, agar tidak menunjuk papan yang sudah berubah.
- **Tidak diubah tata letaknya:** tutorial, archive, rangkuman, asesmen — sudah lolos cek label & resolusi; mendapat transisi layar & modal yang sama.

## 7. Perbandingan sebelum dan sesudah

Gambar berdampingan (runtime Godot 4.7.1, bukan mockup): `evidence/polish_revision/before_after/`.

| Layar | Sebelum | Sesudah |
|---|---|---|
| Menu (`01_menu.png`) | 7 tombol sama; 3 bintang penuh walau 0 | Aksi utama jelas; progres jujur |
| Peta (`04_map_start.png`) | Status hanya warna; L1 selalu hijau | Pill status teks; hijau = selesai |
| Level 1 (`05_level_1.png`) | "mRNA/Protein" tidak terbaca | Label di plat; metrik terbaca |
| Level 5 (`11_level_5.png`) | "Badan Golgi" tidak terbaca | Terbaca; kargo per cabang berwarna |
| Feedback salah (`08_error_feedback.png`) | Instan, hanya warna | Transisi, ✕ + warna, reaksi pemandu |
| Selesai (`10_completion.png`) | Instan | Fade/skala, bintang pop |
| Pengaturan (`19_settings.png`) | Switch & slider hampir tak terlihat | Switch ✓/✕ jelas, slider biru, angka volume |

Frame animasi: `evidence/polish_revision/*_anim_0..3.png` (Level 1 salah/benar, Level 2–6) memperlihatkan kargo di tengah jalur.

## 8. Pemetaan Jobsheet

Dokumen yang ditemukan (`Jobsheet_Game_Edukasi_ProteinFrorge.zip`):
- **Pedoman asli (1 file):** `Jobsheet_9_Teknik_Pembuatan_Game_Edukasi.pdf`. Catatan: nama file "9", header halaman "Jobsheet 10", judul "Jobsheet 7", pertemuan 9. Isinya: teknik visual, interaktif, storytelling, penggunaan aset; Kegiatan 6 pemeriksaan awal.
- **Laporan mahasiswa (bukan rubrik resmi):** JS04 Design (mind map/flowchart), JS05 Algoritma, JS10 Teknik (pdf+docx), dan file `JS10_..._PrototypeGameEdukasi.pdf` yang isinya berjudul **Jobsheet 08** (rancangan, storyboard, prototype awal).
- Pedoman JS02, JS03, JS04, JS05, JS07, JS08 **tidak ada** → tidak dikarang; ditandai belum terverifikasi terhadap rubrik.

| Jobsheet | Requirement aktual | Implementasi sebelum | Kekurangan | Implementasi sesudah | File terkait | Bukti pengujian | Status |
|---|---|---|---|---|---|---|---|
| Pedoman Teknik (JS7/9/10) — Teknik visual | Warna, ikon, ilustrasi, tipografi, animasi feedback, hierarki; terbaca, tidak berlebihan | Ilustrasi & warna konsisten | Label board tidak terbaca; status peta hanya warna; feedback instan; kontras tombol hijau 2,7:1 | Plat label, pill status teks, transisi & pop feedback, kontras diperbaiki, mipmap | main.gd, ui_kit.gd, button_green.svg, .import | `before_after/*.png`, blueprint UI 50/0 (label muat) | Terpenuhi (pedoman asli) |
| Pedoman Teknik — Teknik interaktif | Klik/pilih, drag-drop, simulasi; respons bermakna terhadap tindakan | Klik, drag, swap, keyboard, simulasi | Kargo tertutup kartu, gerak patah; target drop tak terlihat | Kargo mengikuti jalur di atas kartu, berhenti di titik salah; state drag/hover/target | main.gd, route_canvas.gd, component_card.gd | UI 43/0 (drag, swap, keyboard), `06_drag_and_drop.png`, frame `_anim_` | Terpenuhi |
| Pedoman Teknik — Storytelling | Misi/karakter/konflik yang mendukung tujuan belajar | Kasus, bukti, misi, pemandu statis | Pemandu tidak bereaksi | Napas + reaksi ucapan salah/berhasil; kasus/misi tidak diubah | main.gd | `08_error_feedback.png`, `10_completion.png` | Terpenuhi |
| Pedoman Teknik — Penggunaan aset | Lisensi/atribusi, format, ukuran, konsistensi gaya | CREDITS.md, OFL font, aset lokal | Aset besar tanpa mipmap | Mipmap; tidak ada aset eksternal baru | .import, project.godot | Import 4.7.1 tanpa error | Terpenuhi |
| Pedoman Teknik — Kegiatan 6 (pemeriksaan awal) | Pemain paham tugas, respons jelas, teknik bisa diterapkan | Belum diuji runtime (v2.0 dokumentasi) | Tidak ada bukti runtime | Suite dijalankan di Godot 4.7.1 + screenshot runtime | tests/* | §9 | Terpenuhi untuk uji teknis; uji pengguna belum |
| JS04 Design (laporan) | Flowchart: menu → level → kasus → manipulasi → simulasi → validasi → feedback/retry → simpan | Ada | Simpan progres tidak termuat ulang (P0) | Fix P0 | progress_store.gd | model 121/0, UI "survive reload" lulus | Sesuai laporan; rubrik resmi belum terverifikasi |
| JS05 Algoritma (laporan) | Sequence, branching, looping, rule-based validation, hint maks 3, diagnosis | Ada di `puzzle_model.gd` | — | Tidak diubah; diagnosis salah tanpa animasi diuji | puzzle_model.gd, tests | run_tests 121/0, blueprint "wrong diagnosis" | Sesuai laporan; rubrik resmi belum terverifikasi |
| JS08 Prototype (file berlabel JS10) | Prototype berjalan, pengujian, bukti | Bukti hanya v1.1; v2.0 belum dijalankan | Tidak ada bukti runtime v2.0 | Bukti runtime before (v2.0.0) & after (2.1.0) | evidence/polish_revision/ | §9, §11 | Sesuai laporan; rubrik resmi belum terverifikasi |
| JS02, JS03, JS07 | Tidak ada dokumen | Pemetaan internal REVISI_V2.md | Tidak dapat diverifikasi | Fitur terkait dipertahankan | — | Suite regresi | **Belum terverifikasi** |

Materi dan mekanisme dari Jobsheet sebelumnya tidak dihapus: tujuh level, kasus, bukti, diagnosis, hint bertahap, skor, bintang, asesmen awal/akhir, archive, tutorial.

## 9. Hasil test aktual (Godot 4.7.1-stable, 7 Des 2026)

| Suite | Source asli 2.0.0 | Sesudah revisi |
|---|---|---|
| `godot --headless --editor --path . --import` | Tanpa error | Tanpa error |
| `tests/run_tests.gd` (model & save) | 117 lulus / **4 gagal** | **121 lulus / 0 gagal** |
| `tests/ui_checks.gd` (klik, keyboard, drag, 7 level, asesmen, archive, setting, reload) | 41 lulus / **2 gagal** | **44 lulus / 0 gagal** (+1 tahap 3: pratinjau editor hilang saat runtime) |
| `tests/blueprint_ui_checks.gd` (label muat, 7 level, modal memblokir, 4:3 letterbox) | 49 lulus / 0 gagal | **50 lulus / 0 gagal** (+1 test baru) |

**Resolusi (tahap 2, `tests/resolution_checks.gd`, jendela nyata via `--resolution`):**

| Jendela | Hasil | Frame yang dirender |
|---|---|---|
| 1024×768 (4:3) | 11/0 | 1024×576 + letterbox atas/bawah |
| 1280×720 | 11/0 | 1280×720 |
| 1366×768 | 11/0 | 1365×768 |
| 1600×900 | 11/0 | 1600×900 |
| 1920×1080 | 11/0 | 1920×1080 |
| 2560×1440 | 11/0 | 2560×1440 |

Setiap ukuran: kanvas 1280×720 utuh, tidak ada label terpotong/keluar layar pada 8 layar, klik pada tombol yang diskalakan tepat sasaran, rasio 16:9 tanpa distorsi. Catatan: versi pertama assertion mengharapkan frame = ukuran jendela; itu keliru untuk letterbox dan diganti assertion rasio/fit, bukan dilonggarkan untuk menutupi bug.

JSON hasil: `evidence/polish_revision/*_results.json` (sesudah) dan `before_v2.0.0/*.json` (sebelum).
UI suite dijalankan dengan jendela nyata (Xvfb, OpenGL 3 via llvmpipe), input mouse/keyboard disuntikkan lewat `push_input`.
Satu-satunya `ERROR` di log adalah driver audio ALSA tidak ada di container (fallback ke dummy driver), bukan dari game.

Butir verifikasi brief yang tercakup otomatis: game terbuka; menu; tutorial; ketujuh level selesai; level terkunci; slot kosong tanpa penalti; diagnosis salah tanpa animasi & tanpa hint; hint terbatas 3; reset papan menjaga riwayat; drag-drop; swap slot; keyboard (Enter memilih kartu, Esc); modal memblokir input di bawahnya; simulasi tidak ganda (Back saat simulasi diabaikan); reduced motion; save/load & reload scene baru; asesmen; archive; Level 7 → rangkuman; label tidak terpotong pada 1280×720; 4:3 mempertahankan kanvas 16:9.

## 10. Performa yang benar-benar diukur

`evidence/polish_revision/performance.json` (monitor engine, rata-rata 30 frame, Godot 4.7.1, **llvmpipe perangkat lunak** di Xvfb 2560×1440):

| Layar | FPS rata-rata | Draw call | Node | Memori tekstur |
|---|---|---|---|---|
| Menu idle | 34,0 | 46 | 23 | 30,5 MB |
| Level 1 idle | 28,3 | 112 | 68 | 28,1 MB |
| Level 7 saat simulasi kargo | 33,0 | 221 | 108 | 31,4 MB |

**Frame time sebelum vs sesudah (tahap 2, `tests/perf_probe.gd`, 1280×720, llvmpipe, dua run masing-masing, satu run dicatat di `performance_frame_time.json`):**

| Layar | 2.0.0 asli: rata-rata / p95 | 2.1.0: rata-rata / p95 | Draw call asli → revisi |
|---|---|---|---|
| Menu idle | 14,8–15,6 / 18,5–20,1 ms | 13,2–15,5 / 16,3–19,4 ms | 49 → 49 |
| Level 7 idle | 30,0–31,5 / 35,8–38,8 ms | 29,6–30,8 / 35,4–37,4 ms | 208 → 210 |
| Level 5 simulasi kargo | 32,6–33,5 / 40,0–45,4 ms | 30,6–32,6 / 40,1–43,9 ms | 327 → 345 |

Kesimpulan yang bisa dipertanggungjawabkan: revisi tidak menambah beban frame yang terukur di lingkungan ini (selisih masih dalam variasi antar-run). Draw call simulasi naik ±18 karena jejak, membran vesikel, dan plat label.

FPS ini dibatasi rasterizer perangkat lunak container dan **bukan** angka perangkat siswa; target 60 FPS belum diverifikasi pada GPU nyata. Monitor `TIME_PROCESS` ikut tercatat tetapi nilainya tidak masuk akal di lingkungan ini dan tidak dipakai sebagai klaim. Optimasi yang dilakukan berbasis temuan nyata: kargo di lapisan terpisah (konveyor statis tidak di-redraw tiap frame), cache stylebox, tidak ada `_process` baru (semua gerak via Tween yang berhenti sendiri).

## 11. Bukti screenshot

Folder `evidence/polish_revision/` (runtime nyata, motion aktif, `tests/capture_evidence.gd`):
`01_menu`, `02_onboarding`, `03_tutorial`, `03b_tutorial_done`, `04_map_start`, `05_level_1`, `06_drag_and_drop`, `07_level_1_wrong_anim_*`, `08_error_feedback`, `09_level_1_success_anim_*`, `10_completion`, `11_level_2..7`, `12_level_2..6_anim_*`, `13_level_2..7_complete`, `14_learning_report`, `15_assessment`, `16_assessment_review`, `17_map_complete`, `18_archive`, `19_settings`, `20_menu_progress`, `21_menu_1080p`, `22_level_5_1080p`, `23_archive_1080p`.
Screenshot dari suite UI otomatis (reduced motion) ada di `evidence/polish_revision/ui_suite/` (`01_menu`…`14_settings`, `blueprint_level_*`, `blueprint_archive_golgi`).
Per resolusi: `evidence/polish_revision/resolutions/<W>x<H>_<layar>.png` + `<W>x<H>_results.json` (menu, peta, Level 1/5/7, archive, rangkuman, pengaturan).
Pratinjau editor (tahap 3): `evidence/polish_revision/editor_preview_2d.png`, editor Godot 4.7.1 tab 2D dengan `scenes/main.tscn` terbuka.
Bukti historis `evidence/baseline_v1.1/` tidak diubah. Rekaman video tidak dibuat; frame berurutan `_anim_0..3` dipakai sebagai bukti gerak.

## 12. Keterbatasan dan risiko yang tersisa

- `config/name` tetap "Protein Forge" karena mengubahnya memindahkan folder `user://` dan save lama tidak akan ditemukan. Judul jendela diset "ProteinFrorge" saat runtime.
- **Logo:** ilustrasi `protein_forge_logo.png` masih bertuliskan "PROTEIN FORGE". Menyisipkan huruf R dengan mengedit piksel sudah dianalisis: huruf F-O-R-G-E saling menempel dan bertumpuk outline, sehingga sambungan akan terlihat dan merusak kualitas. Tidak ada alat image-generation di lingkungan ini, jadi logo **tidak** dipalsukan. Nama resmi tampil sebagai teks tajam di panel menu, header, dan judul jendela; prompt pembuatan ulang ada di `assets/art/ART_PROMPTS.md`.
- Belum diuji di GPU nyata dan Windows/macOS. Resolusi 1024×768 sampai 2560×1440 sudah diuji di Linux (§9).
- Tidak ditambahkan: gelembung ambien, parallax, conveyor bergerak saat idle, kedip mata (butuh layer sprite) — sengaja, agar puzzle tetap fokus dan tanpa redraw terus-menerus.
- Uji pengguna (guru/siswa) belum dilakukan; skor asesmen bukan bukti efektivitas.
- Ilustrasi & animasi adalah model skematis pembelajaran, bukan simulasi biologis berskala.

## 13. Cara menjalankan

1. Ekstrak ZIP; buka Godot 4.7.x (diuji 4.7.1), Import `project.godot`, tunggu impor, tekan F5.
   Pratinjau tanpa F5: buka `scenes/main.tscn`, pilih tab **2D** di atas. Menu utama tampil (label kuning "Pratinjau editor"). Jika kosong: Scene > Reload Saved Scene, atau Project > Reload Current Project. Pratinjau hanya gambar; tombol baru berfungsi setelah F5. Jika tata letak menu di `main.gd` diubah, samakan koordinat di `editor_preview.gd`.
2. Test (dari folder yang berisi `project.godot`):
```
godot --headless --editor --path . --import
godot --headless --path . --script res://tests/run_tests.gd
godot --path . --script res://tests/ui_checks.gd
godot --path . --script res://tests/blueprint_ui_checks.gd
godot --path . --script res://tests/capture_evidence.gd   # screenshot bukti, perlu layar
godot --path . --resolution 1366x768 --script res://tests/resolution_checks.gd   # ulangi per ukuran
godot --path . --resolution 1280x720 --script res://tests/perf_probe.gd
```
Di Linux tanpa layar: awali perintah UI dengan `xvfb-run -a -s "-screen 0 1920x1080x24"` dan tambahkan `--rendering-driver opengl3`.
