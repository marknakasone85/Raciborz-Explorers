extends "res://scripts/puzzle.gd"
## Bottle caps (asked: games they invent): flick them along the pavement at a target in chalk. The arrow swings: press. The bar fills: press. Five caps. Level 2 smaller rings, level 3 pebbles in the way, which the caps bounce off.
var who := "rudi"
const START := Vector2(120, 300)
var target := Vector2(760, 300)
var stage := "aim"                          # aim, power, roll
var swing := 0.0
var force := 0.0
var _up := 1.0
var _held := 0.0                            # how long the bar has been going
var pos := START
var vel := Vector2()
var landed: Array = []                      # where the others lie
var points := 0
var shots := 0
var stones: Array = []


func fresh() -> void:
	id = "street:" + who
	free_tips = true
	points = 0
	shots = 0
	landed.clear()
	target = Vector2(rng.randf_range(700, 820), rng.randf_range(200, 400))
	stones.clear()
	for x: float in [400.0, 480.0, 560.0] if level == 3 else []:          # (close to the straight line, but never on it)
		var y := lerpf(START.y, target.y, (x - START.x) / (target.x - START.x))
		stones.append(Vector2(x, y + rng.randf_range(66.0, 100.0) * (1.0 if rng.randf() < 0.5 else -1.0)))
	_ready_one()


func need() -> int:
	return 8                                  # (the rings and the pebbles make it harder; nobody should wait for the third heart for ever)


func rings() -> Array:
	return [[36.0, 5], [80.0, 3], [130.0, 1]] if level == 1 else [[30.0, 5], [68.0, 3], [112.0, 1]]


func _ready_one() -> void:
	stage = "aim"
	pos = START
	vel = Vector2.ZERO
	swing = rng.randf_range(-1.0, 1.0)
	task = ["The arrow swings. Space when it points at the target!", "Strzałka się kołysze. Spacja, gdy celuje w tarczę!"]


func angle() -> float:
	return 0.55 * sin(swing)


func press_() -> void:
	if stage == "aim":
		stage = "power"
		force = 0.0
		_held = 0.0
		_up = 1.0
		Sfx.near("tick")
		task = ["Now how hard? Space again!", "A teraz jak mocno? Jeszcze raz spacja!"]
	elif stage == "power" and _held > 0.25:     # (a double click isn't a flick)
		stage = "roll"
		vel = Vector2.from_angle(angle()) * lerpf(150.0, 860.0, force)
		shots += 1
		Sfx.near("coin", -8.0)


func click(_p: Vector2, _right: bool) -> void:
	press_()


func _input(e: InputEvent) -> void:
	if not over and e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_SPACE:
		get_viewport().set_input_as_handled()
		press_()


## How hard for this far (friction takes 380 a second off)
func force_for(far: float) -> float:
	return clampf((sqrt(2.0 * 380.0 * far) - 150.0) / 710.0, 0.0, 1.0)


func tip() -> void:
	task = ["The mark on the bar shows how hard is right.", "Kreska na pasku pokazuje, jak mocno pstryknąć."]


func worth_(p: Vector2) -> int:
	for q: Array in rings():
		if p.distance_to(target) < q[0]:
			return q[1]
	return 0


func step(dt: float) -> void:
	match stage:
		"aim": swing += dt * [0.0, 1.5, 1.7, 1.8][level]
		"power":
			_held += dt
			force += _up * dt * [0.0, 0.75, 0.85, 0.9][level]
			if force > 1.0 or force < 0.0:
				_up = -_up
				force = clampf(force, 0.0, 1.0)
		"roll":
			for i in 4:
				var h := dt / 4.0
				pos += vel * h
				vel = vel.move_toward(Vector2.ZERO, 380.0 * h)
				if pos.y < 40.0 or pos.y > high - 40.0:
					vel.y = -vel.y * 0.7
					pos.y = clampf(pos.y, 40.0, high - 40.0)
				if pos.x > wide - 40.0:
					vel.x = -absf(vel.x) * 0.6
					pos.x = wide - 40.0
				for s: Vector2 in stones:
					if pos.distance_to(s) < 48.0:
						var n := (pos - s).normalized()
						pos = s + n * 48.0
						vel = vel.bounce(n) * 0.75
						Sfx.near("tick")
			if vel.length() < 1.0:
				var w := worth_(pos)
				points += w
				landed.append([pos, w])
				Sfx.near("coin" if w > 0 else "thunk")
				if shots < 5:
					_ready_one()
				elif points >= need():
					win(["Rudi takes his hat off to you!", "Rudi zdejmuje przed tobą czapkę!"], ["%d points! Children in Poland have flicked bottle caps along chalk tracks for generations. They called it kapsle." % points, "Punkty: %d! Dzieci w Polsce od pokoleń pstrykają kapsle po trasach narysowanych kredą. Kiedyś robiono z nich całe wyścigi kolarskie." % points])
				else:
					lose(["%d points" % points, "Punkty: %d" % points], ["You need %d. \"Gently, like stroking a cat,\" says Rudi." % need(), "Potrzeba %d. „Delikatnie, jak przy głaskaniu kota” – mówi Rudi." % need()])


