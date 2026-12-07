# Kredit dan sumber

**Protein Forge** · Proyek untuk Sahrul Amin · 24076067 · PTI UNP.
Implementasi GDScript, UI, materi, pengujian, dan aset disusun dengan bantuan
ChatGPT/Codex berdasarkan cetak biru visual yang diberikan pengguna.

## Materi biologi

Teks penjelasan ditulis ulang untuk konteks puzzle; tidak mengambil ilustrasi dari buku.

- Clark, M. A., Douglas, M., dan Choi, J. (2018). *Biology 2e*, OpenStax.
  Bab 4.3–4.4 dan 15.5. Materi diparafrasekan; ilustrasi buku tidak dipakai.
  https://openstax.org/books/biology-2e/pages/4-3-eukaryotic-cells
  https://openstax.org/books/biology-2e/pages/4-4-the-endomembrane-system-and-proteins
  https://openstax.org/books/biology-2e/pages/15-5-ribosomes-and-protein-synthesis
- Alberts et al. (2002). *Molecular Biology of the Cell*, edisi ke-4,
  NCBI Bookshelf: The Endoplasmic Reticulum; Transport from the Trans Golgi
  Network to Lysosomes. Dipakai sebagai rujukan penargetan RE dan jalur endosomal.
  https://www.ncbi.nlm.nih.gov/books/NBK26841/
  https://www.ncbi.nlm.nih.gov/books/NBK26844/

## Aset

- `assets/art/cell_factory.png` dan `organelle_atlas.png`: ilustrasi AI baru,
  dibuat memakai fitur image generation bawaan ChatGPT pada 25 Oktober 2026,
  dengan cetak biru pengguna sebagai arahan visual. Prompt dan pemetaan sprite
  tersedia di `assets/art/ART_PROMPTS.md`. Salinan blueprint acuan tersedia di `referensi/` sebagai dokumentasi.
- `assets/art/protein_forge_logo.png` dan `factory_stage.png`: ilustrasi AI baru
  dibuat pada 26 Oktober 2026 mengikuti blueprint yang diunggah pengguna.
  Logo merupakan aset bergambar; teks interaktif tetap dibuat oleh Godot.
- Rantai protein, panah, bintang, panel, dan skin SVG: geometri serta native UI
  Godot dalam source proyek. Angka, panah, dan bentuk skematis bukan data molekul.
- `assets/audio/*.wav`: nada pendek sintetis lokal, dibuat secara prosedural
  menggunakan gelombang sinus; tidak mengambil rekaman musik pihak ketiga.
- Font Roboto Condensed: The Roboto Condensed Project Authors, sumber Google Fonts.
  https://github.com/google/fonts/tree/main/ofl/robotocondensed
  Lisensi SIL Open Font License 1.1 di `assets/fonts/OFL_RobotoCondensed.txt`.
  Font Regular (400), SemiBold (600), dan ExtraBold (800) merupakan instance statis
  dari font variabel resmi, dibentuk memakai FontTools; atribusi dipertahankan.
- Font DejaVu Sans / DejaVu Sans Bold (fallback simbol): proyek DejaVu, turunan Bitstream Vera.
  Atribusi dan lisensi lengkap berada di `assets/fonts/LICENSE.txt`.
- Godot Engine: https://godotengine.org/ — MIT; engine tidak dibundel.

## Dokumentasi teknis

- Godot Control dan native drag/drop:
  https://docs.godotengine.org/en/stable/classes/class_control.html
- Penyimpanan lokal:
  https://docs.godotengine.org/en/stable/tutorials/io/saving_games.html

Paket merupakan proyek sumber yang dapat diimpor dan diedit untuk tugas ini.
Hak dan lisensi font pihak ketiga tetap mengikuti berkas lisensinya.
