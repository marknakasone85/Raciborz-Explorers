extends "res://scripts/puzzle.gd"
## Fishing (asked: a rod or a net, different baits for different fish, take them home or sell them). You see into the water from the side. Choose a bait, click where it should go; the float dips a little: wait! It goes under: strike (Space).
## Then hold Space to reel in, and let go while the fish pulls; the landing net at the end. Measure it: too short, and it goes back. Goes on until you leave.

const Fish := preload("res://scripts/data/fish.gd")
const TOP := 150.0                         # the water's surface
const FLOOR := 556.0
var water := "canal"
var ice := false                            # winter: a hole in the ice; the bait only goes straight down, and you jig it (hold Space a moment, let go)
var jig := 0.0
const HOLE := 520.0
var bait := ""
var stage := "choose"                       # choose, wait, reel, net, look
var hook := Vector2()
var shoal: Array = []                       # [kind, where, which way, cm, busy: how long it stays away]
var catch_: Array = []                      # [kind, cm]
var who := -1
var nibbles := 0
var under := 0.0
var dip := 0.0
var _wait := 0.0
var strain := 0.0
var way := 1.0
var slack := 0.0
var pulls := false
var _pull_t := 0.0
var swing := 0.0
var tries := 0
var said: Array = ["", ""]
var weeds: Array = []


func fresh() -> void:
	high = 620.0
	id = ""
	stage = "choose"
	bait = ""
	if _buttons:
		_buttons.get_node("Again").visible = false
	weeds.clear()
	for i in 3:
		weeds.append(330.0 + i * 230.0 + rng.randf_range(-50, 50))
	shoal.clear()
	for i in 8:
		_one_more()
	_ask()


func has_net() -> bool:
	return town.gear.with_me("net")


func baits() -> Array:
	return Fish.BAITS.keys().filter(func(b: String) -> bool: return town.gear.with_me("box") if b in ["worm", "corn"] else town.gear.with_me(b))


func _one_more() -> void:
	var kinds: Array = Fish.LIST.keys().filter(func(k: String) -> bool: return water in Fish.LIST[k]["in"])
	var k: String = kinds[rng.randi() % kinds.size()]
	if k in ["catfish", "carp", "pike"] and rng.randf() < 0.35:       # (the big ones are fewer)
		k = kinds[rng.randi() % kinds.size()]
	var q: Dictionary = Fish.LIST[k]
	shoal.append([k, Vector2(rng.randf_range(260, 940), _depth(k)), -1.0 if rng.randf() < 0.5 else 1.0, roundi(lerpf(q["cm"][0], q["cm"][1], pow(rng.randf(), 1.4))), rng.randf_range(0.0, 1.5)])


func _depth(k: String) -> float:
	return TOP + 46.0 + float(Fish.LIST[k]["deep"]) * 140.0 + rng.randf_range(-24, 34)


func _ask() -> void:
	task = ["Choose a bait, then click in the water where you want it.", "Wybierz przynętę, a potem kliknij miejsce w wodzie."] if bait == "" else ["Now click in the water: near the top, in the middle, or at the bottom?", "Teraz kliknij w wodzie: przy powierzchni, w połowie czy przy dnie?"]


func _bait_at(i: int) -> Vector2:
	if ice:                                                          # (beside whoever sits by the hole)
		return Vector2(592 + i * 148, 56) if i < 3 else Vector2(240, 56)
	return Vector2(330 + i * 160, 56)


