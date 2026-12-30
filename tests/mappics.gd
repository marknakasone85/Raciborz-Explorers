extends Node
## Pictures of the map, the calendar and the bedtime question (--test=mappics [--lang=en], a window) -> shots/look_mp_*.jpg
var town: Node3D
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	await get_tree().create_timer(1.8).timeout
	var l: Node = town.life
	l.told["letter"] = true
	l.told["met"] = ["walenty", "bolek", "zofia", "beata", "iga", "klara"]
	l.stars["walenty"] = 2
	l.stars["bolek"] = 1
	l.been = ["The Rynek", "The museum", "The H2Ostróg pools", "The yard market", "The prison tower", "Park Roth"]
	town.hud._tell_t = 0.0
	town.hud.open("map")
	var m: Control = town.hud._page
	await snap("map")
	for q: Array in [["The Rynek", "place"], ["The yard market", "market"], ["Pan Walenty", "walenty"], ["Pani Krysia", ""], ["Pan Leon", "unmet"], ["The bakery", "bakery"], ["The station", "new"]]:
		for i in m._pins.size():
			if m._pins[i][1][0] == q[0] and q[1] != "":
				m.choose(i)
				await snap("map_" + q[1])
				break
	m.choose(-1)
	m.zoom(1)
	await snap("zoom1")
	m.zoom(1)
	m.zoom(1)
	await snap("zoom3")
	m.zoom(1)
	await snap("zoom4")
	for i in 5:
		m.zoom(-1)
	m.zoom(1, Vector2(1420, 200))
	await snap("zoom_north")
	town.hud.close()
	const Mem := preload("res://scripts/memories.gd")
	Profile.data["life"] = {"day": 7, "home": ["ryebread", "milk"], "cal": [7, 9, 3]}
	Mem.keep(["The beginning of May", "Początek miesiąca: maj"], true)
	Mem.keep(["You saved it", "Zapis zrobiony przez ciebie"])
	town.hud.open("calendar")
	await snap("calendar")
	town.hud.close()
	l.minute = 1300.0
	l._tomorrow()
	await snap("tomorrow")
	print("RESULT ALL GOOD")
	get_tree().quit()
func snap(n: String) -> void:
	await get_tree().create_timer(0.35).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("res://shots/look_mp_%s%s.jpg" % [n, "_en" if Settings.arg("lang") == "en" else ""], 0.9)
