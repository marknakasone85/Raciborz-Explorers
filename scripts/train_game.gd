extends "res://scripts/pool_game.gd"
## Driving Rudy's steam engine once round (rails.gd). W: steam, S: brake (and slowly back, when it stands). Stop at the halts with the engine by the board. 1: only that. 2: whistle (Space) between the W board and the crossing. 3: slowly round the bend with the 20, and whoever's on the line has to be whistled away.
## 0: a passenger: Pan Ksawery drives (auto()), you look round. C: from inside or outside.

const Animal := preload("res://scripts/animal.gd")
const FAST := 12.0                             # metres a second
const LIMIT := 5.7
const NEAR_ := [9.0, 8.0, 5.5, 3.8]           # how exactly it has to stand
const MAY := [99, 99, 2, 1]
var v := 0.0
var s := 0.0                                  # how far from the start
var plan: Array = []                          # [kind, how far from the start, more]: stop, cross, slow, deer
var next := 0
var served := 0
var mistakes := 0
var wait_ := -1.0
var inside := true
var seat_yaw := 0.0
var seat_pitch := -0.05
var hands := NAN                              # a test's own lever
var self_ := false                            # Pan Ksawery drives
var _t := 0.0
var _chuff := 0.0
var _whistled := -99.0
var _fast_t := 0.0
var _deer: Node3D
var _gone := false
var _note := ["", ""]
var _boards: Array[Node3D] = []


func home() -> Node3D:
	return town.rails


func begin() -> void:
	var R: Node3D = lido
	R.free_line()
	Sfx.loop("steam", true, -6.0)
	self_ = level == 0
	for q: Array in R.halts:
		plan.append(["stop", _rel(q[1]), q[0]])
	for c: float in R.crossings:
		plan.append(["cross", _rel(c), ""])
	if level == 3:
		plan.append(["slow", _rel(R.halts[0][1]) + 70.0, 150.0])
		plan.append(["deer", _rel(R.halts[1][1]) - 105.0, ""])
		for e: float in [0.0, 150.0]:                                         # the board: 20, and at the end of it a board without a number
			_board(R.at(R.home_s + float(plan[-2][1]) + e), "20" if e == 0.0 else "")
	plan.append(["stop", R.long, "Rudy"])
	plan.sort_custom(func(a: Array, b: Array) -> bool: return a[1] < b[1])
	leave = R.at(R.home_s - 5.0) * Vector3(-3.6, 0, 0)
	leave.y = town.floor_at(leave.x, leave.z)
	var to: Vector3 = R.train[0].global_position - leave
	leave_way = atan2(-to.x, -to.z)
	town.life.folk["ksawery"].visible = false
	if self_:
		for j in [9, 10, 11]:                                                  # (your side of the second carriage)
			R.seats[j].visible = false
	cam.near = 0.06
	cam.fov = 68.0
	R.place(R.home_s)
	R.whistle()
	_cam(1.0)


func _rel(a: float) -> float:
	return fposmod(a - lido.home_s, lido.long)


func _board(t: Transform3D, text: String) -> void:
	var n := Node3D.new()
	put(n)
	n.global_transform = t
	var k := Kit.new()
	k.box(Vector3(1.9, -0.4, 0), Vector3(0.08, 2.0, 0.08), Color(0.90, 0.90, 0.88), Kit.PAINT, 0.01)
	k.box(Vector3(1.9, 1.35, 0.06), Vector3(0.62, 0.62, 0.05), Color(0.98, 0.80, 0.16) if text != "" else Color(0.96, 0.96, 0.93), Kit.PAINT, 0.01)
	k.put(n)
	var l := Label3D.new()
	l.text = text
	l.font_size = 96
	l.pixel_size = 0.0046
	l.outline_size = 0
	l.modulate = Color(0.06, 0.07, 0.08)
	n.add_child(l)
	l.position = Vector3(1.9, 1.66, 0.092)


func _exit_tree() -> void:
	Sfx.loop("steam", false)
	var next_: Control = hud._page
	if next_ == self or not is_instance_valid(next_) or next_.get("plan") == null:
		lido.park()
		if town.life.folk.has("ksawery"):
			town.life.folk["ksawery"].visible = true
	super()


## How Pan Ksawery would do it: the lever, from -1 to 1
func auto() -> float:
	var want := 9.2
	for q: Array in plan.slice(next):
		var d: float = float(q[1]) - s
		if q[0] == "stop":
			want = minf(want, sqrt(maxf(0.0, 2.0 * 1.25 * (d - 0.4))) if d > 0.4 else 0.0)
			break
		elif q[0] == "slow" and d < 26.0:
			want = minf(want, 5.0)
		elif q[0] == "cross" and d < 52.0 and d > 8.0 and _t - _whistled > 12.0:
			blow()
		elif q[0] == "deer" and d < 60.0 and not _gone:
			want = minf(want, 4.0)
			if d < 48.0 and _deer and _t - _whistled > 2.0:
				blow()
	return clampf((want - v) * 1.6, -1.0, 1.0)