func click(p: Vector2, _right: bool) -> void:
	if stage in ["choose", "wait"]:
		var l := baits()
		for i in l.size():
			if Rect2(_bait_at(i) - Vector2(72, 34), Vector2(144, 68)).has_point(p):
				bait = l[i]
				stage = "choose"
				who = -1
				Sfx.near("tick")
				_ask()
				return
		if stage == "wait" and (under > 0.0 or dip > 0.0):
			strike()
			return
		if bait != "" and p.y > TOP + 10.0 and p.x > 230.0:
			hook = Vector2(p.x if not ice else HOLE, minf(p.y, FLOOR - 12.0))
			stage = "wait"
			who = -1
			under = 0.0
			dip = 0.0
			_wait = 0.0
			Sfx.near("splash", -12.0)
			task = ["Wait quietly. A small dip means: it's only tasting!", "Czekaj cicho. Mały ruch spławika to jeszcze nie branie!"] if not ice else ["Under the ice they're sleepy: jig with W and S to wake them up!", "Pod lodem są ospałe: ruszaj przynętą klawiszami W i S, żeby je obudzić!"]
	elif stage == "net":
		scoop()
	elif stage == "look":
		if _keep_at(0).has_point(p):
			keep(true)
		elif _keep_at(1).has_point(p):
			keep(false)


func _input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_SPACE:
		get_viewport().set_input_as_handled()
		if stage == "wait":
			strike()
		elif stage == "net":
			scoop()


func strike() -> void:
	if under > 0.0:
		stage = "reel"
		strain = 0.1
		slack = 0.0
		way = 1.0
		pulls = false
		_pull_t = 1.2
		Sfx.near("splash", -6.0)
		task = ["Hold Space (or the mouse button) to reel in. When it pulls, let go!", "Trzymaj Spację (albo przycisk myszy), żeby zwijać. Gdy ciągnie, puść!"]
	elif dip > 0.0 or who >= 0:
		_gone(["Too soon! It was only tasting. Wait until the float goes right under.", "Za wcześnie! Tylko próbowała. Poczekaj, aż spławik całkiem zniknie."])


func _gone(why: Array) -> void:
	if who >= 0:
		shoal[who][4] = 9.0
		shoal[who][1].x = clampf(shoal[who][1].x + 260.0 * (1.0 if shoal[who][1].x < 600.0 else -1.0), 250, 950)
	who = -1
	under = 0.0
	dip = 0.0
	nibbles = 0
	stage = "wait" if stage == "wait" else "choose"
	task = why
	Sfx.near("thunk", -10.0)


func tip() -> void:
	var l := shoal.filter(func(q: Array) -> bool: return Fish.LIST[q[0]]["bait"].any(func(b: String) -> bool: return b in baits()))
	if l.is_empty() or not stage in ["choose", "wait"]:
		return
	var q: Array = l[rng.randi() % l.size()]
	var d: Dictionary = Fish.LIST[q[0]]
	var b: String = (d["bait"] as Array).filter(func(z: String) -> bool: return z in baits())[0]
	var where: Array = [["near the top", "przy powierzchni"], ["half way down", "w połowie głębokości"], ["at the bottom", "przy dnie"]][int(d["deep"])]
	task = ["%s: with %s, %s%s." % [d["name"][0], (Fish.BAITS[b][0] as String).to_lower(), where[0], ", by the weeds" if d.has("weeds") else ""], "%s: przynęta %s, %s%s." % [d["name"][1], (Fish.BAITS[b][1] as String).to_lower(), where[1], ", koło roślin" if d.has("weeds") else ""]]


func scoop() -> void:
	var good := absf(sin(swing)) < 0.42
	if good:
		_landed()
	else:
		tries += 1
		Sfx.near("splash", -8.0)
		if tries >= 3:
			_gone(["It slipped past the net. Next time!", "Umknęła obok podbieraka. Następnym razem!"])
		else:
			task = ["Missed! Press when it's over the net.", "Pudło! Naciśnij, gdy ryba jest nad siatką."]


func _landed() -> void:
	catch_ = [shoal[who][0], shoal[who][3]]
	shoal.remove_at(who)
	who = -1
	stage = "look"
	bait_used()
	Sfx.near("clap")
	var q: Dictionary = Fish.LIST[catch_[0]]
	var new_: bool = town.fishing.caught(catch_[0], catch_[1])
	task = [("New in your fish book! " if new_ else "") + "%s, %d cm. Keep it, or let it go?" % [q["name"][0], catch_[1]], ("Nowa ryba w twoim atlasie! " if new_ else "") + "%s, %d cm. Zabierasz czy wypuszczasz?" % [q["name"][1], catch_[1]]]
	said = q["say"]
	_one_more()


