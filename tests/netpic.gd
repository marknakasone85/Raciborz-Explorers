extends Node
## The net of ways as letters (--test=netpic --box=x0,z0,x1,z1): # shut, . street, - grass
var town: Node3D
func _ready() -> void:
	while not town.ways.ready_:
		await get_tree().process_frame
	var b := str(Settings.arg("box")).split(",")
	var a: Vector2i = town.ways.cell(float(b[0]), float(b[1]))
	var c: Vector2i = town.ways.cell(float(b[2]), float(b[3]))
	for j in range(a.y, c.y + 1):
		var s := "%7.1f " % town.ways._mid(Vector2i(0, j)).y
		for i in range(a.x, c.x + 1):
			var p := Vector2i(i, j)
			s += "#" if town.ways.grid.is_point_solid(p) else ("." if town.ways.grid.get_point_weight_scale(p) < 1.5 else "-")
		print(s)
	print("RESULT ALL GOOD")
	get_tree().quit()
