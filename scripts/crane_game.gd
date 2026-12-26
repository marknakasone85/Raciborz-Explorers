extends "res://scripts/pool_game.gd"
## Putting the Matka Polka monument up again with a crane (sights.gd), on the real spot: A and D move the hook, Space lowers it: over a piece it takes it, over the foot it sets it down. What's below has to stand before what's above it.
## 1: six pieces, a quiet hook, and a pale shape shows where each goes. 2: nine, and the load swings when you hurry. 3: twelve and wind, and only four mistakes. The pieces are cut out of the real shape (sights.gd body()).

const Sights := preload("res://scripts/sights.gd")
const TOP := 10.6                            # the beam, over the lawn
const REST := 8.9                            # how high the hook travels
const CUTS := [[], [0.0, 1.9, 3.9, 5.92], [0.0, 1.3, 2.6, 3.8, 4.85, 5.92], [0.0, 0.7, 1.4, 2.1, 2.8, 3.5, 4.2, 4.95, 5.92]]
const LIVES := [0, 99, 7, 4]
const NEAR := [0.0, 0.42, 0.34, 0.27]        # how exactly it has to hang over its place
var parts: Array = []                        # {node, rank, home (its middle, from the foot's), low (its lowest), tall, lie: where it lies, done}
var hook := 0.0                              # along the beam, from the monument
var pace := 0.0
var rope := TOP - REST
var angle := 0.0
var spin := 0.0
var load_ := -1
var going := ""                              # "", down, up
var goal := 0.0                              # how long the rope is to be
var then := ""                               # what happens at the bottom: take, set, miss, back
var lives := 99
var hands := NAN                             # a test's own hands
var clock := 0.0
var _hook: Node3D
var _car: Node3D
var _rope: MeshInstance3D
var _ghost: Node3D
var _ghost_of := -1
var _won_t := -1.0


func home() -> Node3D:
	return town.sights


func _y() -> float:
	return town.height(Sights.AT.x, Sights.AT.y)


func begin() -> void:
	lives = LIVES[level]
	lido.statue.visible = false
	for k: String in town.life.folk:                                       # (nobody stands about under a crane)
		if town.life.folk[k].global_position.distance_to(lido.base) < 16.0:
			town.life.folk[k].visible = false
	var cuts: Array = CUTS[level]
	for i in cuts.size() - 1:
		var k := Kit.new()
		Sights.body(k, cuts[i], cuts[i + 1], cuts[i])
		_part(k, i, Vector3(0, cuts[i], 0), float(cuts[i + 1]) - float(cuts[i]), 0.82)
	var k := Kit.new()
	if level == 1:                                                          # (head, child and arms: three pieces; the arms together)
		Sights.head(k, 5.86)
		_part(k, 50, Vector3(0, 5.86, 0), 0.75, 0.3)
		k = Kit.new()
		Sights.child(k, 5.36)
		_part(k, 50, Vector3(0, 5.36, 0), 1.0, 0.25)
		k = Kit.new()
		for i in 2:
			Sights.arm(k, i, 5.4)
		_part(k, 60, Vector3(0, 5.4, 0), 1.35, 0.8)
	else:
		Sights.head(k, 5.86)
		_part(k, 50, Vector3(0, 5.86, 0), 0.75, 0.3)
		k = Kit.new()
		Sights.child(k, 5.36)
		_part(k, 50, Vector3(0, 5.36, 0), 1.0, 0.25)
		for i in 2:
			k = Kit.new()
			Sights.arm(k, i, 5.4)
			_part(k, 60, Vector3(0, 5.4, 0), 1.35, 0.45)
	var order := range(parts.size())
	for i in range(order.size() - 1, 0, -1):
		var j := randi() % (i + 1)
		var x: int = order[i]
		order[i] = order[j]
		order[j] = x
	var left := -2.6
	var right := 2.6
	for n in order.size():
		var p: Dictionary = parts[order[n]]
		var w: float = p["wide"]
		var x := 0.0
		if n % 2 == 0:
			x = right + w
			right += w * 2.0 + 0.45
		else:
			x = left - w
			left -= w * 2.0 + 0.45
		p["lie"] = Vector3(x, 0, 0.6)
		_lay(order[n])
	_model()
	leave = Vector3(Sights.AT.x + 2.6, _y(), Sights.AT.y + 6.2)
	leave_way = 0.4
	hook = 3.0
	cam.fov = 58.0
	var o := Vector3(Sights.AT.x, _y(), Sights.AT.y)
	var far := maxf(13.5, (right - left) * 0.5 * 1.10)
	cam.look_at_from_position(o + Vector3((left + right) * 0.5, 3.5, far), o + Vector3((left + right) * 0.5, 4.2, 0))
	say("Up it goes!", "Do dzieła!", 1.4)


