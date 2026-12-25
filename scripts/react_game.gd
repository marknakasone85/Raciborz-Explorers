extends "res://scripts/puzzle.gd"
## The reaction wall (asked: "reaction time"): lights go on, you hit them. 1: all of them. 2: only the green ones. 3: the rule changes in the middle: look at what's written at the top.

const LONG := 25.0
const NEED := [0, 16, 14, 14]
var clock := -2.0
var lamps: Array = []                      # [on?, kind 0 green 1 red, how long still]
var hits := 0
var wrong := 0
var times: Array = []
var rule := 0                             # which kind to hit
var _next := 0.0
var _deck: Array = []
var _flash := {}


func fresh() -> void:
	id = "ex:react"
	free_tips = true
	task = [["", ""], ["Hit every light as soon as it goes on!", "Klikaj każde światło, gdy tylko się zapali!"], ["Only the GREEN ones. Leave the red ones alone!", "Tylko ZIELONE. Czerwonych nie ruszaj!"], ["Watch the rule at the top: it changes!", "Patrz na zasadę u góry: będzie się zmieniać!"]][level]
	clock = -2.0
	hits = 0
	wrong = 0
	times.clear()
	rule = 0
	lamps.clear()
	for i in 12:
		lamps.append([false, 0, 0.0, 0.0])


func _spot(i: int) -> Vector2:
	return Vector2(wide * (0.17 + 0.22 * (i % 4)), 170 + 160 * (i / 4))


func click(p: Vector2, _right: bool) -> void:
	for i in 12:
		if _spot(i).distance_to(p) < 76.0:
			hit(i)
			return


func hit(i: int) -> void:
	if clock < 0.0:
		return
	var l: Array = lamps[i]
	if not l[0]:
		return
	l[0] = false
	if level == 1 or l[1] == rule:
		hits += 1
		times.append(l[3])
		_flash[i] = 0.25
		Sfx.near("tick")
	else:
		wrong += 1
		_flash[i] = -0.35
		Sfx.near("thunk")


func tip() -> void:
	task = ["Look at the middle of the board, not at one light: you'll see all of them.", "Patrz na środek tablicy, a nie na jedno światło: zobaczysz wszystkie."]


func step(dt: float) -> void:
	clock += dt
	for k: int in _flash.keys():
		_flash[k] = move_toward(_flash[k], 0.0, dt)
	if clock < 0.0:
		return
	if clock >= LONG:
		_end()
		return
	if level == 3:
		var was := rule
		rule = int(clock / 6.0) % 2
		if was != rule:
			Sfx.near("whistle", -4.0)
	for l: Array in lamps:
		if l[0]:
			l[2] -= dt
			l[3] += dt
			if l[2] <= 0.0:
				l[0] = false
	_next -= dt
	if _next <= 0.0:
		_next = [0.0, 1.05, 0.82, 0.80][level] * rng.randf_range(0.8, 1.15)
		var off: Array = range(12).filter(func(i: int) -> bool: return not lamps[i][0])
		if not off.is_empty():
			var i: int = off[rng.randi() % off.size()]
			if _deck.is_empty():                                            # out of every six, two are the wrong kind, never more: so there are always enough to win
				_deck = mix([true, true, true, true, false, false])
			var good: bool = _deck.pop_back() or level == 1
			lamps[i] = [true, rule if good else 1 - rule, [0.0, 1.7, 1.5, 1.6][level], 0.0]


func _end() -> void:
	var mean := 0.0
	for q: float in times:
		mean += q / times.size()
	var ms := "%.2f" % mean
	var n := hits - wrong
	if n >= NEED[level]:
		win(["%d points!" % n, "Punkty: %d!" % n], [["", ""], ["You needed %s seconds on average. From the eye to the finger, the signal runs through your nerves at up to 100 metres a second." % ms, "Średnio %s sekundy. Sygnał biegnie nerwami od oka do palca z prędkością nawet 100 metrów na sekundę." % ms.replace(".", ",")], ["%s seconds on average. Stopping yourself is harder than being quick: your brain has to say no!" % ms, "Średnio %s sekundy. Powstrzymać się jest trudniej niż szybko kliknąć: mózg musi powiedzieć „nie”!" % ms.replace(".", ",")], ["%s seconds on average. Changing the rule in the middle is what trains your brain most." % ms, "Średnio %s sekundy. Zmiana zasad w trakcie gry najlepiej ćwiczy mózg." % ms.replace(".", ",")]][level])
	else:
		lose(["%d points" % n, "Punkty: %d" % n], ["You need %d. Look at the middle of the board, and only click when you're sure." % NEED[level], "Potrzeba %d. Patrz na środek tablicy i klikaj tylko wtedy, gdy masz pewność." % NEED[level]])


func paint(r: Rect2) -> void:
	var a := r.position
	var g := Color("35d06a")
	var d := Color("ff4d3d")
	if level == 3 or level == 2:
		draw_style_box(UI.style(g if rule == 0 else d, 16, 0.0), Rect2(a + Vector2(wide * 0.5 - 190, 18), Vector2(380, 54)))
		label(a + Vector2(wide * 0.5, 45), Words.two("Hit the GREEN ones", "Klikaj ZIELONE") if rule == 0 else Words.two("Hit the RED ones", "Klikaj CZERWONE"), 28, Color.WHITE, 380)
	for i in 12:
		var c := a + _spot(i)
		var l: Array = lamps[i]
		draw_circle(c, 72, Color("38404f"))
		draw_circle(c, 62, Color("4a5364"))
		if l[0]:
			var col := g if l[1] == 0 else d
			draw_circle(c, 78, Color(col, 0.35))
			draw_circle(c, 60, col)
			draw_circle(c - Vector2(16, 18), 14, Color(1, 1, 1, 0.55))
			draw_arc(c, 68, -PI * 0.5, -PI * 0.5 + TAU * clampf(l[2] / 1.6, 0.0, 1.0), 40, Color(1, 1, 1, 0.7), 5.0, true)
		var f: float = _flash.get(i, 0.0)
		if f != 0.0:
			label(c, "✓" if f > 0.0 else "×", 60, Color.WHITE, 100)
	label(a + Vector2(110, 40), "%d / %d" % [hits - wrong, NEED[level]], 34, UI.GREEN if hits - wrong >= NEED[level] else UI.INK, 200)
	label(a + Vector2(wide - 90, 40), "%d s" % int(ceilf(LONG - maxf(0.0, clock))), 34, UI.INK, 160)
	if clock < 0.0:
		label(a + Vector2(wide * 0.5, high * 0.5), str(int(ceilf(-clock))), 120, UI.GOLD, 300)
