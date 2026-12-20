extends Node2D

const K = preload("res://skrip/kehidupan.gd")
const W = preload("res://skrip/warga.gd")
const KEBUN = preload("res://seni/kebun.png")
const DESA = preload("res://seni/desa.png")
const LOGO = preload("res://seni/logo.png")
const ATLAS = preload("res://seni/atlas.png")
const LOKASI := ["Kebun Senja","Pasar Wangi","Teluk Biru","Rumah","Kota Aruna"]
const LAGU := ["Carefree","Life of Riley","Easy Lemon","Wallpaper","Porch Swing Days - slower","Batty McFaddin","Fluffing a Duck","Monkeys Spinning Monkeys"]
const HITAM := Color("442235")
const SUSU := Color("fff0c4")
const EMAS := Color("ffc451")
const HIJAU := Color("285743")
const AREA := Rect2(0,0,960,540)
const LAHAN := Rect2(216,286,528,176)
const HEWAN := [Vector2(83,152),Vector2(169,163),Vector2(239,154),Vector2(116,203),Vector2(210,205)]
var hidup := K.new()
var d:Dictionary = hidup.data
var warga := range(W.NAMA.size()).map(func(i): return W.new(i))
var layar := "judul"
var tombol:Array = []
var pemain := Vector2(480,259)
var tujuan := pemain
var setelah := Callable()
var alat := 0
var naik := -1
var orang := 0
var slot := 1
var waktu := 0.0
var detik := 0.0
var kabar := ""
var batas := 0.0
var lagu := 0
var suara := AudioStreamPlayer.new()
var nama := LineEdit.new()
var bergerak := false
var kiri := false
var titik := Vector2.ZERO
var gambar := []
var daftar := []
var baru := true
const GERAK = preload("res://seni/gerak.png")
const IKON := ["Tas","Peta","Jurnal","Menu","Kalender","Warga","Keluarga","Bengkel","Pengaturan","Panduan","Kredit","Pakaian","Simpan","Tomat","Padi","Cabai","Telur","Susu","Wol","Ikan","Tuna","Nasi","Pepes","Ayam","Sapi","Domba","Kuda","Kerbau","Sepeda","Motor","Cangkul","Siram","Kandang","Koin","Makan","Tidur","Nonton","Masak","Hadiahkan","Lamar","Pancing","Jual","Pakan","Slot","Pasar","Rumah","Kota","Teluk","Kebun","Cerah","Badai","Hujan","Kabut","Berawan","Angin","Volume","Analog","Tuntaskan","Tanya"]
var ikon := {}
var efek := preload("res://skrip/suasana.gd").new()
var analog := Vector2.ZERO
var digeser := false
var skala := Vector2.ONE
var aksi := ""
var mulai_aksi := 0.0
var durasi := 0.0
var tujuan_aksi := Vector2.ZERO
var topik := 0
var mulai_tv := 0.0
var jeda_tv := -1.0
var langkah := 0.0
var jarak_roda := 0.0
var gerak_desa := preload("res://skrip/gerak_desa.gd").new()
var tepi := Vector2.ZERO

func pusat() -> Vector2:
	return Vector2(89-tepi.x,389+tepi.y)

func adegan(jenis:String,lama:float) -> void:
	aksi = jenis
	durasi = lama
	mulai_aksi = waktu
	tujuan_aksi = pemain
	analog = Vector2.ZERO
	digeser = false
	bergerak = false
	buka("")

func _ready() -> void:
	add_child(efek)
	for k in IKON:
		ikon[k] = load("res://ikon/"+k+".svg")
	add_child(suara)
	suara.finished.connect(berikut)
	add_child(nama)
	nama.visible = false
	nama.placeholder_text = "Nama petani"
	nama.max_length = 12
	nama.size = Vector2(280,46)
	nama.add_theme_font_size_override("font_size",22)
	nama.alignment = HORIZONTAL_ALIGNMENT_CENTER
	nama.text_submitted.connect(func(_teks): nama.release_focus())
	get_viewport().size_changed.connect(atur_ukuran)
	atur_ukuran()
	var kolom := [[0,314,626,940,1254],[0,314,621,933,1254],[0,305,618,950,1254],[0,314,622,940,1254]]
	var baris := [0,340,638,941,1254]
	for i in 16:
		var y := i>>2
		var x := i%4
		gambar.append(Rect2(kolom[y][x],baris[y],kolom[y][x+1]-kolom[y][x],baris[y+1]-baris[y]))
	for i in range(1,4):
		var simpanan := K.new()
		daftar.append(simpanan.data if simpanan.muat(i) else {})
	putar()
	if "--potret" in OS.get_cmdline_user_args():
		potret()

func atur_ukuran() -> void:
	position = ((get_viewport_rect().size-AREA.size)/2).floor()
	skala = get_viewport_rect().size/AREA.size
	tepi = position
	if OS.has_feature("android"):
		var aman := DisplayServer.get_display_safe_area()
		var ukuran := DisplayServer.screen_get_size()
		var lekuk := maxi(aman.position.x,ukuran.x-aman.end.x)
		tepi.x -= minf(46,lekuk*get_viewport_rect().size.x/ukuran.x)
	nama.position = Vector2(340,187)

func berikut() -> void:
	lagu = (lagu+1)%LAGU.size()
	putar()

func putar() -> void:
	suara.stream = load("res://musik/"+LAGU[lagu]+".mp3")
	suara.stream.loop = false
	suara.volume_db = [-80,-22,-14,-6][d.musik]
	if DisplayServer.get_name()!="headless":
		suara.play()

func buka(menu:String) -> void:
	layar = menu
	suara.volume_db = [-80,-22,-14,-6][d.musik]-(7 if menu in ["bicara","tv"] else 0)
	if menu=="tv":
		mulai_tv = waktu
		jeda_tv = -1
		efek.mainkan("berita")
	digeser = false
	analog = Vector2.ZERO
	bergerak = false
	nama.visible = menu=="profil"
	setelah = Callable()
	tujuan = pemain
	tombol.clear()

func info(pesan:String) -> void:
	kabar = pesan
	batas = waktu+2.3

func simpan() -> void:
	if hidup.simpan(slot):
		daftar[slot-1] = d.duplicate(true)
		info("Tersimpan di slot %d"%slot)
	else:
		info("Gagal menyimpan. Periksa ruang perangkat.")

func _notification(apa:int) -> void:
	if apa==NOTIFICATION_APPLICATION_PAUSED and layar not in ["judul","slot","profil","timpa"]:
		simpan()
	if apa==NOTIFICATION_WM_GO_BACK_REQUEST:
		kembali()

func kembali() -> void:
	if aksi!="":
		return
	match layar:
		"judul": get_tree().quit()
		"slot","profil","timpa": buka("judul")
		"": buka("menu")
		_: buka("")

func _unhandled_input(e:InputEvent) -> void:
	if aksi!="":
		return
	if e is InputEventMouseMotion and digeser:
		analog = ((e.position-position-pusat())/48).limit_length()
		return
	if e is InputEventMouseButton and not e.pressed and digeser:
		analog = Vector2.ZERO
		digeser = false
		tujuan = pemain
		return
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode==KEY_ESCAPE:
			kembali()
		elif layar=="" and e.keycode>=KEY_1 and e.keycode<=KEY_5:
			alat = e.keycode-KEY_1
	if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
		var p:Vector2 = e.position-position
		if layar=="" and d.analog and pusat().distance_to(p)<63:
			digeser = true
			analog = ((p-pusat())/48).limit_length()
			setelah = Callable()
			tujuan = pemain
			return
		for i in range(tombol.size()-1,-1,-1):
			if tombol[i][0].has_point(p):
				var pilihan:Callable = tombol[i][1]
				efek.mainkan("pilih","menu")
				pilihan.call()
				return
		if layar=="":
			ketuk(e.position/skala)

