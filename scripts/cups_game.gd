extends "res://scripts/puzzle.gd"
## Three cups and a ball (asked): Pan Heniek hides the ball, moves the cups about, and you say where it is. Three rounds, two must be right. Level 2 quicker, level 3 four cups and a trick in the middle.
const JOKES := [["Watch closely! I once did this with three elephants.", "Patrz uważnie! Kiedyś robiłem to z trzema słoniami."], ["Left, right, over the bridge, and home for soup!", "W lewo, w prawo, przez most i do domu na zupę!"], ["Even I don't know where it is now. Honestly!", "Teraz to i ja nie wiem, gdzie jest. Słowo daję!"], ["My hands are quicker than the bus to Rybnik.", "Moje ręce są szybsze niż autobus do Rybnika."]]
var who := "heniek"
var cups: Array = []                       # where each cup is: x
var ball := 0
var moves := 0
var a := -1
var b := -1
var k := 0.0
var stage := "show"                         # show, mix, ask, open
var _t := 0.0
var round_ := 0
var right := 0
var picked := -1
var joke := 0


func fresh() -> void:
	id = "street:" + who
	free_tips = true
	round_ = 0
	right = 0
	_hide()


func n_() -> int:
	return 4 if level == 3 else 3


func _hide() -> void:
	cups.clear()
	for i in n_():
		cups.append(wide * 0.5 + (i - (n_() - 1) * 0.5) * 210.0)
	ball = rng.randi() % n_()
	moves = [0, 5, 8, 11][level]
	stage = "show"
	_t = 1.7
	a = -1
	picked = -1
	joke = rng.randi() % JOKES.size()
	task = ["Remember where the ball is!", "Zapamiętaj, gdzie jest kulka!"]


func pace_() -> float:
	return [0.0, 0.55, 0.38, 0.32][level]


func click(p: Vector2, _right: bool) -> void:
	if stage == "ask":
		for i in cups.size():
			if absf(p.x - cups[i]) < 90.0 and p.y > 180.0 and p.y < 520.0:
				pick(i)
				return


func pick(i: int) -> void:
	picked = i
	stage = "open"
	_t = 2.0
	var ok := i == ball
	right += int(ok)
	Sfx.near("coin" if ok else "thunk")
	task = ["Ha! You've got eyes like a hawk!", "Ha! Masz oczy jak sokół!"] if ok else ["It was over there! Don't be cross, it took me years to learn.", "Była tam! Nie złość się, ja się tego uczyłem latami."]


func _input(e: InputEvent) -> void:
	if not over and stage == "ask" and e is InputEventKey and e.pressed and not e.echo and e.physical_keycode >= KEY_1 and e.physical_keycode < KEY_1 + n_():
		get_viewport().set_input_as_handled()
		var order: Array = range(n_())
		order.sort_custom(func(x: int, y: int) -> bool: return cups[x] < cups[y])
		pick(order[e.physical_keycode - KEY_1])


func tip() -> void:
	task = ["Don't look at his hands. Look at one cup only!", "Nie patrz na ręce. Pilnuj wzrokiem tylko jednego kubka!"]


func step(dt: float) -> void:
	match stage:
		"show":
			_t -= dt
			if _t <= 0.0:
				stage = "mix"
				task = JOKES[joke]
				Sfx.read(Words.pick(task))
		"mix":
			if a < 0:
				if moves == 0:
					stage = "ask"
					task = ["Where's the ball? Click a cup!", "Gdzie jest kulka? Kliknij kubek!"]
					return
				moves -= 1
				a = rng.randi() % n_()
				b = (a + 1 + rng.randi() % (n_() - 1)) % n_()
				k = 0.0
				set_meta("ax", cups[a])
				set_meta("bx", cups[b])
				Sfx.near("tick", -8.0)
			k = minf(1.0, k + dt / pace_())
			var s := smoothstep(0.0, 1.0, k)
			cups[a] = lerpf(get_meta("ax"), get_meta("bx"), s)
			cups[b] = lerpf(get_meta("bx"), get_meta("ax"), s)
			if k >= 1.0:
				a = -1
		"open":
			_t -= dt
			if _t <= 0.0:
				round_ += 1
				if round_ < 3:
					_hide()
				elif right >= 2:
					win(["You've beaten Pan Heniek!", "Pan Heniek pokonany!"], ["The secret: people who play this for money in the street always cheat, and the ball isn't under any cup. So never bet! With a friend it's just fun.", "Sekret: kto gra w to na ulicy za pieniądze, ten zawsze oszukuje, a kulki nie ma pod żadnym kubkiem. Dlatego nigdy się nie zakładaj! Z przyjacielem to po prostu zabawa."])
				else:
					lose(["%d of 3" % right, "%d z 3" % right], ["\"Come on, once more! You'll get it this time,\" says Pan Heniek.", "„No, jeszcze raz! Teraz na pewno się uda” – mówi pan Heniek."])


func paint(r: Rect2) -> void:
	var o := r.position
	draw_rect(Rect2(o + Vector2(12, 12), Vector2(wide - 24, high - 24)), Color("8d9a86"))
	for i in 9:                                                     # a crate for a table, chalk on the wall
		draw_rect(Rect2(o + Vector2(12, 440 + i * 18.0), Vector2(wide - 24, 16)), Color("9c7446").darkened(0.06 * (i % 3)))
	label(o + Vector2(130, 60), "HENIEK  &  S-KA", 26, Color(1, 1, 1, 0.55), 240)
	label(o + Vector2(wide - 110, 50), "✓ %d   %d / 3" % [right, mini(3, round_ + 1)], 26, Color.WHITE, 180)
	var up := 1.0 if stage in ["show"] and _t > 0.5 else (clampf((2.0 - _t) * 4.0, 0.0, 1.0) if stage == "open" else 0.0)
	draw_circle(o + Vector2(cups[ball], 452), 24, UI.RED)
	draw_circle(o + Vector2(cups[ball] - 7, 444), 7, Color(1, 1, 1, 0.7))
	var order: Array = range(cups.size())
	order.sort_custom(func(x: int, y: int) -> bool: return x != a and y == a)
	for i: int in order:
		var lift := 0.0
		var side := 0.0
		if i == a and stage == "mix":
			side = 34.0 * sin(PI * k)
		elif i == b and stage == "mix":
			side = -26.0 * sin(PI * k)
		if up > 0.0 and (i == ball or i == picked):
			lift = 120.0 * up
		var c := o + Vector2(cups[i], 478 + side - lift)
		var col: Color = [Color("c94f3a"), Color("3a78b8"), Color("d9a02c"), Color("4a9a5a")][i] if level == 1 else Color("b8bec8")          # (all the same from the second level on)
		draw_colored_polygon(PackedVector2Array([c + Vector2(-72, 0), c + Vector2(72, 0), c + Vector2(52, -170), c + Vector2(-52, -170)]), col)
		draw_colored_polygon(PackedVector2Array([c + Vector2(20, 0), c + Vector2(72, 0), c + Vector2(52, -170), c + Vector2(14, -170)]), col.darkened(0.16))
		draw_rect(Rect2(c + Vector2(-76, -16), Vector2(152, 16)), col.darkened(0.25))
		draw_rect(Rect2(c + Vector2(-55, -178), Vector2(110, 12)), col.lightened(0.2))
		for q in 2:                                                  # dents
			draw_arc(c + Vector2(-30 + q * 46, -70 - q * 38), 11, 0.3, 2.6, 10, col.darkened(0.3), 3.0)
