extends "res://scripts/puzzle.gd"
## Polish letters with Pani Alicja: a picture and its word with a hole in it: ó or u? ż or rz? Then words whose letters have been shaken up. In both languages it's the Polish word: that's the lesson; the English is under it.
## [picture (food or animal), the word, the hole (from, how long), what else might go in], [English]
const WORDS := [["jam", "dżem", 0, 2, ["dź", "cz"], "jam"], ["honeybutter", "miód", 2, 1, ["u", "o"], "honey"], ["flour", "mąka", 1, 1, ["on", "ę"], "flour"], ["butter", "masło", 3, 1, ["l", "w"], "butter"], ["zurek", "żurek", 0, 1, ["rz", "z"], "sour rye soup"],
	["ryebread", "chleb", 0, 2, ["h", "k"], "bread"], ["plums", "śliwka", 0, 1, ["sz", "s"], "plum"], ["pears", "gruszka", 3, 2, ["ż", "ś"], "pear"], ["cherries", "wiśnia", 2, 1, ["sz", "s"], "cherry"], ["hazelnuts", "orzech", 1, 2, ["ż", "sz"], "nut"],
	["cucumbers", "ogórek", 2, 1, ["u", "o"], "cucumber"], ["paczki", "pączek", 1, 1, ["on", "ę"], "doughnut"], ["golabki", "gołąbek", 3, 1, ["om", "ę"], "stuffed cabbage"], ["a:rabbit", "królik", 2, 1, ["u", "o"], "rabbit"], ["a:hedgehog", "jeż", 2, 1, ["rz", "sz"], "hedgehog"],
	["a:squirrel", "wiewiórka", 5, 1, ["u", "o"], "squirrel"], ["cream", "śmietana", 0, 1, ["sz", "s"], "cream"], ["cheesecake", "sernik", 4, 1, ["y", "j"], "cheesecake"], ["cabbage", "kapusta", 3, 1, ["ó", "o"], "cabbage"], ["eggs", "jajko", 2, 1, ["i", "y"], "egg"]]
var list: Array = []
var at_ := 0
var right := 0
var picks: Array = []
var shown := -1
var tiles: Array = []                      # level 3: [letter, where in the word it's been put or -1]
var _wait := 0.0


func fresh() -> void:
	id = "alicja"
	list = mix(WORDS.duplicate())
	if level == 3:
		list = list.filter(func(q: Array) -> bool: return (q[1] as String).length() <= 6)
	list = list.slice(0, 6 if level < 3 else 4)
	at_ = 0
	right = 0
	_ask()


func _ask() -> void:
	shown = -1
	var w: Array = list[at_]
	if level < 3:
		picks = mix([(w[1] as String).substr(w[2], w[3])] + (w[4] as Array).slice(0, 1 if level == 1 else 2))
		task = ["What's missing? Choose the right letters.", "Czego brakuje? Wybierz dobre litery."]
	else:
		var l: Array = []
		for i in (w[1] as String).length():
			l.append((w[1] as String)[i])
		var tries := 0
		while tries < 20 and "".join(l) == w[1]:
			l = mix(l)
			tries += 1
		tiles = l.map(func(c: String) -> Array: return [c, -1])
		task = ["The letters have been shaken up. Click them in the right order!", "Litery się pomieszały. Klikaj je po kolei!"]
	Sfx.both([w[5], w[1]])


func word() -> String:
	return list[at_][1]


func put_() -> int:                                  # how many letters stand already
	return tiles.filter(func(q: Array) -> bool: return q[1] >= 0).size()


func click(p: Vector2, _right: bool) -> void:
	if shown >= 0:
		return
	if level < 3:
		for i in picks.size():
			if _box(i, picks.size()).has_point(p):
				choose(i)
		return
	for i in tiles.size():
		if tiles[i][1] < 0 and _box(i, tiles.size()).has_point(p):
			take(i)
			return
	if Rect2(0, 250, wide, 120).has_point(p) and put_() > 0:              # (a click on the word: the last letter comes back)
		for q: Array in tiles:
			if q[1] == put_() - 1:
				q[1] = -1
				Sfx.near("tick")
				return


func _input(e: InputEvent) -> void:
	if not over and shown < 0 and e is InputEventKey and e.pressed and not e.echo and e.physical_keycode >= KEY_1 and e.physical_keycode <= KEY_8:
		var i: int = e.physical_keycode - KEY_1
		get_viewport().set_input_as_handled()
		if level < 3 and i < picks.size():
			choose(i)
		elif level == 3 and i < tiles.size() and tiles[i][1] < 0:
			take(i)


func choose(i: int) -> void:
	shown = i
	var good: bool = picks[i] == word().substr(list[at_][2], list[at_][3])
	right += int(good)
	Sfx.near("coin" if good else "thunk")
	_wait = 1.5 if good else 2.4


