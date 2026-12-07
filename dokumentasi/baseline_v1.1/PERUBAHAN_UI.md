# Penyesuaian visual terhadap blueprint

Versi 1.1.0 · 26 Oktober 2026.

| Bagian | Hasil revisi |
|---|---|
| Logo | Wordmark ilustrasi dua baris: PROTEIN kuning/oranye, FORGE biru, bingkai pipa dan roda gigi |
| Font | Roboto Condensed Regular, SemiBold, dan ExtraBold; huruf lebih ramping mengikuti acuan |
| Main menu | Logo terpusat, panel subjudul lavender, lima tombol biru vertikal |
| Pilih level | Simpul lingkaran bernomor, jalur penghubung, bintang di bawah setiap simpul, status terkunci |
| Layar game | Header navy, kasus/petunjuk di kiri, lantai pabrik terbuka, organel di atas konveyor |
| Slot puzzle | Bidang putus-putus bertanda ?, label krem, penanda merah ketika salah |
| Pilihan komponen | Kartu putih/krem dengan gambar organel, ditempatkan pada panel bawah |
| Tombol aksi | Hint dengan ikon lampu, Reset dengan ikon putar, Jalankan Simulasi berwarna biru |
| Feedback salah | Panel merah muda di atas, simbol silang merah, panduan teknisi dan tombol Coba Lagi |
| Level selesai | Tiga bintang, judul emas, ringkasan percobaan/Hint, tombol lanjut hijau dan kembali biru |
| Protein Archive | Bingkai cokelat/kuningan, daftar organel di kiri, ilustrasi dan fungsi di kanan, panah halaman |
| Pengaturan | Panel krem, tombol dan font konsisten dengan layar lain |

Tata letak diadaptasi untuk layar desktop 16:9. Tipografi merupakan pemilihan
font yang mendekati karakter acuan, bukan klaim identifikasi font sumber.
Panel, teks, tombol, kartu, dan slot adalah elemen Godot yang berfungsi;
bukan screenshot blueprint yang dipakai sebagai keseluruhan layar.

Aturan puzzle, isi materi tujuh level, skor, syarat membuka level, serta format
penyimpanan progres dipertahankan dari proyek yang diunggah. Teks kasus level 7
pada panel layar diringkas agar terbaca tanpa tumpang tindih; maknanya tetap sama.

## Mengubah tampilan

- Posisi dan ukuran layar: `scripts/main.gd`.
- Font, warna, dan skin tombol: `scripts/ui_kit.gd`.
- Gambar/label slot dan kartu: `scripts/component_card.gd`.
- Konveyor, panah, dan gerak kargo: `scripts/route_canvas.gd`.
- Bentuk bintang: `scripts/star_badges.gd`.
- Ilustrasi: `assets/art/`; skin vektor: `assets/ui/`.

Semua aset yang dirujuk disertakan di dalam proyek. Tidak ada unduhan saat game
berjalan. Daftar sumber dan lisensi tersedia pada `CREDITS.md`.
