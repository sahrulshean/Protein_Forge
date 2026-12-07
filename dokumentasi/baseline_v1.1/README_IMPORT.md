# Protein Forge — Proyek Godot, 7 Level

**Game edukasi puzzle 2D berbasis alur sintesis dan transport protein pada sel.**

Dibuat untuk Sahrul Amin · 24076067 · Pendidikan Teknik Informatika, UNP.
Versi proyek: 1.1.0 — revisi visual blueprint · Bahasa antarmuka: Indonesia · Desktop, mouse dan keyboard.

## Cara membuka

1. Ekstrak seluruh ZIP ke folder biasa. Jangan menjalankan dari dalam ZIP.
2. Buka **Godot 4.7.2**, lalu pilih **Import** di Project Manager.
3. Pilih berkas **project.godot** di folder hasil ekstraksi.
4. Pilih **Import & Edit**. Tunggu proses impor gambar, font, dan suara selesai.
5. Tekan **F5** atau tombol **Run Project**. Scene utama sudah ditetapkan.

Gunakan renderer **Compatibility**. Proyek sumber ini tidak memerlukan plugin,
internet, API key, atau pemasangan paket tambahan. Binary Godot dan export
template tidak disertakan. Jika ingin membuat executable Windows/Linux,
pasang export template yang sesuai melalui Godot lalu gunakan menu Project → Export.

Resolusi desain 1280 × 720 dengan penyesuaian ukuran dan letterbox. Pengujian
dilakukan pada Godot 4.7.2 Linux dengan renderer Compatibility. Versi engine
lain dan hasil export executable belum diuji.

## Cara bermain

- Baca **Kasus** dan **Misi** di kiri layar.
- **Seret kartu** dari bank ke slot tujuan, atau **klik kartu lalu klik slot**.
- Seret isi slot ke slot lain untuk **menukar** dua posisi yang dapat diedit.
- **Klik kanan** slot untuk mengosongkannya. Komponen tetap terkunci; tooltip menjelaskan komponennya.
- Pada level diagnosis, pilih penjelasan gangguan sebelum menjalankan simulasi.
- Tekan **Jalankan Simulasi** untuk memeriksa jawaban dan melihat gerakan kargo.
- Jika salah, baca penjelasannya lalu **Coba Lagi**. Susunan terakhir dipertahankan.
- Tombol **Hint** membuka tiga tahap bantuan. Setelah tahap 3, bantuan yang
  sama ditampilkan lagi tanpa penalti tambahan.
- **Reset** mengembalikan susunan awal; riwayat percobaan dan petunjuk tetap ada.
- **Tab / Shift+Tab** memindahkan fokus; **Enter atau Spasi** mengaktifkan kartu/tombol.
  **Esc** menutup dialog atau kembali. Navigasi menunggu simulasi selesai.

## Isi permainan

| Level | Nama | Tantangan |
|---|---|---|
| 1 | Translation Bay | Mengenali organel penerjemah mRNA |
| 2 | Rough ER Entry | Menyusun tahap penargetan dan masuk ke RE |
| 3 | Processing Error | Menukar RE dan Golgi yang salah posisi |
| 4 | Vesicle Transit Failure | Memasang vesikel pengangkut yang hilang |
| 5 | Golgi Sorting Center | Menyortir tiga kargo ke cabang tujuan |
| 6 | Destination Error | Mendiagnosis salah sortir dan memperbaiki tujuan |
| 7 | Protein Forge Crisis | Memperbaiki urutan, transpor, dan tujuan sekaligus |

Menu tambahan: peta 7 level, Protein Archive dengan 9 entri, pengaturan volume,
bisukan suara, pengurangan gerakan, konfirmasi hapus progres, dan konfirmasi keluar.
Gaya visual mengikuti cetak biru: logo ilustrasi, font Roboto Condensed, tombol biru,
peta lingkaran, konveyor organel, panel krem, feedback merah, dan arsip berbingkai
cokelat. Lihat `PERUBAHAN_UI.md` untuk rincian revisi.

