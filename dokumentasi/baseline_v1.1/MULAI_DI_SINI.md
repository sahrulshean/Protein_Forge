# Protein Forge — Revisi Visual Blueprint

Game edukasi puzzle 2D · 7 level · Antarmuka Bahasa Indonesia.
Untuk Sahrul Amin · 24076067 · Pendidikan Teknik Informatika, UNP.

## Jalankan di Godot

1. Ekstrak **Protein_Forge.zip** seluruhnya ke folder biasa.
2. Buka Godot, lalu klik **Import** pada Project Manager.
3. Masuk ke folder **Protein_Forge**, lalu pilih **project.godot**.
4. Klik **Import & Edit**. Tunggu impor gambar, font, dan suara selesai.
5. Tekan **F5** / **Run Project** untuk membuka game.

**Penting:** tampilan menu dibuat saat game berjalan. Jika editor hanya
menampilkan root `ProteinForge`, tekan F5. Itu bukan error atau aset hilang.
Jangan menjalankan berkas dari dalam ZIP.

Diuji dengan **Godot 4.7.2**, renderer **Compatibility**, resolusi desain
**1280 × 720**. Jendela dengan rasio berbeda memakai letterbox agar isi game
utuh. Font dan aset sudah disertakan; permainan berjalan offline tanpa plugin.
Godot Engine dan executable hasil ekspor tidak dibundel.

## Cara bermain

- Baca **Kasus**, **Petunjuk Kasus**, dan **Misi** di kiri.
- Seret komponen ke slot bertanda **?**, atau klik kartu lalu klik slot.
- Seret isi satu slot ke slot lain untuk menukar posisi yang bisa diedit.
- Klik kanan pada slot yang bisa diedit untuk mengosongkannya.
- Di level 6–7, pilih diagnosis sebelum menjalankan simulasi.
- Klik **Jalankan Simulasi**. Jika keliru, baca feedback lalu klik **Coba Lagi**.
- **Hint** membuka bantuan bertahap; **Reset** mengembalikan susunan awal.
- Selesaikan level untuk membuka level berikutnya. Progres tersimpan otomatis.
- **Tab / Shift+Tab** memindah fokus; **Enter / Spasi** memilih; **Esc** kembali.

## Isi folder

| Berkas/folder | Isi |
|---|---|
| `project.godot` | Berkas yang dipilih saat Import |
| `scenes/` | Scene utama |
| `scripts/` | Tampilan, aturan, interaksi, dan penyimpanan |
| `assets/art/` | Logo bergambar, latar pabrik, dan sprite organel/teknisi |
| `assets/ui/` | Skin tombol, simpul level, serta ikon Hint/Reset/Run |
| `assets/fonts/` | Font offline dan lisensi |
| `assets/audio/` | Efek suara |
| `evidence/` | Tangkapan game aktual dan hasil pengujian |
| `referensi/` | Blueprint yang diberikan sebagai acuan |
| `PERUBAHAN_UI.md` | Rincian penyesuaian visual |
| `README_IMPORT.md` | Panduan teknis, progres, dan perhitungan skor |
| `PANDUAN_LEVEL.md` | Kunci dan catatan tiap level untuk pembuat |
| `CREDITS.md` | Sumber materi, aset, dan atribusi |

Pratinjau utama: `evidence/01_menu.png`, `02_map_locked.png`,
`07_level_4.png`, `blueprint_level_4_feedback.png`, `04_level_complete.png`,
dan `blueprint_archive_golgi.png`. Semua diambil dari Godot yang berjalan.