func _process(delta:float) -> void:
	waktu += delta
	queue_redraw()
	efek.proses(delta,d,hidup.cuaca(d.hari),bergerak,naik,layar=="")
	if aksi!="":
		if waktu-mulai_aksi>=durasi:
			var selesai := aksi
			aksi = ""
			if selesai=="tidur":
				istirahat()
		return
	if layar!="":
		return
	gerak_desa.proses(delta)
	detik += delta*d.laju
	if detik>=1:
		d.menit += int(detik)
		detik = fmod(detik,1)
		if d.menit>=1260:
			tidur_malam()
			return
		if d.menit>=1200 and d.pesan_malam!=d.hari:
			d.pesan_malam = d.hari
			info("Pukul 21.00 kamu akan pulang untuk tidur.")
	for w in warga:
		w.jalan(d.menit,delta,warga,pemain,d.daerah,d.hari%7==0,naik>=0 and bergerak)
	var arah := Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	if digeser:
		arah = analog if analog.length()>0.16 else Vector2.ZERO
	if arah!=Vector2.ZERO:
		pergi(pemain+arah*24)
	elif digeser:
		tujuan = pemain
	bergerak = tujuan.distance_to(pemain)>1
	if bergerak:
		var awal := pemain
		if absf(tujuan.x-pemain.x)>0.1:
			kiri = tujuan.x<pemain.x
		pemain = pemain.move_toward(tujuan,delta*(analog.length() if digeser else 1.0)*(136 if naik<0 else 250 if naik!=11 else 340))
		var jarak := pemain.distance_to(awal)
		langkah += jarak/136.0
		jarak_roda += jarak
		efek.pijak(jarak,d.daerah,naik)
	elif setelah.is_valid():
		var tugas := setelah
		setelah = Callable()
		tugas.call()
	if d.tenaga<=0:
		istirahat(true)

func pergi(p:Vector2,aksi:Callable=Callable()) -> void:
	var zona:Rect2 = [Rect2(186,242,575,230),Rect2(245,209,470,220),Rect2(150,190,660,210),Rect2(160,239,697,205),Rect2(232,268,496,192)][d.daerah]
	tujuan = p.clamp(zona.position,zona.end)
	if d.daerah==0 and p.y<270 and (p.x<186 or p.x>761):
		tujuan = Vector2(clampf(p.x,40,772),251)
	setelah = aksi
	titik = tujuan

func pindah(lokasi:int) -> void:
	d.daerah = lokasi
	if lokasi==3:
		naik = -1
	pemain = Vector2(480,259 if lokasi==0 else 364)
	buka("")

func tidur_malam() -> void:
	batas = 0
	if d.daerah!=3:
		pindah(3)
	adegan("tidur",2.4)

func istirahat(pingsan:bool=false) -> void:
	var pesan := hidup.tidur(pingsan)
	pindah(3)
	simpan()
	if kabar.begins_with("Tersimpan"):
		info(pesan)

func ketuk(p:Vector2) -> void:
	for w in warga:
		if w.tempat==d.daerah and not (w.id==d.pasangan and d.menit>=1200) and ((w.posisi-p)*skala-Vector2(0,28)).length()<34:
			pergi(w.posisi+Vector2(38,0),bicara.bind(w.id))
			return
	match d.daerah:
		0:
			if LAHAN.has_point(p):
				var sel := Vector2i((p-LAHAN.position)/44)
				pergi(LAHAN.position+Vector2(sel)*44+Vector2(22,39),bertani.bind(sel.x+12*sel.y))
				return
			if p.y<225 and p.x<294:
				buka("ternak")
				return
			if p.y<235 and p.x<660:
				pergi(Vector2(480,244),pindah.bind(3))
				return
			if p.x>770:
				pergi(Vector2(754,250),pancing)
				return
			if p.x<180 and p.y>270:
				pungut()
				return
		1:
			if p.y<205 or p.x<235 or p.x>720:
				buka("pasar")
				return
		2:
			if p.y>395:
				pergi(p,pancing)
				return
		3:
			if d.pasangan>=0 and d.menit>=1200 and p.distance_to(Vector2(240,313))<42:
				bicara(d.pasangan)
				return
			if p.y<250 or p.x<155:
				buka(["tidur","tv","dapur"][mini(2,int(maxf(p.x,0)/320))])
				return
			if p.y>444:
				pindah(0)
				return
		4:
			if p.y<264:
				buka("pesta")
				return
	pergi(p)

func bertani(i:int) -> void:
	var tenaga:int = d.tenaga
	var pesan := hidup.garap(i,alat)
	if d.tenaga!=tenaga or pesan.begins_with("+"):
		naik = -1
		adegan("panen" if pesan.begins_with("+") else ["gali","tanam","tanam","tanam","air"][alat],0.52)
		efek.mainkan("air" if aksi=="air" else "gali")
	info(pesan)

func pungut() -> void:
	if d.pungut==d.hari:
		info("Cari ranting lagi besok.")
		return
	d.pungut = d.hari
	d.kayu += 2
	d.tenaga -= 1
	info("+2 kayu dari sekitar sumur")

func pancing() -> void:
	naik = -1
	adegan("pancing",1.35)
	efek.mainkan("air")
	var ikan := "Tuna" if d.daerah==2 and randf()<0.5 else "Ikan"
	hidup.tambah(ikan)
	d.ikan += 1
	d.tenaga -= 3
	info("+1 "+ikan)

func bicara(i:int) -> void:
	if warga[i].fase==5:
		info(W.NAMA[i]+" sedang tidur.")
		return
	topik = 0
	efek.mainkan("sapa","aksi",0.76+i*0.055)
	orang = i
	if d.sapa[i]!=d.hari:
		d.sapa[i] = d.hari
		d.hati[i] += 1
	buka("bicara")

func kotak(r:Rect2,warna:Color=SUSU) -> void:
	var gaya := StyleBoxFlat.new()
	gaya.bg_color = warna
	gaya.border_color = HITAM
	gaya.set_border_width_all(3)
	gaya.set_corner_radius_all(9)
	gaya.shadow_offset = Vector2(0,3)
	gaya.shadow_size = 1
	gaya.shadow_color = Color("3e2022bb")
	draw_style_box(gaya,r)
	draw_line(r.position+Vector2(10,5),r.position+Vector2(r.size.x-10,5),Color(1,1,1,0.3),2)

func teks(isi:String,x:float,y:float,ukuran:int=18,warna:Color=HITAM,lebar:float=900) -> void:
	var huruf := ThemeDB.fallback_font
	while ukuran>12 and huruf.get_string_size(isi,HORIZONTAL_ALIGNMENT_LEFT,-1,ukuran).x>lebar:
		ukuran -= 1
	var awal := Vector2(x-lebar/2,y+ukuran*0.34).round()
	draw_string_outline(huruf,awal,isi,HORIZONTAL_ALIGNMENT_CENTER,lebar,ukuran,2,warna)
	draw_string(huruf,awal,isi,HORIZONTAL_ALIGNMENT_CENTER,lebar,ukuran,warna)

