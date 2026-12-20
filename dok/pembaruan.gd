extends SceneTree

func _initialize() -> void:
	call_deferred("uji")

func uji() -> void:
	var g = load("res://utama.tscn").instantiate()
	root.add_child(g)
	var h = g.hidup
	var lama:Dictionary = h.data.duplicate(true)
	for kunci in h.TAMBAHAN:
		lama.erase(kunci)
	lama.hari = 4
	lama.uang = 1564
	lama.hati = [5,4,1]
	lama.sapa = [1,2,3]
	lama.kado = [3,2,1]
	var jalur := "user://kebun90874.dat"
	var berkas := FileAccess.open(jalur,FileAccess.WRITE)
	berkas.store_var(lama)
	berkas.close()
	assert(h.muat(90874))
	g.d = h.data
	assert(g.d.uang==1564 and g.d.hari==4 and g.d.hati[0]==5)
	assert(g.d.hati.size()==11 and g.d.hati[10]==0 and g.d.analog)
	g.slot = 90874
	g.daftar.resize(90874)
	g.pindah(0)
	var klik := InputEventMouseButton.new()
	klik.button_index = MOUSE_BUTTON_LEFT
	klik.position = g.pusat()+g.position+Vector2(0,27)
	klik.pressed = true
	g._unhandled_input(klik)
	var awal:Vector2 = g.pemain
	g._process(0.1)
	assert(g.pemain.y>awal.y)
	klik.pressed = false
	g._unhandled_input(klik)
	assert(g.analog==Vector2.ZERO)
	for jam in [7,12,18]:
		g.d.menit = jam*60
		g.d.tenaga = 30
		h.santap()
		h.santap()
		assert(g.d.tenaga==55)
	assert(h.hujan(5) and h.cuaca(5)=="Badai")
	g.d.menit = 1259
	g._process(0.6)
	assert(g.aksi=="tidur")
	g._process(2.5)
	assert(g.d.menit==360 and g.d.hari==5 and g.d.tenaga==100)
	for i in 11:
		g.bicara(i)
		assert(g.orang==i)
		g.tanya(1)
		await process_frame
		await process_frame
	g.tanya(3)
	h.tambah(g.pesanan(),2)
	g.antar()
	var uang:int = g.d.uang
	g.antar()
	assert(g.d.uang==uang and g.d.isi[g.pesanan()]==1)
	g.buka("tv")
	g.jeda_siaran()
	assert(g.jeda_tv>=0)
	g.berita_lanjut(1)
	assert(g.jeda_tv<0)
	for akhiran in ["",".bak"]:
		DirAccess.open("user://").remove(jalur+akhiran)
	print("LULUS: data 0.1, analog, 3 bekal, badai, tidur 21.00, 11 warga, TV")
	quit()
