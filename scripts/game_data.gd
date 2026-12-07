class_name ForgeData
extends RefCounted
## Editable educational content. Stage IDs are also the validation contract.

const TOKENS: Dictionary = {
	"ribosome": {"name": "Ribosom", "short": "Ribosom", "sprite": 0, "color": "53cbff"},
	"rough_er": {"name": "RE kasar", "short": "RE kasar", "sprite": 1, "color": "bd90ff"},
	"golgi": {"name": "Badan Golgi", "short": "Golgi", "sprite": 2, "color": "97dc72"},
	"vesicle": {"name": "Vesikel transpor", "short": "Vesikel", "sprite": 3, "color": "c1a1ff"},
	"mitochondria": {"name": "Mitokondria", "short": "Mitokondria", "sprite": 4, "color": "ffb157"},
	"lysosome": {"name": "Lisosom", "short": "Lisosom", "sprite": 5, "color": "969bff"},
	"membrane": {"name": "Membran plasma", "short": "Membran", "sprite": 6, "color": "ff91bb"},
	"endosome": {"name": "Endosom", "short": "Endosom", "sprite": 7, "color": "6be1df"},
	"translation_start": {"name": "Mulai translasi", "short": "Mulai translasi", "sprite": 0, "color": "53cbff"},
	"signal_target": {"name": "Sinyal → RE (SRP)", "short": "Sinyal → RE", "sprite": 1, "color": "ffd66b"},
	"er_entry": {"name": "Masuk RE sambil translasi", "short": "Masuk RE", "sprite": 1, "color": "bd90ff"},
	"cargo_secreted": {"name": "Kargo A: larut untuk luar sel", "short": "Kargo A", "sprite": 3, "color": "ffcd61"},
	"cargo_membrane": {"name": "Kargo B: tertanam di membran", "short": "Kargo B", "sprite": 6, "color": "ff91bb"},
	"cargo_lysosomal": {"name": "Kargo C: enzim pengurai", "short": "Kargo C", "sprite": 5, "color": "6be1df"}
}