func lambang(k:String,p:Vector2,s:float=30) -> void:
	if ikon.has(k):
		draw_texture_rect(ikon[k],Rect2(p-Vector2.ONE*s/2,Vector2.ONE*s),false)

func tekan(r:Rect2,label:String,tindakan:Callable,warna:Color=SUSU) -> void:
	kotak(r,warna)
	var k := label.get_slice(" ",0)
	if label.begins_with("5 "):
		k = label.split(" ")[2] if "bibit" in label else "Pakan"
	k = {"Kendaraan":"Sepeda","Turun":"Sepeda","Rumahku":"Rumah","Balai":"Kota","Ke":"Kebun","Ganti":"Pakaian","Buka":"Peta","Cara":"Panduan","Bekal":"Makan","Pulang":"Rumah","Mulai":"Slot","Lanjutkan":"Simpan","Beli":"Motor","Rakit":"Bengkel"}.get(k,k)
	var ruang := 39 if ikon.has(k) else 0
	if ruang:
		lambang(k,Vector2(r.position.x+23,r.get_center().y))
	var bagian := label.split("   /   ")
	var sisa := 92 if bagian.size()>1 else 0
	var warna_teks := SUSU if warna==HIJAU else HITAM
	teks(bagian[0],r.get_center().x+(ruang-sisa)*0.5,r.get_center().y,17,warna_teks,r.size.x-ruang-sisa-13)
	if sisa:
		var harga := bagian[1].strip_edges()
		var x := r.end.x-52
		draw_rect(Rect2(x-41,r.position.y+9,83,r.size.y-18),Color("ca883333"))
		if harga.is_valid_int():
			lambang("Koin",Vector2(x-24,r.get_center().y),22)
			teks(harga,x+11,r.get_center().y,17,HITAM,47)
		else:
			teks(harga,x,r.get_center().y,15,HITAM,80)
	tombol.append([r,tindakan])

func sosok(i:int,kaki:Vector2,ukuran:float,balik:bool=false) -> void:
	var r := Rect2((kaki-Vector2(ukuran/2,ukuran)).round(),Vector2.ONE*ukuran)
	if balik:
		r.size.x *= -1
	if i>=16:
		bingkai_gerak(i-8,r)
	else:
		draw_texture_rect_region(ATLAS,r,gambar[i])

func bingkai_gerak(i:int,r:Rect2) -> void:
	var tinggi := [0,298,610,939,1254]
	var y := i>>2
	draw_texture_rect_region(GERAK,r,Rect2(i%4*313,tinggi[y],313,tinggi[y+1]-tinggi[y]))

func tokoh(i:int,kaki:Vector2,gerak:bool,kendaraan:int=-1) -> void:
	bayangan(kaki)
	# Titik kaki mengikuti dunia, tetapi proporsi tokoh selalu tetap.
	if kendaraan==10:
		gerak_desa.sepeda(self,kaki*skala-position,kiri,i,jarak_roda)
		draw_set_transform(-position,0,skala)
		return
	draw_set_transform(kaki*skala-position-kaki)
	gambar_tokoh(i,kaki,gerak,kendaraan)
	draw_set_transform(-position,0,skala)

func gambar_tokoh(i:int,kaki:Vector2,gerak:bool,kendaraan:int) -> void:
	var tinggi := 70.0+sin(waktu*4)
	if gerak and i<2 and kendaraan<0:
		var r := Rect2(kaki-Vector2(36,72),Vector2(72,72))
		if kiri:
			r.size.x *= -1
		bingkai_gerak(i*4+[0,1,2,3,2,1][int(langkah*15)%6],r)
		return
	if gerak and kendaraan in [8,9]:
		kaki.y -= absf(sin(jarak_roda*PI/18))*2
	if kendaraan>=0:
		var arah := -1 if kiri else 1
		if kendaraan==11:
			sosok(kendaraan,kaki+Vector2(0,6),90,not kiri)
			for sisi in [-1,1]:
				var pusat_roda := kaki+Vector2(sisi*26,-13)
				for j in 5:
					var sudut := j*TAU/5+langkah*arah*15
					draw_line(pusat_roda,pusat_roda+Vector2.from_angle(sudut)*12,Color("e8ebe5cc"),1.3)
			if gerak:
				for j in 5:
					var a := fposmod(waktu*1.8+j*0.2,1.0)
					draw_circle(kaki+Vector2(-arah*(38+52*a),-19-a*27),4+9*a,Color(0.87,0.88,0.93,0.68*(1-a)))
		else:
			gerak_desa.hewan(self,kendaraan-5,kaki*skala-position,kiri,jarak_roda if gerak else 10.0,false,103)
			draw_set_transform(kaki*skala-position-kaki)
		if gerak and kendaraan<10:
			for j in 3:
				draw_circle(kaki+Vector2(-arah*(26+j*9),-absf(sin(waktu*7+j))*9),4,Color("ffd48e88"))
		# Dudukan motor dan punggung tunggangan memiliki tinggi berbeda.
		var pinggul := kaki-Vector2(arah*4,47 if kendaraan==11 else 63 if kendaraan==8 else 56)
		var kaki_depan := pinggul+Vector2(arah*6,17)
		var lutut := pinggul+Vector2(arah*12,6)
		for bagian in [[pinggul,lutut],[lutut,kaki_depan]]:
			draw_line(bagian[0],bagian[1],HITAM,9)
			draw_line(bagian[0],bagian[1],Color("665046"),6)
		draw_line(kaki_depan,kaki_depan+Vector2(arah*7,0),HITAM,7)
		var sumber := Rect2(314,0 if i==0 else 298,313,190)
		var kursi := Rect2(pinggul-Vector2(34,40),Vector2(68,42))
		if kiri:
			kursi.size.x *= -1
		draw_texture_rect_region(GERAK,kursi,sumber)
		return
	sosok(i,kaki,tinggi,kiri and i<2)

func tampil_aksi() -> void:
	var t := clampf((waktu-mulai_aksi)/durasi,0,1)
	var ayun := sin(t*PI)
	var p := tujuan_aksi
	if aksi=="tidur":
		var lompat := minf(1,t*2.7)
		p = p.lerp(Vector2(87,241),lompat)-Vector2(0,96*sin(lompat*PI))
		sosok(d.rupa,p,76)
		if lompat>=1:
			kotak(Rect2(30,195,110,96),Color("af463a"))
			for y in 4:
				draw_line(Vector2(36,209+y*21),Vector2(133,209+y*21),EMAS,4)
			teks("Z z z",146,157-20*t,24,SUSU)
			draw_rect(AREA,Color(0.05,0.05,0.15,t*0.77))
		return
	if aksi=="pancing" and d.daerah==2:
		p = Vector2(p.x,397)
	var tangan := p+Vector2(13,-33)
	bayangan(p)
	bingkai_gerak(d.rupa*4+1,Rect2(p-Vector2(37,72-8*ayun),Vector2(73,72)))
	match aksi:
		"gali":
			var ujung := tangan+Vector2.from_angle(-1.68+ayun*2.58)*42
			draw_line(tangan,ujung,HITAM,7)
			draw_line(tangan,ujung,Color("d99d51"),4)
			draw_line(ujung+Vector2(-9,6),ujung+Vector2(8,-7),Color("697083"),9)
			if t>0.42:
				for j in 6:
					draw_circle(p+Vector2(34+(j-3)*32*(t-0.42),-sin((t-0.42)*5)*(11+j*3)),3,Color("824326"))
		"air":
			lambang("Siram",tangan,33)
			for j in 10:
				var v := fposmod(2*t+j*0.1,1.0)
				draw_circle(tangan+Vector2(8+v*22,33*v*v),2.5,Color.SKY_BLUE)
		"masak":
			lambang("Masak",tangan+Vector2(16,0),51)
			draw_line(tangan+Vector2(sin(19*t)*16,-25),tangan+Vector2(11,4),HITAM,4)
			for j in 4:
				var v := fposmod(2*t+j*0.25,1.0)
				draw_circle(tangan+Vector2(9+sin(v*9)*7,-10-47*v),5+4*v,Color(1,1,1,1-v))
		"pancing":
			var ujung := tangan+Vector2(45,-50+25*ayun)
			var pelampung := Vector2(825,307) if d.daerah==0 else p+Vector2(93,43)
			pelampung = tangan.lerp(pelampung,minf(1,ayun*2.2))
			draw_line(tangan,ujung,HITAM,4)
			draw_line(ujung,pelampung,Color.WHITE,1.6)
			draw_arc(pelampung,10+sin(t*24)*4,0,TAU,20,Color.WHITE,2)
			draw_circle(pelampung,5,Color.TOMATO)
			if t>0.7:
				lambang("Ikan",pelampung,31)
		_:
			lambang("Slot" if aksi=="tanam" else "Jual",tangan+Vector2(4,-24*ayun))

