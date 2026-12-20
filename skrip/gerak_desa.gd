extends RefCounted

const LEMBAR := [
	preload("res://seni/siklus0.png"),preload("res://seni/siklus1.png"),
	preload("res://seni/siklus2.png"),preload("res://seni/siklus3.png"),
	preload("res://seni/siklus4.png"),preload("res://seni/siklus5.png")
]
const JALAN := [[3,0],[3,1],[3,2],[3,3],[5,0]]
const MAKAN := [[5,1],[4,2],[4,3],[4,1],[4,0]]
const LEBAR := [49,68,61,73,73]
const SUMBU := [258,566,888,1210]
const SUMBU_MAKAN := [566,885,1203,578,266]
var detik := 0.0
var disayang := [0.0,0.0,0.0,0.0,0.0]

func proses(delta:float) -> void:
	detik += delta
	for i in disayang.size():
		disayang[i] = maxf(0,disayang[i]-delta)

func reaksi(i:int) -> void:
	disayang[i] = 2.8

func bingkai_warga(jarak:float) -> int:
	return int(jarak/7.5)%4

# Semua gambar profil menghadap kanan. Balik seluruh pose terhadap titik kaki.
func gambar(papan:Node2D,p:Vector2,kiri:bool,lembar:int,baris:int,bingkai:int,lebar:float,alas:int) -> void:
	papan.draw_set_transform(p,0,Vector2(-1 if kiri else 1,1))
	var sel := Rect2(313.5*bingkai,313.5*baris,313.5,313.5)
	var tinggi := (alas-sel.position.y)*lebar/313.5
	papan.draw_texture_rect_region(LEMBAR[lembar],Rect2(-lebar/2,-tinggi,lebar,lebar),sel)
	papan.draw_set_transform(Vector2.ZERO)

func warga(papan:Node2D,w) -> void:
	var p:Vector2 = w.posisi*papan.skala-papan.position
	papan.bayangan(w.posisi)
	var baris:int = w.id%4
	gambar(papan,p,w.kiri,w.id>>2,baris,bingkai_warga(w.jarak),68,[301,615,929,1244][baris])

func sepeda(papan:Node2D,p:Vector2,kiri:bool,rupa:int,jarak:float) -> void:
	var bingkai := int(jarak/21.0)%4
	gambar(papan,p,kiri,5,2+rupa,bingkai,92,915 if rupa==0 else 1240)
	var sudut := jarak/14.0*(-1 if kiri else 1)
	for sisi in [-1,1]:
		var pusat := p+Vector2(27*sisi,-15)
		for i in 5:
			papan.draw_line(pusat,pusat+Vector2.from_angle(sudut+i*TAU/5)*12,Color("fef4cd80"),1)

func hewan(papan:Node2D,i:int,p:Vector2,kiri:bool,jarak:float,makan:bool,ukuran:float) -> void:
	var jenis:Array = MAKAN[i] if makan else JALAN[i]
	var bingkai := int(jarak/(5.0 if i==0 else 9.0))%4
	if makan:
		bingkai = int((detik+i)*(4.4 if i==0 else 1.45))%4
	var alas:int = SUMBU_MAKAN[i] if makan else (253 if i==4 else SUMBU[i])
	gambar(papan,p,kiri,jenis[0],jenis[1],bingkai,ukuran,alas)

func kandang(papan:Node2D,i:int,asal:Vector2) -> void:
	# Setiap ternak punya jalur pendek serta jeda makan sendiri.
	var rentang := 14.0 if i!=0 else 21.0
	var periode := 7.2+0.42*i
	var fase := fposmod(detik+i*1.9,periode)/periode
	var kiri := fase>=0.5
	var bagian := fmod(fase,0.5)
	var makan:bool = bagian>=0.22 or disayang[i]>0
	var kemajuan := minf(bagian/0.22,1.0)
	var selisih := lerpf(-rentang,rentang,kemajuan)*(-1 if kiri else 1)
	var kaki := asal+Vector2(selisih,3*sin(fase*TAU))
	papan.bayangan(kaki)
	var p:Vector2 = kaki*papan.skala-papan.position
	hewan(papan,i,p,kiri,kemajuan*rentang*2,makan,LEBAR[i])
	if disayang[i]>0:
		papan.lambang("Keluarga",p-Vector2(0,48+(2.8-disayang[i])*9),19)
	papan.draw_set_transform(-papan.position,0,papan.skala)

func kunang(papan:Node2D) -> void:
	for i in 18:
		var t := detik*(0.58+0.07*(i%4))+i*2.3
		var p := Vector2(32+(i*137)%899+sin(t)*14,133+(i*97)%310+cos(t*1.7)*9)
		var cahaya := 0.5+0.45*sin(t*2)
		papan.draw_circle(p,6,Color(1,0.83,0.3,cahaya*0.22))
		papan.draw_circle(p,1.8,Color(1,1,0.58,cahaya))