## Skor, bintang, dan progres

Skor akhir = `max(40, 100 − 10 × kesalahan − 5 × tahap petunjuk yang dipakai)`.
Satu simulasi yang gagal, termasuk slot kosong atau diagnosis yang salah,
menghitung satu kesalahan. Percobaan bertambah ketika simulasi dijalankan.

- **3 bintang:** benar tanpa kesalahan dan tanpa petunjuk.
- **2 bintang:** tidak memenuhi syarat 3 bintang, tetapi skor minimal 70.
- **1 bintang:** skor di bawah 70.

Selesaikan level untuk membuka level berikutnya. Skor dan bintang terbaik
disimpan secara terpisah dan tidak menurun saat mengulang level.
Progres level yang sudah selesai dan pengaturan tersimpan otomatis di
`user://protein_forge_progress_v1.json`. Godot menyimpan `user://` di direktori
data aplikasi pengguna, bukan di dalam ZIP. Susunan level yang belum selesai
tidak disimpan ketika game ditutup. Menu Pengaturan menyediakan hapus progres
dengan konfirmasi.

## Struktur untuk pengembangan

```text
project.godot             konfigurasi dan main scene
scenes/main.tscn          root scene; buka lalu F5
scripts/main.gd          layar, navigasi, animasi, dan dialog
scripts/game_data.gd     teks kasus, isi bank, solusi, hint, arsip
scripts/puzzle_model.gd  aturan, validasi, skor, diagnosis, tukar kartu
scripts/progress_store.gd penyimpanan dan rekor terbaik
scripts/component_card.gd native drag/drop dan akses klik/keyboard
scripts/ui_kit.gd        tema panel, tombol, font, region sprite
scripts/route_canvas.gd  panah jalur, mRNA, dan animasi kargo
scripts/protein_glyph.gd skema rantai protein untuk kartu kargo
scripts/star_badges.gd  bintang hadiah berbingkai tinta
assets/                 ilustrasi, font, efek suara, dan lisensi
tests/                  pengujian aturan, penyimpanan, dan UI
evidence/               hasil pengujian dan tangkapan viewport game
PANDUAN_LEVEL.md         kunci dan catatan presentasi untuk pembuat
```

Antarmuka dibangun oleh GDScript saat game berjalan. Editor scene menampilkan
root Control; tekan **F5** untuk melihat semua layar. Untuk mengubah isi
tantangan, edit `game_data.gd`. Untuk tata letak dan tema, edit `main.gd` dan
`ui_kit.gd`. Setiap level memiliki state baru ketika dimulai ulang.

## Pengujian ulang

Jalankan dari folder proyek dengan binary Godot tersedia di PATH:

```bash
godot --headless --editor --import
godot --headless --script res://tests/run_tests.gd
godot --script res://tests/ui_checks.gd
godot --script res://tests/blueprint_ui_checks.gd
```

Pengujian UI menggunakan file progres QA terpisah, kemudian menghapusnya;
progres pemain tidak diubah. Pengujian menulis laporan JSON ke `evidence/`.
Jika dijalankan dengan tampilan grafis, pengujian UI juga menangkap PNG dari
viewport sebenarnya. Lihat `evidence/VALIDASI.md` untuk hasil pengujian paket ini.

## Catatan materi

Jalur ini khusus protein yang ditargetkan ke sistem sekresi/endomembran,
bukan semua protein sel. Masuk ke RE dapat berlangsung bersamaan dengan
translasi. Tahap perantara dan jenis selubung vesikel disederhanakan.
Enzim lisosomal diarahkan melalui sistem endosomal. Gambar organel, rantai
protein, dan gerak kargo merupakan skema permainan, bukan simulasi molekuler.

Sumber, atribusi, dan bantuan AI tercantum dalam `CREDITS.md` dan
`assets/art/ART_PROMPTS.md`. Efektivitas pembelajaran belum diuji pada peserta didik.