const LEVELS: Array[Dictionary] = [
	{
		"id": 1, "title": "Translation Bay", "tag": "KENALI ORGANEL", "mode": "select",
		"case": "mRNA asal inti berada di sitosol. Asam amino tersedia, tetapi polipeptida belum terbentuk.",
		"goal": "Pilih organel yang menerjemahkan mRNA tersebut.",
		"instruction": "Klik kartu, lalu klik slot kosong. Atau seret kartu ke slot.",
		"board_title": "Di mana translasi dimulai?", "board_note": "mRNA menjadi cetakan; asam amino dirangkai menjadi polipeptida.",
		"initial": [""], "expected": ["ribosome"], "editable": [0],
		"bank": ["ribosome", "golgi", "mitochondria", "lysosome"],
		"slot_names": ["Pembaca mRNA"], "diagnoses": [], "correct_diagnoses": [],
		"hints": ["Carilah tempat perakitan polipeptida.", "Organel ini memiliki subunit besar dan kecil.", "Pilih ribosom: ribosom membaca mRNA dan merangkai asam amino."],
		"learn": "Ribosom sitosolik menerjemahkan mRNA asal inti menjadi polipeptida. Mitokondria juga memiliki ribosom sendiri, tetapi bukan tujuan mRNA pada kasus ini."
	},
	{
		"id": 2, "title": "Rough ER Entry", "tag": "SUSUN TAHAP", "mode": "sequence",
		"case": "Protein yang sedang dibuat memiliki sinyal untuk masuk ke retikulum endoplasma (RE), menuju jalur sekresi.",
		"goal": "Susun tiga tahap masuk ke RE kasar.",
		"instruction": "Susun dari kiri ke kanan. Isi kartu yang salah dengan kartu pengganti.",
		"board_title": "Dari ribosom ke RE kasar", "board_note": "Pada jalur ini, masuk ke RE berlangsung saat translasi masih berjalan.",
		"initial": ["", "", ""], "expected": ["translation_start", "signal_target", "er_entry"], "editable": [0, 1, 2],
		"bank": ["er_entry", "golgi", "translation_start", "signal_target", "lysosome"],
		"slot_names": ["Tahap 1", "Tahap 2", "Tahap 3"], "diagnoses": [], "correct_diagnoses": [],
		"hints": ["Translasi dimulai pada ribosom di sitosol.", "Sinyal pada rantai yang tumbuh dikenali SRP (partikel pengenal sinyal), yang menargetkan kompleks ke RE.", "Urutan: mulai translasi → sinyal menuju RE → rantai masuk RE sambil translasi."],
		"learn": "Pada jalur sekresi yang disederhanakan ini, translasi dimulai di sitosol. Sinyal dan SRP mengarahkan ribosom ke RE; polipeptida masuk melalui translokon saat translasi berlanjut."
	},
	{
		"id": 3, "title": "Processing Error", "tag": "PERBAIKI URUTAN", "mode": "repair",
		"case": "Protein belum menjalani pelipatan awal. Catatan menunjukkan pemrosesan lanjutan terjadi lebih dahulu.",
		"goal": "Audit dan pulihkan urutan pemrosesan.",
		"instruction": "Seret kartu dari satu slot ke slot lain untuk menukar, atau gunakan kartu di bawah.",
		"board_title": "Audit jalur produksi", "board_note": "Skema jalur sekresi; tahap ribosom dan masuk RE dapat saling bertumpang tindih.",
		"initial": ["ribosome", "golgi", "vesicle", "rough_er", "membrane"],
		"expected": ["ribosome", "rough_er", "vesicle", "golgi", "membrane"], "editable": [1, 3],
		"bank": ["rough_er", "golgi", "lysosome"],
		"slot_names": ["Translasi", "Pemrosesan awal", "Transpor", "Modifikasi & sortir", "Ke luar sel"],
		"diagnoses": [], "correct_diagnoses": [],
		"hints": ["Protein sekresi masuk RE sebelum mencapai Golgi.", "RE kasar melakukan pemrosesan awal; Golgi memodifikasi dan menyortir.", "Tukar Golgi pada posisi 2 dengan RE kasar pada posisi 4."],
		"learn": "Protein jalur sekresi melewati RE sebelum Golgi. Vesikel membawa kargo antarkompartemen. Pada skema ini, panah Golgi ke membran merangkum transport pasca-Golgi melalui vesikel."
	},
	{
		"id": 4, "title": "Vesicle Transit Failure", "tag": "LENGKAPI KOMPONEN", "mode": "missing",
		"case": "Kargo telah diproses di RE. Golgi aktif, tetapi belum menerima muatan tersebut.",
		"goal": "Pasang pembawa kargo antara RE dan Golgi.",
		"instruction": "Isi slot yang kosong, lalu jalankan simulasi untuk memeriksa alurnya.",
		"board_title": "Jembatani pengiriman kargo", "board_note": "Yang dibawa vesikel adalah kargo protein, bukan mRNA.",
		"initial": ["rough_er", "", "golgi"], "expected": ["rough_er", "vesicle", "golgi"], "editable": [1],
		"bank": ["lysosome", "vesicle", "mitochondria", "ribosome"],
		"slot_names": ["Asal: RE kasar", "Pembawa kargo", "Tujuan: Golgi"], "diagnoses": [], "correct_diagnoses": [],
		"hints": ["RE dan Golgi adalah kompartemen bermembran yang berbeda.", "Pembawa ini bertunas dari membran dan dapat berfusi dengan target.", "Pasang vesikel transpor di antara RE kasar dan Golgi."],
		"learn": "Vesikel transpor memindahkan kargo protein dari RE menuju Golgi melalui jalur perantara. Membran vesikel berfusi dengan kompartemen tujuan."
	},
	{
		"id": 5, "title": "Golgi Sorting Center", "tag": "SORTIR KARGO", "mode": "sorting",
		"case": "Tiga kargo memiliki fungsi berbeda. Tentukan tujuannya berdasarkan karakteristik A, B, dan C.",
		"goal": "Cocokkan ketiga kargo dengan cabang tujuannya.",
		"instruction": "Letakkan setiap kartu kargo pada satu slot tujuan. Baca jalur kecil di bawah slot.",
		"board_title": "Satu pusat sortir, tiga tujuan", "board_note": "Golgi menyortir kargo; setiap cabang menggunakan transport vesikular.",
		"initial": ["", "", ""], "expected": ["cargo_secreted", "cargo_membrane", "cargo_lysosomal"], "editable": [0, 1, 2],
		"bank": ["cargo_membrane", "cargo_lysosomal", "cargo_secreted"],
		"slot_names": ["Luar sel", "Membran plasma", "Lisosom"], "diagnoses": [], "correct_diagnoses": [],
		"hints": ["Protein sekresi dilepas ke ruang di luar sel.", "Protein membran menjadi bagian membran; enzim lisosomal bekerja di lisosom.", "Kiri: A (sekresi). Tengah: B (membran). Kanan: C (enzim lisosomal melalui endosom)."],
		"learn": "Golgi mengarahkan protein sekresi ke luar sel, protein membran ke membran, serta enzim lisosomal melalui jalur endosomal menuju lisosom. Tidak semua protein sel melewati RE dan Golgi."
	},
	{
		"id": 6, "title": "Destination Error", "tag": "DIAGNOSIS & PERBAIKAN", "mode": "diagnose",
		"case": "Protein larut untuk luar sel sudah mencapai Golgi, tetapi tidak ditemukan di luar sel.",
		"goal": "Tentukan gangguannya dan ganti tujuan akhir.",
		"instruction": "Pilih satu diagnosis di atas jalur. Perbaiki slot tujuan, lalu uji simulasi.",
		"board_title": "Ke mana kargo harus dikirim?", "board_note": "Telusuri bukti dan tentukan gerbang yang sesuai untuk kargo larut.",
		"initial": ["ribosome", "rough_er", "vesicle", "golgi", "lysosome"],
		"expected": ["ribosome", "rough_er", "vesicle", "golgi", "membrane"], "editable": [4],
		"bank": ["lysosome", "endosome", "membrane", "mitochondria"],
		"slot_names": ["Translasi", "RE kasar", "Transpor", "Golgi", "Gerbang sekresi"],
		"diagnoses": [["translation", "Translasi gagal"], ["sorting", "Salah sortir tujuan"], ["energy", "Pasokan energi"]],
		"correct_diagnoses": ["sorting"],
		"hints": ["Rantai protein sudah terbentuk dan sudah mencapai Golgi.", "Masalah terletak pada keputusan tujuan pengiriman.", "Pilih salah sortir tujuan. Ganti lisosom dengan membran plasma untuk eksositosis."],
		"learn": "Protein sekresi larut dikemas dalam vesikel pasca-Golgi lalu dilepas melalui eksositosis di membran plasma. Mengirimnya ke jalur lisosomal akan menghasilkan tujuan yang keliru."
	},
	{
		"id": 7, "title": "Protein Forge Crisis", "tag": "TANTANGAN TERPADU", "mode": "crisis",
		"case": "Protein untuk luar sel tidak sampai. Beberapa catatan proses menunjukkan kondisi yang tidak normal.",
		"goal": "Tentukan gangguan dari bukti, lalu pulihkan jalur.",
		"instruction": "Diagnosis bisa lebih dari satu. Tukar organel, isi slot, dan perbaiki tujuan.",
		"board_title": "Pulihkan Protein Forge", "board_note": "Model jalur sekresi: gunakan bukti untuk mengaudit setiap tahap.",
		"initial": ["ribosome", "golgi", "", "rough_er", "vesicle", "endosome"],
		"expected": ["ribosome", "rough_er", "vesicle", "golgi", "vesicle", "membrane"], "editable": [1, 2, 3, 5],
		"bank": ["rough_er", "vesicle", "golgi", "membrane", "lysosome", "mitochondria"],
		"slot_names": ["Translasi", "Masuk RE", "Transpor I", "Pusat sortir", "Transpor II", "Eksositosis"],
		"diagnoses": [["order", "Urutan"], ["transport", "Transpor hilang"], ["destination", "Tujuan"], ["energy", "Energi"]],
		"correct_diagnoses": ["order", "transport", "destination"],
		"hints": ["Bandingkan catatan pemrosesan, transit, tujuan, dan energi.", "Periksa kompartemen pemrosesan awal, struktur pembawa bermembran, dan lokasi pelepasan protein larut.", "Pilih urutan, transpor hilang, dan tujuan. Jalur: ribosom → RE → vesikel → Golgi → vesikel → membran."],
		"learn": "Kamu memadukan translasi, masuk ke RE, transport vesikular, penyortiran Golgi, dan eksositosis. Jalur ini berlaku bagi protein yang ditargetkan ke sistem sekresi, bukan semua protein sel."
	}
]