func _part(k: Kit, rank: int, home_: Vector3, tall: float, wide: float) -> void:
	var n := Node3D.new()
	put(n)
	k.put(n)
	parts.append({"node": n, "rank": rank, "home": home_, "tall": tall, "wide": wide, "lie": Vector3.ZERO, "done": false})


## The middle of a piece, sideways: the figure leans, so it isn't over the foot's middle
func mid(i: int) -> float:
	var p: Dictionary = parts[i]
	if p["rank"] < 50:
		var h: float = p["home"].y
		return float(Sights.ring(h + p["tall"] * 0.5)[2])
	var box: AABB = (p["node"].get_child(0) as MeshInstance3D).get_aabb()
	return box.get_center().x


func _lay(i: int) -> void:
	var p: Dictionary = parts[i]
	var o := Vector3(Sights.AT.x, _y(), Sights.AT.y)
	p["node"].global_position = o + p["lie"] + Vector3(-mid(i), 0.02, 0)
	p["node"].rotation = Vector3.ZERO


func _model() -> void:
	var o := Vector3(Sights.AT.x, _y(), Sights.AT.y)
	var k := Kit.new()
	var yellow := Color(0.95, 0.70, 0.10)
	for z: float in [-0.35, 0.35]:                                         # the beam: a lattice across the picture
		for y: float in [0.0, 0.7]:
			k.tube([o + Vector3(-22, TOP + y, z), o + Vector3(22, TOP + y, z)], 0.055, yellow, Kit.GLAZE, 8)
	for i in 44:
		var x := -22.0 + i
		for z: float in [-0.35, 0.35]:
			k.tube([o + Vector3(x, TOP + 0.7 * float(i % 2), z), o + Vector3(x + 1.0, TOP + 0.7 * float((i + 1) % 2), z)], 0.030, yellow, Kit.GLAZE, 6)
	k.box(o + Vector3(-19.5, -0.2, -1.6), Vector3(1.6, TOP + 0.9, 1.0), yellow, Kit.GLAZE, 0.05)
	k.put(put(Node3D.new()) as Node3D)
	_car = put(Node3D.new())
	k = Kit.new()
	k.box(Vector3(0, -0.30, 0), Vector3(1.1, 0.26, 0.95), Color(0.20, 0.22, 0.25), Kit.METAL, 0.03)
	k.put(_car)
	_rope = MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 0.025
	c.bottom_radius = 0.025
	c.height = 1.0
	c.radial_segments = 6
	c.rings = 0
	c.material = Lido_._shine(Color(0.12, 0.12, 0.13), 0.6)
	_rope.mesh = c
	put(_rope)
	_hook = put(Node3D.new())
	k = Kit.new()
	k.box(Vector3(0, 0.10, 0), Vector3(0.40, 0.42, 0.22), Color(0.92, 0.62, 0.08), Kit.GLAZE, 0.05)
	k.tube([Vector3(0, 0.10, 0), Vector3(0, -0.10, 0), Vector3(0.13, -0.22, 0), Vector3(0.05, -0.36, 0), Vector3(-0.11, -0.30, 0)], [0.045, 0.045, 0.045, 0.040, 0.020], Color(0.30, 0.31, 0.33), Kit.METAL, 10)
	k.put(_hook)


const Lido_ := preload("res://scripts/lido.gd")


func _exit_tree() -> void:
	var next: Control = hud._page                                          # ("once more": the next one's begun, and its lawn stays as it is)
	if next != self and is_instance_valid(next) and next.get("parts") != null:
		super()
		return
	lido.statue.visible = true
	for k: String in town.life.folk:
		if town.life.folk[k].global_position.distance_to(lido.base) < 16.0:
			town.life.folk[k].visible = town.seasons == null or town.seasons.is_here(k)
	super()


## Is everything under it standing?
func ready_for(i: int) -> bool:
	return parts.all(func(p: Dictionary) -> bool: return p["done"] or int(p["rank"]) >= int(parts[i]["rank"]))


func load_x() -> float:                                                 # where the load hangs, sideways
	return hook + sin(angle) * rope


