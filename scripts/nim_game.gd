extends "res://scripts/puzzle.gd"
## Matchsticks (asked: games they invent; this one's old and clever): you and Pan Zbyszek take them by turns, never more than so many at once. Who takes the last one wins. Whoever sees the trick always wins: leave him a number he can't get out of.
var who := "zbyszek"
var left := 10
var most := 2
var yours := true
var _wait := 0.0
var last := 0
var gone: Array = []                       # [which, how long ago]
const SAYS := [["Hmm. I'll take %d. I've thought about it very hard.", "Hm. Biorę %d. Bardzo długo o tym myślałem."], ["%d for me! And one eyebrow.", "%d dla mnie! I jedna brew."], ["%d. My uncle always took %d, too, and he was a professor. Of sleeping.", "%d. Mój wujek też zawsze brał %d, a był profesorem. Od spania."]]


func fresh() -> void:
	id = "street:" + who
	left = [0, 10, 15, 21][level]
	most = [0, 2, 3, 4][level]
	yours = true
	gone.clear()
	last = 0
	task = ["Take 1 to %d. Who takes the last one wins!" % most, "Weź od 1 do %d. Kto weźmie ostatnią, wygrywa!" % most]


func best(n: int) -> int:                                           # what leaves the other one stuck; 0: nothing does
	return n % (most + 1)


func take(n: int) -> void:
	if not yours or n < 1 or n > mini(most, left) or over:
		return
	_off(n)
	if left == 0:
		win(["You've taken the last one!", "Ostatnia jest twoja!"], ["The trick: always leave %d, or twice, three times as many. Then whatever he takes, you make it up to %d. Mathematicians call games like this Nim." % [most + 1, most + 1], "Sztuczka: zawsze zostawiaj %d zapałki albo wielokrotność tej liczby. Ilekolwiek weźmie, ty dobierasz do %d. Matematycy nazywają takie gry Nim." % [most + 1, most + 1] if most < 4 else "Sztuczka: zawsze zostawiaj %d zapałek albo wielokrotność tej liczby. Ilekolwiek weźmie, ty dobierasz do %d. Matematycy nazywają takie gry Nim." % [most + 1, most + 1]])
		return
	yours = false
	_wait = 1.3
	task = ["Pan Zbyszek's thinking...", "Pan Zbyszek myśli..."]


func _off(n: int) -> void:
	for i in n:
		gone.append([left - 1 - i, 0.0])
	left -= n
	last = n
	Sfx.near("tick")


func his() -> int:
	var b := best(left)
	if b == 0 or rng.randf() < [0.0, 0.75, 0.40, 0.0][level]:
		return rng.randi_range(1, mini(most, left)) if left > most or level == 3 else (left if rng.randf() < 0.7 else rng.randi_range(1, left))
	return b


func tip() -> void:
	if not yours:
		return
	var b := best(left)
	task = ["Count in groups of %d. Take %d, and he's stuck!" % [most + 1, b], "Policz grupami po %d. Weź %d, a będzie w kropce!" % [most + 1, b]] if b > 0 else ["Whatever you take now, he could win. Take 1 and hope he sleeps!", "Cokolwiek teraz weźmiesz, może wygrać. Weź 1 i licz na to, że się zagapi!"]


func _spot(i: int) -> Rect2:
	return Rect2(Vector2(wide * 0.5 - most * 95.0 + i * 190.0 + 10.0, high - 118), Vector2(170, 84))


func click(p: Vector2, _right: bool) -> void:
	for i in most:
		if _spot(i).has_point(p):
			take(i + 1)


func _input(e: InputEvent) -> void:
	if not over and e is InputEventKey and e.pressed and not e.echo and e.physical_keycode >= KEY_1 and e.physical_keycode < KEY_1 + most:
		get_viewport().set_input_as_handled()
		take(e.physical_keycode - KEY_0)


func step(dt: float) -> void:
	for g: Array in gone:
		g[1] += dt
	if not yours and not over:
		_wait -= dt
		if _wait <= 0.0:
			var n := his()
			_off(n)
			yours = true
			if left == 0:
				lose(["He's taken the last one!", "Wziął ostatnią!"], ["\"Don't worry, I've had years to practise,\" says Pan Zbyszek. \"A tip\" shows you his trick.", "„Nie martw się, ja ćwiczyłem latami” – mówi pan Zbyszek. „Podpowiedź” zdradzi ci jego sztuczkę."])
			else:
				var s: Array = SAYS[rng.randi() % SAYS.size()]
				task = [s[0] % ([n, n] if s[0].count("%d") == 2 else [n]), s[1] % ([n, n] if s[1].count("%d") == 2 else [n])]


func paint(r: Rect2) -> void:
	var o := r.position
	draw_rect(Rect2(o + Vector2(12, 12), Vector2(wide - 24, high - 24)), Color("b99a68"))
	for i in 6:
		draw_rect(Rect2(o + Vector2(12, 12 + i * 98.0), Vector2(wide - 24, 95)), Color("c2a472").darkened(0.05 * (i % 2)))
	var all: int = [0, 10, 15, 21][level]
	for i in all:
		var row_ := 11
		var c := o + Vector2(wide * 0.5 + (i % row_ - (mini(all, row_) - 1) * 0.5) * 78.0, 190 + (i / row_) * 190)
		var fade := 1.0
		if i >= left:
			var g: Array = gone.filter(func(q: Array) -> bool: return q[0] == i)
			fade = 0.0 if g.is_empty() else clampf(1.0 - g[0][1] * 1.6, 0.0, 1.0)
			c.y -= (1.0 - fade) * 60.0
		if fade <= 0.0:
			continue
		var lean := 0.06 * sin(i * 2.3)
		draw_line(c + Vector2(lean * 60, -62), c + Vector2(-lean * 60, 66), Color(0.93, 0.83, 0.62, fade), 11.0, true)
		draw_circle(c + Vector2(lean * 60, -64), 10, Color(0.74, 0.16, 0.12, fade))
	label(o + Vector2(110, 50), Words.two("Left: %d" % left, "Zostało: %d" % left), 30, UI.INK, 200)
	for i in most:
		var b := _spot(i)
		b.position += o
		var can: bool = yours and i + 1 <= left
		draw_style_box(UI.style(UI.SKY if can else Color(0.6, 0.6, 0.6), 20, 0.0, Color.WHITE, 3), b)
		label(b.get_center(), Words.two("Take %d" % (i + 1), "Biorę %d" % (i + 1)), 30, Color.WHITE, 160)
