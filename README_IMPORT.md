# Protein Forge 2.0.0 — Learning & Assessment Edition

Source project Godot untuk Sahrul Amin (24076067), Pendidikan Teknik Informatika UNP. Judul akademik: Protein Forge: Game Edukasi Puzzle 2D Berbasis Alur Sintesis dan Transport Protein pada Sel.

## Mulai
1. Ekstrak seluruh ZIP. Jangan buka dari dalam ZIP.
2. Buka Godot 4.7.2 (Compatibility). Pilih Import, lalu `project.godot`.
3. Pilih Import & Edit, tunggu impor aset. Tekan F5.
4. Pilih Mulai untuk orientasi, asesmen awal opsional dan tutorial. Pilih Level untuk akses langsung. Setelah tujuh level, buka Rangkuman Belajar untuk asesmen akhir.

Tidak membutuhkan plugin atau koneksi internet. Resolusi desain 1280 × 720; viewport mempertahankan rasio 16:9. Engine dan template ekspor tidak disertakan.

**Status versi ini:** source telah direvisi; pemeriksaan statis dan integritas paket dilakukan. Runtime Godot belum dapat dijalankan di lingkungan pembuatan revisi karena binary Godot tidak tersedia. Jika ada error saat impor/F5, periksa Output dan Debugger. Jangan gunakan bukti versi lama sebagai bukti v2.0.

## Cara bermain
Baca kasus dan bukti, pilih kartu lalu klik slot atau seret. Klik dua slot yang dapat diedit untuk menukar, atau seret slot. Klik kanan untuk mengosongkan. Tab/Shift+Tab, Enter/Spasi mendukung kontrol keyboard. Pilih diagnosis bila diminta dan tekan Jalankan Simulasi. Input belum lengkap tidak menambah percobaan. Feedback korektif gratis; Petunjuk bertahap mengurangi 5 poin hanya untuk tingkat baru. Atur Ulang tidak menghapus riwayat sesi. Skor dan bintang bukan ukuran tunggal penguasaan.

## Pengujian
Buka terminal pada folder proyek. Gunakan executable Godot sesuai OS:
```
godot --headless --editor --path . --import
godot --headless --path . --script res://tests/run_tests.gd
godot --path . --script res://tests/ui_checks.gd
godot --path . --script res://tests/blueprint_ui_checks.gd
```
Jalankan dua suite UI pada lingkungan grafis untuk screenshot/visual. Test menyimpan progres QA pada file terpisah. Lihat `dokumentasi/PENGUJIAN.md` dan `REVISI_V2.md`. Bukti lama berada di `evidence/baseline_v1.1/`.
