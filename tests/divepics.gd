extends Node
## Pictures of the ring dive (--test=divepics, a window) -> shots/look_d1..3.jpg
var town: Node3D
func _ready() -> void:
	await get_tree().create_timer(1.5).timeout
	town.life.told["how_all"] = true
	town.life.told["letter"] = true
	town.life.minute = 640
	town.life.paint_sky()
	town.aqua.game("dive", 3)
	var g: Control = town.hud._page
	await get_tree().create_timer(0.8).timeout
	await snap("d1")
	g.at_ = Vector3(g.rings[0][2].x + 0.2, -0.9, g.rings[0][2].z + 2.6)
	g.turn = 0.0
	g.drive = {"go": 0.0, "turn": 0.0, "down": true}
	await get_tree().create_timer(0.9).timeout
	await snap("d2")
	print("RESULT ALL GOOD")
	get_tree().quit()
func snap(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("res://shots/look_%s.jpg" % n, 0.9)
