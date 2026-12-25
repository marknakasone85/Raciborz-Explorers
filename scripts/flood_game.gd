extends "res://scripts/puzzle.gd"
## The flood watch (asked: civil engineering): a flood wave comes down the Oder, and you open and shut the gates. Too open, and the town's flooded; too shut, and the basin overflows. Before the second wave you have to make room.
## A picture of it from the side, and the forecast below: that's what the people at the real dam go by.

const LONG := [0.0, 55.0, 80.0, 90.0]
const SAFE := 45.0                        # so much the river in the town can take
const RED := 58.0
var gate := 4.0
var want := 4
var fill := 0.06
var out := 20.0
var clock := -1.5
var danger := 0.0
var _big := 1.0


func fresh() -> void:
	id = "adam"
	free_tips = true
	task = [["", ""], ["Open and shut the gates: keep the town AND the basin out of the red.", "Otwieraj i zamykaj zasuwy: ani miasto, ani zbiornik nie może dojść do czerwonego."], ["Two waves! Make room in the basin before the second one.", "Dwie fale! Zanim przyjdzie druga, zrób miejsce w zbiorniku."], ["The gates move slowly now: look at the forecast and act in time.", "Zasuwy ruszają się teraz powoli: patrz na prognozę i działaj w porę."]][level]
	gate = 4.0
	want = 4
	fill = 0.06
	out = 20.0
	clock = -1.5
	danger = 0.0
	_big = rng.randf_range(0.96, 1.03)


## (tried out: from the second level on no setting of the gates wins if you leave it alone; looking every three seconds is enough)
func inflow(at: float) -> float:
	var w := func(mid: float, wide_: float, tall: float) -> float: return tall * exp(-pow((at - mid) / wide_, 2.0))
	match level:
		1: return 20.0 + _big * w.call(25.0, 11.0, 68.0)
		2: return 20.0 + _big * (w.call(22.0, 11.0, 48.0) + w.call(60.0, 10.0, 88.0))
	return 20.0 + _big * (w.call(18.0, 8.0, 54.0) + w.call(47.0, 7.0, 54.0) + w.call(72.0, 9.0, 84.0))


func turn(by: int) -> void:
	want = clampi(want + by, 0, 10)
	Sfx.near("tick")


func click(p: Vector2, _right: bool) -> void:
	for q: Array in [[Vector2(wide * 0.5 - 130, 62), 1], [Vector2(wide * 0.5 + 130, 62), -1]]:
		if (q[0] as Vector2).distance_to(p) < 48.0:
			turn(q[1])


func _input(e: InputEvent) -> void:
	if over:
		return
	if e is InputEventKey and e.pressed and e.physical_keycode in [KEY_W, KEY_UP, KEY_S, KEY_DOWN]:
		get_viewport().set_input_as_handled()
		turn(1 if e.physical_keycode in [KEY_W, KEY_UP] else -1)
	elif e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		get_viewport().set_input_as_handled()
		turn(1 if e.button_index == MOUSE_BUTTON_WHEEL_UP else -1)


func tip() -> void:
	task = ["Let out as much as the town can take (just under the red), all the time: then the basin has most room.", "Wypuszczaj cały czas tyle, ile miasto wytrzyma (tuż pod czerwonym): wtedy w zbiorniku zostaje najwięcej miejsca."]