func bayangan(p:Vector2) -> void:
	draw_set_transform(p*skala-position,0,Vector2(1,0.32))
	draw_circle(Vector2.ZERO,23,Color("361f2f73"))
	draw_set_transform(-position,0,skala)

func _draw() -> void:
	tombol.clear()
	var penuh := Rect2(-position,get_viewport_rect().size)
	draw_set_transform(-position,0,skala)
	if layar in ["judul","slot","profil","timpa"]:
		draw_texture_rect(KEBUN,AREA,false)
		draw_rect(AREA,Color("20162c66"))
		draw_set_transform(Vector2.ZERO)
		if layar=="judul":
			draw_texture_rect(LOGO,Rect2(240,10,480,320),false)
			tekan(Rect2(342,340,276,54),"Mulai berkebun",pilih_slot.bind(true),EMAS)
			tekan(Rect2(342,406,276,54),"Lanjutkan",pilih_slot.bind(false),HIJAU)
			teks("MUHAMMAD ARIF TRIYANA    •    v0.3.0",480,502,15,SUSU)
		else:
			menu_awal()
	else:
		if d.daerah==0:
			draw_texture_rect(KEBUN,AREA,false)
			kebun()
		else:
			var n:int = d.daerah-1
			draw_texture_rect_region(DESA,AREA,Rect2(n%2*836,(n>>1)*470,836,470))
		for w in warga:
			if w.tempat==d.daerah and not (w.id==d.pasangan and d.menit>=1200):
				if w.bergerak:
					gerak_desa.warga(self,w)
				else:
					tokoh(w.rupa(),w.posisi,false)
				var selisih:Vector2 = (w.posisi-pemain)*skala
				var geser := Vector2.ZERO
				if absf(selisih.x)<76 and selisih.y>0 and selisih.y<110:
					geser.x = -78 if selisih.x<=0 else 78
				draw_set_transform(w.posisi*skala-position-w.posisi+geser)
				var kata:String = w.kegiatan if w.kegiatan not in ["Berjalan","Jalan pagi","Bekerja"] else W.NAMA[w.id]
				draw_rect(Rect2(w.posisi-Vector2(45,99),Vector2(90,23)),Color("382032de"))
				teks(kata,w.posisi.x,w.posisi.y-88,14,SUSU,85)
				draw_set_transform(-position,0,skala)
		if d.daerah==3:
			if d.pasangan>=0 and d.menit>=1200:
				tokoh(warga[d.pasangan].rupa(),Vector2(240,344),false)
			if d.anak:
				sosok(1,Vector2(315,350),43)
		if bergerak:
			draw_arc(tujuan,13,0,TAU,20,SUSU,3)
		if aksi=="":
			tokoh(d.rupa,pemain,bergerak,naik)
		else:
			tampil_aksi()
		if d.daerah!=3:
			cuaca()
			if d.daerah==0 and d.menit>=1110 and not hidup.hujan(d.hari):
				gerak_desa.kunang(self)
		draw_set_transform(Vector2.ZERO)
		if aksi!="tidur":
			hud()
		if layar!="":
			draw_rect(penuh,Color("2115289c"))
			tombol.clear()
			menu()
	if waktu<batas:
		var y := 106-tepi.y if layar=="" else 508.0
		kotak(Rect2(225,y-19,510,38),HIJAU)
		teks(kabar,480,y,17,SUSU,490)

func kebun() -> void:
	for i in 5:
		if d.hewan[i] and naik!=i+5:
			gerak_desa.kandang(self,i,HEWAN[i])
	for i in 48:
		var p:Array = d.petak[i]
		var sudut := LAHAN.position+Vector2(i%12,floori(i/12.0))*44
		var r := Rect2(sudut,Vector2.ONE*44)
		if p[0]==-1:
			draw_rect(r.grow(-1),Color("ffee992e"))
			draw_rect(r.grow(-1),Color("79522670"),false,2)
			continue
		draw_rect(r,Color("693b2e"))
		draw_rect(r.grow(-1),Color("855035") if p[2] else Color("ba7643"))
		for j in 7:
			draw_rect(Rect2(sudut+Vector2(4+(j*11+i)%34,5+(j*13+i)%33),Vector2(5,3)),Color("572b264e"))
		if p[0]>=0:
			var siap:bool = p[1]>=K.UMUR[p[0]]
			sosok(13+p[0] if siap else 12,sudut+Vector2(22,42),50 if siap else 24+6*p[1])
			if not p[2] and not siap:
				draw_circle(sudut+Vector2(36,8),4,Color.SKY_BLUE)

func cuaca() -> void:
	if d.menit>=1020:
		draw_rect(AREA,Color(0.68,0.22,0.06,0.19))
	if d.menit>=1110:
		draw_rect(AREA,Color(0.04,0.06,0.25,minf(0.56,(d.menit-1110)/300.0)))
	var jenis := hidup.cuaca(d.hari)
	if jenis in ["Kabut","Berawan","Angin"]:
		draw_rect(AREA,Color("d3e5ed61") if jenis=="Kabut" else Color("3844752b"))
		if jenis=="Angin":
			for i in 19:
				lambang("Angin",Vector2(fposmod(i*135+waktu*168,960),i*27+sin(waktu+i)*12),21)
	if jenis=="Badai":
		draw_rect(AREA,Color("16244766"))
		if efek.petir<0.22:
			draw_polyline(PackedVector2Array([Vector2(631,0),Vector2(557,94),Vector2(599,86),Vector2(548,166)]),SUSU,5)
	if hidup.hujan(d.hari):
		draw_rect(AREA,Color("3b507239"))
		for i in (315 if jenis=="Badai" else 125):
			var p := Vector2(fposmod(i*173-waktu*55,960),fposmod(i*219+waktu*387,540))
			draw_line(p,p+Vector2(-2,10),Color("c1eeff99"),1.6)

