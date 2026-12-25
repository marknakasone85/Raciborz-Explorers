extends "res://scripts/pool_game.gd"
## The surfing wave (asked; the wave itself is made up): it stands still, and you ride on it. Catch the golden stars and the ducks that come down it, keep away from the balls. Space: a jump; in the air A or D turns you
## round, and a whole turn that lands straight is worth five. Forty seconds.

const LONG := 40.0
const NEED := [0, 10, 18, 26]
const SPEED := [0.0, 0.26, 0.34, 0.38]
const OFTEN := [0.0, 0.95, 0.72, 0.62]
var clock := -2.5
var u := 0.0
var v := 0.35
var vu := 0.0
var vv := 0.0
var h := 0.0                             # over the water
var vh := 0.0
var spin := 0.0
var spins := 0
var points := 0
var down := 0.0                          # in the water, after a fall
var items: Array = []                    # [what, u, v, node]
var hand := Vector2.INF                  # a test's own
var _me: Node3D
var _board: Node3D
var _next := 0.6
var _rng := RandomNumberGenerator.new()


func begin() -> void:
	_rng.randomize()
	leave = Vector3(lido.WAVE.x + 9.0, lido.Y, lido.WAVE.y + 6.6)
	leave_way = PI * 0.5
	_me = friend("today", 41, Color(0.96, 0.72, 0.14), false)
	(_me.get_child(0) as Node3D).position.y = 0.05
	(_me.get_child(0) as Node3D).rotation.y = -1.1
	Summer.surf(_me.get_child(0))
	_board = Node3D.new()
	_me.add_child(_board)
	var k := Kit.new()
	k.turn(Vector3(0, 0, 0), [[0.0001, 0.0], [0.24, 0.005], [0.26, 0.025], [0.24, 0.045], [0.0001, 0.05]], Color(0.98, 0.98, 0.96), Kit.GLAZE, 36, Vector2(1.0, 3.2))
	k.box(Vector3(0, 0.046, 0), Vector3(0.05, 0.006, 1.45), Color(0.86, 0.16, 0.14), Kit.GLAZE, 0.002)
	for i in 3:
		k.box(Vector3((i - 1) * 0.12, -0.07, 0.55), Vector3(0.012, 0.08, 0.10), Color(0.14, 0.40, 0.76), Kit.GLAZE, 0.003)
	k.put(_board)
	cam.fov = 58.0
	_place(0.0)


static func _star() -> Mesh:
	var k := Kit.new()
	var gold := Color(1.0, 0.80, 0.18)
	gold.a = Kit.GLAZE
	k.st.set_color(gold)
	for i in 10:
		var a := TAU * i / 10.0 + PI * 0.5
		var b := TAU * (i + 1) / 10.0 + PI * 0.5
		var ra := 0.42 if i % 2 == 0 else 0.18
		var rb := 0.18 if i % 2 == 0 else 0.42
		var p := Vector3(cos(a) * ra, sin(a) * ra, 0)
		var q := Vector3(cos(b) * rb, sin(b) * rb, 0)
		for s: float in [-1.0, 1.0]:
			var n := Vector3(cos((a + b) * 0.5) * 0.5, sin((a + b) * 0.5) * 0.5, s).normalized()
			k._tri([Vector3(0, 0, 0.14 * s), n, Vector2.ZERO], [p, n, Vector2.ZERO], [q, n, Vector2.ZERO])
	return k.mesh()


static func _duck() -> Mesh:
	var k := Kit.new()
	var y := Color(1.0, 0.84, 0.10)
	k.ball(Vector3(0, 0.16, 0), Vector3(0.24, 0.18, 0.30), y, Kit.GLAZE, 20)
	k.ball(Vector3(0, 0.42, -0.14), Vector3(0.15, 0.15, 0.15), y, Kit.GLAZE, 18)
	k.ball(Vector3(0, 0.40, -0.30), Vector3(0.07, 0.03, 0.07), Color(0.96, 0.46, 0.10), Kit.GLAZE, 12)
	for e: float in [-1.0, 1.0]:
		k.ball(Vector3(e * 0.08, 0.47, -0.25), Vector3.ONE * 0.022, Color(0.06, 0.06, 0.08), Kit.GLAZE, 8)
	return k.mesh()