## Space
func drop() -> void:
	if going != "" or over or _won_t >= 0.0:
		return
	var x := load_x()
	if load_ < 0:
		var best := -1
		for i in parts.size():
			var p: Dictionary = parts[i]
			if not p["done"] and absf(float(p["lie"].x) - x) < maxf(0.55, float(p["wide"])) and (best < 0 or absf(float(p["lie"].x) - x) < absf(float(parts[best]["lie"].x) - x)):
				best = i
		going = "down"
		then = "take:%d" % best if best >= 0 else "miss"
		goal = TOP - (float(parts[best]["tall"]) + 0.45 if best >= 0 else 1.2)
		return
	var p: Dictionary = parts[load_]
	var to := x - mid(load_)                                                # how far from its place
	going = "down"
	if absf(to) > 1.6:                                                      # back on the lawn
		then = "back"
		goal = TOP - (float(p["tall"]) + 0.45)
	elif not ready_for(load_):
		then = "early"
		goal = TOP - minf(REST, float(p["home"].y) + float(p["tall"]) + 0.55 + 0.9)
	elif absf(to) > NEAR[level]:
		then = "right" if to < 0.0 else "left"
		goal = TOP - (float(p["home"].y) + float(p["tall"]) + 0.55 + 0.45 + 0.35)
	else:
		then = "set"
		goal = TOP - (float(p["home"].y) + float(p["tall"]) + 0.55 + 0.45)


func _bottom() -> void:
	going = "up"
	goal = TOP - REST
	match then.get_slice(":", 0):
		"take":
			load_ = int(then.get_slice(":", 1))
			Sfx.near("clang", -8.0)
			if level == 1 and not ready_for(load_):
				say("That one goes higher up. Try a wider one first!", "Ta część idzie wyżej. Najpierw jakaś szersza!", 2.4)
		"miss":
			say("Nothing there", "Tu nic nie ma", 1.0)
		"back":
			parts[load_]["lie"].x = clampf(load_x(), -20.0, 20.0)
			_lay(load_)
			load_ = -1
			Sfx.near("thunk", -4.0)
		"early":
			_mistake("Something's still missing below it!", "Pod spodem jeszcze czegoś brakuje!")
		"left":
			_mistake("A little more to the left", "Trochę bardziej w lewo")
		"right":
			_mistake("A little more to the right", "Trochę bardziej w prawo")
		"set":
			var p: Dictionary = parts[load_]
			p["done"] = true
			p["node"].global_position = lido.base + p["home"] + Vector3(0, 0, 0)
			p["node"].rotation = Vector3.ZERO
			load_ = -1
			Sfx.near("clang", -2.0)
			var n := parts.filter(func(q: Dictionary) -> bool: return not q["done"]).size()
			if n == 0:
				_won_t = 0.0
				Sfx.near("clap")
				say("It's standing!", "Stoi!", 2.0)
			else:
				say("Perfect!", "Idealnie!", 0.9)


func _mistake(en: String, pl: String) -> void:
	lives -= 1
	Sfx.near("thunk")
	say(en, pl, 2.0)
	if lives <= 0:
		_won_t = -2.0


