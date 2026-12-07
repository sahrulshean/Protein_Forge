# Catatan revisi Protein Forge 2.0.0

Baseline: `Protein_Forge.zip` 1.1.0, SHA256 `247eaa3015e11c3d31b6d9134bc10bab84fea423c60a92a2ade22915bfd0bf6e`.

## Matriks audit dan perubahan

| Temuan baseline | Perubahan source | File | Status |
|---|---|---|---|
| Menu petunjuk belum ada | Petunjuk dan orientasi pemain | main.gd | Implementasi source |
| Instruksi level belum tampil | Instruksi + catatan board | main.gd | Implementasi source |
| Slot kosong dihitung salah | Kategori incomplete, tanpa penalti atau animasi | puzzle_model.gd, main.gd | Implementasi source |
| Diagnosis kosong/salah bercampur | Kategori incomplete/diagnosis/slot/success | puzzle_model.gd | Implementasi source |
| Feedback selalu menunjuk slot dan memberi hint gratis | Feedback sesuai jenis, dua tombol, tanpa hint otomatis | main.gd | Implementasi source |
| Animasi diagnosis salah dapat melewati jalur | Skip animasi bila diagnosis salah | main.gd | Implementasi source |
| Diagnosis/solusi terlalu terbuka pada L3/L6/L7 | Kasus gejala dan bukti; hilangkan jalur solusi pada board awal L7 | game_data.gd, main.gd | Implementasi source |
| Sorting berdasarkan label nama | Kargo A/B/C dengan sifat/fungsi | game_data.gd, main.gd | Implementasi source |
| Slot kosong dan fokus kurang eksplisit | Label, centang, klik pertukaran dan fokus modal | component_card.gd, main.gd | Implementasi source |
| Next level kembali ke 7 | Sentinel 0 jika selesai; masuk Rangkuman Belajar | progress_store.gd, main.gd | Implementasi source |
| Tidak ada tutorial interaktif | Latihan kartu/slot, hint dan feedback tanpa skor | main.gd | Implementasi source |
| Tidak ada asesmen | 7 butir awal + 7 akhir, pembahasan, hasil tersimpan lokal | assessment_data.gd, main.gd, progress_store.gd | Implementasi source |
| Skor dianggap hasil belajar | Label skor performa, laporan terpisah dan selisih poin persentase | main.gd | Implementasi source |
| Bantuan belum adaptif | Saran bertahap berdasar jumlah kesalahan, pemain tetap memilih membuka hint | main.gd | Implementasi source sederhana |
| Progres perlu kompatibel | Skema 2, masih membaca skema 1; hasil asesmen/reset terpisah | progress_store.gd | Implementasi source |
| Test lama menggunakan aturan berbeda | Ubah skenario penalti, tambah skenario tutorial, asesmen, fokus dan validasi | tests/ | Disiapkan, belum dieksekusi |

## Dipertahankan
Nama, tujuh level, mode, array jawaban/diagnosis internal, logo, ilustrasi, audio, font, renderer Compatibility, jalur 16:9, archive, pengaturan dan sistem skor dasar 100/-10/-5/minimum 40. Tidak ada aset eksternal baru atau layanan online. Metafora pabrik tetap merupakan skema pembelajaran.

## Keputusan dan batasan
- Pre-assessment opsional dan hanya dapat dimulai sebelum level pertama selesai; jika dilewati hasil tidak disamakan dengan 0. Asesmen akhir dibuka setelah seluruh level. Hanya jawaban asesmen lengkap pertama dicatat; reset asesmen eksplisit tersedia. Performa percobaan/petunjuk di laporan adalah sesi terakhir yang selesai, skor dan bintang adalah best record. Tidak ada data siswa yang dibuat-buat.
- Perubahan dibuat bertahap pada arsitektur yang ada, tanpa rewrite, agar tidak memperbesar risiko regresi. Belum memecah main.gd, belum membuat randomisasi kasus atau animasi molekuler baru; animasi skematis baseline dipertahankan dengan koreksi validasi. Tidak menambah opsi ukuran teks. Fitur lanjutan tersebut belum diterapkan. Tidak melakukan benchmark perangkat rendah.
- Pengujian runtime, tampilan, kompatibilitas simpan pada Windows, executable, dan uji pengguna/guru belum tersedia. Hasil 191/191 hanya milik baseline 1.1.0. Tidak ada klaim validasi ilmiah eksternal atau peningkatan belajar.
- Keterkaitan jobsheet: JS02/03 (gameplay edukatif dan feedback), JS04 (alur validasi/retry), JS05 (sequence, branching, looping, rule-based, progres), teknik JS07/JS10 (interaksi, visual, aset, cerita ringkas), JS08 (prototype dan pengujian). Berdasarkan pembahasan sebelumnya dan prompt; tidak mengklaim setiap rubrik telah lulus.