func hud() -> void:
	var x := 14-tepi.x
	var kanan := 946+tepi.x
	var y := 13-tepi.y
	var bawah := 473+tepi.y
	var sela := minf(121.0,(kanan-x-321)/5.0)
	kotak(Rect2(x,y,215,66))
	sosok(d.rupa,Vector2(x+34,y+65),60)
	teks(d.nama,x+134,y+21,18,HITAM,136)
	draw_rect(Rect2(x+69,y+39,133,14),HITAM)
	draw_rect(Rect2(x+71,y+41,1.29*d.tenaga,10),Color("68ba48"))
	tekan(Rect2(x+226,y,181+minf(tepi.x,0),62),LOKASI[d.daerah],buka.bind("peta"),HIJAU)
	var cuaca_hari := hidup.cuaca(d.hari)
	var jam := Rect2(kanan-366-minf(tepi.x,0),y,224+minf(tepi.x,0),63)
	kotak(jam)
	lambang(cuaca_hari,jam.position+Vector2(32,31),40)
	teks("Hari %d   %02d:%02d"%[d.hari,int(d.menit/60.0),d.menit%60],jam.position.x+jam.size.x/2+24,y+20,19,HITAM,jam.size.x-63)
	teks(cuaca_hari+" hari ini",jam.position.x+jam.size.x/2+24,y+44,15,HIJAU,jam.size.x-63)
	tombol.append([jam,buka.bind("kalender")])
	kotak(Rect2(kanan-132,y,132,63),EMAS)
	lambang("Koin",Vector2(kanan-105,y+31),32)
	teks(str(d.uang),kanan-46,y+31,20,HITAM,79)
	for i in 4:
		var r := Rect2(kanan-79,120+84*i,79,76)
		kotak(r)
		lambang(["Tas","Peta","Jurnal","Menu"][i],r.get_center()-Vector2(0,11),36)
		teks(["Tas","Peta","Jurnal","Menu"][i],r.get_center().x,r.end.y-16,16)
		tombol.append([r,buka.bind(["tas","peta","jurnal","menu"][i])])
	var makan := hidup.waktu_makan()
	tekan(Rect2(430,y,138,62),"Bekal "+["pagi","siang","malam"][makan] if d.makan[makan]!=d.hari else "Makan selesai",santap,EMAS if d.makan[makan]!=d.hari else SUSU)
	if d.analog:
		draw_circle(pusat(),59,Color("26172c72"))
		draw_arc(pusat(),56,0,TAU,48,Color("fff4c893"),3)
		draw_circle(pusat()+analog*35,24,Color("ffdfa5e6"))
		draw_arc(pusat()+analog*35,24,0,TAU,36,HITAM,3)
	tekan(Rect2(x,bawah,148,54),"Turun" if naik>=0 else "Kendaraan",kendaraan)
	if d.daerah==0:
		for i in 5:
			var r := Rect2(476+(i-2.5)*sela,bawah,sela-6,54)
			tekan(r,["Cangkul","Tomat","Padi","Cabai","Siram"][i],pilih_alat.bind(i),EMAS if i==alat else SUSU)
		tekan(Rect2(kanan-157,bawah,157,54),"Kandang",buka.bind("ternak"),HIJAU)
	else:
		tekan(Rect2(362,bawah,236,54),["","Jual beli","Pancing","Rumahku","Balai kota"][d.daerah],pancing if d.daerah==2 else buka.bind(["","pasar","","rumah","pesta"][d.daerah]),EMAS)
		tekan(Rect2(kanan-175,bawah,175,54),"Ke kebun",pindah.bind(0))

func santap() -> void:
	info(hidup.santap())

func kendaraan() -> void:
	if naik>=0:
		naik = -1
	elif d.daerah==3:
		info("Keluar rumah dahulu.")
	else:
		buka("kendaraan")

func pilih_alat(i:int) -> void:
	alat = i
	if i in [1,2,3]:
		info("%d bibit tersisa"%d.bibit[i-1])

func pilih_slot(mulai:bool) -> void:
	baru = mulai
	buka("slot")

func pilih(i:int) -> void:
	slot = i+1
	if baru:
		hidup = K.new()
		d = hidup.data
		nama.text = d.nama
		buka("profil" if daftar[i].is_empty() else "timpa")
	elif hidup.muat(slot):
		d = hidup.data
		mulai(false)
	else:
		info("Slot ini kosong.")

func mulai(pertama:bool) -> void:
	if pertama:
		d.nama = nama.text.strip_edges() if nama.text.strip_edges()!="" else "Arif"
	gerak_desa = preload("res://skrip/gerak_desa.gd").new()
	naik = -1
	alat = 0
	warga = range(W.NAMA.size()).map(func(i): return W.new(i))
	pindah(d.daerah)
	suara.volume_db = [-80,-22,-14,-6][d.musik]
	if pertama:
		simpan()
		batas = 0
		buka("jurnal")

func bingkai(judul:String) -> void:
	kotak(Rect2(142,43,676,434),Color("ffe6ac"))
	kotak(Rect2(163,60,634,59),HIJAU)
	teks(judul,459,89,25,SUSU,525)
	tekan(Rect2(741,66,49,46),"×",kembali,EMAS)

func baris(teks_baris:String,i:int) -> void:
	teks(teks_baris,480,150+30*i,19,HITAM,597)

func opsi(i:int,label:String,aksi:Callable,utama:bool=false) -> void:
	tekan(Rect2(178+i%2*308,142+floori(i/2.0)*63,296,53),label,aksi,EMAS if utama else SUSU)

func lebar(i:int,label:String,aksi:Callable) -> void:
	tekan(Rect2(180,142+i*63,600,52),label,aksi,EMAS)

func menu_awal() -> void:
	match layar:
		"slot":
			bingkai("Pilih lahan baru" if baru else "Lanjutkan kisah")
			for i in 3:
				var s:Dictionary = daftar[i]
				var r := Rect2(180,150+i*95,600,81)
				kotak(r,SUSU)
				if s.is_empty():
					lambang("Slot",Vector2(230,r.get_center().y),52)
				else:
					sosok(s.rupa,Vector2(230,r.end.y-6),68)
				teks("Lahan %d"%[i+1],335,r.get_center().y,21)
				teks("Belum ditanami" if s.is_empty() else "%s    •    Hari %d"%[s.nama,s.hari],530,r.get_center().y,18,HIJAU,218)
				if not s.is_empty():
					lambang("Koin",Vector2(669,r.get_center().y),26)
					teks(str(s.uang),722,r.get_center().y,17,HITAM,70)
				tombol.append([r,pilih.bind(i)])
		"timpa":
			bingkai("Mulai lagi?")
			baris("Kebun lama di slot %d akan diganti saat kamu mulai."%slot,2)
			lebar(3,"Ya, buat petani baru",buka.bind("profil"))
		"profil":
			bingkai("Petani baru")
			baris("Siapa namamu?",0)
			for i in 2:
				sosok(i,Vector2(335+i*290,347),107)
				tekan(Rect2(225+290*i,346,220,46),["Jaket biru","Caping"][i],func(): d.rupa=i,EMAS if d.rupa==i else SUSU)
			tekan(Rect2(331,405,298,51),"Pulang ke lembah",mulai.bind(true),HIJAU)