func _process(dt: float) -> void:
	dt = minf(dt, 0.05)
	clock += dt
	if over:
		return
	if _won_t == -2.0 and going == "":
		finish(["The crane needs a rest", "Dźwig musi odpocząć"], ["Pani Wiola: \"Slowly! The one who hurries sets it down twice.\" Wait until the load hangs still, and then lower it.", "Pani Wiola: „Spokojnie! Kto się spieszy, ten ustawia dwa razy”. Poczekaj, aż ładunek przestanie się kołysać, i dopiero opuszczaj."], false, "wiola", 3)
		return
	if _won_t >= 0.0:
		_won_t += dt
		if _won_t > 1.8:
			finish(["The monument's up!", "Pomnik stoi!"], [["", ""], ["The real one's bronze, 6.7 metres high and weighs three tonnes. It was put together from thirty pieces in 1973.", "Prawdziwy jest z brązu, ma 6,7 metra i waży trzy tony. W 1973 roku złożono go z trzydziestu części."],
				["First they wanted her to carry three children, and to wear Silesian dress. In the end it was one child.", "Najpierw miała nieść troje dzieci i być w śląskim stroju. W końcu niesie jedno dziecko."], ["When she was unveiled on 14 July 1973, 20 thousand people came to look. For a while newly-weds used to bring her flowers.", "Na odsłonięcie 14 lipca 1973 roku przyszło 20 tysięcy ludzi. Przez pewien czas pary młode przynosiły tu kwiaty."]][level], true, "wiola", [0, 6, 8, 10][level])
			return
	var hand := hands if not is_nan(hands) else held(KEY_A, KEY_D, KEY_LEFT, KEY_RIGHT)
	if going != "":
		hand = 0.0
	var was := pace
	pace = move_toward(pace, hand * 6.2, dt * (10.0 if level == 1 else 7.5))
	hook = clampf(hook + pace * dt, -20.0, 20.0)
	var push := (pace - was) / maxf(dt, 0.001)
	var wind := 0.0 if level < 3 else 0.55 * sin(clock * 0.7) + 0.35 * sin(clock * 1.9)
	var calm: float = [0.0, 3.2, 1.1, 0.95][level]
	spin += (-9.8 / maxf(rope, 1.6) * sin(angle) - calm * spin - push / maxf(rope, 1.6) * [0.0, 0.35, 0.85, 0.85][level] + wind * float(load_ >= 0) / maxf(rope, 1.6)) * dt
	angle = clampf(angle + spin * dt, -0.7, 0.7)
	if going != "":
		if going == "down":
			spin *= 1.0 - minf(1.0, dt * 5.0)
			angle *= 1.0 - minf(1.0, dt * (5.0 if then == "set" else 1.0))
		rope = move_toward(rope, goal, dt * 6.6)
		if absf(rope - goal) < 0.005:
			if going == "down":
				_bottom()
			else:
				going = ""
	_place()
	queue_redraw()


func _place() -> void:
	var o := Vector3(Sights.AT.x, _y(), Sights.AT.y)
	_car.global_position = o + Vector3(hook, TOP, 0)
	var end := o + Vector3(hook + sin(angle) * rope, TOP - cos(angle) * rope, 0)
	_hook.global_position = end
	_hook.rotation.z = angle
	var from := _car.global_position - Vector3.UP * 0.3
	_rope.global_position = (from + end) * 0.5
	_rope.rotation.z = angle
	_rope.scale.y = maxf(0.05, from.distance_to(end) - 0.3)
	if load_ >= 0:
		var p: Dictionary = parts[load_]
		var n: Node3D = p["node"]
		n.rotation.z = angle
		n.global_position = end + Vector3(0, -0.45 - float(p["tall"]), 0).rotated(Vector3.BACK, angle) - Vector3(mid(load_), 0, 0)
	if load_ != _ghost_of:
		_ghost_of = load_
		if _ghost:
			_ghost.queue_free()
			_ghost = null
		if load_ >= 0 and level < 3:
			_ghost = Node3D.new()
			put(_ghost)
			var m := MeshInstance3D.new()
			m.mesh = (parts[load_]["node"].get_child(0) as MeshInstance3D).mesh
			m.material_override = Kit.ghost()
			_ghost.add_child(m)
			_ghost.global_position = lido.base + parts[load_]["home"]


func _input(e: InputEvent) -> void:
	if over:
		return
	if pressed(e, [KEY_SPACE, KEY_S, KEY_DOWN, KEY_F, KEY_ENTER]) or (e is InputEventMouseButton and e.pressed):
		get_viewport().set_input_as_handled()
		drop()


func _draw() -> void:
	if over:
		return
	var n := parts.filter(func(q: Dictionary) -> bool: return q["done"]).size()
	big(Words.two("%d of %d pieces" % [n, parts.size()], "Części: %d z %d" % [n, parts.size()]) + ("" if level == 1 else Words.two("     mistakes left: %d" % maxi(0, lives), "     pomyłki: jeszcze %d" % maxi(0, lives))), 62, 34)
	if load_ >= 0 and going == "":                                           # a plumb line under the load
		var o := Vector3(Sights.AT.x, _y(), Sights.AT.y)
		var a := cam.unproject_position(o + Vector3(load_x(), REST - 1.0 - float(parts[load_]["tall"]), 0))
		var b := cam.unproject_position(o + Vector3(load_x(), 0.6, 0))
		draw_dashed_line(a, b, Color(1.0, 0.82, 0.24, 0.8), 3.0, 12.0)
	_draw_say(get_process_delta_time())
	keys_line([[["A", "D"], Words.two("Move the hook", "Przesuń hak")], [["Space"], Words.two("Lower it", "Opuść") if load_ < 0 else Words.two("Set it down", "Postaw")], [["Esc"], Words.two("Leave", "Wyjdź")]])
