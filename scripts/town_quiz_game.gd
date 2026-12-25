extends "res://scripts/puzzle.gd"
## Quiz night in the Strzecha (asked): five questions about the town (what the signs with the star say), Poland, food and animals. Three answers at first, then four, then four and a clock. Four right is a win. 1 to 4, or a click.
const Data := preload("res://scripts/data/stars.gd")
var list: Array = []
var at_ := 0
var right := 0
var order: Array = []
var shown := -1                            # which answer you've given; then it says what was right
var clock := 0.0
var _wait := 0.0


func fresh() -> void:
	id = "teofil"
	var all: Array = []
	for k: String in Data.LIST:
		all.append([Data.LIST[k][1], Data.LIST[k][2], k])
	var more: Array = mix(Data.MORE.map(func(q: Array) -> Array: return [q[0], q[1], ""]))
	var known: Array = town.stars.stamps() if town and town.stars else []
	all = mix(all)
	all.sort_custom(func(a: Array, b: Array) -> bool: return int(a[2] in known) > int(b[2] in known))          # (at first what you've read; later anything)
	list = (all.slice(0, 3) + more.slice(0, 2)) if level == 1 else (mix(all).slice(0, 4) + more.slice(0, 1) if level == 3 else all.slice(0, 2) + mix(all.slice(2)).slice(0, 2) + more.slice(0, 1))
	list = mix(list)
	at_ = 0
	right = 0
	_ask()


func _ask() -> void:
	shown = -1
	clock = 20.0
	var n := 3 if level == 1 else 4
	order = mix(range(n))
	task = list[at_][0]
	Sfx.read(Words.pick(task))


func tip() -> void:                               # two wrong ones less
	if shown < 0 and order.size() > 2:
		var wrong: Array = order.filter(func(i: int) -> bool: return i != 0)
		order.erase(wrong[0])


func _box(i: int) -> Rect2:
	return Rect2(120, 110 + i * 112, wide - 240, 96)


func click(p: Vector2, _right: bool) -> void:
	for i in order.size():
		if _box(i).has_point(p):
			answer(i)


func _input(e: InputEvent) -> void:
	if not over and e is InputEventKey and e.pressed and not e.echo and e.physical_keycode >= KEY_1 and e.physical_keycode <= KEY_4:
		get_viewport().set_input_as_handled()
		answer(e.physical_keycode - KEY_1)


func answer(i: int) -> void:
	if shown >= 0 or i >= order.size():
		return
	shown = i
	_wait = 1.6
	if i >= 0 and order[i] == 0:
		right += 1
		Sfx.near("coin")
	else:
		Sfx.near("thunk")
		_wait = 2.6


func step(dt: float) -> void:
	if shown == -1:
		if level == 3:
			clock -= dt
			if clock <= 0.0:
				shown = 9
				_wait = 2.6
				Sfx.near("thunk")
		return
	_wait -= dt
	if _wait <= 0.0:
		at_ += 1
		if at_ < list.size():
			_ask()
		elif right >= 4:
			win(["%d of 5: the hall claps!" % right, "%d z 5: sala bije brawo!" % right], ["The signs with the golden star know all the answers. J opens your Racibórz book.", "Tablice ze złotą gwiazdą znają wszystkie odpowiedzi. Klawisz J otwiera książkę o Raciborzu."])
		else:
			lose(["%d of 5" % right, "%d z 5" % right], ["Four would do. Look for the signs with the golden star: it's all written there!", "Wystarczą cztery. Szukaj tablic ze złotą gwiazdą: tam jest wszystko napisane!"])


func paint(r: Rect2) -> void:
	var o := r.position
	for i in 12:                                                       # red curtains
		draw_rect(Rect2(o + Vector2(10 + i * 80, 10), Vector2(80, high - 20)), Color("8e1f2b").darkened(0.10 * float(i % 2)))
	for i in 5:
		draw_circle(o + Vector2(wide * 0.5 - 120 + i * 60, 52), 18, UI.GREEN if i < right else (Color("f3e6c4") if i >= at_ + int(shown >= 0) else UI.RED))
	if level == 3 and shown < 0:
		draw_arc(o + Vector2(wide - 70, 54), 26, -PI * 0.5, -PI * 0.5 + TAU * clock / 20.0, 30, UI.GOLD, 9.0, true)
	for i in order.size():
		var b := _box(i)
		var c := UI.SKY
		if shown >= 0:
			c = UI.GREEN if order[i] == 0 else (UI.RED if i == shown else Color("6c7480"))
		draw_style_box(UI.style(c, 20, 0.0, Color.WHITE, 4), Rect2(o + b.position, b.size))
		var a: Array = list[at_][1][order[i]] if at_ < list.size() else ["", ""]
		label(o + b.position + Vector2(44, 48), str(i + 1), 34, UI.GOLD, 60)
		label(o + b.get_center() + Vector2(20, 0), Words.pick(a), 27 if Words.pick(a).length() < 44 else 21, Color.WHITE, b.size.x - 120)