func step(dt: float) -> void:
	clock += dt
	if clock < 0.0:
		return
	gate = move_toward(gate, float(want), dt * (6.0 if level < 3 else 1.5))
	var q := inflow(clock)
	var can := gate * (4.2 + 5.0 * sqrt(fill))                          # the higher the water behind it, the harder it presses
	var o := minf(can, q) if fill <= 0.001 else can
	fill = clampf(fill + (q - o) * dt * 0.00118, 0.0, 1.2)
	out = lerpf(out, o, minf(1.0, dt * 1.6))
	if out > RED:
		danger += dt
		if danger > 2.2:
			lose(["The town's under water!", "Woda zalała miasto!"], ["Too much at once. Shut the gates a little when the town's gauge gets near the red.", "Za dużo naraz. Przymknij zasuwy, gdy wskaźnik miasta zbliża się do czerwonego."])
			return
	else:
		danger = maxf(0.0, danger - dt)
	if fill >= 1.0:
		lose(["The basin's overflowing!", "Zbiornik się przelał!"], ["It was full before the wave had passed. Let more out early, while the river's still low.", "Napełnił się, zanim fala przeszła. Wypuszczaj więcej wcześniej, dopóki rzeka jest niska."])
		return
	if clock >= LONG[level]:
		win(["The wave has passed!", "Fala przeszła!"], [["", ""], ["In September 2024 people at the real dam did just that: the basin held back about 148 million cubic metres of water.", "We wrześniu 2024 roku ludzie na prawdziwej zaporze zrobili dokładnie to: zbiornik zatrzymał około 148 milionów metrów sześciennych wody."], ["That was the first time the reservoir was needed: it began to hold back the Oder on 15 September 2024, before dawn.", "Wtedy zbiornik był potrzebny po raz pierwszy: zaczął zatrzymywać Odrę 15 września 2024 roku, jeszcze przed świtem."], ["Most of the time the reservoir's dry: there are meadows in it, and birds. That's why it always has room.", "Przez większość czasu zbiornik jest suchy: są w nim łąki i ptaki. Dlatego zawsze ma miejsce na wodę."]][level])


