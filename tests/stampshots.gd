extends Node
## The pictures on the place stamps (--test=stampshots --day=14 [--map=east], a window of 960x680) -> art/stamps/*.jpg; then godot --headless --path . --import
var town: Node3D
## place -> [x, z, height over the ground, which way (0 north, 90 east), up or down] where the place itself isn't the best view
const BEST := {"The castle in Tworków": [6.0, 36.0, 3.2, -28.0, 9.0], "The Rynek": [-6.0, 27.0, 8.5, 12.0, 3.0], "The Zamkowy bridge": [150.0, -225.0, 26.0, 22.0, -14.0], "The bridge over the Ulga canal": [-440.0, -1186.0, 7.0, 20.0, -4.0], "The great dam": [-1150.0, 1590.0, 34.0, 105.0, -13.0], "Park Roth": [-186.0, 771.0, 1.8, 285.0, 2.0],
	"Obora": [466.0, -1893.0, 11.0, 0.0, -24.0], "The prison tower": [26.0, 322.0, 1.8, 285.0, 14.0], "The Church of the Assumption": [2.0, 100.0, 1.8, 88.0, 16.0], "The observatory": [-972.0, 897.0, 1.8, -28.0, 8.0]}
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	await get_tree().create_timer(2.0).timeout
	var S := preload("res://scripts/stamp.gd")
	town.hud.visible = false
	town.life.set_process(false)
	town.life.minute = 640
	town.life.paint_sky()
	town.stars.visible = false
	for q: Array in town.stars.Places.LIST:
		var id: String = q[1][0]
		if q[0] != town.map or not town.stars.Data.LIST.has(id) or Settings.has_arg("only") and not str(Settings.arg("only")) in id:
			continue
		var b: Array = BEST.get(id, [q[2], q[3], 1.8, q[4], 6.0])
		for who: String in town.life.folk:
			town.life.folk[who].visible = false
		if id == "The bison farm" and town.bison.herd.size() > 0:
			var a: Node3D = town.bison.herd[0]
			var side: Vector3 = a.global_position + Vector3(4.2, 0, 3.0)
			b = [side.x, side.z, 1.5, rad_to_deg(atan2(a.global_position.x - side.x, -(a.global_position.z - side.z))), -3.0]
		town.walker.look_from(Vector3(b[0], town.floor_at(b[0], b[1]) + b[2], b[1]), -deg_to_rad(b[3]), deg_to_rad(b[4]))
		await get_tree().create_timer(0.9).timeout
		await RenderingServer.frame_post_draw
		var im := get_viewport().get_texture().get_image()
		im.resize(480, 340, Image.INTERPOLATE_LANCZOS)
		im.save_jpg(S.file(id), 0.88)
	print("RESULT ALL GOOD")
	get_tree().quit()