func blow() -> void:
	_whistled = _t
	lido.whistle()
	if _deer and not _gone and _deer.global_position.distance_to(lido.train[0].global_position) < 75.0:
		_gone = true
		Sfx.near("glint", -6.0)
		_tell("The deer's jumped away!", "Sarna odskoczyła!", true)


func _tell(en: String, pl: String, fine: bool) -> void:
	say(en, pl, 2.2)
	if not fine:
		mistakes += 1
		Sfx.near("thunk", -4.0)


func _process(dt: float) -> void:
	dt = minf(dt, 0.05)
	_t += dt
	if over:
		return
	var R: Node3D = lido
	var hand := hands if not is_nan(hands) else (auto() if self_ else held(KEY_S, KEY_W, KEY_DOWN, KEY_UP))
	if wait_ >= 0.0:                                                          # people get in and out
		hand = 0.0
		v = move_toward(v, 0.0, dt * 4.0)
		wait_ -= dt
		if wait_ < 0.0:
			_off()
			if over:
				return
	var slope: float = (-R.at(R.home_s + s - 5.0).basis.z).y
	if hand > 0.0:
		v += hand * dt * 1.15 * (1.0 - v / FAST)
	elif hand < 0.0:
		if v > 0.05:
			v = maxf(0.0, v + hand * dt * 2.3)
		elif not self_:                                                         # (standing: slowly back)
			v = maxf(-1.6, v + hand * dt * 0.6)
	elif absf(v) < 0.06:
		v = 0.0
	if v != 0.0:
		v -= signf(v) * dt * 0.07 + slope * 9.8 * 0.35 * dt
		if v < 0.0 and hand >= 0.0:                                             # (going back, it stops as soon as you let go)
			v = minf(0.0, v + dt * 2.0)
	s = maxf(-3.0, s + v * dt)
	R.place(R.home_s + s)
	R.smoke.speed_scale = 0.6 + absf(v) * 0.16
	_chuff -= absf(v) * dt
	if _chuff <= 0.0 and absf(v) > 0.2:                                        # chuff, chuff
		_chuff = 1.05
		Sfx.near("putt", -5.0 + 5.0 * maxf(0.0, hand))
	_watch(dt)
	if over:
		return
	_cam(minf(1.0, dt * 9.0))
	queue_redraw()


## What's coming, and whether it went well
func _watch(dt: float) -> void:
	if next >= plan.size():                                                    # (past Rudy as well: that's enough coal for one day)
		finish(["Where are you off to?", "A dokąd to?"], ["Pan Ksawery: \"And who's going to stop?\" Everybody's still waiting on the platforms. Let go of W in good time, and hold S.", "Pan Ksawery: „A kto będzie hamował?” Wszyscy dalej czekają na peronach. Puść W odpowiednio wcześnie i trzymaj S."], false, "ksawery", 3)
		return
	var q: Array = plan[next]
	var d: float = float(q[1]) - s
	match q[0]:
		"stop":
			_note = [("Next stop: %s, %d m" % [q[2], maxi(0, int(d))]), ("Następny przystanek: %s, %d m" % [q[2], maxi(0, int(d))])]
			if wait_ < 0.0 and absf(v) < 0.10 and absf(d) < float(NEAR_[level]):
				_arrive(q)
			elif d < -float(NEAR_[level]) and v > 0.0 and not q.has("late"):
				q.append("late")
				if level > 0:
					_tell("Too far! Brake, and hold S to go back.", "Za daleko! Zahamuj i trzymaj S, żeby się cofnąć.", level < 2)
			elif d < -70.0:                                                      # (gone past altogether)
				_tell("They're still waiting at %s!" % q[2], "%s: ludzie dalej czekają na peronie!" % q[2], false)
				next += 1
		"cross":
			if d < 66.0:
				_note = ["A crossing in %d m: whistle!" % maxi(0, int(d)), "Przejazd za %d m: gwiżdż!" % maxi(0, int(d))]
			if d < 2.5:
				if level >= 2 and _t - _whistled > 14.0:
					_tell("You forgot to whistle!", "A gdzie gwizd?", false)
				elif level >= 1 and _t - _whistled <= 14.0:
					_tell("Well whistled!", "Pięknie zagwizdane!", true)
				next += 1
		"slow":
			_note = ["The bend: no more than 20 km/h" if d < 20.0 else "In %d m: slowly round the bend, 20 km/h" % int(d), "Zakręt: najwyżej 20 km/h" if d < 20.0 else "Za %d m wolno na zakręcie: 20 km/h" % int(d)]
			if d < 0.0 and v > LIMIT + 0.5:
				_fast_t += dt
				if _fast_t > 1.2:
					_fast_t = -99.0
					_tell("Too fast! The coffee's spilt!", "Za szybko! Kawa się wylała!", false)
			if d < -float(q[2]):
				next += 1
		"deer":
			if d < 130.0 and _deer == null:
				_deer = Animal.new()
				_deer.setup("roe", 1)
				_deer.set("town", town)
				put(_deer)
				_deer.set_process(false)
				_deer.global_transform = lido.at(lido.home_s + float(q[1])) * Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(0, -0.2, 0))
			if _deer and _gone:                                                   # off it goes, into the wood
				_deer.global_position += _deer.global_basis * Vector3(0, 0, -1) * dt * 7.0
				_deer.global_position.y = town.floor_at(_deer.global_position.x, _deer.global_position.z) + 0.3 * absf(sin(_t * 9.0))
			elif _deer:
				_note = ["Somebody's standing on the line! Whistle, or brake!", "Ktoś stoi na torach! Gwizd albo hamulec!"]
			if d < 6.0 and not _gone:                                             # (nobody's ever hurt: Pan Ksawery's quicker)
				v = minf(v, 0.0)
				blow()
				_tell("Pan Ksawery's pulled the brake! That was close.", "Pan Ksawery złapał za hamulec! Mało brakowało.", false)
			if d < -10.0:
				next += 1