func paint(r: Rect2) -> void:
	var a := r.position
	var sky := Rect2(a + Vector2(14, 14), Vector2(wide - 28, 372))
	draw_rect(sky, Color("bfe0f2"))
	var ground := a.y + 330.0
	for i in 3:                                                      # the mountains the water comes from
		draw_colored_polygon(PackedVector2Array([Vector2(a.x + 14 + i * 60, ground), Vector2(a.x + 80 + i * 62, a.y + 90 + i * 36), Vector2(a.x + 170 + i * 60, ground)]), Color("7f9fb0").lightened(0.08 * i))
	var rain := clampf((inflow(maxf(0.0, clock) + 6.0) - 24.0) / 60.0, 0.0, 1.0)
	if rain > 0.05:
		for i in 5:
			draw_circle(a + Vector2(70 + i * 36, 60 + 8 * sin(i * 2.0)), 26, Color(0.42, 0.46, 0.54, 0.35 + 0.5 * rain))
		for i in int(26 * rain):
			var p := a + Vector2(50 + fposmod(i * 37.0, 200.0), 84 + fposmod(i * 53.0 + t * 260.0, 150.0))
			draw_line(p, p + Vector2(-4, 14), Color(0.3, 0.45, 0.65, 0.7), 2.0)
	var x0 := a.x + 250.0                                               # the basin
	var x1 := a.x + wide * 0.5 - 20.0
	var top := a.y + 130.0
	var full := ground - top
	draw_rect(Rect2(x0, top - 8, x1 - x0, full + 8), Color("d6e8c4"))
	var hue := Color("2f8fe0") if fill < 0.8 else Color("2f8fe0").lerp(Color("e2453c"), (fill - 0.8) / 0.2)
	var y := ground - maxf(5.0, full * minf(fill, 1.0))
	var pts := PackedVector2Array([Vector2(x1, ground), Vector2(x0, ground)])
	for i in 13:
		pts.append(Vector2(lerpf(x0, x1, i / 12.0), y + 2.5 * sin(t * 3.0 + i)))
	draw_colored_polygon(pts, hue)
	draw_line(Vector2(x0, top), Vector2(x1, top), Color("e2453c"), 4.0)
	for i in 5:
		draw_line(Vector2(x0, ground - full * i / 5.0), Vector2(x0 + 14, ground - full * i / 5.0), UI.INK, 2.0)
	label(Vector2((x0 + x1) * 0.5, top + 26), Words.two("Basin: %d%%" % int(fill * 100.0), "Zbiornik: %d%%" % int(fill * 100.0)), 26, UI.INK, 260)
	var dx := x1                                                         # the dam and its gate
	draw_colored_polygon(PackedVector2Array([Vector2(dx, top - 24), Vector2(dx + 34, top - 24), Vector2(dx + 78, ground), Vector2(dx, ground)]), Color("9a9a94"))
	var hole := 6.0 + gate * 7.0
	draw_rect(Rect2(dx, ground - 84, 72, 84), Color("55606c"))
	draw_rect(Rect2(dx, ground - hole, 78, hole), Color("2f8fe0"))
	draw_rect(Rect2(dx + 24, ground - 90 - gate * 7.0, 16, 90), Color("3d6794"))
	var tx := dx + 78.0                                                  # the river, and the town
	var level_ := clampf(out / RED, 0.0, 1.35)
	var wy := ground - 14.0 - 58.0 * level_
	draw_rect(Rect2(tx, ground - 8, a.x + wide - 14 - tx, 64), Color("8b7a54"))
	for i in 4:
		var hx := tx + 120.0 + i * 82.0
		var hy := ground - 74.0
		draw_rect(Rect2(hx, hy - 44, 56, 46), [Color("f0d9a6"), Color("e6b8a0"), Color("dfe6ea"), Color("f4ead0")][i])
		draw_colored_polygon(PackedVector2Array([Vector2(hx - 7, hy - 44), Vector2(hx + 63, hy - 44), Vector2(hx + 28, hy - 80)]), Color("b5432f"))
		draw_rect(Rect2(hx + 20, hy - 24, 16, 26), Color("6b4a2f"))
		draw_rect(Rect2(hx - 14, hy + 2, 84, 80), Color("7fae5a"))
	var w2 := PackedVector2Array([Vector2(a.x + wide - 14, ground + 56), Vector2(tx, ground + 56)])
	for i in 13:
		w2.append(Vector2(lerpf(tx, a.x + wide - 14, i / 12.0), wy + 3.0 * sin(t * 5.0 + i * 1.3)))
	draw_colored_polygon(w2, Color(0.18, 0.56, 0.88, 0.80))
	draw_line(Vector2(tx, ground - 14 - 58.0), Vector2(a.x + wide - 14, ground - 14 - 58.0), Color("e2453c"), 4.0)
	label(Vector2(a.x + wide - 140, a.y + 60), Words.two("The town's river", "Rzeka w mieście"), 24, UI.INK, 260)
	label(Vector2(a.x + wide - 150, a.y + 92), Words.two("safe", "bezpiecznie") if out < SAFE else (Words.two("careful!", "uwaga!") if out < RED else Words.two("TOO MUCH!", "ZA DUŻO!")), 26, UI.GREEN if out < SAFE else (Color("d98a00") if out < RED else UI.RED), 260)
	for q: Array in [[-130.0, "▲", UI.GREEN], [130.0, "▼", UI.RED]]:
		var c := a + Vector2(wide * 0.5 + q[0], 62)
		draw_circle(c, 40, q[2])
		draw_arc(c, 40, 0, TAU, 40, Color.WHITE, 4.0, true)
		label(c, q[1], 40, Color.WHITE, 80)
	draw_style_box(UI.style(UI.INK, 14, 0.0), Rect2(a + Vector2(wide * 0.5 - 80, 34), Vector2(160, 56)))
	label(a + Vector2(wide * 0.5, 62), Words.two("Gates: %d" % want, "Zasuwy: %d" % want), 26, Color.WHITE, 160)
	var f := Rect2(a + Vector2(40, 410), Vector2(wide - 80, high - 440))        # the forecast
	draw_style_box(UI.style(UI.PAPER, 12, 0.0, UI.INK, 2), f)
	var line := PackedVector2Array()
	for i in 91:
		var s: float = LONG[level] * i / 90.0
		line.append(Vector2(f.position.x + f.size.x * i / 90.0, f.end.y - f.size.y * inflow(s) / 115.0))
	draw_line(Vector2(f.position.x, f.end.y - f.size.y * SAFE / 115.0), Vector2(f.end.x, f.end.y - f.size.y * SAFE / 115.0), Color("d98a00"), 2.0)
	draw_polyline(line, Color("2f6fb0"), 5.0, true)
	var nx := f.position.x + f.size.x * clampf(clock / LONG[level], 0.0, 1.0)
	draw_line(Vector2(nx, f.position.y), Vector2(nx, f.end.y), UI.RED, 4.0)
	label(Vector2(f.position.x + 190, f.position.y + 22), Words.two("Forecast: water coming down", "Prognoza: ile wody nadpłynie"), 20, UI.INK, 360)
	if clock < 0.0:
		label(a + Vector2(wide * 0.5, 180), Words.two("Ready?", "Gotowe?"), 60, UI.GOLD, 400)
