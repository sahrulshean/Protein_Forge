class_name ForgePuzzle
extends RefCounted
## No scene or UI dependencies: the same rules drive play and automated checks.

var spec: Dictionary
var placements: Array = []
var diagnoses: Array[String] = []
var attempts: int = 0
var mistakes: int = 0
var hints_used: int = 0
var completed: bool = false
var result: Dictionary = {}

func _init(level_number: int = 1) -> void:
	spec = ForgeData.level(level_number)
	placements = spec.initial.duplicate()

func place(index: int, token_id: String) -> bool:
	if completed or not spec.editable.has(index):
		return false
	if token_id != "" and not spec.bank.has(token_id):
		return false
	placements[index] = token_id
	return true

func move(from_index: int, to_index: int) -> bool:
	if completed or from_index == to_index:
		return false
	if not spec.editable.has(from_index) or not spec.editable.has(to_index):
		return false
	var old: String = placements[to_index]
	placements[to_index] = placements[from_index]
	placements[from_index] = old
	return true

func choose_diagnosis(id: String) -> void:
	if completed:
		return
	var valid: bool = false
	for item: Array in spec.diagnoses:
		if item[0] == id:
			valid = true
	if not valid:
		return
	if diagnoses.has(id):
		diagnoses.erase(id)
	else:
		if spec.mode != "crisis":
			diagnoses.clear()
		diagnoses.append(id)

func reset_board() -> void:
	if completed:
		return
	placements = spec.initial.duplicate()
	diagnoses.clear()
	# Reset changes the board only; it cannot erase attempts or used hints.

func hint() -> String:
	if not completed:
		hints_used = mini(spec.hints.size(), hints_used + 1)
	return spec.hints[maxi(0, hints_used - 1)]

func inspect_answer() -> Dictionary:
	for index: int in range(placements.size()):
		if placements[index] == "":
			return {"ok": false, "kind": "incomplete", "slot": index, "title": "Ada komponen yang kosong", "message": "Isi slot “%s” terlebih dahulu. Gunakan kartu komponen di bawah jalur." % spec.slot_names[index]}
	if not spec.correct_diagnoses.is_empty() and diagnoses.is_empty():
		return {"ok": false, "kind": "incomplete", "slot": -1, "title": "Diagnosis belum dipilih", "message": "Pilih diagnosis berdasarkan bukti sebelum menjalankan simulasi."}
	if diagnoses.size() != spec.correct_diagnoses.size():
		return diagnosis_error()
	for id: String in spec.correct_diagnoses:
		if not diagnoses.has(id):
			return diagnosis_error()
	for index: int in range(placements.size()):
		if placements[index] != spec.expected[index]:
			return {"ok": false, "kind": "slot", "slot": index, "title": "Jalur belum bekerja", "message": feedback(index)}
	return {"ok": true, "kind": "success", "slot": -1, "title": "Sistem kembali aktif!", "message": spec.learn}

func diagnosis_error() -> Dictionary:
	var message: String = "Kargo sudah terbentuk dan mencapai Golgi. Bukti ini tidak mendukung kegagalan translasi; periksa catatan tujuan dan kondisi energi."
	if spec.mode == "crisis":
		message = "Bandingkan semua catatan pemrosesan, perpindahan kargo, tujuan akhir, dan kondisi energi. Pilih hanya gangguan yang didukung bukti."
	return {"ok": false, "kind": "diagnosis", "slot": -1, "title": "Periksa diagnosis", "message": message}

func feedback(index: int) -> String:
	var id: String = placements[index]
	match int(spec.id):
		1:
			match id:
				"golgi": return "Golgi memodifikasi dan menyortir protein yang datang dari RE. mRNA pada kasus ini perlu diterjemahkan oleh ribosom sitosolik."
				"mitochondria": return "Mitokondria berperan dalam metabolisme energi dan punya ribosom sendiri. Namun mRNA asal inti pada kasus ini diterjemahkan oleh ribosom di sitosol."
				"lysosome": return "Lisosom menguraikan bahan dengan enzim, bukan membaca mRNA. Cari organel yang merangkai asam amino."
		2: return "Urutan tahap belum tepat. Translasi dimulai di sitosol; sinyal dan SRP menargetkan kompleks ke RE. Rantai kemudian masuk RE saat translasi berlanjut."
		3: return "Urutan RE dan Golgi masih tertukar. Protein pada jalur sekresi masuk RE terlebih dahulu, baru dibawa menuju Golgi untuk pemrosesan dan sortir berikutnya."
		4: return "%s bukan pembawa kargo dari RE ke Golgi. Dibutuhkan kantong bermembran yang bertunas dan berfusi: vesikel transpor." % ForgeData.token(id).name
		5: return "Kargo pada cabang “%s” belum sesuai. Protein sekresi menuju luar sel; protein membran menuju membran; enzim lisosomal menuju jalur endosomal dan lisosom." % spec.slot_names[index]
		6: return "Tujuan akhir belum memungkinkan sekresi ke luar sel. Arahkan vesikel pasca-Golgi ke membran plasma, tempat eksositosis melepaskan kargo larut."
		7:
			if index == 1 or index == 3: return "Urutan RE dan Golgi belum pulih. Tempatkan RE sebelum Golgi pada jalur protein sekresi."
			if index == 2: return "Kargo masih membutuhkan vesikel transpor untuk berpindah dari RE menuju Golgi."
			return "Tujuan akhir protein sekresi adalah gerbang eksositosis di membran plasma. Endosom dan lisosom melayani jalur tujuan lain."
	return "Periksa kembali fungsi komponen dan urutan jalurnya."

func submit() -> Dictionary:
	if completed:
		return result.duplicate(true)
	result = inspect_answer()
	if result.kind == "incomplete":
		return result.duplicate(true)
	attempts += 1
	if result.ok:
		completed = true
		result.score = maxi(40, 100 - 10 * mistakes - 5 * hints_used)
		result.stars = 3 if mistakes == 0 and hints_used == 0 else (2 if result.score >= 70 else 1)
	else:
		mistakes += 1
	return result.duplicate(true)
