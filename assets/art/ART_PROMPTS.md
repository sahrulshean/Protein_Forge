# Aset ilustrasi Protein Forge

Mode: image generation bawaan ChatGPT, memakai gambar referensi cetak biru
yang diberikan pengguna. Bukan API eksternal, tidak memerlukan kunci layanan.
Gambar sumber tidak diedit menggunakan pemrosesan piksel. Godot menggunakan
AtlasTexture dengan region individual; region disesuaikan untuk menghindari
sprite tetangga dan mempertahankan seluruh siluet.

## cell_factory.png

Prompt desain:
Create a new wide 16:9 illustration, a polished, hand-painted cartoon cellular
factory inspired by the provided reference. Lilac/purple walls, peach floor,
chunky orange pipes, cyan glass, soft blue light, dark purple outlines. Keep
the central 65 percent airy and uncluttered for an interactive game UI.
Concentrate machinery around the edges. No text, logo, UI, foreground
organelles, or characters. One continuous scene.

## organelle_atlas.png

Prompt desain:
Create a new transparent square sprite atlas with nine isolated sprites in a
3 by 3 grid. Center each with generous padding, no text, grid, labels, or ground
shadows. Match the reference's polished cartoon science factory style,
volumetric shading, and dark purple outlines. Row 1: blue two-subunit ribosome,
purple rough ER with blue ribosome dots, green Golgi. Row 2: violet transport
vesicle, orange cutaway mitochondrion with cristae, blue-violet lysosome with
granules. Row 3: pink plasma membrane secretory gate, cyan endosome with cargo,
original smiling young scientist with brown hair, blue goggles, white lab coat,
clipboard, pointing. Do not put faces on organelles.

Pemetaan indeks: 0 ribosom, 1 RE, 2 Golgi, 3 vesikel, 4 mitokondria,
5 lisosom, 6 membran, 7 endosom, 8 teknisi. Lihat `ui_kit.gd` untuk koordinat.
Ilustrasi bersifat skematis dan tidak mewakili struktur ultrasel yang presisi.

Kartu kargo protein level 5 memakai rantai geometri GDScript, sehingga berbeda
jelas dari ikon organel. Tangkapan dalam `evidence/` berasal dari game yang
berjalan, bukan hasil image generation.


## protein_forge_logo.png — 26 Oktober 2026

Ilustrasi transparan berdasarkan logo di blueprint pengguna. Dua baris teks
PROTEIN (kuning/oranye) dan FORGE (biru), huruf kartun tebal dengan highlight,
outline navy, tepi mesin, pipa, baut, dan roda gigi. Tidak memuat latar atau UI.
Dibuat dengan image generation bawaan; alpha asli dipertahankan.

## factory_stage.png — 26 Oktober 2026

Latar 16:9 pabrik sel kartun mengikuti blueprint: mesin ungu/pink, pipa tembaga,
kaca biru, outline tinta navy, lantai keemasan yang terbuka. Mesin terkonsentrasi
di belakang dan tepi. Tidak memuat teks, panel UI, karakter, atau konveyor
foreground. Konveyor dan organel yang bisa dimainkan dipasang di Godot.

## Skin dan font

`assets/ui/*.svg` dibuat sebagai kode vektor untuk tombol bergradasi, pinggir
mengilap, simpul lingkaran, serta ikon aksi. Bintang digambar oleh
`star_badges.gd`. Font Roboto Condensed disertakan secara offline; lisensi dan
sumbernya tercantum pada CREDITS. Screenshot pada evidence berasal dari
viewport nyata, bukan dari generator gambar.

## Rencana: logo ProteinFrorge (belum dibuat)

Status revisi 2.1.0: `protein_forge_logo.png` masih bertuliskan "PROTEIN FORGE".
Menyisipkan huruf "R" dengan menyambung piksel dicoba dianalisis dan ditolak:
huruf FORGE saling menempel, sehingga sambungan akan terlihat. Tidak ada alat
image-generation di lingkungan revisi. Nama resmi ditampilkan sebagai teks tajam
di panel menu, header, dan judul jendela.

Prompt untuk pembuatan ulang (pertahankan gaya logo lama):
Recreate the existing chunky cartoon game logo with the exact same style, colours,
pipes, gears and outline weight, but with the two-line wordmark "PROTEIN" (orange,
top) and "FRORGE" (blue, bottom). Transparent background, about 1620×970 px, no
other text. Spelling must be exactly P-R-O-T-E-I-N and F-R-O-R-G-E.
Ganti file dengan nama yang sama agar path `res://assets/art/protein_forge_logo.png` tetap berlaku.
