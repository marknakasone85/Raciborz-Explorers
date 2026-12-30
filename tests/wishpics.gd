extends Node
## Pictures of the neighbours' wishes (--test=wishpics --only=snow,leaves, a window): what lies about, the ! over their head, the page "What now?" -> shots/look_w_*.jpg
var town: Node3D
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	await get_tree().create_timer(1.8).timeout
	var l: Node = town.life
	l.told["letter"] = true
	l.told["how_all"] = true
	const W := preload("res://scripts/data/wishes.gd")
	for id: String in str(Settings.arg("only", "snow,pansies,snails,leaves,chestnuts,feeders")).split(","):
		var q: Dictionary = W.LIST[id]
		l.day += 1
		l.Year.base = [l.day, {"winter": 4, "spring": 8, "summer": 14, "autumn": 21}[q["season"]], 0]
		l.minute = 640
		l.paint_sky()
		await get_tree().create_timer(1.2).timeout
		var o: Vector3 = l.folk[q["who"]].global_position
		if id == "snow":
			var g := town.walker as Node3D
			town.walker.place(o + Vector3(3.6, 0.2, 2.6), 0.0)
			await _look(o + Vector3.UP * 1.2)
			await snap("mark")
			town.hud.open("now")
			await snap("now")
			town.hud.close()
		town.errands.begin(id)
		await get_tree().create_timer(0.4).timeout
		var a: Vector3 = town.errands.spots.values()[0]
		var d := (o - a).normalized()
		town.walker.place(a - d * 1.5 + Vector3.UP * 0.2, 0.0)
		await _look(a + Vector3.UP * 0.1)
		await snap(id)
		town.errands.drop()
	print("RESULT ALL GOOD")
	get_tree().quit()
func _look(p: Vector3) -> void:
	await get_tree().create_timer(0.5).timeout
	var w: Node3D = town.walker
	var d: Vector3 = p - w.cam.global_position
	w.rotation.y = atan2(-d.x, -d.z)
	w._pitch = atan2(d.y, Vector2(d.x, d.z).length())
	w.cam.rotation.x = w._pitch
func snap(n: String) -> void:
	await get_tree().create_timer(0.6).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("res://shots/look_w_%s.jpg" % n, 0.9)
