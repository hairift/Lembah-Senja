extends Node

var pustaka := {}
var kanal := {}
var tingkat := 2
var jarak_sisa := 0.0
var volume_kaki := 1
var kendaraan := -2
var pagi := -1
var lapar := 0.0
var petir := 0.0

func _ready() -> void:
	for nama in ["kokok","cow","chicken","horse","kerbau","gali","air","masak","guntur","hujan","langkah","lantai","pasir","motor","sepeda","tapak","sapa","pilih","berita"]:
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
	if jalur=="langkah":
		p.volume_db -= [80,16,10,5][volume_kaki]
	p.pitch_scale = nada
	p.play()

func ulang(jalur:String,nama:String) -> void:
	var p:AudioStreamPlayer = kanal[jalur]
	if nama=="" or tingkat==0:
		p.stop()
	elif p.stream!=pustaka[nama] or not p.playing:
		mainkan(nama,jalur)

# Pijakan mengikuti jarak nyata, termasuk saat analog ditarik sebagian.
func pijak(jarak:float,daerah:int,naik:int) -> bool:
	if naik!=kendaraan:
		jarak_sisa = 0
		kendaraan = naik
	if volume_kaki==0 or naik>=10:
		return false
	var panjang := 42.0 if naik<0 else 82.0
	jarak_sisa += jarak
	if jarak_sisa<panjang:
		return false
	jarak_sisa = fmod(jarak_sisa,panjang)
	var jenis := "tapak" if naik>=0 else ("pasir" if daerah==2 else "lantai" if daerah in [3,4] else "langkah")
	mainkan(jenis,"langkah",randf_range(0.965,1.035))
	return true

func proses(delta:float,d:Dictionary,cuaca:String,jalan:bool,naik:int,aktif:bool) -> void:
	if volume_kaki!=d.volume_kaki:
		volume_kaki = d.volume_kaki
		kanal.langkah.stop()
	if tingkat!=d.efek:
		tingkat = d.efek
		for p in kanal.values():
			p.stop()
	var luar:bool = aktif and d.daerah!=3
	ulang("alam","hujan" if luar and cuaca in ["Hujan","Badai"] else "")
	ulang("kendaraan",("sepeda" if naik==10 else "motor") if aktif and jalan and naik>=10 else "")
	if not aktif:
		return
	lapar -= delta
	petir -= delta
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
