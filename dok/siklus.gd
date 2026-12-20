extends SceneTree

func _initialize() -> void:
	call_deferred("uji")

func foto(nama:String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://rilis/"+nama+".png")

func uji() -> void:
	var g = load("res://utama.tscn").instantiate()
	root.add_child(g)
	g.pindah(4)
	g.d.menit = 495
	g.d.hari = 2
	g.d.hewan = [1,1,1,1,1]
	g.set_process(false)
	assert(g.efek.pijak(41,0,-1)==false)
	assert(g.efek.pijak(1,0,-1))
	g.efek.volume_kaki = 0
	assert(not g.efek.pijak(100,2,-1))
	for i in 11:
		var w = g.warga[i]
		w.jalan(480,0.01,g.warga,Vector2.ZERO,3,false)
		w.posisi = w.tujuan+Vector2(0,92)
		var urutan := {}
		for j in 36:
			w.jalan(480,0.04,g.warga,Vector2.ZERO,3,false)
			urutan[g.gerak_desa.bingkai_warga(w.jarak)] = true
		assert(urutan.size()==4)
	for jenis in [10,11,8,9]:
		g.naik = jenis
		for rupa in 2:
			g.d.rupa = rupa
			for arah in [-1,1]:
				g.pemain = Vector2(505,306)
				g.pergi(g.pemain+Vector2(arah*164,0))
				g._process(0.15)
				assert(g.kiri==(arah<0))
				g.queue_redraw()
				await foto("arah%d_%d_%d"%[jenis,rupa,arah])
	g.naik = -1
	g.pindah(0)
	g.d.hari = 1
	g.d.menit = 433
	g._process(0.08)
	g.queue_redraw()
	await foto("pagi")
	g.d.menit = 1150
	g._process(0.08)
	g.queue_redraw()
	await foto("malam")
	for i in 5:
		g.elus(i)
		assert(g.gerak_desa.disayang[i]>0)
	g.buka("ternak")
	g.queue_redraw()
	await foto("ternak")
	g.buka("atur")
	g.queue_redraw()
	await foto("volume")
	g.suara.stop()
	for p in g.efek.kanal.values():
		p.stop()
	await create_timer(0.35).timeout
	print("LULUS: empat bingkai per warga, arah tunggangan, jarak pijakan dan mode senyap")
	quit()
