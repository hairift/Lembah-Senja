class_name Warga
extends RefCounted

const NAMA := ["Sari","Ayu","Bima","Bu Ratih","Pak Darto","Jaya","Laras","Deni","Agus","Nisa","Intan"]
const SUKA := ["Tomat","Cabai","Ikan","Padi","Tomat","Tuna","Susu","Telur","Wol","Cabai","Tomat"]
const KISAH := [
	["Warna merah selendang Mbah dari kulit kayu. Kamu masih ingat baunya?","Aku mau membatik aliran air yang baru. Temani aku ke hulu, ya?","Kusisakan selembar kain terbaik untukmu."],
	["Cabai tumbuh pelan, tapi harganya bagus di pasar.","Dulu aku menyimpan benih dalam kaleng biskuit. Mbah selalu tertipu!","Nanti sore mampir, ya. Aku baru bikin sambal."],
	["Ikan di muara suka bersembunyi di bawah perahu.","Mbah mengajariku membaca arah angin dari bau tanah.","Besok kita berangkat melaut sebelum matahari terbit?"],
	["Mau belajar menenun?","Benang ungu ini dari kulit manggis.","Nanti kurajutkan syal untukmu."],
	["Dengar air di bawah jembatan?","Parit di hulu perlu dibersihkan.","Besok kita cek pintu air bersama."],
	["Tuna paling enak dibakar.","Tarik jala saat ombak surut.","Kapan ikut perahuku lagi?"],
	["Aku mengajar anak-anak membaca.","Mereka suka cerita tentang sawah.","Boleh kelas kami berkunjung?"],
	["Aroma bawang sudah tercium?","Telur terakhir kusimpan untuk nasi goreng.","Coba resep pepesku di dapur."],
	["Rantai sepedamu masih bagus?","Di bengkel ada suku cadang.","Motor itu kurakit sendiri."],
	["Aku membuka kedai sambal.","Cabai merah sedang laris.","Kamu selalu datang saat aku perlu bantuan."],
	["Selamat datang di studio TV Senja.","Siaran hari ini soal cuaca.","Kebunmu masuk berita sore ini!"]
]
const SAPA := ["Lihat batikku!","Cari benih?","Ayo mancing!","Mampir, Nak","Ke sawah?","Laut tenang","Pagi ceria!","Sudah makan?","Servis, yuk","Coba sambal?","Ada kabar!"]
const KERJA := [1,1,2,1,0,2,4,1,4,1,4]

func rupa() -> int:
	return id+2 if id<3 else id+13

var id:int
var tempat := 0
var posisi := Vector2.ZERO
var kegiatan := ""
var bergerak := false
var kiri := false
var jarak := 0.0
var tujuan := Vector2.ZERO
var fase := -1

func _init(nomor:int) -> void:
	id = nomor

func jalan(menit:int,delta:float,semua:Array,pemain:Vector2,lokasi:int,pesta:bool,melintas:bool=false) -> void:
	var jam := int(menit/60.0)
	var baru := 0 if jam<8 else 1 if jam<12 else 2 if jam<14 else 3 if jam<17 else 4 if jam<21 else 5
	if pesta and jam>=8 and jam<21:
		baru = 6
	if baru!=fase:
		fase = baru
		var asal := tempat
		tempat = [0 if id<3 else KERJA[id],KERJA[id],1 if id<6 else 4, [4,0,2,4,0,2,1,4,1,2,4][id],4,4,4][fase]
		var urutan := id
		if tempat==1 and fase!=2:
			urutan = [0,1,2,2,0,1,2,3,0,4,1][id]
		if tempat==2:
			urutan = [2,5,9].find(id)
		if tempat==0:
			tujuan = Vector2([141,630,754,0,293][id],252)
		else:
			tujuan = Vector2(252+(urutan%6)*92,273+int(urutan/6.0)*116)
		if asal!=tempat or posisi==Vector2.ZERO:
			posisi = tujuan+Vector2(26,0)
	kegiatan = ["Jalan pagi","Bekerja","Mengobrol","Bekerja","Duduk","Tidur","Merayakan"][fase]
	if fase==2:
		kegiatan = [["Sudah panen?","Baru tadi!","Bagi, ya?"],["Ke laut?","Ayo!","Bawa jala."]][int(menit/6.0)%2][id%3]
	var dekat := tempat==lokasi and posisi.distance_to(pemain)<64
	if dekat and fase!=5:
		kegiatan = SAPA[id]
	# Saat bekerja, berjalan bergantian di antara dua sisi lapak.
	var titik := tujuan
	if fase in [0,1,3,6]:
		var tahap := (int(menit/5.0)+id*3)%6
		var sisi := -1 if tahap<3 else 1
		if tempat==0:
			titik.x += sisi*(42 if id!=2 else 23)
		else:
			titik.x += sisi*14
			titik.y += [0,27,0,-10,20,14][tahap]
	if melintas and tempat==lokasi and posisi.distance_to(pemain)<85:
		dekat = false
		var menjauh := posisi-pemain
		if menjauh.length()<1:
			menjauh = Vector2.RIGHT
		titik = posisi+menjauh.normalized()*38
		titik.x = clampf(titik.x,104 if tempat==0 else 215,770)
		titik.y = clampf(titik.y,239,267) if tempat==0 else clampf(titik.y,241,412)
	var arah := posisi.direction_to(titik)
	for lain in semua:
		if lain!=self and tempat==lain.tempat and posisi.distance_to(lain.posisi)<58:
			arah += lain.posisi.direction_to(posisi)*1.4
	bergerak = posisi.distance_to(titik)>3 and not dekat
	if bergerak:
		var gerak := arah.normalized()*minf((43+id%4*4)*delta,posisi.distance_to(titik))
		if absf(gerak.x)>0.05:
			kiri = gerak.x<0
		jarak += gerak.length()
		posisi += gerak
		kegiatan = "Berjalan"
