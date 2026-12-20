class_name Kehidupan
extends RefCounted

const TANAMAN := ["Tomat","Padi","Cabai"]
const UMUR := [2,3,4]
const TERNAK := ["Ayam","Sapi","Domba","Kuda","Kerbau"]
const PRODUK := ["Telur","Susu","Wol"]
const HARGA := {"Tomat":35,"Padi":55,"Cabai":80,"Telur":22,"Susu":42,"Wol":46,"Ikan":30,"Tuna":65,"Nasi goreng":120,"Pepes":150}
const ACARA := ["Pasar Kaget","Sedekah Laut","Kirab Padi","Malam Lentera"]
const CERITA := [
	["Surat dari Mbah","Air dari bukit tak lagi mencapai sawah. Di balik surat Mbah ada gambar tiga tomat dan pesan, “Bawalah hasil pertamamu ke pasar. Sari tahu jalan ke hulu.”","Panen 3 tanaman"],
	["Peta di kain batik","Sari membuka selendang Mbah. Garis biru pada batiknya mengikuti aliran sungai sampai ke mercusuar. Di sana, nelayan menunggu bantuan.","Tangkap 2 ikan"],
	["Bekal gotong royong","Nelayan menemukan pintu air tertutup bambu. Para tetangga bersedia membukanya. Mereka hanya perlu bekal untuk mendaki.","Masak 1 hidangan"],
	["Bunyi kentongan","Butuh tiga orang untuk menarik tali pintu air. Ajak warga yang sudah mengenalmu untuk ikut naik ke bukit.","Berteman dengan 3 warga"],
	["Air pulang","Kentongan berbunyi tiga kali. Air berkilau di sela padi. Di ujung selendang, kamu menemukan sulaman baru bertuliskan namamu. Kini irigasi mengairi kebun setiap pagi.","Rawat lembah sesukamu"]
]
var data := {
	"nama":"Arif","rupa":0,"hari":1,"menit":420,"uang":450,"tenaga":100,
	"bibit":[10,6,4],"pakan":8,"petak":[],"hewan":[1,1,0,0,0],"rawat":[0,0,0,0,0],
	"isi":{},"hati":[0,0,0],"sapa":[0,0,0],"kado":[0,0,0],"pasangan":-1,"nikah":0,"anak":false,
	"panen":0,"ikan":0,"masak":0,"bab":0,"pesta":0,"musik":2,"laju":2,"irigasi":false,
	"kayu":0,"daerah":0,"bonus":false,"pungut":0,"motor":false
}

const TAMBAHAN := {"volume_kaki":1,"kirim":[0,0,0,0,0,0,0,0,0,0,0],"makan":[0,0,0],"analog":true,"efek":2,"pesan_malam":0}

func lengkapi(isi:Dictionary) -> void:
	isi.merge(TAMBAHAN.duplicate(true))
	for kunci in ["hati","sapa","kado"]:
		while isi[kunci].size()<11:
			isi[kunci].append(0)

func _init() -> void:
	lengkapi(data)
	for i in 48:
		data.petak.append([-1,0,false])
	for i in [0,1,2,12,13,14,8,9,10,20,21,22]:
		data.petak[i] = [0 if i%12<4 else 1,UMUR[0 if i%12<4 else 1] if i<12 else 1,true]

func musim() -> String:
	return ["Hujan","Pancaroba","Kemarau","Angin"][int((data.hari-1)%56/14.0)]

func cuaca(hari:int) -> String:
	var pola := [
		"Cerah Hujan Berawan Hujan Badai Kabut Cerah",
		"Hujan Angin Cerah Berawan Kabut Badai Cerah",
		"Cerah Cerah Angin Cerah Berawan Cerah Cerah",
		"Angin Kabut Berawan Angin Hujan Badai Cerah"]
	return pola[int((hari-1)%56/14.0)].split(" ")[(hari-1)%7]

func hujan(hari:int) -> bool:
	return cuaca(hari) in ["Hujan","Badai"]

