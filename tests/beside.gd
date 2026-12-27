extends "res://tests/play.gd"
## A bicycle left beside everybody there is (--test=beside [--map=east] --profile=t_beside, no window). Found by the owner: F always talked to whoever stood there, and the bicycle could never be got on again.
## E gets on and off, whoever's there; F talks to who you look at, and gets on when you look at the bicycle.

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	w = town.walker
	l = town.life
	h = town.hud
	w.set_process_unhandled_input(true)
	Profile.data["life"] = {"day": 14, "money": 30, "told": {"letter": true, "how_all": true}}
	l._load()
	h.refresh()
	while not town.ways.ready_:
		await wait(0.1)
	await wait(0.5)
	var n := 0
	var looked := 0
	for who: String in l.folk:
		var f: Node3D = l.folk[who]
		if not f.visible or not f.is_inside_tree():
			continue
		var p := f.global_position
		if town.rooms and town.rooms.inside(p + Vector3.UP * 0.5) != "":
			continue
		var spot := Vector3.INF
		for i in 12:
			var q := p + Vector3(sin(TAU * i / 12.0), 0, cos(TAU * i / 12.0)) * 1.8
			q.y = town.floor_at(q.x, q.z)
			if absf(q.y - p.y) < 0.5 and w.fits(q):
				spot = q
				break
		if spot == Vector3.INF:
			continue
		n += 1
		w.place(spot + Vector3.UP * 0.1, 0.0)
		await wait(0.2)
		town.bikes.own_now = false
		town.bikes._gone()
		town.bikes.left = town.bikes.model(town.bikes.RED)
		town.bikes.add_child(town.bikes.left)
		town.bikes.left.global_position = spot + (p - spot).normalized().rotated(Vector3.UP, PI * 0.5) * 0.7
		look(f.global_position)
		await wait(0.2)
		l._look_round()
		var near: String = l.near_person()
		if near != who:
			print("note: ", who, " and ", near, " side by side")
		var other: Array = l.other()
		if other.is_empty() or other[0] != "bike:left" or str(l.offer()[0]) == "bike:left":
			ok(false, "%s: F %s, E %s" % [who, str(l.offer()), str(other)])
		if DisplayServer.get_name() != "headless" and who == Settings.arg("part"):
			await wait(1.5)
			get_viewport().get_texture().get_image().save_png("user://beside.png")
			_end()
			return
		await key(KEY_E)
		if w.ride != "bike":
			ok(false, "%s: E didn't get me on" % who)
			continue
		await wait(0.1)
		await key(KEY_E)
		if w.ride != "" or h.page != "":
			ok(false, "%s: E didn't get me off (%s, page %s)" % [who, w.ride, h.page])
			w.get_off()
		await wait(0.2)
		if town.bikes.left == null:
			ok(false, "%s: the bicycle has gone" % who)
			continue
		var b: Vector3 = town.bikes.left.global_position
		if l._towards(p) < 0.99 and (b - w.global_position).normalized().dot((p - w.global_position).normalized()) < 0.75:            # (unless they stand one behind the other)
			look(b)
			looked += 1
			await wait(0.15)
			await key(KEY_F)
			if w.ride != "bike":
				ok(false, "%s: looking at the bicycle, F did %s" % [who, str(l.offer())])
				h.close()
			else:
				await key(KEY_E)
	ok(n >= int({"centre": 21, "east": 9, "north": 2, "south": 2}[town.map]), "a bicycle beside %d people: on, off; and %d times by looking at it" % [n, looked])
	ok(looked > n / 3, "looked at it often enough")
	_end()


func look(p: Vector3) -> void:
	var d := p - w.global_position
	w.rotation.y = atan2(-d.x, -d.z)