func bait_used() -> void:
	bait = ""


func keep(yes: bool) -> void:
	var q: Dictionary = Fish.LIST[catch_[0]]
	stage = "choose"
	if yes and not Fish.ok(catch_[0], catch_[1]):
		task = ["This one's protected. Back it goes, carefully!", "Ta ryba jest pod ochroną. Wypuszczamy ją ostrożnie!"] if q.get("safe", false) else ["Too short: it has to be %d cm. It goes back to grow!" % q["min"], "Za krótka: musi mieć %d cm. Wraca do wody, niech rośnie!" % q["min"]]
		Sfx.near("splash")
	elif yes and not town.fishing.keep(catch_[0], catch_[1]):
		task = ["Your bucket's full! Five fish are enough for a day. This one swims on.", "Wiaderko jest pełne! Pięć ryb na dzień wystarczy. Ta płynie dalej."]
		Sfx.near("splash")
	elif yes:
		task = ["In the bucket! Sell it on the Rynek, or fry it at home. Another one?", "Do wiaderka! Sprzedaj ją na Rynku albo usmaż w domu. Jeszcze jedna?"]
		Sfx.near("coin")
	else:
		task = ["Off it swims! Another one?", "Płynie dalej! Jeszcze jedna?"]
		Sfx.near("splash")


func _held() -> bool:
	return Input.is_physical_key_pressed(KEY_SPACE) or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)


func step(dt: float) -> void:
	for i in shoal.size():
		var q: Array = shoal[i]
		if i == who:
			continue
		q[4] = maxf(0.0, q[4] - dt)
		q[1].x += q[2] * (26.0 + 10.0 * (i % 3)) * dt
		q[1].y += 7.0 * sin(t * 0.9 + i * 2.0) * dt
		if q[1].x < 260.0 or q[1].x > 945.0:
			q[2] = 1.0 if q[1].x < 260.0 else -1.0
	match stage:
		"wait": _waiting(dt)
		"reel": _reel(dt)
		"net": swing += dt * (2.3 + 0.5 * float(Fish.LIST[shoal[who][0]]["pull"]))


## How much this one likes what's in the water, 0 to 1
func likes(q: Array) -> float:
	var d: Dictionary = Fish.LIST[q[0]]
	if not bait in d["bait"]:
		return 0.0
	var deep := clampf((hook.y - TOP) / (FLOOR - TOP), 0.0, 1.0)
	var fit := 1.0 - clampf(absf(deep - (0.10 + 0.40 * float(d["deep"]))) / 0.34, 0.0, 1.0)
	if d.has("weeds"):
		fit *= 1.0 if weeds.any(func(w: float) -> bool: return absf(w - hook.x) < 85.0) else 0.45
	return fit