static func _beachball() -> Mesh:
	var k := Kit.new()
	var rings: Array = []
	for i in 13:
		var a := -PI * 0.5 + PI * i / 12.0
		rings.append([maxf(0.0001, cos(a)) * 0.38, 0.38 + sin(a) * 0.38, [Color(0.88, 0.16, 0.13), Color(0.97, 0.97, 0.95), Color(0.16, 0.40, 0.80)][i / 2 % 3]])
	k.turn(Vector3.ZERO, rings, Color.WHITE, Kit.GLAZE, 24)
	return k.mesh()


func _process(dt: float) -> void:
	dt = minf(dt, 0.05)
	if over:
		return
	var was := clock
	clock += dt
	if was < 0.0 and clock >= 0.0:
		Sfx.near("whistle")
		say("Ride it!", "Na falę!", 0.9)
	if clock >= LONG:
		_end()
		return
	if clock >= 0.0:
		_ride(dt)
		_things_come(dt)
	_place(dt)
	queue_redraw()


func _ride(dt: float) -> void:
	if down > 0.0:
		down -= dt
		if down <= 0.0:
			u = 0.0
			v = 0.35
			vu = 0.0
			vv = 0.0
			spin = 0.0
		return
	var a := hand if hand != Vector2.INF else Vector2(held(KEY_A, KEY_D, KEY_LEFT, KEY_RIGHT), -held(KEY_W, KEY_S, KEY_UP, KEY_DOWN))
	if h > 0.0:
		vh -= 9.0 * dt
		h += vh * dt
		spin += a.x * 7.6 * dt
		if h <= 0.0:
			h = 0.0
			vh = 0.0
			Sfx.near("splash", -4.0)
			var off := absf(angle_difference(spin, 0.0))
			if off > 1.25:
				_fall()
			elif absf(spin) > 4.5:
				spins += 1
				points += 5
				say("A whole turn! +5", "Pełny obrót! +5", 1.2)
				Sfx.near("clap", -6.0)
			spin = 0.0
	else:
		vu += (a.x * 4.6 - vu * 3.2) * dt
		vv += (a.y * 2.6 - 0.10 - vv * 3.4) * dt
	u += vu * dt
	v += vv * dt
	if absf(u) > 0.88:
		u = clampf(u, -0.88, 0.88)
		vu *= -0.4
	v = clampf(v, 0.10, 0.86)


func jump() -> void:
	if clock >= 0.0 and h <= 0.0 and down <= 0.0:
		vh = 4.3
		h = 0.01
		Sfx.near("splash", -10.0)


func _fall() -> void:
	down = 1.6
	points = maxi(0, points - 2)
	lido.splash(_me.global_position, 1.8)
	say("Splash! Up again!", "Plusk! Wstajemy!", 1.2)


