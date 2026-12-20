# Rekam langsung dari adegan dengan --fixed-fps 24 dan --write-movie.
extends SceneTree

func _initialize() -> void:
	call_deferred("rekam")

func rekam() -> void:
	var g = load("res://utama.tscn").instantiate()
	root.add_child(g)
	g.d.menit = 493
	g.d.hari = 2
	g.d.hewan = [1,1,1,1,1]
	g.pindah(4)
	g.pemain = Vector2(710,321)
	g.tunggang(10)
	g.pergi(Vector2(245,321))
	for bingkai in 480:
		match bingkai:
			52: g.pergi(Vector2(714,335))
			104:
				g.d.rupa = 1
				g.pergi(Vector2(245,324))
			156:
				g.d.hari = 1
				g.d.menit = 427
				g.naik = -1
				g.pindah(0)
				g.pergi(Vector2(280,251))
			199: g.pergi(Vector2(711,251))
			229: g.elus(0)
			260: g.elus(1)
			302:
				g.tunggang(8)
				g.pergi(Vector2(278,251))
			354:
				g.tunggang(9)
				g.pergi(Vector2(700,251))
			410:
				g.d.menit = 1155
				g.naik = -1
				g.pergi(Vector2(402,251))
		await process_frame
	g.suara.stop()
	for pemutar in g.efek.kanal.values():
		pemutar.stop()
	await create_timer(0.18).timeout
	quit()