func _waiting(dt: float) -> void:
	_wait += dt
	if ice:
		var k := float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W))
		jig = clampf(jig + absf(k) * dt * 1.4 - dt * 0.35, 0.0, 1.0)
		hook.y = clampf(hook.y + k * dt * 60.0, TOP + 40.0, FLOOR - 12.0)
	dip = maxf(0.0, dip - dt)
	if under > 0.0:
		under -= dt
		if under <= 0.0:
			_gone(["It's eaten the bait and gone! Strike when the float goes under.", "Zjadła przynętę i uciekła! Zacinaj, gdy spławik zniknie."])
			bait = ""
			stage = "choose"
		return
	if who < 0:
		var best := 0.12
		for i in shoal.size():
			var q: Array = shoal[i]
			var l: float = likes(q) * (1.15 - q[1].distance_to(hook) / 700.0) * (1.0 if not ice else clampf(jig, 0.0, 1.0))
			if q[4] <= 0.0 and l > best and _wait > 1.2:
				best = l
				who = i
		if who >= 0:
			nibbles = rng.randi_range(1, 3)
		elif _wait > 9.0:
			_wait = 0.0
			task = ["Nobody likes this bait here. Try another depth, or another bait.", "Nikt tu tego nie chce. Spróbuj innej głębokości albo innej przynęty."]
		return
	var f: Array = shoal[who]
	var to := hook + Vector2(-26.0 * f[2], 0)
	if f[1].distance_to(to) > 5.0:
		f[1] = f[1].move_toward(to, dt * 130.0)
		if absf(hook.x - f[1].x) > 8.0:
			f[2] = signf(hook.x - f[1].x)
		return
	if dip <= 0.0:
		_pull_t -= dt
		if _pull_t <= 0.0:
			_pull_t = rng.randf_range(0.5, 1.2)
			if nibbles > 0:
				nibbles -= 1
				dip = 0.30
				Sfx.near("tick", -12.0)
			else:
				under = 1.25
				Sfx.near("splash", -8.0)
				task = ["NOW! Space!", "TERAZ! Spacja!"]


func _end() -> Vector2:                          # where it comes out of the water
	return Vector2(236, TOP + 16.0) if not ice else Vector2(HOLE, TOP + 16.0)


func _reel(dt: float) -> void:
	var f: Array = shoal[who]
	var d: Dictionary = Fish.LIST[f[0]]
	var force: float = float(d["pull"]) * lerpf(0.75, 1.15, float(f[3]) / float(d["cm"][1]))
	_pull_t -= dt
	if _pull_t <= 0.0:
		pulls = not pulls
		_pull_t = rng.randf_range(0.7, 1.3) if pulls else rng.randf_range(1.0, 2.0)
	var on := _held()
	if on:
		strain += dt * (0.24 + (0.8 * force + 0.15 if pulls else 0.0))
		f[1] = f[1].move_toward(_end(), dt * (95.0 if not pulls else 18.0) * (1.25 - 0.5 * force))
	else:
		strain -= dt * 0.85
		if pulls:
			f[1].x = minf(945.0, f[1].x + dt * 55.0 * force)
			f[1].y = minf(FLOOR - 20.0, f[1].y + dt * 26.0 * force)
	f[2] = -1.0 if on and not pulls else 1.0
	strain = clampf(strain, 0.0, 1.05)
	slack = slack + dt if strain <= 0.01 else 0.0
	if strain > 1.0:
		_gone(["The line's broken! Let go of the key while it pulls.", "Żyłka pękła! Gdy ryba ciągnie, puść klawisz."])
		bait = ""
		stage = "choose"
	elif slack > 3.5:
		_gone(["It's shaken itself off: the line was slack for too long.", "Zerwała się: żyłka była za długo luźna."])
		bait = ""
		stage = "choose"
	elif f[1].distance_to(_end()) < 8.0:
		if f[3] < 30 or not has_net():
			if f[3] >= 40:
				_gone(["Too heavy to lift without a landing net! It splashes off. Pan Zenek sells nets.", "Za ciężka, żeby ją wyjąć bez podbieraka! Chlupnęła i uciekła. Podbieraki sprzedaje pan Zenek."])
				stage = "choose"
			else:
				_landed()
		else:
			stage = "net"
			swing = 0.8
			tries = 0
			task = ["The net! Press Space when the fish is right over it.", "Podbierak! Naciśnij Spację, gdy ryba jest dokładnie nad siatką."]


func _keep_at(i: int) -> Rect2:
	return Rect2(Vector2(wide * 0.5 - 330 + i * 340, high - 112), Vector2(320, 78))