func menu() -> void:
	match layar:
		"menu":
			bingkai("Lembah Senja   •   Slot %d"%slot)
			for i in 8:
				opsi(i,["Kalender","Warga","Keluarga","Bengkel","Pengaturan","Panduan","Kredit","Pakaian"][i],buka.bind(["kalender","warga","keluarga","bengkel","atur","panduan","kredit","baju"][i]))
			opsi(8,"Simpan",simpan,true)
			opsi(9,"Simpan & ke judul",ke_judul)
		"baju":
			bingkai("Lemari")
			for i in 2:
				sosok(i,Vector2(320+i*310,322),165)
				opsi(6+i,["Jaket biru","Caping"][i],func(): d.rupa=i; buka(""))
		"panduan":
			bingkai("Catatan Mbah")
			var panduan := ["Ketuk tanah untuk berjalan. Ketuk tanaman matang untuk panen.","Pilih Cangkul, ketuk petak kosong, pilih bibit, lalu ketuk lagi.","Siram tiap hari. Titik biru berarti tanaman masih perlu air.","Ketuk sumur untuk kayu, sungai untuk ikan, warga untuk menyapa.","Ketuk Jurnal untuk menyelesaikan bab dan menerima hadiah.","Lewat Peta, kunjungi pasar untuk belanja atau menjual hasil.","Tidur di rumah sebelum pukul 21.00 dan jaga tenaga.","Simpanan otomatis dibuat saat tidur. Simpan manual lewat Menu."]
			for i in panduan.size():
				baris(panduan[i],i)
			lebar(4,"Buka peta",buka.bind("peta"))
		"atur":
			bingkai("Pengaturan")
			opsi(0,"Volume musik   •   "+["Mati","Pelan","Sedang","Keras"][d.musik],volume)
			opsi(1,"Volume efek   •   "+["Mati","Pelan","Sedang","Keras"][d.efek],func(): d.efek=(d.efek+1)%4)
			lebar(1,"Lagu berikutnya   •   "+LAGU[lagu],berikut)
			lebar(2,"Jam desa   •   %d menit per detik"%d.laju,func(): d.laju=d.laju%4+1)
			lebar(3,"Paket bonus Lombok   •   "+("Aktif" if d.bonus else "Nonaktif"),func(): d.bonus=not d.bonus)
			opsi(8,"Analog   •   "+("Aktif" if d.analog else "Nonaktif"),func(): d.analog=not d.analog)
			opsi(9,"Volume langkah   •   "+["Mati","Lembut","Sedang","Jelas"][d.volume_kaki],func(): d.volume_kaki=(d.volume_kaki+1)%4)
		"kredit":
			bingkai("Lembah-Senja   •   0.3.0")
			baris("© Muhammad Arif Triyana   •   Godot Engine 4.5.1",0)
			baris("Musik oleh Kevin MacLeod (incompetech.com)",2)
			for i in 4:
				baris(LAGU[i*2]+"   /   "+LAGU[i*2+1],3+i)
			baris("https://creativecommons.org/licenses/by/4.0/",7)
			lebar(4,"Lisensi mesin dan komponen",lisensi)
		"peta":
			bingkai("Peta perjalanan")
			for i in 5:
				var kot := Rect2(180+i%3*202,137+floori(i/3.0)*155,192,99)
				if i==0:
					draw_texture_rect(KEBUN,kot,false)
				else:
					draw_texture_rect_region(DESA,kot,Rect2((i-1)%2*836,((i-1)>>1)*470,836,470))
				tombol.append([kot,pindah.bind(i)])
				tekan(Rect2(kot.position.x,kot.end.y,192,45),LOKASI[i],pindah.bind(i),EMAS if i==d.daerah else SUSU)
			teks("Ketuk lokasi",681,348,19)
			teks("untuk pergi",681,374,19)
		"jurnal":
			var bab:Array = K.CERITA[d.bab]
			bingkai("Bab %d   •   "%[d.bab+1]+bab[0])
			draw_multiline_string(ThemeDB.fallback_font,Vector2(186,155),bab[1],HORIZONTAL_ALIGNMENT_LEFT,585,17,4,HITAM)
			kotak(Rect2(179,245,601,67))
			lambang(["Tomat","Ikan","Masak","Warga","Tuntaskan"][d.bab],Vector2(219,279),41)
			teks(bab[2],440,272,19,HITAM,385)
			if d.bab<4:
				var target:int = [3,2,1,3][d.bab]
				var jumlah := mini(target,hidup.kemajuan())
				teks("%d dari %d"%[jumlah,target],698,276,18,HIJAU)
				draw_rect(Rect2(258,292,362,8),Color("dbbd8a"))
				draw_rect(Rect2(258,292,362.0*jumlah/target,8),HIJAU)
				if jumlah>=target:
					lebar(3,"Tuntaskan bab   •   +150 koin",bab_baru)
				else:
					lebar(3,["Ke kebun","Pancing di Teluk Biru","Masak di rumah","Warga desa"][d.bab],buka.bind("warga") if d.bab==3 else pindah.bind([0,2,3,0][d.bab]))
			lebar(4,"Cara bermain",buka.bind("panduan"))
		"kalender":
			bingkai("Musim "+hidup.musim()+"   •   Tahun %d"%[1+int((d.hari-1)/56.0)])
			var awal:int = d.hari-(d.hari-1)%28
			for i in 28:
				var r := Rect2(188+i%7*84,139+floori(i/7.0)*57,78,51)
				kotak(r,EMAS if awal+i==d.hari else Color("addce1") if hidup.hujan(awal+i) else SUSU)
				teks(str(awal+i)+("*" if i%7==6 else ""),r.get_center().x,r.get_center().y)
			baris("Biru = hujan    •    * = festival di Kota Aruna",8)
			baris("Berikutnya   •   "+hidup.acara(d.hari+(7-d.hari%7)%7),9)
		"pesta":
			bingkai("Balai Kota Aruna")
			if d.hari%7==0:
				baris(hidup.acara(d.hari),1)
				baris("Seluruh warga hadir mulai pukul 08.00 sampai 21.00.",3)
				lebar(3,"Ikut perayaan",festival)
			else:
				baris("Alun-alun kembali meriah setiap tujuh hari.",2)
				lebar(3,"Lihat kalender",buka.bind("kalender"))
		"kendaraan":
			bingkai("Pilih kendaraan")
			for i in 4:
				var indeks:int = [10,11,8,9][i]
				sosok(indeks,Vector2(318+i%2*315,213+(i>>1)*154),83)
				tekan(Rect2(179+i%2*310,218+(i>>1)*154,291,51),["Sepeda","Motor","Kuda","Kerbau"][i],tunggang.bind(indeks))
		"warga","bicara","keluarga":
			sosial()
		_:
			ekonomi()

func ke_judul() -> void:
	simpan()
	if kabar.begins_with("Tersimpan"):
		buka("judul")

func volume() -> void:
	d.musik = (d.musik+1)%4
	suara.volume_db = [-80,-22,-14,-6][d.musik]

func lisensi() -> void:
	var jendela := AcceptDialog.new()
	jendela.title = "Godot Engine"
	var isi := TextEdit.new()
	isi.editable = false
	isi.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	isi.text = Engine.get_license_text()
	for bagian in Engine.get_license_info().values():
		isi.text += "\n"+bagian
	jendela.add_child(isi)
	add_child(jendela)
	jendela.confirmed.connect(jendela.queue_free)
	jendela.close_requested.connect(jendela.queue_free)
	jendela.popup_centered(Vector2i(670,420))

func bab_baru() -> void:
	if hidup.kemajuan()<[3,2,1,3][d.bab]:
		info("Tugas belum selesai.")
		return
	d.bab += 1
	d.uang += 150
	if d.bab==4:
		d.irigasi = true
	info("Bab selesai! +150 koin")

