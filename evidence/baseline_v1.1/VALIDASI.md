# Validasi revisi visual Protein Forge

Tanggal: 26 Oktober 2026. Godot 4.7.2.stable.official.ed1daf0bf, Linux,
Compatibility/OpenGL. Pengujian grafis memakai viewport Godot 1280 × 720.

| Suite | Lulus | Gagal | Cakupan |
|---|---:|---:|---|
| `tests/run_tests.gd` | 107 | 0 | Aturan tujuh level, validasi, diagnosis, pertukaran, hint, skor, simpan/muat |
| `tests/ui_checks.gd` | 37 | 0 | Input mouse/keyboard, drag-and-drop, navigasi, animasi level 4–5, seluruh level, progres |
| `tests/blueprint_ui_checks.gd` | 47 | 0 | Font offline, keterbacaan semua layar, modal memblokir input, arsip, rasio jendela |
| **Total** | **191** | **0** | Laporan terperinci pada tiga berkas JSON di folder ini |

Pemeriksaan layout memeriksa kebutuhan tinggi setiap label terhadap ruang yang
disediakan, serta batas viewport, pada menu, peta, kasus awal tujuh level,
Hint tujuh level, completion tujuh level, feedback, sembilan entri arsip,
pengaturan, dan konfirmasi reset. Hasil akhir: tidak ada masalah layout.

Pemeriksaan interaksi menunjukkan semua tujuh level tetap dapat diselesaikan,
modal feedback memblokir klik pada tombol Run di bawahnya, dan panah sebelumnya/
berikutnya pada arsip bekerja. Jendela 1024 × 768 mempertahankan canvas desain
16:9 melalui letterbox. Progres QA memakai berkas terpisah yang dihapus setelah
pengujian; tidak menyentuh progres pemain.

Tangkapan PNG di folder ini berasal dari viewport sebenarnya, bukan mockup.
Peninjauan visual mencakup menu, peta terkunci/selesai, tujuh level, feedback
merah, layar selesai, Protein Archive, dan pengaturan.

Aturan materi (`game_data.gd`), model (`puzzle_model.gd`), dan format simpan
(`progress_store.gd`) identik dengan versi yang diunggah. Revisi berfokus pada
tampilan, aset, salinan teks kasus level 7 di panel, dan dokumentasi.

Warning V-Sync pada lingkungan render pengujian disebabkan driver software
virtual dan tidak menghalangi permainan. Tidak ada klaim pengujian pada peserta
didik, sistem operasi lain, perangkat seluler, atau executable hasil ekspor.

## Menjalankan pengujian

Dari folder proyek, dengan binary Godot tersedia di PATH:

```bash
godot --headless --editor --import
godot --headless --script res://tests/run_tests.gd
godot --script res://tests/ui_checks.gd
godot --script res://tests/blueprint_ui_checks.gd
```

Pengujian UI menulis ulang screenshot dan JSON ketika dijalankan dengan tampilan
grafis. Ketika dijalankan secara headless, screenshot dilewati.