func take(i: int) -> void:
	tiles[i][1] = put_()
	Sfx.near("tick")
	if put_() == tiles.size():
		var l := tiles.duplicate()
		l.sort_custom(func(a: Array, b: Array) -> bool: return a[1] < b[1])
		if "".join(l.map(func(q: Array) -> String: return q[0])) == word():
			right += 1
			shown = 0
			_wait = 1.5
			Sfx.near("coin")
		else:
			var straw: bool = word() == "masło" and "".join(l.map(func(q: Array) -> String: return q[0])) == "słoma"
			for q: Array in tiles:
				q[1] = -1
			Sfx.near("thunk")
			task = ["Not a word yet. Say it slowly, and try once more!", "To jeszcze nie słowo. Powiedz je powoli i spróbuj znów!"] if not straw else ["Clever! That's a word, too: straw. But look at the picture!", "Sprytnie! Słoma to też słowo. Ale popatrz na obrazek!"]


func tip() -> void:
	if shown >= 0:
		return
	if level < 3:
		choose(picks.find(word().substr(list[at_][2], list[at_][3])))
	else:
		var n := put_()
		for i in tiles.size():
			if tiles[i][1] < 0 and tiles[i][0] == word()[n]:
				take(i)
				return
		for q: Array in tiles:
			q[1] = -1


func step(dt: float) -> void:
	if shown < 0:
		return
	_wait -= dt
	if _wait <= 0.0:
		at_ += 1
		if at_ < list.size():
			_ask()
			return
		var need := list.size() - 1
		if right >= need:
			win(["%d of %d!" % [right, list.size()], "%d z %d!" % [right, list.size()]], [["Ó and u sound the same. There's a trick: miód, miodu. If it turns into an o, it's written ó.", "Ó i u brzmią tak samo. Jest sposób: miód, bo miodu. Jeśli wymienia się na o, piszemy ó."], ["Ż and rz sound the same, too. Rz often turns into r: morze (sea), morski. The exceptions you have to remember!", "Ż i rz też brzmią tak samo. Rz często wymienia się na r: morze, bo morski. A wyjątki trzeba zapamiętać!"], ["The Polish alphabet has 32 letters: nine more than Latin had, and each of them is needed.", "Polski alfabet ma 32 litery. Dziewięć z nich ma ogonek, kreskę albo kropkę: ą, ć, ę, ł, ń, ó, ś, ź, ż."]][level - 1])
		else:
			lose(["%d of %d" % [right, list.size()], "%d z %d" % [right, list.size()]], ["Even grown-ups look these up. Once more!", "Nawet dorośli sprawdzają je w słowniku. Jeszcze raz!"])


func _box(i: int, n: int) -> Rect2:
	var w := 170.0 if level < 3 else minf(130.0, 860.0 / n - 10.0)
	return Rect2(wide * 0.5 - n * (w + 14) * 0.5 + i * (w + 14) + 7, 420, w, 120)


func paint(r: Rect2) -> void:
	var o := r.position
	draw_style_box(UI.style(Color("2c5a48"), 14, 0.0, Color("8a5a34"), 12), Rect2(o + Vector2(24, 20), Vector2(wide - 48, high - 40)))          # a blackboard
	if at_ >= list.size():
		return
	var w: Array = list[at_]
	var t: Texture2D = hud.pics.animal((w[0] as String).substr(2)) if (w[0] as String).begins_with("a:") else hud.pics.of(w[0])
	draw_circle(o + Vector2(wide * 0.5, 146), 98, Color("f7efdb"))
	if t:
		draw_texture_rect(t, Rect2(o + Vector2(wide * 0.5 - 88, 58), Vector2(176, 176)), false)
	label(o + Vector2(wide * 0.5 + 250, 150), "%d / %d" % [at_ + 1, list.size()], 28, Color("cfe6d8"), 160)
	label(o + Vector2(wide * 0.5 - 250, 150), w[5], 28, Color("cfe6d8"), 260)
	var s := ""
	if level < 3:
		s = word() if shown >= 0 else word().substr(0, w[2]) + "_".repeat(maxi(1, w[3])) + word().substr(w[2] + w[3])
	else:
		for i in tiles.size():
			var c := "_"
			for q: Array in tiles:
				if q[1] == i:
					c = q[0]
			s += c + " "
	label(o + Vector2(wide * 0.5, 310), s, 76, Color("f6f3e6") if shown < 0 else (Color("8fe08a") if level == 3 or picks[shown] == word().substr(w[2], w[3]) else Color("ffb0a0")), 860.0)
	var all: Array = picks if level < 3 else tiles
	for i in all.size():
		var b := _box(i, all.size())
		var gone: bool = level == 3 and tiles[i][1] >= 0
		if gone:
			continue
		draw_style_box(UI.style(UI.GOLD if shown != i or level == 3 else UI.SKY, 18, 0.0, Color.WHITE, 4), Rect2(o + b.position, b.size))
		label(o + b.get_center() + Vector2(0, -2), picks[i] if level < 3 else tiles[i][0], 58, UI.INK, b.size.x)
		label(o + b.position + Vector2(b.size.x * 0.5, 104), str(i + 1), 17, Color(UI.INK, 0.6), b.size.x)
