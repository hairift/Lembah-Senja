extends Node

var pustaka := {}
var kanal := {}
var tingkat := 2
var jeda := 0.0
var pagi := -1
var lapar := 0.0
var petir := 0.0

func _ready() -> void:
	for nama in ["kokok","cow","chicken","horse","kerbau","gali","air","masak","guntur","hujan","langkah","motor","sepeda","tapak","sapa","pilih","berita"]:
		var jenis := ".ogg" if nama in ["kokok","cow","chicken","horse","kerbau"] else ".wav"
		var rekaman = load("res://bunyi/"+nama+jenis)
		if nama in ["hujan","motor","sepeda"]:
			rekaman.loop_mode = AudioStreamWAV.LOOP_FORWARD
			rekaman.loop_end = int(rekaman.get_length()*rekaman.mix_rate)
		pustaka[nama] = rekaman
	for nama in ["alam","kendaraan","aksi","hewan","langkah","menu"]:
		var pemutar := AudioStreamPlayer.new()
		add_child(pemutar)
		kanal[nama] = pemutar

func mainkan(nama:String,jalur:String="aksi",nada:float=1.0) -> void:
	if tingkat==0 or DisplayServer.get_name()=="headless":
		return
	var p:AudioStreamPlayer = kanal[jalur]
	p.stream = pustaka[nama]
	p.volume_db = [-80,-20,-12,-7][tingkat] - (7 if jalur in ["alam","kendaraan","menu"] else 0)
	p.pitch_scale = nada
	p.play()

func ulang(jalur:String,nama:String) -> void:
	var p:AudioStreamPlayer = kanal[jalur]
	if nama=="" or tingkat==0:
		p.stop()
	elif p.stream!=pustaka[nama] or not p.playing:
		mainkan(nama,jalur)

func proses(delta:float,d:Dictionary,cuaca:String,jalan:bool,naik:int,aktif:bool) -> void:
	if tingkat!=d.efek:
		tingkat = d.efek
		for p in kanal.values():
			p.stop()
	var luar:bool = aktif and d.daerah!=3
	ulang("alam","hujan" if luar and cuaca in ["Hujan","Badai"] else "")
	ulang("kendaraan",("sepeda" if naik==10 else "motor") if aktif and jalan and naik>=10 else "")
	if not aktif:
		return
	jeda -= delta
	lapar -= delta
	petir -= delta
	if jalan and naik<10 and jeda<=0:
		mainkan("tapak" if naik>=0 else "langkah","langkah",randf_range(0.92,1.09))
		jeda = 0.23 if naik<0 else 0.31
	if luar and cuaca=="Badai" and petir<=0:
		mainkan("guntur")
		petir = randf_range(9,17)
	if d.daerah==0 and d.hewan[0] and d.menit<540 and pagi!=d.hari:
		mainkan("kokok","hewan")
		pagi = d.hari
		lapar = 9
	if d.daerah==0 and d.hewan[1] and d.rawat[1]!=d.hari and lapar<=0:
		mainkan("cow","hewan")
		lapar = 48
