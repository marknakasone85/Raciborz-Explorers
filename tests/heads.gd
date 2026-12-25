extends Node
## People from close by (--test=heads --who=heniek,rudi [--state=0..5], a window) -> shots/look_head_*.jpg
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(1.8).timeout
	var l: Node = town.life
	l.set_process(false)
	l.minute = 640
	l.paint_sky()
	town.hud.visible = false
	if Settings.has_arg("state"):
		l.told["street"] = {"heniek": int(Settings.arg("state")), "zbyszek": int(Settings.arg("state")), "lucyna": int(Settings.arg("state")), "rudi": int(Settings.arg("state"))}
		town.wanderers._dress_all()
	for w: String in str(Settings.arg("who")).split(","):
		var f: Node3D = l.folk[w]
		var p: Vector3 = f.global_position + Vector3.UP * 1.60 - f.global_basis.z * 1.05
		town.walker.look_from(p, f.rotation.y + PI, -0.08)
		await get_tree().create_timer(0.8).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("res://shots/look_head_%s%s.jpg" % [w, Settings.arg("state", "")], 0.92)
	print("RESULT ALL GOOD")
	get_tree().quit()
