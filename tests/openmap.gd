extends Node
## Where people can walk (--test=openmap --box=x0,z0,x1,z1 [--to=x,z]): one letter a square of the paths: . open, # shut, f felt with the hand (ways.gd FEEL), P somebody with a name, T a tree of the Rynek
var town: Node3D
func _ready() -> void:
	while not town.ways.ready_:
		await get_tree().create_timer(0.1).timeout
	await get_tree().create_timer(0.5).timeout
	var b := str(Settings.arg("box")).split(",")
	var W: Node = town.ways
	var a: Vector2i = W.cell(float(b[0]), float(b[1]))
	var z: Vector2i = W.cell(float(b[2]), float(b[3]))
	var who := {}
	for k: String in town.life.folk:
		var p: Vector3 = town.life.folk[k].global_position
		who[W.cell(p.x, p.z)] = k
	for j in range(a.y, z.y + 1):
		var l := "%7.1f " % W._mid(Vector2i(a.x, j)).y
		for i in range(a.x, z.x + 1):
			var c := Vector2i(i, j)
			l += "P" if who.has(c) else ("f" if c in W._felt else ("#" if W.grid.is_point_solid(c) else "."))
		print(l)
	for c: Vector2i in who:
		if Rect2i(a, z - a).has_point(c):
			var r: Array = town.ways.route(town.start_place(), town.life.folk[who[c]].global_position)
			print(who[c], " ", c - a, " way of ", r.size(), " ends ", r[-1] if not r.is_empty() else "NOWHERE")
	print("RESULT ALL GOOD")
	get_tree().quit()
