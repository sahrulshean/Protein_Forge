extends RefCounted
## Parallel, authored items. Not a validated psychometric instrument.
const COMPETENCIES = ["Fungsi ribosom", "Penargetan RE", "Urutan pemrosesan", "Transpor vesikular", "Penyortiran kargo", "Diagnosis distribusi", "Integrasi jalur"]
const PRE = [
	["mRNA asal inti tersedia di sitosol, tetapi rantai asam amino tidak terbentuk. Komponen mana yang perlu diperiksa?", ["Ribosom sitosolik", "Golgi", "Lisosom"], 0, "Ribosom membaca mRNA dan merangkai asam amino."],
	["Rantai protein yang sedang tumbuh memiliki sinyal menuju RE. Apa yang terjadi berikutnya pada jalur yang dimodelkan?", ["Rantai menuju lisosom", "SRP membantu menargetkan kompleks ke RE", "Golgi membaca mRNA"], 1, "SRP mengenali sinyal dan membantu mengarahkan kompleks ke RE saat translasi berlangsung."],
	["Protein sekresi memerlukan pelipatan awal dan modifikasi lanjutan. Urutan kompartemen yang sesuai?", ["Golgi lalu RE", "Lisosom lalu Golgi", "RE lalu Golgi"], 2, "Pemrosesan awal di RE mendahului modifikasi lanjutan di Golgi."],
	["Kargo protein telah masuk RE. Apa yang membawanya menuju Golgi?", ["mRNA", "Vesikel transpor", "Ribosom bebas"], 1, "Vesikel membawa kargo protein melalui jalur antarkompartemen."],
	["Sebuah protein harus menjadi bagian membran plasma. Ke mana kargo diarahkan?", ["Membran plasma", "Ruang luar sebagai protein larut", "Lisosom"], 0, "Protein membran dikirim menuju membran dan menjadi bagian membran."],
	["Protein larut sudah terbentuk dan melewati Golgi, tetapi ditemukan di jalur endosomal, bukan luar sel. Gangguan paling sesuai?", ["Translasi gagal", "mRNA tidak terbentuk", "Penyortiran tujuan keliru"], 2, "Bukti menunjukkan produksi berhasil, tetapi tujuan distribusi tidak sesuai."],
	["Protein larut perlu disekresikan. Jalur ringkas mana yang sesuai?", ["Ribosom → Golgi → RE → lisosom", "Ribosom/RE → vesikel → Golgi → vesikel → membran", "Ribosom → lisosom → inti"], 1, "Protein sekretori memasuki RE, menuju Golgi melalui transpor vesikular, lalu dilepas di membran plasma."]
]
const POST = [
	["Sel memiliki cetakan mRNA asal inti dan asam amino. Produksi polipeptida terhenti. Peran apa yang hilang?", ["Penyortiran Golgi", "Pembacaan mRNA oleh ribosom", "Penguraian oleh lisosom"], 1, "Translasi berlangsung pada ribosom; mRNA menjadi cetakan, bukan kargo protein."],
	["Sinyal RE baru muncul pada polipeptida yang belum selesai. Langkah yang sesuai?", ["SRP menargetkan kompleks ribosom ke RE", "mRNA dikirim ke Golgi dalam vesikel", "Ribosom langsung masuk lisosom"], 0, "SRP membantu penargetan ke RE saat translasi masih berlangsung."],
	["Kargo dijadwalkan untuk modifikasi lanjut sebelum pemrosesan awal. Perbaikan apa yang sesuai?", ["Hilangkan RE", "Dahulukan Golgi", "Dahulukan pemrosesan di RE"], 2, "RE melakukan pelipatan dan pemrosesan awal sebelum kargo mencapai Golgi."],
	["Golgi aktif tetapi kargo tertahan di RE. Struktur yang perlu diperiksa terlebih dahulu?", ["Vesikel transpor", "DNA inti", "Ribosom mitokondria"], 0, "Vesikel memungkinkan transpor kargo menuju kompartemen berikutnya."],
	["Enzim akan bekerja menguraikan bahan dalam lisosom. Jalur tujuan yang tepat setelah Golgi?", ["Luar sel", "Sistem endosomal menuju lisosom", "Inti sel"], 1, "Enzim lisosomal melewati sistem endosomal menuju lisosom."],
	["Protein untuk luar sel ditemukan pada jalur internal. Translasi, transpor menuju Golgi, dan energi normal. Diagnosis yang sesuai?", ["Tidak ada ribosom", "Tidak ada ATP", "Kesalahan pengarahan kargo setelah Golgi"], 2, "Bukti menempatkan gangguan pada penentuan tujuan setelah Golgi."],
	["Protein sekresi gagal diproses, berpindah, dan dilepas. Pilih perbaikan jalur secara terpadu.", ["Golgi → RE → inti", "Ribosom → lisosom → Golgi", "Ribosom/RE → vesikel → Golgi → vesikel → membran"], 2, "Jalur sekretori melibatkan RE, Golgi, transpor vesikular, dan eksositosis. Tidak semua protein melewati jalur ini."]
]
static func items(kind: String) -> Array:
	return POST if kind == "post" else PRE

static func score(kind: String, answers: Array) -> int:
	var count: int = 0
	var questions: Array = items(kind)
	for index: int in range(mini(answers.size(), questions.size())):
		if int(answers[index]) == int(questions[index][2]): count += 1
	return count
