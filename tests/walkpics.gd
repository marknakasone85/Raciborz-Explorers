extends Node
## You walk, and it's photographed (--test=walkpics --day=1 --from="x,z,turn" --secs=4 --name=snow, a window): footprints, puddles -> shots/look_NAME.jpg, the camera looks back at where you came from
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(1.5).timeout
	var l: Node = town.life
	l.told["letter"] = true
	l.minute = float(Settings.arg("minute", "600"))
	l.paint_sky()
	town.hud._tell_t = 0.0
	town.hud.visible = false
	var q: Array = str(Settings.arg("from", "0,20,0")).split(",")
	var w: CharacterBody3D = town.walker
	w.place(Vector3(float(q[0]), town.floor_at(float(q[0]), float(q[1])) + 0.1, float(q[1])), deg_to_rad(float(q[2])))
	var f := -w.global_basis.z
	w.drive = f * 2.6
	await get_tree().create_timer(float(Settings.arg("secs", "4"))).timeout
	if Settings.has_arg("puddle"):                                 # into the nearest one, with a jump
		for i in 400:
			var a := i * 0.5
			var p := w.global_position + Vector3(cos(a), 0, sin(a)) * i * 0.06
			if town.puddle(p.x, p.z):
				w.drive = Vector3.ZERO
				w.place(Vector3(p.x, town.floor_at(p.x, p.z) + 0.05, p.z), w.rotation.y)
				await get_tree().create_timer(0.3).timeout
				town.prints.splash(p, 1.5)
				await get_tree().create_timer(0.12).timeout
				break
	w.drive = Vector3.INF
	w.look_from(w.global_position + Vector3(0, 1.7, 0) + (f * 1.6 if not Settings.has_arg("puddle") else -f * 2.4), w.rotation.y + (PI if not Settings.has_arg("puddle") else 0.0), -0.42)
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("res://shots/look_%s.jpg" % Settings.arg("name", "walk"), 0.9)
	print("RESULT ALL GOOD")
	get_tree().quit()