# ------------------------------------------------------------------ the picture
static func draw_fish(on: CanvasItem, k: String, c: Vector2, long: float, dir: float, wag := 0.0, dark := 1.0) -> void:
	var q: Dictionary = Fish.LIST[k]
	var back := Color(q["col"][0]).darkened(1.0 - dark)
	var belly := Color(q["col"][1]).darkened(1.0 - dark)
	var fins := Color(q["col"][2]).darkened(1.0 - dark)
	var h: float = long * float(q["tall"])
	var P := func(x: float, y: float) -> Vector2: return c + Vector2(x * long * 0.5 * dir, y * h * 0.5 + (wag * long * 0.05 * maxf(0.0, -x) if x < 0.0 else 0.0))
	on.draw_colored_polygon(PackedVector2Array([P.call(-0.70, 0.0), P.call(-1.08, -0.85), P.call(-0.94, 0.0), P.call(-1.08, 0.85)]), fins)
	on.draw_colored_polygon(PackedVector2Array([P.call(0.20, -0.80), P.call(-0.02, -1.35), P.call(-0.36, -1.05), P.call(-0.36, -0.60)] if k != "pike" else [P.call(-0.40, -0.60), P.call(-0.60, -1.30), P.call(-0.76, -0.9), P.call(-0.70, -0.35)]), fins)
	for x: float in [0.10, -0.42]:
		on.draw_colored_polygon(PackedVector2Array([P.call(x + 0.10, 0.72), P.call(x - 0.06, 1.28), P.call(x - 0.14, 0.66)]), fins)
	var up := PackedVector2Array()
	var low := PackedVector2Array()
	for i in 17:
		var x := 1.0 - 1.78 * i / 16.0
		var w: float = pow(maxf(0.0, sin(PI * clampf((1.02 - x) / 1.95, 0.0, 1.0))), 0.62) if k != "pike" else pow(maxf(0.0, sin(PI * clampf((1.03 - x) / 1.92, 0.0, 1.0))), 0.40)
		w = maxf(w, 0.20 if i > 0 else 0.10)
		up.append(P.call(x, -w))
		low.append(P.call(x, w))
	low.reverse()
	var mid := PackedVector2Array()
	for i in 17:
		mid.append((up[i] + low[16 - i]) * 0.5)
	var rim := up.duplicate()
	var m2 := mid.duplicate()
	m2.reverse()
	rim.append_array(m2)
	on.draw_colored_polygon(rim, back)
	var under_ := mid.duplicate()
	under_.append_array(low)
	on.draw_colored_polygon(under_, belly)
	if q.has("bars"):
		for i in 6:
			on.draw_line(P.call(0.45 - i * 0.18, -0.72), P.call(0.42 - i * 0.18, 0.35), Color(0.12, 0.16, 0.08, 0.6), maxf(1.5, long * 0.022))
	if q.has("spots"):
		for i in 26:
			on.draw_circle(P.call(0.5 - 1.1 * fposmod(i * 0.618, 1.0), -0.6 + 1.0 * fposmod(i * 0.377, 1.0)), maxf(1.0, long * 0.012), Color(0.86, 0.84, 0.56, 0.8))
	if q.has("beard"):
		for s: float in [-0.3, 0.3]:
			on.draw_polyline(PackedVector2Array([P.call(0.94, s), P.call(1.10, s * 2.6), P.call(1.02, s * 5.0)]), back, maxf(1.5, long * 0.012), true)
	on.draw_circle(P.call(0.78, -0.24), maxf(2.0, long * 0.026), Color("f4e8b0") if k != "roach" else Color("e8502a"))
	on.draw_circle(P.call(0.79, -0.24), maxf(1.2, long * 0.014), Color(0.05, 0.05, 0.06))