func _arrive(q: Array) -> void:
	v = 0.0
	wait_ = 3.4
	Sfx.near("bikebell")
	lido.steam.restart()
	lido.steam.emitting = true
	get_tree().create_timer(1.2, false).timeout.connect(func() -> void:
		if is_instance_valid(lido):
			lido.steam.emitting = false)
	var i := -1
	for j in lido.halts.size():
		if lido.halts[j][0] == q[2]:
			i = j
	if i >= 0:
		say("%s! Everybody in!" % q[2], "%s! Proszę wsiadać!" % q[2], 2.4)
		for f: Node3D in lido.waiting[i]:
			f.visible = false
		var n := 0
		for f: Node3D in lido.seats:                                            # (there they sit now)
			if not f.visible and n < 3 and not (self_ and lido.seats.find(f) in [9, 10, 11]):
				f.visible = true
				n += 1
	served += 1


func _off() -> void:
	var q: Array = plan[next]
	next += 1
	if q[2] != "Rudy":
		say("Off we go!", "Odjazd!", 1.2)
		Sfx.near("whistle")
		return
	if level == 0:
		over = true
		hud.close.call_deferred()
		hud.tell.call_deferred("Rudy! Everybody out. Once round the forest: 1300 metres.", "Rudy! Proszę wysiadać. Jedno okrążenie przez las to 1300 metrów.")
		return
	var win: bool = mistakes <= int(MAY[level]) and served >= 3
	finish(["Right on time!", "Punktualnie i bez zarzutu!"] if win else ["%d mistakes" % mistakes, "Pomyłki: %d" % mistakes], [["", ""], ["In 1899 the first trains steamed from Gliwice to Rudy, and later on to Racibórz. Until the 1960s this was how people here got to work and to market.", "W 1899 roku pojechały pierwsze pociągi z Gliwic do Rud, a potem aż do Raciborza. Do lat sześćdziesiątych tak się tu jeździło do pracy i na targ."],
		["Narrow means 785 millimetres between the rails. An ordinary railway has 1435, almost twice as much.", "Wąskotorowa, czyli 785 milimetrów między szynami. Zwykła kolej ma 1435, prawie dwa razy tyle."], ["The engine at Rudy is a Las49. \"Las\" means forest: engines like that used to pull wood out of it.", "Parowóz w Rudach to Las49. Nazwa mówi wszystko: takie parowozy woziły drewno z lasu."]][level] if win else
		["Pan Ksawery: \"A driver looks a long way ahead.\" Brake early, and whistle as soon as you see the W.", "Pan Ksawery: „Maszynista patrzy daleko przed siebie”. Hamuj wcześnie i gwiżdż, jak tylko zobaczysz tablicę W."], win, "ksawery", [0, 6, 8, 10][level])


