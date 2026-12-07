# Pengujian

## Versi 2.1.0 (revisi polish) — dijalankan 7 Des 2026, Godot 4.7.1-stable

| Suite | 2.0.0 asli | 2.1.0 |
|---|---|---|
| Import editor headless | tanpa error | tanpa error |
| `tests/run_tests.gd` | 117/4 gagal (save tidak termuat) | 121/0 |
| `tests/ui_checks.gd` | 41/2 gagal (akar sama) | 44/0 (+ pratinjau editor hilang saat runtime) |
| `tests/blueprint_ui_checks.gd` | 49/0 | 50/0 (+ test diagnosis salah tanpa animasi) |
| `tests/resolution_checks.gd` (1024×768, 1280×720, 1366×768, 1600×900, 1920×1080, 2560×1440) | — | 11/0 per ukuran |

Hasil JSON: `evidence/polish_revision/`. Sebelum: `evidence/polish_revision/before_v2.0.0/`. Detail: `REVISI_POLISH.md` §9–§11.
Belum diuji: GPU nyata (FPS), Windows/macOS, uji pengguna.

---

## Catatan versi 2.0.0 (riwayat)

Status: runtime belum diuji. Binary Godot tidak tersedia dalam lingkungan revisi. Suite lama dipertahankan dan disesuaikan dengan aturan baru. Hasil sebelumnya disimpan di evidence/baseline_v1.1, bukan bukti versi ini.

## Uji regresi manual setelah membuka Godot
| Skenario | Harapan | Aktual |
|---|---|---|
| F5, menu Help, tutorial | Menu terbuka, tutorial menerima klik/drag dan umpan balik tanpa mengubah bintang | Belum diuji |
| Level 1 Run tanpa kartu | Modal lengkapi, percobaan 0 | Belum diuji |
| Level 1 pilih Golgi | Feedback salah, hint tetap 0, susunan tetap | Belum diuji |
| Buka Petunjuk 4 kali | Tingkat maksimal 3, tidak ada penalti tambahan | Belum diuji |
| Reset papan | Riwayat sesi tetap | Belum diuji |
| L3 klik dua slot / drag | Pertukaran berhasil | Belum diuji |
| L6 diagnosis kosong dan salah | Kosong tidak dipenalti; salah tidak menjalankan animasi sukses | Belum diuji |
| L5 kargo A/B/C | Tiga cabang sesuai dan terpisah | Belum diuji |
| L7 | Tidak ada jalur solusi lengkap sebelum berhasil/hint akhir | Belum diuji |
| Setelah L7 | Rangkuman, tidak otomatis kembali L7 | Belum diuji |
| Tab selama modal | Fokus tetap di modal, Esc menutup sesuai konteks | Belum diuji |
| Asesmen awal/akhir | Skor 0–7, pembahasan, penyimpanan, selisih | Belum diuji |
| Save/load 1.1/2.0, reset terpisah | Progres terbaik tetap; data lokal terpisah | Belum diuji |
| Resolusi 1280×720, 1366×768, 1024×768 | UI terbaca, tidak tumpang tindih | Belum diuji |

## Uji pengguna dan materi (rencana, belum dilaksanakan)
Guru Biologi: nilai akurasi istilah, kasus, solusi, feedback, dan model visual (1–4 + alasan/koreksi). Siswa SMA: amati pemahaman instruksi, kelancaran klik/drag, navigasi, feedback, keterbacaan, penyelesaian level (1–4 + catatan). Minta izin yang sesuai dan jangan kumpulkan data pribadi yang tidak diperlukan. Jika asesmen dipakai, catat jumlah peserta aktual, kondisi uji, pre/post lengkap, serta batasan instrumen. Jangan menafsirkan perubahan sebagai bukti kausal tanpa rancangan evaluasi yang memadai.
