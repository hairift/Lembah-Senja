class_name Warga
extends RefCounted

const NAMA := ["Sari","Ayu","Bima"]
const SUKA := ["Tomat","Cabai","Ikan"]
const KISAH := [
	["Warna merah selendang Mbah dari kulit kayu. Kamu masih ingat baunya?","Aku mau membatik aliran air yang baru. Temani aku ke hulu, ya?","Kusisakan selembar kain terbaik untukmu."],
	["Cabai tumbuh pelan, tapi harganya bagus di pasar.","Dulu aku menyimpan benih dalam kaleng biskuit. Mbah selalu tertipu!","Nanti sore mampir, ya. Aku baru bikin sambal."],
	["Ikan di muara suka bersembunyi di bawah perahu.","Mbah mengajariku membaca arah angin dari bau tanah.","Besok kita berangkat melaut sebelum matahari terbit?"]
]
var id:int
var tempat := 0
var posisi := Vector2.ZERO
var kegiatan := ""
var bergerak := false
var tujuan := Vector2.ZERO
var fase := -1

func _init(nomor:int) -> void:
	id = nomor

func jalan(menit:int,delta:float,semua:Array,pemain:Vector2,lokasi:int,pesta:bool) -> void:
	var jam := int(menit/60.0)
	var baru := 0 if jam<8 else 1 if jam<12 else 2 if jam<14 else 3 if jam<17 else 4 if jam<21 else 5
	if pesta and jam>=8 and jam<21:
		baru = 6
	if baru!=fase:
		fase = baru
		var asal := tempat
		tempat = [0,[1,1,2][id],1,[4,0,2][id],4,4,4][fase]
		tujuan = Vector2(330+id*140,315+40*(id%2))
		if tempat==0:
			tujuan = Vector2([144,670,760][id],248)
		elif fase==2:
			tujuan = Vector2(403+id*76,325)
		elif fase==5:
			tujuan.y = 268
		if asal!=tempat or posisi==Vector2.ZERO:
			posisi = Vector2(360+id*110 if tempat else [185,635,755][id],375 if tempat else 250)
	kegiatan = ["Jalan pagi","Bekerja","Mengobrol","Bekerja","Duduk","Tidur","Merayakan"][fase]
	if fase==2:
		kegiatan = [["Sudah panen?","Baru tadi!","Bagi, ya?"],["Ke laut?","Ayo!","Bawa jala."]][int(menit/6.0)%2][id]
	var dekat := tempat==lokasi and posisi.distance_to(pemain)<64
	if dekat and fase!=5:
		kegiatan = "Halo!"
	var arah := posisi.direction_to(tujuan)
	for lain in semua:
		if lain!=self and tempat==lain.tempat and posisi.distance_to(lain.posisi)<58:
			arah += lain.posisi.direction_to(posisi)*1.4
	bergerak = posisi.distance_to(tujuan)>3 and not dekat
	if bergerak:
		posisi += arah.normalized()*minf(50*delta,posisi.distance_to(tujuan))
		kegiatan = "Berjalan"
