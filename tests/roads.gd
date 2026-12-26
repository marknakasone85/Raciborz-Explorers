extends Node
## Can you really walk where the golden trail leads (--test=roads [--map=east] [--part=0/3], --fixed-fps 60)? Walks from place to place along it. Says where it got stuck.
var town: Node3D
func _ready() -> void:
	var w: CharacterBody3D = town.walker
	var t0 := Time.get_ticks_msec()
	while not town.ways.ready_:
		await get_tree().process_frame
	print("     the net was ready after %d ms" % (Time.get_ticks_msec() - t0))
	var bad := 0
	var all: Array = town.life.Places.LIST.filter(func(q: Array) -> bool: return q[0] == town.map).map(func(q: Array) -> Array: return [q[1][0], Vector3(q[2], 0, q[3])])
	for who: String in town.life.folk:
		all.append([who, town.life.folk[who].global_position])
	if town.get("bikes"):
		for s: Array in town.bikes.stands():
			all.append(["bikes: " + s[0], s[1]])
	for s: Array in town.head["stops"]:
		if town.bus.TO.any(func(t: Array) -> bool: return t[0] == town.map and town.bus.nearest(town.head["stops"], t[2], t[3])[0] == s[0]):
			all.append(["stop: " + s[0], town.bus.front(s)])
	if town.map == "centre":
		for s: Array in town.critters.STRAYS:
			all.append(["stray " + s[2][0], Vector3(s[0], 0, s[1])])
		for k: String in ["photo", "bakery", "deli", "milkbar"]:
			all.append(["shop " + k, town.life.shop_at(k)])
		all.append(["my shelves", town.flat.shelves()])
		for id: String in town.finds.ALL:
			all.append(["find " + id, town.finds.where(id)])
	elif town.map == "east":
		for q: Array in town.forest.PATCHES:
			all.append([q[0], Vector3(q[1].x, 0, q[1].y)])
		all.append(["hutch", Vector3(town.forest.HUTCH.x, 0, town.forest.HUTCH.y + 1.6)])
		all.append(["goats", Vector3(town.forest.PENS[0][0].x, 0, town.forest.PENS[0][0].y)])
	if Settings.has_arg("only"):                       # (--only=shop: those whose name begins so)
		all = all.filter(func(q: Array) -> bool: return str(q[0]).begins_with(str(Settings.arg("only"))))
	var part := str(Settings.arg("part", "0/1")).split("/")
	var home := Vector3(-6, 0, 44) if town.map == "centre" else (Vector3(412, 0, -1640) if town.map == "east" else Vector3(44, 0, 62))
	for i in all.size():
		if i % int(part[1]) != int(part[0]):
			continue
		var from := home
		var to: Vector3 = all[i][1]
		from.y = town.floor_at(from.x, from.z)
		to.y = town.floor_at(to.x, to.z)
		var t1 := Time.get_ticks_usec()
		var r: Array = town.ways.route(from, to)
		var ms := (Time.get_ticks_usec() - t1) / 1000.0
		if r.is_empty():
			bad += int(from.distance_to(to) > 8.0)
			print("%s %s: no way there" % ["BAD " if from.distance_to(to) > 8.0 else "ok  ", all[i][0]])
			continue
		w.place(from + Vector3.UP * 0.3, 0.0)
		var stuck := 0
		var k := 1
		var best := 1e9
		var still := 0.0
		while k < r.size():
			var d: Vector3 = r[k] - w.global_position
			d.y = 0.0
			if d.length() < (1.0 if k < r.size() - 1 else 2.6):
				k += 1
				best = 1e9
				continue
			if d.length() < best - 0.1:
				best = d.length()
				still = 0.0
			still += 1.0 / 60.0
			if still > 2.5:
				stuck += 1
				var ahead: Vector3 = w.global_position + d.normalized() * town.ways._side * 0.6
				var c := KinematicCollision3D.new()
				w.test_move(w.global_transform, d.normalized() * 1.0, c)
				print("     SNAG [%.1f, %.1f] %s" % [ahead.x, ahead.z, c.get_collider().get_parent().name if c.get_collider() else "?"])
				print("     stuck at %.1f, %.1f on the way to %.1f, %.1f" % [w.global_position.x, w.global_position.z, r[k].x, r[k].z])
				w.place(r[k] + Vector3.UP * 0.3, 0.0)
				still = 0.0
				if stuck > 5:
					break
			w.drive = d.normalized() * 13.0
			await get_tree().physics_frame
		w.drive = Vector3.INF
		bad += int(stuck > 0)
		print("%s %s: %d m (%d straight), %d corners, stuck %d times, found in %.0f ms" % ["ok  " if stuck == 0 else "BAD ", all[i][0], town.ways.length(r), from.distance_to(to), r.size(), stuck, ms])
	print("RESULT %s" % ("ALL GOOD" if bad == 0 else "%d PROBLEMS" % bad))
	get_tree().quit()
