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
var warga := [W.new(0),W.new(1),W.new(2)]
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

func _ready() -> void:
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
	match layar:
		"judul": get_tree().quit()
		"slot","profil","timpa": buka("judul")
		"": buka("menu")
		_: buka("")

func _unhandled_input(e:InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode==KEY_ESCAPE:
			kembali()
		elif layar=="" and e.keycode>=KEY_1 and e.keycode<=KEY_5:
			alat = e.keycode-KEY_1
	if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
		var p:Vector2 = e.position-position
		for i in range(tombol.size()-1,-1,-1):
			if tombol[i][0].has_point(p):
				var aksi:Callable = tombol[i][1]
				aksi.call()
				return
		if layar=="":
			ketuk(p)

func _process(delta:float) -> void:
	waktu += delta
	queue_redraw()
	if layar!="":
		return
	detik += delta*d.laju
	if detik>=1:
		d.menit += int(detik)
		detik = fmod(detik,1)
		if d.menit>=1440:
			istirahat(true)
		elif d.menit in [1320,1321,1322,1323]:
			info("Sudah malam. Pulang sebelum pukul 00.00!")
	for w in warga:
		w.jalan(d.menit,delta,warga,pemain,d.daerah,d.hari%7==0)
	var arah := Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	if arah!=Vector2.ZERO:
		pergi(pemain+arah*12)
	bergerak = tujuan.distance_to(pemain)>1
	if bergerak:
		kiri = tujuan.x<pemain.x
		pemain = pemain.move_toward(tujuan,delta*(136 if naik<0 else 250 if naik!=11 else 340))
	elif setelah.is_valid():
		var tugas := setelah
		setelah = Callable()
		tugas.call()
	if d.tenaga<=0:
		istirahat(true)

func pergi(p:Vector2,aksi:Callable=Callable()) -> void:
	var zona:Rect2 = [Rect2(186,242,575,230),Rect2(245,209,470,220),Rect2(150,190,660,210),Rect2(160,239,697,205),Rect2(232,268,496,192)][d.daerah]
	tujuan = p.clamp(zona.position,zona.end)
	if d.daerah==0 and p.y<270:
		tujuan = Vector2(clampf(p.x,40,772),251)
	setelah = aksi
	titik = tujuan

func pindah(lokasi:int) -> void:
	d.daerah = lokasi
	if lokasi==3:
		naik = -1
	pemain = Vector2(480,259 if lokasi==0 else 364)
	buka("")

func istirahat(pingsan:bool=false) -> void:
	var pesan := hidup.tidur(pingsan)
	pindah(3)
	simpan()
	if kabar.begins_with("Tersimpan"):
		info(pesan)

func ketuk(p:Vector2) -> void:
	for w in warga:
		if w.tempat==d.daerah and (w.posisi-Vector2(0,28)).distance_to(p)<33:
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
	info(hidup.garap(i,alat))

func pungut() -> void:
	if d.pungut==d.hari:
		info("Cari ranting lagi besok.")
		return
	d.pungut = d.hari
	d.kayu += 2
	d.tenaga -= 3
	info("+2 kayu dari sekitar sumur")

func pancing() -> void:
	var ikan := "Tuna" if d.daerah==2 and randf()<0.5 else "Ikan"
	hidup.tambah(ikan)
	d.ikan += 1
	d.tenaga -= 7
	info("+1 "+ikan)

func bicara(i:int) -> void:
	if warga[i].fase==5:
		info(W.NAMA[i]+" sedang tidur.")
		return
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

func tekan(r:Rect2,label:String,aksi:Callable,warna:Color=SUSU) -> void:
	kotak(r,warna)
	teks(label,r.get_center().x,r.get_center().y,18,SUSU if warna==HIJAU else HITAM,r.size.x-12)
	tombol.append([r,aksi])

func sosok(i:int,kaki:Vector2,ukuran:float,balik:bool=false) -> void:
	var r := Rect2((kaki-Vector2(ukuran/2,ukuran)).round(),Vector2.ONE*ukuran)
	if balik:
		r.size.x *= -1
	draw_texture_rect_region(ATLAS,r,gambar[i])

func tokoh(i:int,kaki:Vector2,gerak:bool,kendaraan:int=-1) -> void:
	bayangan(kaki)
	var tinggi := 69.0+sin(waktu*4)
	if gerak:
		tinggi += absf(sin(waktu*13))*5
	if kendaraan>=0:
		sosok(kendaraan,kaki,82,kiri)
		kaki.y -= 36
		tinggi = 59
	sosok(i,kaki,tinggi,kiri and i<2)

func bayangan(p:Vector2) -> void:
	draw_set_transform(p,0,Vector2(1,0.32))
	draw_circle(Vector2.ZERO,23,Color("361f2f73"))
	draw_set_transform(Vector2.ZERO)

func _draw() -> void:
	tombol.clear()
	var penuh := Rect2(-position,get_viewport_rect().size)
	draw_texture_rect(KEBUN,penuh,false,Color("495653"))
	if layar in ["judul","slot","profil","timpa"]:
		draw_texture_rect(KEBUN,AREA,false)
		draw_rect(penuh,Color("20162c66"))
		if layar=="judul":
			draw_texture_rect(LOGO,Rect2(240,10,480,320),false)
			tekan(Rect2(342,340,276,54),"Mulai berkebun",pilih_slot.bind(true),EMAS)
			tekan(Rect2(342,406,276,54),"Lanjutkan",pilih_slot.bind(false),HIJAU)
			teks("MUHAMMAD ARIF TRIYANA    •    v0.1.0",480,502,15,SUSU)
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
			if w.tempat==d.daerah:
				tokoh(w.id+2,w.posisi,w.bergerak)
				var kata:String = W.NAMA[w.id] if w.kegiatan in ["Berjalan","Jalan pagi"] else w.kegiatan
				draw_rect(Rect2(w.posisi-Vector2(45,99),Vector2(90,23)),Color("382032de"))
				teks(kata,w.posisi.x,w.posisi.y-88,14,SUSU)
		if d.daerah==3:
			if d.pasangan>=0 and d.menit>=1200:
				tokoh(2+d.pasangan,Vector2(240,344),false)
			if d.anak:
				sosok(1,Vector2(315,350),43)
		if bergerak:
			draw_arc(tujuan,13,0,TAU,20,SUSU,3)
		tokoh(d.rupa,pemain,bergerak,naik)
		if d.daerah!=3:
			cuaca()
		hud()
		if layar!="":
			draw_rect(penuh,Color("2115289c"))
			tombol.clear()
			menu()
	if waktu<batas:
		var y := 103 if layar=="" else 508
		kotak(Rect2(225,y-19,510,38),HIJAU)
		teks(kabar,480,y,17,SUSU,490)

func kebun() -> void:
	for i in 5:
		if d.hewan[i] and naik!=i+5:
			var kaki:Vector2 = HEWAN[i]+Vector2(sin(waktu+i)*4,0)
			bayangan(kaki)
			sosok(i+5,kaki,51 if i==0 else 70)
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
	if hidup.hujan(d.hari):
		draw_rect(AREA,Color("3b507239"))
		for i in 125:
			var p := Vector2(fposmod(i*173-waktu*55,960),fposmod(i*219+waktu*387,540))
			draw_line(p,p+Vector2(-2,10),Color("c1eeff99"),1.6)

func hud() -> void:
	kotak(Rect2(13,12,223,68))
	sosok(d.rupa,Vector2(50,76),62)
	teks(d.nama,148,34,20,HITAM,130)
	draw_rect(Rect2(84,53,135,15),HITAM)
	draw_rect(Rect2(86,55,1.31*d.tenaga,11),Color("68ba48"))
	tekan(Rect2(249,16,196,49),LOKASI[d.daerah]+"  ›",buka.bind("peta"),HIJAU)
	tekan(Rect2(572,12,231,61),"Hari %d   %02d:%02d   %s"%[d.hari,int(d.menit/60.0),d.menit%60,"Rintik" if hidup.hujan(d.hari) else "Cerah"],buka.bind("kalender"))
	kotak(Rect2(813,12,133,61),EMAS)
	teks("%d koin"%d.uang,880,43,19,HITAM,120)
	for i in 4:
		tekan(Rect2(852,189+61*i,95,51),["Tas","Peta","Jurnal","Menu"][i],buka.bind(["tas","peta","jurnal","menu"][i]))
	tekan(Rect2(14,476,141,51),"Turun" if naik>=0 else "Kendaraan",kendaraan)
	if d.daerah==0:
		for i in 5:
			var r := Rect2(164+i*122,476,116,51)
			tekan(r,["Cangkul","Tomat","Padi","Cabai","Siram"][i],pilih_alat.bind(i),EMAS if i==alat else SUSU)
			if i in [1,2,3]:
				sosok(12+i,Vector2(r.position.x+14,492),31)
		tekan(Rect2(777,476,169,51),"Kandang",buka.bind("ternak"),HIJAU)
	else:
		tekan(Rect2(362,472,236,55),["","Jual beli","Pancing","Rumahku","Balai kota"][d.daerah],pancing if d.daerah==2 else buka.bind(["","pasar","","rumah","pesta"][d.daerah]),EMAS)
		tekan(Rect2(771,476,175,51),"Ke kebun",pindah.bind(0))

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
	naik = -1
	alat = 0
	warga = [W.new(0),W.new(1),W.new(2)]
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
				lebar(i+1,"Slot %d   •   "%[i+1]+("Kosong" if s.is_empty() else "%s    /    Hari %d    /    %d koin"%[s.nama,s.hari,s.uang]),pilih.bind(i))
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
			bingkai("Lembah Senja    /    Slot %d"%slot)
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
			var panduan := ["Ketuk tanah untuk berjalan. Ketuk tanaman matang untuk panen.","Pilih Cangkul, ketuk petak kosong, pilih bibit, lalu ketuk lagi.","Siram tiap hari. Titik biru berarti tanaman masih perlu air.","Ketuk sumur untuk kayu, sungai untuk ikan, warga untuk menyapa.","Ketuk Jurnal untuk menyelesaikan bab dan menerima hadiah.","Lewat Peta, kunjungi pasar untuk belanja atau menjual hasil.","Tidur di rumah sebelum tengah malam dan jaga tenaga.","Simpanan otomatis dibuat saat tidur. Simpan manual lewat Menu."]
			for i in panduan.size():
				baris(panduan[i],i)
			lebar(4,"Buka peta",buka.bind("peta"))
		"atur":
			bingkai("Pengaturan")
			lebar(0,"Volume musik   •   "+["Mati","Pelan","Sedang","Keras"][d.musik],volume)
			lebar(1,"Lagu berikutnya   •   "+LAGU[lagu],berikut)
			lebar(2,"Jam desa   •   %d menit per detik"%d.laju,func(): d.laju=d.laju%4+1)
			lebar(3,"Paket bonus Lombok   •   "+("Aktif" if d.bonus else "Nonaktif"),func(): d.bonus=not d.bonus)
			baris("Bonus lokal membuka resep pepes dan harga cabai ekstra.",9)
		"kredit":
			bingkai("Lembah-Senja   •   0.1.0")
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
			draw_multiline_string(ThemeDB.fallback_font,Vector2(197,168),bab[1],HORIZONTAL_ALIGNMENT_LEFT,565,21,-1,HITAM)
			baris(bab[2]+("   •   %d"%hidup.kemajuan() if d.bab<4 else ""),5)
			if d.bab<4:
				lebar(3,"Tuntaskan bab   •   +150 koin",bab_baru)
			lebar(4,"Cara bermain",buka.bind("panduan"))
		"kalender":
			bingkai("Musim "+hidup.musim()+"   •   Tahun %d"%[1+int((d.hari-1)/56.0)])
			var awal:int = d.hari-(d.hari-1)%28
			for i in 28:
				var r := Rect2(188+i%7*84,139+floori(i/7.0)*57,78,51)
				kotak(r,EMAS if awal+i==d.hari else Color("addce1") if hidup.hujan(awal+i) else SUSU)
				teks(str(awal+i)+("*" if i%7==6 else ""),r.get_center().x,r.get_center().y)
			baris("Biru = hujan    •    * = festival di Kota Aruna",8)
			baris("Berikutnya    /    "+hidup.acara(d.hari+(7-d.hari%7)%7),9)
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
	for i in 3:
		d.hati[i] += 1
	info("Kenduri bersama! +100 koin dan +1 hati semua warga")

func tunggang(i:int) -> void:
	if (i==11 and not d.motor) or (i in [8,9] and not d.hewan[i-5]):
		info("Motor ada di Bengkel, ternak di pasar.")
		return
	naik = i
	buka("")

func sosial() -> void:
	if layar=="warga":
		bingkai("Tetangga")
		for i in 3:
			var w = warga[i]
			lebar(i+1,"%s  /  %d hati  /  %s  /  %s"%[W.NAMA[i],d.hati[i],LOKASI[w.tempat],w.kegiatan],pindah.bind(w.tempat))
		baris("Ketuk nama untuk pergi ke lokasinya.",9)
	elif layar=="keluarga":
		bingkai("Keluarga")
		if d.pasangan<0:
			baris("Temui warga dan kumpulkan 10 hati untuk melamar.",3)
		else:
			baris("Menikah dengan %s sejak hari %d"%[W.NAMA[d.pasangan],d.nikah],2)
			baris("Anak  •  Senja" if d.anak else "Si kecil hadir tujuh hari setelah pernikahan.",4)
	else:
		bingkai("%s    •    %d hati"%[W.NAMA[orang],d.hati[orang]])
		sosok(2+orang,Vector2(260,310),156)
		draw_multiline_string(ThemeDB.fallback_font,Vector2(364,185),W.KISAH[orang][mini(2,int(d.hati[orang]/3.0))],HORIZONTAL_ALIGNMENT_LEFT,390,20,-1,HITAM)
		lebar(3,"Hadiahkan "+W.SUKA[orang]+"    •    +2 hati",hadiah)
		if d.pasangan<0:
			lebar(4,"Lamar    •    10 hati dan 300 koin",lamar)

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
				opsi(i,"%s × %d"%[barang,d.isi.get(barang,0)]+("    /    %d koin"%harga_jual(barang) if layar=="jual" else ""),pakai.bind(barang))
				i += 1
			baris("Bibit tomat %d   •   Padi %d   •   Cabai %d   •   Kayu %d   •   Pakan %d"%[d.bibit[0],d.bibit[1],d.bibit[2],d.kayu,d.pakan],9)
		"ternak":
			bingkai("Kandang    •    %d pakan"%d.pakan)
			for i in 5:
				var hasil:String = K.PRODUK[i] if i<3 else "Tunggangi"
				lebar(i,K.TERNAK[i]+"    /    "+("Belum punya" if not d.hewan[i] else "Sudah diberi makan" if d.rawat[i]==d.hari and i<3 else hasil),rawat.bind(i))
		"rumah":
			bingkai("Rumah Mbah")
			lebar(0,"Tidur sampai pagi",buka.bind("tidur"))
			lebar(1,"Nonton TV",buka.bind("tv"))
			lebar(2,"Masak",buka.bind("dapur"))
			lebar(3,"Ganti baju",buka.bind("baju"))
			lebar(4,"Keluarga",buka.bind("keluarga"))
		"tv":
			bingkai("TV Senja   /   Kabar desa")
			baris("Besok "+("turun hujan. Simpan penyirammu." if hidup.hujan(d.hari+1) else "cerah. Jangan lupa siram tanaman."),2)
			baris("Harga unggulan hari ini    •    "+K.TANAMAN[d.hari%3]+" +10 koin",4)
			baris("Pekan ini    •    "+hidup.acara(d.hari+(7-d.hari%7)%7),6)
		"tidur":
			bingkai("Akhiri hari?")
			baris("Tanaman yang disiram tumbuh satu tahap saat kamu tidur.",2)
			lebar(3,"Tidur dan simpan otomatis",istirahat)
		"dapur":
			bingkai("Dapur")
			lebar(1,"Nasi goreng    /    Padi + Telur",masak.bind(false))
			lebar(2,"Pepes    /    Cabai + Ikan    •    Paket Lombok",masak.bind(true))
		"bengkel":
			bingkai("Bengkel   •   %d kayu"%d.kayu)
			lebar(1,"Rakit irigasi    /    8 kayu + 150 koin",rakit)
			lebar(2,"Beli motor    /    500 koin",beli.bind(9,500))
			baris("Kumpulkan kayu di sumur, sekali per hari.",8)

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

func rawat(i:int) -> void:
	if not d.hewan[i]:
		info("Beli ternak di pasar.")
	elif i>=3:
		tunggang(i+5)
	elif d.pakan<1 or d.rawat[i]==d.hari:
		info("Perlu pakan. Beri makan sekali per hari.")
	else:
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
	info(hasil+" siap disantap!")

func potret() -> void:
	for halaman in ["judul","","peta","pasar","bicara","jurnal","kalender","profil","rumah"]:
		if halaman=="pasar":
			pindah(1)
		if halaman=="rumah":
			pindah(3)
		buka(halaman)
		await get_tree().create_timer(0.35).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://dok/"+("kebun" if halaman=="" else halaman)+".png")
	get_tree().quit()
