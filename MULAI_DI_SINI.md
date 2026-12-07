# ProteinFrorge 2.1.0 — Polish Edition (basis 2.0.0 Learning & Assessment)

Source project Godot untuk Sahrul Amin (24076067), Pendidikan Teknik Informatika UNP. Judul akademik: Protein Forge: Game Edukasi Puzzle 2D Berbasis Alur Sintesis dan Transport Protein pada Sel.

## Mulai
1. Ekstrak seluruh ZIP. Jangan buka dari dalam ZIP.
2. Buka Godot 4.7.x (diuji dengan 4.7.1, Compatibility). Pilih Import, lalu `project.godot`.
3. Pilih Import & Edit, tunggu impor aset. Tekan F5.
   Ingin melihat tampilan sebelum F5? Buka `scenes/main.tscn` lalu pilih tab 2D: menu utama tampil sebagai pratinjau editor.
4. Pilih Mulai untuk orientasi, asesmen awal opsional dan tutorial. Pilih Level untuk akses langsung. Setelah tujuh level, buka Rangkuman Belajar untuk asesmen akhir.

Tidak membutuhkan plugin atau koneksi internet. Resolusi desain 1280 × 720; viewport mempertahankan rasio 16:9. Engine dan template ekspor tidak disertakan.

**Status versi ini:** revisi polish 2.1.0 telah dijalankan di Godot 4.7.1: model & save 121/0, UI 43/0, blueprint UI 50/0, resolusi 1024×768–2560×1440 11/0 per ukuran. Rincian, bukti screenshot, dan keterbatasan ada di `REVISI_POLISH.md` dan `evidence/polish_revision/`. Revisi ini juga memperbaiki bug save yang tidak termuat pada 2.0.0.

## Cara bermain
Baca kasus dan bukti, pilih kartu lalu klik slot atau seret. Klik dua slot yang dapat diedit untuk menukar, atau seret slot. Klik kanan untuk mengosongkan. Tab/Shift+Tab, Enter/Spasi mendukung kontrol keyboard. Pilih diagnosis bila diminta dan tekan Jalankan Simulasi. Input belum lengkap tidak menambah percobaan. Feedback korektif gratis; Petunjuk bertahap mengurangi 5 poin hanya untuk tingkat baru. Atur Ulang tidak menghapus riwayat sesi. Skor dan bintang bukan ukuran tunggal penguasaan.

## Pengujian
Buka terminal pada folder proyek. Gunakan executable Godot sesuai OS:
```
godot --headless --editor --path . --import
godot --headless --path . --script res://tests/run_tests.gd
godot --path . --script res://tests/ui_checks.gd
godot --path . --script res://tests/blueprint_ui_checks.gd
godot --path . --script res://tests/capture_evidence.gd
```
Jalankan dua suite UI pada lingkungan grafis untuk screenshot/visual. Test menyimpan progres QA pada file terpisah. Lihat `dokumentasi/PENGUJIAN.md` dan `REVISI_V2.md`. Bukti lama berada di `evidence/baseline_v1.1/`; bukti revisi polish di `evidence/polish_revision/`.