const ARCHIVE: Array[Dictionary] = [
	{"token": "ribosome", "title": "Ribosom", "role": "Penerjemah kode", "body": "Membaca mRNA dan merangkai asam amino menjadi polipeptida. Ribosom yang membuat protein bertarget RE dapat menempel di RE selama translasi. Mitokondria juga memiliki ribosomnya sendiri."},
	{"token": "rough_er", "title": "Retikulum endoplasma kasar", "role": "Pintu jalur sekresi", "body": "Permukaannya ditempeli ribosom yang sedang membuat protein bertarget RE. Rantai masuk melalui translokon; pelipatan dan sebagian pemrosesan awal berlangsung di RE. Tidak semua protein masuk ke sini."},
	{"token": "vesicle", "title": "Vesikel transpor", "role": "Pembawa kargo", "body": "Kantong bermembran yang bertunas dari kompartemen asal dan mengantar kargo ke kompartemen tujuan. Kargonya dapat berupa protein larut atau protein membran. mRNA bukan kargo yang dikirim dari RE ke Golgi dalam kasus game ini."},
	{"token": "golgi", "title": "Badan Golgi", "role": "Modifikasi dan sortir", "body": "Menerima kargo dari jalur RE, melakukan modifikasi lebih lanjut, dan menyortirnya. Cabang keluaran dapat menuju membran plasma, sekresi, atau jalur endosomal menuju lisosom."},
	{"token": "membrane", "title": "Membran plasma", "role": "Batas dan gerbang sel", "body": "Memisahkan sitoplasma dan lingkungan luar. Saat vesikel sekresi berfusi, isi larutnya dilepas ke luar melalui eksositosis, sedangkan protein membran tertentu menjadi bagian membran."},
	{"token": "endosome", "title": "Endosom", "role": "Persimpangan pengiriman", "body": "Kompartemen pemilah dalam jalur endositosis dan transport intrasel. Enzim lisosomal dari Golgi melewati sistem endosomal sebelum mencapai lisosom; bukan langsung melompat dari Golgi ke lisosom."},
	{"token": "lysosome", "title": "Lisosom", "role": "Pencernaan intrasel", "body": "Organel dengan lingkungan asam dan enzim hidrolitik untuk menguraikan serta mendaur ulang bahan. Lisosom bukan tempat translasi dan bukan tujuan protein yang harus disekresikan ke luar sel."},
	{"token": "mitochondria", "title": "Mitokondria", "role": "Metabolisme energi", "body": "Berperan dalam produksi ATP dan proses metabolik lain. Memiliki DNA dan ribosom sendiri. Sebagian besar protein mitokondria dikodekan di inti, dibuat oleh ribosom sitosolik, lalu diimpor; tidak melalui rute sekresi yang dimainkan di sini."},
	{"token": "translation_start", "title": "mRNA, sinyal, dan protein", "role": "Dari informasi ke kargo", "body": "mRNA adalah cetakan informasi untuk ribosom. Polipeptida adalah hasil rangkaian asam amino. Pada jalur yang dimodelkan, sinyal pada rantai baru dikenali SRP untuk menargetkan kompleks ke RE. Ikon dan animasi game merupakan skema, bukan bentuk atau skala molekul yang tepat."}
]

static func level(number: int) -> Dictionary:
	return LEVELS[clampi(number - 1, 0, LEVELS.size() - 1)].duplicate(true)

static func token(id: String) -> Dictionary:
	return TOKENS.get(id, {"name": "Slot kosong", "short": "Pilih kartu", "sprite": -1, "color": "a599bb"})