func paint(r: Rect2) -> void:
	var o := r.position
	draw_rect(Rect2(o + Vector2(12, 12), Vector2(wide - 24, high - 24)), Color("9a9a96"))
	for i in 7:                                                      # paving slabs
		for j in 5:
			draw_rect(Rect2(o + Vector2(16 + i * 137.0, 16 + j * 115.0), Vector2(132, 110)), Color("a8a7a2").darkened(0.05 * float(absi(hash([i, j])) % 3)))
	var chalk := [Color("f7f3e8"), Color("ffd6e0"), Color("cfe6ff")]
	var l := rings()
	for i in 3:
		draw_arc(o + target, l[i][0], 0, TAU, 60, chalk[i], 6.0, true)
		label(o + target + Vector2(0, -float(l[i][0]) + 16 if i > 0 else 0.0), str(l[i][1]), 24, chalk[i], 60)
	for s: Vector2 in stones:
		draw_circle(o + s + Vector2(3, 4), 30, Color(0, 0, 0, 0.25))
		draw_circle(o + s, 30, Color("6f6a62"))
		draw_circle(o + s + Vector2(-8, -9), 11, Color("8f8a80"))
	for q: Array in landed:
		_cap(o + q[0], Color("d9a02c") if q[1] > 0 else Color("8a8f98"))
		label(o + q[0] + Vector2(0, -30), "+%d" % q[1], 22, UI.INK, 60)
	if stage in ["aim", "power"]:
		var d := Vector2.from_angle(angle())
		draw_line(o + START + d * 34, o + START + d * 190, UI.RED, 7.0, true)
		draw_colored_polygon(PackedVector2Array([o + START + d * 214, o + START + d * 184 + d.orthogonal() * 15, o + START + d * 184 - d.orthogonal() * 15]), UI.RED)
	_cap(o + pos, UI.SKY)
	if stage == "power":
		var b := Rect2(o + Vector2(wide * 0.5 - 220, high - 66), Vector2(440, 34))
		draw_style_box(UI.style(Color.WHITE, 14, 0.0, UI.INK, 3), b.grow(4))
		draw_style_box(UI.style(UI.GREEN.lerp(UI.RED, force), 12, 0.0), Rect2(b.position, Vector2(maxf(14, b.size.x * force), b.size.y)))
		var x: float = b.position.x + b.size.x * force_for(START.distance_to(target))
		draw_line(Vector2(x, b.position.y - 10), Vector2(x, b.end.y + 10), UI.INK, 5.0)
	label(o + Vector2(140, 46), Words.two("Points: %d of %d" % [points, need()], "Punkty: %d z %d" % [points, need()]), 26, UI.INK, 260)
	label(o + Vector2(wide - 120, 46), Words.two("Caps: %d" % (5 - shots), "Kapsle: %d" % (5 - shots)), 26, UI.INK, 200)


func _cap(c: Vector2, col: Color) -> void:
	draw_circle(c + Vector2(2, 4), 19, Color(0, 0, 0, 0.3))
	for i in 18:
		draw_circle(c + Vector2.from_angle(TAU * i / 18.0) * 17.0, 4.0, col.darkened(0.2))
	draw_circle(c, 17, col)
	draw_circle(c, 11, col.lightened(0.35))
