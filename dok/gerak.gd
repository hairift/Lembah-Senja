extends SceneTree

func _initialize() -> void:
	call_deferred("uji")

func uji() -> void:
	var g = load("res://utama.tscn").instantiate()
	root.add_child(g)
	g.pindah(0)
	await process_frame
	var ketuk := InputEventMouseButton.new()
	ketuk.button_index = MOUSE_BUTTON_LEFT
	ketuk.pressed = true
	ketuk.position = Vector2(369,310)*g.skala
	g._unhandled_input(ketuk)
	assert(g.setelah.is_valid())
	g.pemain = g.tujuan
	g._process(0.01)
	assert(g.d.petak[3][0]==-2)
	g.aksi = ""
	for jenis in ["jalan","sepeda","motor","kuda","kerbau","tanam","gali","air","pancing","masak","tidur"]:
		g.naik = -1
		g.pindah(3 if jenis in ["masak","tidur"] else 0)
		g.d.hari = 5 if jenis=="motor" else 1
		g.pemain = Vector2(735,260) if jenis in ["masak","pancing"] else Vector2(456,332)
		g.tujuan = g.pemain
		if jenis in ["jalan","sepeda","motor","kuda","kerbau"]:
			g.naik = {"jalan":-1,"sepeda":10,"motor":11,"kuda":8,"kerbau":9}[jenis]
			g.pergi(Vector2(738,330))
		else:
			g.adegan(jenis,2)
			g.mulai_aksi -= 0.86
		await create_timer(0.15).timeout
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://rilis/"+jenis+".png")
		g.aksi = ""
	g.suara.stop()
	g.buka("judul")
	for p in g.efek.kanal.values():
		p.stop()
	await create_timer(0.4).timeout
	print("LULUS: ketuk petak dan render 11 adegan")
	quit()