func _things_come(dt: float) -> void:
	_next -= dt
	if _next <= 0.0 and clock < LONG - 2.0:
		_next = OFTEN[level] * _rng.randf_range(0.8, 1.2)
		var r := _rng.randf()
		var what := "star" if r < 0.48 else ("duck" if r < 0.68 else "ball")
		var m := MeshInstance3D.new()
		m.mesh = {"star": _star, "duck": _duck, "ball": _beachball}[what].call()
		put(m)
		items.append([what, _rng.randf_range(-0.8, 0.8), 1.0, m])
	for q: Array in items.duplicate():
		q[2] -= SPEED[level] * dt * (1.15 if q[0] == "ball" else 1.0)
		var p: Vector3 = lido.wave_at(q[1], maxf(0.0, q[2]))
		q[3].global_position = p + Vector3.UP * (0.55 + 0.1 * sin(clock * 4.0) if q[0] == "star" else 0.02)
		q[3].rotation = Vector3(0, clock * 3.0, 0) if q[0] == "star" else (Vector3(clock * 5.0, 0, 0) if q[0] == "ball" else Vector3(0, PI + sin(clock * 3.0) * 0.4, 0))
		var hit: bool = down <= 0.0 and absf(q[1] - u) < 0.15 and absf(q[2] - v) < 0.075 and (h < 0.75 or q[0] == "star")
		if hit:
			if q[0] == "ball":
				_fall()
			else:
				points += 2 if q[0] == "star" else 1
				Sfx.near("coin", -4.0)
		if hit or q[2] < 0.0:
			q[3].queue_free()
			items.erase(q)


func _place(dt: float) -> void:
	var p: Vector3 = lido.wave_at(u, v)
	var up: Vector3 = lido.wave_at(u, v + 0.03) - lido.wave_at(u, v - 0.03)
	var slope := atan2(up.y, -up.z)
	_me.visible = down <= 0.0 or down < 0.35
	_me.global_position = p + Vector3.UP * (0.03 + h)
	_me.global_basis = Basis(Vector3.RIGHT, slope * 0.75) * Basis(Vector3.UP, spin - vu * 0.5) * Basis(Vector3.BACK, -vu * 0.28)
	var at := Vector3(lido.WAVE.x + u * 1.6, lido.Y + 3.7, lido.WAVE.y + 9.6)
	cam.global_position = at if dt == 0.0 else cam.global_position.lerp(at, minf(1.0, dt * 4.0))
	cam.look_at(Vector3(lido.WAVE.x + u * 1.2, lido.Y + 1.55, lido.WAVE.y))


func _input(e: InputEvent) -> void:
	if not over and (pressed(e, [KEY_SPACE]) or (e is InputEventMouseButton and e.pressed)):
		get_viewport().set_input_as_handled()
		jump()


func _end() -> void:
	var win: bool = points >= NEED[level] and (level < 3 or spins > 0)
	finish(["%d points!" % points, "Punkty: %d!" % points], [["You ride like a dolphin.", "Suniesz po fali jak delfin!"], ["Igor's clapping: that was fast!", "Igor bije brawo: ale tempo!"], ["What a show! The whole pool's watching.", "Co za pokaz! Patrzy cały basen."]][level - 1] if win else (["A whole turn in the air is still missing. Jump, and hold A or D.", "Brakuje jeszcze pełnego obrotu w powietrzu. Skocz i przytrzymaj A lub D."] if points >= NEED[level] else ["You need %d. The stars are worth two." % NEED[level], "Potrzeba %d. Gwiazdki są warte dwa punkty." % NEED[level]]), win, "igor", [6, 8, 10][level - 1])


func _draw() -> void:
	if over:
		return
	if clock < 0.0:
		big(str(int(ceilf(-clock))), size.y * 0.40, 120, UI.GOLD)
	big(Words.two("Points: %d of %d" % [points, NEED[level]], "Punkty: %d z %d" % [points, NEED[level]]), 66, 40, Color("5fe08a") if points >= NEED[level] else Color.WHITE)
	big("%d s" % int(ceilf(LONG - maxf(0.0, clock))), 112, 30)
	if level == 3:
		big(Words.two("Whole turns: %d" % spins, "Obroty: %d" % spins), 152, 26, Color("5fe08a") if spins > 0 else Color.WHITE)
	_draw_say(get_process_delta_time())
	keys_line([[["W", "A", "S", "D"], Words.two("Ride about", "Pływaj po fali")], [["Space"], Words.two("Jump; A or D turns you in the air", "Skok; A lub D obraca w powietrzu")], [["Esc"], Words.two("Leave", "Wyjdź")]])
