extends SceneTree

func _initialize() -> void:
	call_deferred("uji")

func uji() -> void:
	var g = load("res://utama.tscn").instantiate()
	root.add_child(g)
	g.slot = 90873
	g.daftar.resize(g.slot)
	g.buka("")
	var h = g.hidup
	var d = h.data
	assert(d.petak.size()==48)
	g.ketuk(Vector2(743,461))
	g.pemain = g.tujuan
	g._process(0.01)
	assert(d.petak[47][0]==-2)
	h.garap(47,1)
	h.garap(47,4)
	assert(d.bibit[0]==9)
	for i in 3:
		h.garap(i,0)
	assert(d.panen==3)
	g.bab_baru()
	g.pancing()
	g.pancing()
	g.bab_baru()
	g.rawat(0)
	g.rawat(0)
	assert(d.isi.Telur==1)
	h.garap(8,0)
	g.masak(false)
	assert(d.isi["Nasi goreng"]==1)
	g.bab_baru()
	for i in 3:
		g.bicara(i)
		g.bicara(i)
		assert(d.hati[i]==1)
	h.tidur()
	h.tidur()
	assert(d.petak[47][1]==2)
	for i in 3:
		g.bicara(i)
	g.bab_baru()
	assert(d.irigasi and d.bab==4)
	g.beli(7,350)
	g.tunggang(8)
	assert(g.naik==8)
	d.hati[2] = 10
	g.lamar()
	assert(d.pasangan==2)
	for i in 7:
		h.tidur()
	assert(d.anak)
	g.aksi = ""
	g.pindah(2)
	d.tenaga = 0
	g._process(0.01)
	assert(d.tenaga==65 and d.daerah==3)
	assert(h.simpan(g.slot))
	d.uang = 0
	assert(h.muat(g.slot) and h.data.uang>0)
	var folder := DirAccess.open("user://")
	for akhir in ["",".bak"]:
		folder.remove("kebun90873.dat"+akhir)
	for judul in ["menu","baju","panduan","atur","kredit","peta","jurnal","kalender","pesta","kendaraan","warga","bicara","keluarga","pasar","tas","jual","ternak","rumah","tv","tidur","dapur","bengkel","slot"]:
		g.buka(judul)
		await process_frame
		await process_frame
		assert(g.tombol.size()>0)
	print("LULUS: kebun, cerita, keluarga, ternak, pingsan, simpan, muat dan menu")
	quit()