func _cam(k: float) -> void:
	var e: Node3D = lido.train[0 if level > 0 else 2]
	var want: Transform3D
	if not inside:                                                              # from outside, behind and to the right
		var t: Transform3D = lido.at(lido.home_s + s - 13.0)
		want = Transform3D(Basis(), t * Vector3(2.3, 2.7, 0)).looking_at(lido.at(lido.home_s + s + 9.0) * Vector3(0, 0.9, 0))
	elif level > 0:                                                             # leaning out of the cab
		var bend := clampf((lido.at(lido.home_s + s + 14.0).basis.z.signed_angle_to(lido.at(lido.home_s + s).basis.z, Vector3.UP)) * 0.7, -0.45, 0.45)
		want = e.global_transform * Transform3D(Basis.from_euler(Vector3(-0.06 + 0.004 * sin(_t * 17.0) * minf(1.0, absf(v) / 4.0), -bend + seat_yaw * 0.6, 0)), Vector3(1.16, 1.86 + 0.008 * sin(_t * 13.0) * minf(1.0, absf(v) / 4.0), 0.95))
	else:
		want = e.global_transform * Transform3D(Basis.from_euler(Vector3(seat_pitch, seat_yaw, 0)), Vector3(0.30, 1.74 + 0.008 * sin(_t * 11.0) * minf(1.0, v / 4.0), 1.5))
	cam.global_transform = want if k >= 1.0 or inside else cam.global_transform.interpolate_with(want, k)


func _input(e: InputEvent) -> void:
	if over:
		return
	if e is InputEventMouseMotion:
		seat_yaw = clampf(seat_yaw - e.relative.x * Settings.mouse, -2.6, 2.6)
		seat_pitch = clampf(seat_pitch - e.relative.y * Settings.mouse, -0.9, 0.8)
	elif pressed(e, [KEY_SPACE]) or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT):
		get_viewport().set_input_as_handled()
		if _t - _whistled > 0.8:
			blow()
	elif pressed(e, [KEY_C, KEY_V]):
		get_viewport().set_input_as_handled()
		inside = not inside
	elif level == 0 and e is InputEventKey and e.pressed and e.physical_keycode in [KEY_LEFT, KEY_RIGHT, KEY_A, KEY_D]:
		get_viewport().set_input_as_handled()
		seat_yaw = clampf(seat_yaw + (0.12 if e.physical_keycode in [KEY_LEFT, KEY_A] else -0.12), -2.6, 2.6)


func _draw() -> void:
	if over:
		return
	var f := get_theme_default_font()
	var a := Vector2(90, 40)                                                   # the line, and where you are on it
	var b := Vector2(size.x - 90, 40)
	draw_style_box(UI.style(Color(UI.INK, 0.72), 18, 0.0), Rect2(40, 12, size.x - 80, 58))
	draw_line(a, b, Color("caa46a"), 6.0)
	for q: Array in plan:
		var p := a.lerp(b, clampf(float(q[1]) / lido.long, 0.0, 1.0))
		match q[0]:
			"stop":
				draw_circle(p, 9, UI.GREEN)
				draw_string(f, p + Vector2(-60, 24), str(q[2]), HORIZONTAL_ALIGNMENT_CENTER, 120, 16, Color.WHITE)
			"cross": draw_string(f, p + Vector2(-10, 7), "✕", HORIZONTAL_ALIGNMENT_CENTER, 20, 22, UI.RED)
			"slow": draw_line(p, a.lerp(b, (float(q[1]) + float(q[2])) / lido.long), UI.GOLD, 6.0)
	draw_circle(a.lerp(b, clampf(s / lido.long, 0.0, 1.0)), 12, Color.WHITE)
	draw_circle(a.lerp(b, clampf(s / lido.long, 0.0, 1.0)), 8, UI.RED)
	if level > 0:
		var fast: bool = next < plan.size() and plan[next][0] == "slow" and float(plan[next][1]) - s < 0.0 and v > LIMIT + 0.3
		draw_style_box(UI.style(UI.PAPER, 20, 0.0, UI.RED if fast else UI.GOLD, 5), Rect2(36, size.y - 208, 170, 104))
		draw_string(f, Vector2(36, size.y - 146), "%d" % int(absf(v) * 3.6), HORIZONTAL_ALIGNMENT_CENTER, 170, 54, UI.RED if fast else UI.INK)
		draw_string(f, Vector2(36, size.y - 116), "km/h", HORIZONTAL_ALIGNMENT_CENTER, 170, 20, UI.INK)
	if wait_ < 0.0:
		big(Words.pick(_note), 118, 30)
	_draw_say(get_process_delta_time())
	keys_line([[["W"], Words.two("Steam", "Para")], [["S"], Words.two("Brake", "Hamulec")], [["Space"], Words.two("Whistle", "Gwizd")], [["C"], Words.two("View", "Widok")], [["Esc"], Words.two("Leave", "Wyjdź")]] if level > 0 else
		[[["Space"], Words.two("Whistle", "Gwizd")], [["C"], Words.two("View", "Widok")], [["Esc"], Words.two("Get out", "Wysiądź")]])
