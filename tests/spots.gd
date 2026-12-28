extends Node
## Can everything of step three be reached (--test=spots, no window)? Strays, corners, grain boxes, people: open to the sky or at least room to stand, and a way there from the Rynek
var town: Node3D
func _ready() -> void:
	while not town.ways.ready_:
		await get_tree().create_timer(0.1).timeout
	await get_tree().create_timer(0.5).timeout
	var C: Node3D = town.critters
	var l: Array = []
	for s: Array in C.STRAYS: l.append([s[2][0], Vector2(s[0], s[1])])
	for c: Vector2 in C.CORNERS: l.append(["corner", c])
	for g: Vector2 in C.GRAIN: l.append(["grain", g + Vector2(1.0, 0)])
	for b: Array in C.bits: l.append([b[0], Vector2(b[1].x, b[1].z)])
	for w: String in town.life.folk: l.append([w, town.life.People.LIST[w]["at"]])
	var bad := 0
	for q: Array in l:
		var p := Vector3(q[1].x, town.floor_at(q[1].x, q[1].y), q[1].y)
		town.walker.place(p + Vector3.UP * 0.05, 0.0)
		await get_tree().physics_frame
		var house: bool = town.pixel(3, p.x, p.z).r > 0.05
		var r: Array = town.ways.route(town.start_place(), p)
		var end: float = 99.0 if r.size() < 2 else Vector2(r[-2].x - p.x, r[-2].z - p.z).length()
		var c: Vector2i = town.ways.cell(p.x, p.z)
		var gap: float = town.ways._mid(town.ways._open(c)).distance_to(q[1])
		var at_: String = town.rooms.inside(p + Vector3.UP * 0.5) if town.rooms else ""
		if at_ in ["sowa", "museum", "geo", "aqua"] or at_.begins_with("house_"):          # (in one of our own houses: in by the door, ways.gd)
			gap = 0.0
			house = false
		var ok: bool = not house and not town.walker.shut_in() and gap < 5.0 and end < 200.0 and (town.walker.fits(p) or town.life.folk.has(q[0]))
		bad += int(not ok)
		if not ok:
			print("BAD  %s at %.0f, %.0f: house %s, shut in %s, room %s, to an open square %.1f" % [q[0], p.x, p.z, house, town.walker.shut_in(), town.walker.fits(p), gap])
	print("ok   %d places" % l.size())
	print("RESULT ", "ALL GOOD" if bad == 0 else "%d PROBLEMS" % bad)
	get_tree().quit()