func festival() -> void:
	if d.pesta==d.hari or d.menit<480 or d.menit>=1260:
		info("Ikut sekali antara 08.00 dan 21.00.")
		return
	d.pesta = d.hari
	d.uang += 100
	d.tenaga = 100
	for i in warga.size():
		d.hati[i] += 1
	info("Kenduri bersama! +100 koin dan +1 hati semua warga")

func tunggang(i:int) -> void:
	if (i==11 and not d.motor) or (i in [8,9] and not d.hewan[i-5]):
		info("Motor ada di Bengkel, ternak di pasar.")
		return
	naik = i
	if i in [8,9]:
		efek.mainkan("horse" if i==8 else "kerbau","hewan")
	buka("")

func sosial() -> void:
	if layar=="warga":
		bingkai("Tetangga")
		for i in warga.size():
			var w = warga[i]
			var lokasi:int = 3 if i==d.pasangan and d.menit>=1200 else w.tempat
			var r := Rect2(164+i%3*213,134+floori(i/3.0)*81,205,73)
			kotak(r)
			sosok(w.rupa(),r.position+Vector2(34,66),59)
			teks(W.NAMA[i]+"  •  %d hati"%d.hati[i],r.position.x+130,r.position.y+22,16,HITAM,138)
			teks(LOKASI[lokasi],r.position.x+130,r.position.y+49,15,HIJAU,137)
			tombol.append([r,pindah.bind(lokasi)])
	elif layar=="keluarga":
		bingkai("Keluarga")
		if d.pasangan<0:
			baris("Temui warga dan kumpulkan 10 hati untuk melamar.",3)
		else:
			baris("Menikah dengan %s sejak hari %d"%[W.NAMA[d.pasangan],d.nikah],2)
			baris("Anak  •  Senja" if d.anak else "Si kecil hadir tujuh hari setelah pernikahan.",4)
	else:
		bingkai("%s    •    %d hati"%[W.NAMA[orang],d.hati[orang]])
		sosok(warga[orang].rupa(),Vector2(260,310),156)
		var obrolan:String = W.KISAH[orang][mini(2,int(d.hati[orang]/3.0))]
		if topik==1:
			obrolan = "Hari ini "+hidup.cuaca(d.hari).to_lower()+". "+("Tanamanmu dapat air gratis!" if hidup.hujan(d.hari) else "Jangan lupa cek tanah sebelum tidur.")
		elif topik==3:
			var barang := pesanan()
			obrolan = "Terima kasih, pesananku sudah datang!" if d.kirim[orang]==d.hari else "Bisa bawakan satu "+barang.to_lower()+"? Kubayar %d koin."%[harga_jual(barang)+20]
		elif topik==2:
			obrolan = "Aku paling suka "+W.SUKA[orang].to_lower()+". "+("Terima kasih untuk hadiahmu tadi!" if d.kado[orang]==d.hari else W.KISAH[orang][(d.hari+orang)%3])
		draw_multiline_string(ThemeDB.fallback_font,Vector2(345,159),obrolan,HORIZONTAL_ALIGNMENT_LEFT,415,18,4,HITAM)
		tekan(Rect2(344,250,202,52),"Tanya cuaca",tanya.bind(1))
		tekan(Rect2(552,250,218,52),"Tanya kesukaan",tanya.bind(2))
		if topik==3:
			lebar(3,"Antarkan "+pesanan()+"   •   Stok %d"%d.isi.get(pesanan(),0),antar)
		else:
			lebar(3,"Hadiahkan "+W.SUKA[orang]+"    •    +2 hati",hadiah)
		if d.pasangan<0:
			opsi(8,"Lamar   •   10 hati + 300 koin",lamar)
		opsi(9,"Tanya pesanan",tanya.bind(3),true)

func pesanan() -> String:
	return ["Padi","Telur","Ikan","Tomat","Susu","Cabai"][(d.hari+orang)%6]

func antar() -> void:
	var barang := pesanan()
	if d.kirim[orang]==d.hari or d.isi.get(barang,0)<1:
		info("Sudah diantar." if d.kirim[orang]==d.hari else "Belum ada "+barang+" di tas.")
		return
	hidup.tambah(barang,-1)
	d.kirim[orang] = d.hari
	d.hati[orang] += 1
	d.uang += harga_jual(barang)+20
	efek.mainkan("sapa")
	info("+%d koin dan +1 hati"%[harga_jual(barang)+20])

func tanya(i:int) -> void:
	topik = i if topik!=i else 0
	efek.mainkan("sapa","aksi",0.8+orang*0.054)

func hadiah() -> void:
	var barang:String = W.SUKA[orang]
	if d.kado[orang]==d.hari or d.isi.get(barang,0)<1:
		info("Perlu "+barang+". Satu hadiah per hari.")
		return
	hidup.tambah(barang,-1)
	d.hati[orang] += 2
	d.kado[orang] = d.hari
	info("Terima kasih! Aku suka sekali.")

func lamar() -> void:
	if d.hati[orang]<10 or d.uang<300:
		info("Belum cukup hati atau koin.")
		return
	d.uang -= 300
	d.pasangan = orang
	d.nikah = d.hari
	buka("keluarga")
	info("Selamat menempuh hidup baru!")

func ekonomi() -> void:
	match layar:
		"pasar":
			bingkai("Pasar Wangi    •    %d koin"%d.uang)
			for i in 3:
				opsi(i,"5 bibit "+K.TANAMAN[i]+"   /   30",beli.bind(i,30))
			opsi(3,"5 pakan   /   25",beli.bind(3,25))
			for i in 5:
				var harga:int = [80,200,180,350,400][i]
				opsi(i+4,K.TERNAK[i]+("   /   Dimiliki" if d.hewan[i] else "   /   "+str(harga)),beli.bind(4+i,harga))
			opsi(9,"Jual hasil",buka.bind("jual"),true)
		"tas","jual":
			bingkai("Ketuk untuk jual satu   •   %d koin"%d.uang if layar=="jual" else "Tas    •    Ketuk untuk makan")
			var i := 0
			for barang in K.HARGA:
				tekan(Rect2(178+i%2*308,132+floori(i/2.0)*54,296,46),"%s × %d"%[barang,d.isi.get(barang,0)]+("   /   %d"%harga_jual(barang) if layar=="jual" else ""),pakai.bind(barang))
				i += 1
			baris("Bibit tomat %d   •   Padi %d   •   Cabai %d   •   Kayu %d   •   Pakan %d"%[d.bibit[0],d.bibit[1],d.bibit[2],d.kayu,d.pakan],9)
		"ternak":
			bingkai("Kandang    •    %d pakan"%d.pakan)
			for i in 5:
				var hasil:String = K.PRODUK[i] if i<3 else "Tunggangi"
				var label := "Belum punya" if not d.hewan[i] else "Sudah diberi makan" if d.rawat[i]==d.hari and i<3 else hasil
				tekan(Rect2(180,142+i*63,425,52),K.TERNAK[i]+"   •   "+label,rawat.bind(i),EMAS)
				if d.hewan[i]:
					tekan(Rect2(616,142+i*63,164,52),"Elus",elus.bind(i),HIJAU)
		"rumah":
			bingkai("Rumah Mbah")
			lebar(0,"Tidur sampai pagi",buka.bind("tidur"))
			lebar(1,"Nonton TV",buka.bind("tv"))
			lebar(2,"Masak",buka.bind("dapur"))
			lebar(3,"Ganti baju",buka.bind("baju"))
			lebar(4,"Keluarga",buka.bind("keluarga"))
		"tv":
			siaran()
		"tidur":
			bingkai("Akhiri hari?")
			baris("Tanaman yang disiram tumbuh satu tahap saat kamu tidur.",2)
			lebar(3,"Tidur dan simpan otomatis",tidur_malam)
		"dapur":
			bingkai("Dapur")
			lebar(1,"Nasi goreng   •   Padi + Telur",masak.bind(false))
			lebar(2,"Pepes   •   Cabai + Ikan    •    Paket Lombok",masak.bind(true))
		"bengkel":
			bingkai("Bengkel   •   %d kayu"%d.kayu)
			lebar(1,"Rakit irigasi   •   8 kayu + 150 koin",rakit)
			lebar(2,"Beli motor   /   500",beli.bind(9,500))
			baris("Kumpulkan kayu di sumur, sekali per hari.",8)