func waktu_makan() -> int:
	return 0 if data.menit<660 else 1 if data.menit<1020 else 2

func santap() -> String:
	var i := waktu_makan()
	if data.makan[i]==data.hari:
		return "Sudah makan. Bekal berikutnya tersedia nanti."
	data.makan[i] = data.hari
	data.tenaga = mini(100,data.tenaga+25)
	return "Bekal habis disantap. Tenaga %d/100"%data.tenaga

func acara(hari:int) -> String:
	return ACARA[int(hari/7.0-1)%4] if hari%7==0 else ""

func tambah(barang:String,jumlah:int=1) -> void:
	data.isi[barang] = data.isi.get(barang,0)+jumlah

func garap(i:int,alat:int) -> String:
	var p:Array = data.petak[i]
	var siap:bool = p[0]>=0 and p[1]>=UMUR[p[0]]
	if siap:
		tambah(TANAMAN[p[0]])
		data.panen += 1
		data.petak[i] = [-2,0,false]
		return "+1 "+TANAMAN[p[0]]
	if alat==0 and p[0]==-1:
		p[0] = -2
	elif alat in [1,2,3] and p[0]==-2:
		if data.bibit[alat-1]<=0:
			return "Beli bibit di pasar."
		data.bibit[alat-1] -= 1
		p[0] = alat-1
		p[2] = hujan(data.hari) or data.irigasi
	elif alat==4 and p[0]>=0:
		if p[2]:
			return "Sudah basah. Tumbuh setelah tidur."
		p[2] = true
	else:
		if p[0]>=0:
			return "%s • %d/%d hari • %s"%[TANAMAN[p[0]],p[1],UMUR[p[0]],"basah" if p[2] else "perlu air"]
		return "Pilih bibit." if p[0]==-2 else "Cangkul tanah dulu."
	data.tenaga -= 1
	return ["Tanah gembur","Tomat ditanam","Padi ditanam","Cabai ditanam","Sudah disiram"][alat]

func tidur(pingsan:bool=false) -> String:
	for p in data.petak:
		if p[0]>=0:
			if p[2]:
				p[1] = mini(p[1]+1,UMUR[p[0]])
			p[2] = hujan(data.hari+1) or data.irigasi
	data.hari += 1
	data.menit = 360
	data.tenaga = 65 if pingsan else 100
	if pingsan:
		data.uang = maxi(0,data.uang-50)
	if data.pasangan>=0 and data.hari-data.nikah>=7 and not data.anak:
		data.anak = true
		return "Keluargamu menyambut si kecil, Senja!"
	return "Kamu pingsan. Biaya perawatan 50 koin." if pingsan else "Selamat pagi, "+data.nama+"!"

func kemajuan() -> int:
	return [data.panen,data.ikan,data.masak,data.hati.filter(func(n): return n>=2).size(),0][data.bab]

func simpan(slot:int) -> bool:
	var jalur := "user://kebun%d.dat"%slot
	var berkas := FileAccess.open(jalur+".baru",FileAccess.WRITE)
	if not berkas:
		return false
	berkas.store_var(data)
	berkas.flush()
	var aman := berkas.get_error()==OK
	berkas.close()
	if not aman:
		return false
	var folder := DirAccess.open("user://")
	if FileAccess.file_exists(jalur) and folder.copy(jalur,jalur+".bak")!=OK:
		return false
	return folder.rename(jalur+".baru",jalur)==OK

func muat(slot:int) -> bool:
	for akhiran in ["",".bak"]:
		var berkas := FileAccess.open("user://kebun%d.dat%s"%[slot,akhiran],FileAccess.READ)
		if berkas:
			var isi = berkas.get_var()
			if isi is Dictionary and isi.has_all(["hati","sapa","kado"]):
				lengkapi(isi)
			if isi is Dictionary and isi.has_all(data.keys()) and isi.petak.size()==48:
				data = isi
				return true
	return false