func paint(r: Rect2) -> void:
	var a := r.position
	draw_rect(Rect2(a + Vector2(8, 8), Vector2(wide - 16, TOP - 8)), Color("cfe8f6"))
	for i in 9:                                                      # the water, darker further down
		draw_rect(Rect2(a + Vector2(8, TOP + i * 46.0), Vector2(wide - 16, 47)), Color("5fa8b8").lerp(Color("1f4f5e"), i / 8.0))
	draw_colored_polygon(PackedVector2Array([a + Vector2(8, TOP - 26), a + Vector2(150, TOP - 22), a + Vector2(214, TOP + 60), a + Vector2(250, FLOOR - 40), a + Vector2(330, FLOOR), a + Vector2(wide - 8, FLOOR - 6), a + Vector2(wide - 8, high - 8), a + Vector2(8, high - 8)]), Color("6a5a3a"))
	draw_colored_polygon(PackedVector2Array([a + Vector2(8, TOP - 34), a + Vector2(140, TOP - 30), a + Vector2(152, TOP - 18), a + Vector2(8, TOP - 14)]), Color("6fa84a"))
	for i in 12:                                                     # stones
		draw_circle(a + Vector2(340 + i * 53, FLOOR - 1 + 5 * sin(i * 2.0)), 9 + 5 * (i % 3), Color("7d7768").darkened(0.08 * (i % 3)))
	for w: float in weeds:
		for i in 9:
			var x := w - 60.0 + i * 15.0
			var pts := PackedVector2Array()
			for j in 8:
				pts.append(a + Vector2(x + 9.0 * sin(t * 1.3 + j * 0.6 + i), FLOOR - 4 - j * (24.0 + 5.0 * (i % 3))))
			draw_polyline(pts, Color("3f7a3a").lightened(0.07 * (i % 3)), 6.0, true)
	draw_rect(Rect2(a + Vector2(110, TOP - 34), Vector2(110, 12)), Color("9a6b3c"))          # the jetty, and you with your rod
	for x: float in [140.0, 206.0]:
		draw_line(a + Vector2(x, TOP - 24), a + Vector2(x, TOP + 90), Color("7a5430"), 9.0)
	var tip_ := a + Vector2(262, 78) + (Vector2(6, 26) * strain if stage == "reel" else Vector2.ZERO)
	if not ice:
		draw_polyline(PackedVector2Array([a + Vector2(168, 100), a + Vector2(216, 82), tip_]), Color("8a5a2e"), 6.0, true)
	if ice:                                                          # a white lid with a hole in it, and you on a stool
		for q: Rect2 in [Rect2(220, TOP - 22, HOLE - 250, 30), Rect2(HOLE + 30, TOP - 22, wide - HOLE - 38, 30)]:
			draw_rect(Rect2(a + q.position, q.size), Color("e8f2f8"))
			draw_rect(Rect2(a + q.position + Vector2(0, 22), Vector2(q.size.x, 8)), Color("b8d4e4"))
		tip_ = a + Vector2(HOLE, TOP - 64)
		draw_polyline(PackedVector2Array([a + Vector2(HOLE - 74, TOP - 40), tip_]), Color("8a5a2e"), 6.0, true)
		draw_circle(a + Vector2(HOLE - 100, TOP - 84), 15, Color("e8b894"))
		draw_style_box(UI.style(UI.RED, 9, 0.0), Rect2(a + Vector2(HOLE - 118, TOP - 70), Vector2(36, 36)))
		draw_arc(a + Vector2(HOLE - 100, TOP - 88), 16, PI, TAU, 18, Color("2f6fb0"), 9.0)
		draw_rect(Rect2(a + Vector2(HOLE - 116, TOP - 34), Vector2(32, 12)), Color("7a5430"))
	if not ice:
		draw_circle(a + Vector2(162, 72), 15, Color("e8b894"))
		draw_style_box(UI.style(UI.RED, 9, 0.0), Rect2(a + Vector2(145, 86), Vector2(34, 34)))
		draw_arc(a + Vector2(162, 68), 16, PI, TAU, 18, Color("2f6fb0"), 9.0)
	for i in shoal.size():
		var q: Array = shoal[i]
		if i == who and stage == "net":
			continue
		var c: Vector2 = q[1]
		draw_fish(self, q[0], a + c, 34.0 + q[3] * 1.05, q[2], sin(t * (9.0 if i == who else 5.0) + i), 0.80)
	for i in 24:                                                      # the surface
		draw_arc(a + Vector2(178 + i * 34, TOP + 3 + 2 * sin(t * 2.0 + i)), 17, PI + 0.4, TAU - 0.4, 8, Color(1, 1, 1, 0.55), 2.5)
	if stage == "wait":
		var y := TOP + 2 * sin(t * 2.4) + (9.0 if dip > 0.0 else 0.0) + (60.0 if under > 0.0 else 0.0)
		draw_line(tip_, a + Vector2(hook.x, y - 12), Color(1, 1, 1, 0.7), 1.5)
		draw_line(a + Vector2(hook.x, y), a + hook, Color(1, 1, 1, 0.45), 1.5)
		draw_circle(a + Vector2(hook.x, y - 5), 8, UI.RED)
		draw_circle(a + Vector2(hook.x, y + 3), 7, Color.WHITE)
		_bait(a + hook, bait, 0.55)
		if under > 0.0:
			draw_arc(a + Vector2(hook.x, TOP), 22 + 14 * fposmod(t * 2.0, 1.0), 0, TAU, 24, Color.WHITE, 3.0)
			label(a + Vector2(hook.x, TOP - 34), "!", 60, UI.RED, 80)
	elif stage == "reel":
		draw_line(tip_, a + shoal[who][1], Color(1, 1, 1, 0.8), 1.5 + strain)
		var b := Rect2(a + Vector2(wide * 0.5 - 220, 92), Vector2(440, 26))
		draw_style_box(UI.style(Color.WHITE, 12, 0.0, UI.INK, 3), b.grow(4))
		draw_style_box(UI.style(UI.GREEN if strain < 0.6 else (UI.GOLD if strain < 0.82 else UI.RED), 10, 0.0), Rect2(b.position, Vector2(maxf(12.0, b.size.x * minf(1.0, strain)), b.size.y)))
		label(b.get_center(), Words.two("The line", "Żyłka"), 19, UI.INK)
		if pulls or _pull_t < 0.3:                                    # (a moment before it does: time enough to let go)
			label(a + shoal[who][1] + Vector2(0, -46), Words.two("It's pulling!", "Ciągnie!"), 30, Color.WHITE, 260)
	elif stage == "net":
		var c := a + Vector2(wide * 0.5, TOP + 130)
		draw_arc(c, 88, 0, TAU, 40, Color("dfe6ea"), 9.0, true)
		for i in 7:
			draw_line(c + Vector2(-80 + i * 26, -36), c + Vector2(-80 + i * 26, 36), Color(1, 1, 1, 0.45), 2.0)
			draw_line(c + Vector2(-78, -48 + i * 16), c + Vector2(78, -48 + i * 16), Color(1, 1, 1, 0.45), 2.0)
		draw_line(c + Vector2(0, 88), c + Vector2(-60, 240), Color("8a5a2e"), 14.0)
		draw_fish(self, shoal[who][0], c + Vector2(sin(swing) * 300.0, 6 * sin(t * 8.0)), 120, signf(cos(swing)), sin(t * 12.0))
	if stage in ["choose", "wait"]:
		var l := baits()
		for i in l.size():
			var c := a + _bait_at(i)
			draw_style_box(UI.style(Color("fff6df") if l[i] != bait else Color("ffe08a"), 16, 0.0, UI.INK if l[i] != bait else UI.RED, 3), Rect2(c - Vector2(72, 34), Vector2(144, 68)))
			_bait(c + Vector2(-44, 0), l[i], 1.0)
			label(c + Vector2(22, 0), Words.pick(Fish.BAITS[l[i]]), 17, UI.INK, 98)
	label(a + Vector2(wide - 88, TOP - 24), Words.two("Bucket: %d of 5" % town.fishing.bucket().size(), "Wiaderko: %d z 5" % town.fishing.bucket().size()), 18, UI.INK, 160)
	if stage == "look":
		var q: Dictionary = Fish.LIST[catch_[0]]
		draw_style_box(UI.style(Color("fffaf0"), 22, 0.0, UI.GOLD, 5), Rect2(a + Vector2(90, 74), Vector2(wide - 180, high - 96)))
		label(a + Vector2(wide * 0.5, 112), "%s   %d cm   %.1f kg" % [Words.pick(q["name"]), catch_[1], Fish.weight(catch_[0], catch_[1])], 34, UI.INK, 760)
		var full := maxf(100.0, ceilf(catch_[1] / 10.0) * 10.0) if catch_[1] > 60 else (60.0 if catch_[1] > 25 else 25.0)
		var px := 640.0 / full
		var x0 := wide * 0.5 - 320.0
		var ly: float = catch_[1] * px
		draw_fish(self, catch_[0], a + Vector2(x0 + ly * 0.52, 232), ly * 0.97, 1.0, 0.3 * sin(t * 7.0))
		draw_style_box(UI.style(Color("f0d070"), 4, 0.0, UI.INK, 2), Rect2(a + Vector2(x0, 322), Vector2(640, 38)))
		for i in int(full) + 1:
			if full > 60 and i % 2 == 1:
				continue
			draw_line(a + Vector2(x0 + i * px, 322), a + Vector2(x0 + i * px, 322 + (18 if i % 10 == 0 else (12 if i % 5 == 0 else 7))), UI.INK, 2.0)
			if i % 10 == 0 and i > 0 and i < full:
				label(a + Vector2(x0 + i * px, 350), str(i), 15, UI.INK, 40)
		if int(q["min"]) > 0:
			var mx := x0 + float(q["min"]) * px
			draw_line(a + Vector2(mx, 306), a + Vector2(mx, 366), UI.RED, 4.0)
			label(a + Vector2(mx, 382), Words.two("at least %d" % q["min"], "co najmniej %d" % q["min"]), 18, UI.RED, 200)
		label(a + Vector2(wide * 0.5, 424), Words.pick(said), 21, UI.INK, 760) if Words.pick(said).length() < 78 else _two_lines(a, Words.pick(said))
		for i in 2:
			var b := _keep_at(i)
			b.position += a
			draw_style_box(UI.style(UI.GREEN if i == 0 else UI.SKY, 20, 0.0), b)
			label(b.get_center(), [Words.two("Keep it  (%d zł)" % Fish.worth(catch_[0], catch_[1]), "Zabieram  (%d zł)" % Fish.worth(catch_[0], catch_[1])), Words.two("Let it go", "Wypuszczam")][i], 26, Color.WHITE, 310)