func jeda_siaran() -> void:
	if jeda_tv<0:
		jeda_tv = waktu
	else:
		mulai_tv += waktu-jeda_tv
		jeda_tv = -1

func siaran() -> void:
	bingkai("TV Senja   •   Kabar desa")
	var t := fposmod((jeda_tv if jeda_tv>=0 else waktu)-mulai_tv,18)
	var babak := int(t/6)
	var berita := ["Prakiraan besok","Dari Pasar Wangi","Agenda Kota Aruna"]
	var judul := ["Besok "+hidup.cuaca(d.hari+1).to_lower(),K.TANAMAN[d.hari%3]+" naik 10 koin",hidup.acara(d.hari+(7-d.hari%7)%7)]
	var layar_tv := Rect2(183,136,594,253)
	kotak(layar_tv,HITAM)
	var bidang := layar_tv.grow(-6)
	if babak==0:
		draw_texture_rect_region(KEBUN,bidang,Rect2(t*25,40,1470,745))
	else:
		draw_texture_rect_region(DESA,bidang,Rect2(Vector2(836,470)*(babak-1)+Vector2(fmod(t,6)*12,0),Vector2(745,415)))
	draw_rect(bidang,Color("17284041"))
	var pusat_berita := Vector2(580,239)
	kotak(Rect2(438,156,295,165),Color("fbecd6ee"))
	teks(berita[babak],585,182,19)
	lambang([hidup.cuaca(d.hari+1),K.TANAMAN[d.hari%3],"Kalender"][babak],pusat_berita+Vector2(0,sin(t*4)*4),74)
	teks(judul[babak],585,296,18,HIJAU,270)
	sosok(23,Vector2(303+4*sin(t*4),358),205+4*sin(t*10))
	draw_rect(Rect2(189,327,582,56),Color("153646"))
	teks("INTAN    •    TV SENJA",309,355,18,SUSU)
	teks(["Cuaca dari lereng bukit","Langsung dari pasar","Sepekan di lembah"][babak],593,355,17,EMAS)
	draw_rect(Rect2(189,378,582*t/18,5),EMAS)
	opsi(8,"Jeda" if jeda_tv<0 else "Lanjutkan",jeda_siaran)
	opsi(9,"Berita berikutnya",berita_lanjut.bind(babak),true)

func berita_lanjut(babak:int) -> void:
	mulai_tv = waktu-6*((babak+1)%3)
	jeda_tv = -1
	efek.mainkan("berita")

func harga_jual(barang:String) -> int:
	var ekstra := 10 if barang==K.TANAMAN[d.hari%3] else 0
	return K.HARGA[barang]+ekstra+(15 if d.bonus and barang=="Cabai" else 0)

func pakai(barang:String) -> void:
	if d.isi.get(barang,0)==0:
		info("Stok kosong.")
		return
	if layar=="jual":
		d.uang += harga_jual(barang)
		info("Terjual! +%d koin"%harga_jual(barang))
	elif barang in ["Tomat","Susu","Nasi goreng","Pepes"] and d.tenaga<100:
		d.tenaga = mini(100,d.tenaga+(45 if barang in ["Nasi goreng","Pepes"] else 12))
		info("Tenaga pulih  •  %d/100"%d.tenaga)
	else:
		info("Tenaga penuh atau barang ini tidak bisa dimakan.")
		return
	hidup.tambah(barang,-1)

func beli(i:int,harga:int) -> void:
	if d.uang<harga:
		info("Koin belum cukup.")
		return
	if i<3:
		d.bibit[i] += 5
	elif i==3:
		d.pakan += 5
	elif i<9 and not d.hewan[i-4]:
		d.hewan[i-4] = 1
	elif i==9 and not d.motor:
		d.motor = true
	else:
		info("Sudah dimiliki.")
		return
	d.uang -= harga
	info("Pembelian berhasil.")

func elus(i:int) -> void:
	if d.daerah!=0 or not d.hewan[i]:
		return
	if naik==5+i:
		naik = -1
	buka("")
	gerak_desa.reaksi(i)
	efek.mainkan(["chicken","cow","sapa","horse","kerbau"][i],"hewan")
	info(["Ayam senang ditemani.","Sapi menikmati belaianmu.","Domba senang dielus.","Kuda mengenali sentuhanmu.","Kerbau kembali tenang."][i])

func rawat(i:int) -> void:
	if not d.hewan[i]:
		info("Beli ternak di pasar.")
	elif i>=3:
		tunggang(i+5)
	elif d.pakan<1 or d.rawat[i]==d.hari:
		info("Perlu pakan. Beri makan sekali per hari.")
	else:
		if i<2:
			efek.mainkan("chicken" if i==0 else "cow","hewan")
		buka("")
		gerak_desa.reaksi(i)
		d.pakan -= 1
		d.rawat[i] = d.hari
		hidup.tambah(K.PRODUK[i])
		info("+1 "+K.PRODUK[i])

func rakit() -> void:
	if d.irigasi or d.kayu<8 or d.uang<150:
		info("Sudah terpasang." if d.irigasi else "Bahan belum cukup.")
		return
	d.irigasi = true
	d.kayu -= 8
	d.uang -= 150
	info("Irigasi aktif mulai besok.")

func masak(pepes:bool) -> void:
	if pepes and not d.bonus:
		info("Aktifkan paket Lombok di Pengaturan.")
		return
	var bahan := ["Cabai","Ikan"] if pepes else ["Padi","Telur"]
	for b in bahan:
		if d.isi.get(b,0)<1:
			info("Kamu masih perlu "+b)
			return
	for b in bahan:
		hidup.tambah(b,-1)
	var hasil := "Pepes" if pepes else "Nasi goreng"
	hidup.tambah(hasil)
	d.masak += 1
	pemain = Vector2(737,252)
	adegan("masak",1.65)
	efek.mainkan("masak")
	info(hasil+" siap disantap!")

func potret() -> void:
	for halaman in ["judul","","peta","pasar","bicara","jurnal","kalender","profil","rumah","menu","tas","warga","tv","slot"]:
		if halaman=="slot":
			baru = true
		if halaman=="pasar":
			pindah(1)
		if halaman=="rumah":
			pindah(3)
		buka(halaman)
		await get_tree().create_timer(0.35).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(("res://rilis/" if "--uji-layar" in OS.get_cmdline_user_args() else "res://dok/")+("kebun" if halaman=="" else halaman)+".png")
	suara.stop()
	for p in efek.kanal.values():
		p.stop()
	await get_tree().create_timer(0.3).timeout
	get_tree().quit()