func _two_lines(a: Vector2, s: String) -> void:
	draw_multiline_string(font(), a + Vector2(wide * 0.5 - 370, 416), s, HORIZONTAL_ALIGNMENT_CENTER, 740, 21, 3, UI.INK)


func _bait(c: Vector2, b: String, s: float) -> void:
	match b:
		"worm": draw_polyline(PackedVector2Array([c + Vector2(-16, 6) * s, c + Vector2(-8, -8) * s, c + Vector2(2, 6) * s, c + Vector2(12, -7) * s, c + Vector2(18, 2) * s]), Color("e08a78"), 7.0 * s, true)
		"corn":
			for i in 3:
				draw_circle(c + Vector2(-10 + i * 10, 4 - (i % 2) * 9) * s, 8 * s, Color("ffd84a"))
		"spoon":
			var p := PackedVector2Array()
			for i in 17:
				p.append(c + Vector2(cos(TAU * i / 16.0) * 18, sin(TAU * i / 16.0) * 8).rotated(sin(t * 3.0) * 0.4) * s)
			draw_colored_polygon(p, Color("e4eaf0"))
			draw_circle(c + Vector2(14, 0) * s, 3 * s, UI.RED)
		"twister":
			draw_circle(c + Vector2(12, 0) * s, 6 * s, Color("7a7f88"))
			draw_polyline(PackedVector2Array([c + Vector2(8, 0) * s, c + Vector2(-6, 3) * s, c + Vector2(-16, 6 * sin(t * 6.0)) * s]), Color("9ad13c"), 8.0 * s, true)
