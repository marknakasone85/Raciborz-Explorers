extends "res://scripts/puzzle.gd"
## Pan Wincenty's wooden clock (castle.gd, Tworków): he says a time, you put the hands there: the buttons, the arrow keys, or a click on the dial for the big hand. 1: full hours and quarters. 2: half past, which in Polish is "half to the next one" (wpół do czwartej = 3:30), and quarters. 3: every five minutes, "za pięć wpół do ósmej" and all.

const NOM := ["pierwsza", "druga", "trzecia", "czwarta", "piąta", "szósta", "siódma", "ósma", "dziewiąta", "dziesiąta", "jedenasta", "dwunasta"]
const LOC := ["pierwszej", "drugiej", "trzeciej", "czwartej", "piątej", "szóstej", "siódmej", "ósmej", "dziewiątej", "dziesiątej", "jedenastej", "dwunastej"]
const EN := ["one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten", "eleven", "twelve"]
const MINS := [[], [0, 15, 45], [30, 30, 15, 45, 0], [5, 10, 20, 25, 35, 40, 50, 55]]
const NEED := 5
const LIVES := 3
var hour := 12
var minute := 0
var goal := [3, 0]
var right := 0
var lives := LIVES
var _msg: Array = ["", ""]
var _msg_t := 0.0
var _next_t := -1.0
var _shown := [12.0, 0.0]
var _used: Array = []


func _init() -> void:
	id = "wincenty"


static func says(h: int, m: int) -> Array:
	var a := h - 1
	var b := h % 12
	match m:
		0: return ["%s o'clock" % EN[a], NOM[a]]
		5, 10, 20: return ["%s past %s" % [{5: "five", 10: "ten", 20: "twenty"}[m], EN[a]], "%s po %s" % [{5: "pięć", 10: "dziesięć", 20: "dwadzieścia"}[m], LOC[a]]]
		15: return ["a quarter past %s" % EN[a], "kwadrans po %s" % LOC[a]]
		25: return ["twenty-five past %s" % EN[a], "za pięć wpół do %s" % LOC[b]]
		30: return ["half past %s" % EN[a], "wpół do %s" % LOC[b]]
		35: return ["twenty-five to %s" % EN[b], "pięć po wpół do %s" % LOC[b]]
		45: return ["a quarter to %s" % EN[b], "za kwadrans %s" % NOM[b]]
	return ["%s to %s" % [{40: "twenty", 50: "ten", 55: "five"}[m], EN[b]], "za %s %s" % [{40: "dwadzieścia", 50: "dziesięć", 55: "pięć"}[m], NOM[b]]]


func fresh() -> void:
	right = 0
	lives = LIVES
	_used.clear()
	_next_t = -1.0
	_msg_t = 0.0
	_ask()


func _ask() -> void:
	while true:
		goal = [1 + rng.randi() % 12, MINS[level][rng.randi() % MINS[level].size()]]
		if not goal in _used and goal != [hour, minute]:
			break
	_used.append(goal)
	var s := says(goal[0], goal[1])
	task = ["Set the clock to: %s!" % s[0], "Nastaw zegar: %s!" % s[1]]


func add(m: int) -> void:
	if over or _next_t >= 0.0:
		return
	var n := posmod((hour % 12) * 60 + minute + m, 720)
	hour = 12 if n / 60 == 0 else n / 60
	minute = n % 60
	Sfx.near("tick")


func check() -> void:
	if over or _next_t >= 0.0:
		return
	if hour == goal[0] and minute == goal[1]:
		right += 1
		_next_t = 1.5
		_say(["Bong! That's right.", "Bim-bam! Zgadza się."])
		Sfx.near("bell", -14.0)
		return
	lives -= 1
	Sfx.near("hit", -10.0)
	if lives <= 0:
		lose(["The clock's got muddled!", "Zegar się pogubił!"], ["It was: %s. The short red hand shows the hour, the long blue one the minutes. From one number to the next it's five minutes." % says(goal[0], goal[1])[0], "Miało być: %s. Krótka czerwona wskazówka pokazuje godzinę, a długa niebieska minuty. Od liczby do liczby jest pięć minut." % says(goal[0], goal[1])[1]])
		return
	if minute == goal[1]:
		_say(["The big hand's right. And the small one?", "Duża wskazówka stoi dobrze. A mała?"])
	elif goal[1] == 30 and hour == goal[0] % 12 + 1 and minute == 30:
		_say(["\"Wpół do\" means: half of the way TO that hour.", "„Wpół do czwartej” to dopiero pół drogi DO czwartej."])
	else:
		_say(["Not yet. Look where the big hand is.", "Jeszcze nie. Popatrz, gdzie stoi duża wskazówka."])


func _say(l: Array) -> void:
	_msg = l
	_msg_t = 3.6


func tip() -> void:
	if goal[1] != minute:
		var n := posmod(int(goal[1]) - minute, 60)
		add(n if n <= 30 else n - 60)
		_say(["Now the big hand's right. And the hour?", "Teraz duża wskazówka stoi dobrze. A godzina?"])
	else:
		_say(["The small hand: between %s and %s." % [EN[goal[0] - 1], EN[goal[0] % 12]] if goal[1] > 0 else "The small hand goes right on the %s." % EN[goal[0] - 1], "Mała wskazówka: między %d a %d." % [goal[0], goal[0] % 12 + 1] if goal[1] > 0 else "Mała wskazówka: dokładnie na %d." % goal[0]])


func step(dt: float) -> void:
	_msg_t -= dt
	var h := fposmod(hour + minute / 60.0, 12.0)
	_shown[0] = fposmod(_shown[0] + wrapf(h - _shown[0], -6.0, 6.0) * minf(1.0, dt * 9.0), 12.0)
	_shown[1] = fposmod(_shown[1] + wrapf(minute - _shown[1], -30.0, 30.0) * minf(1.0, dt * 9.0), 60.0)
	if _next_t >= 0.0:
		_next_t -= dt
		if _next_t < 0.0:
			_next_t = -1.0
			if right >= NEED:
				win(["The clock's going!", "Zegar chodzi!"], [["In 1876 the watchmaker Weiss from Głogówek put a clock into the castle's tower. It had four faces, so that the whole village could see what time it was.", "W 1876 roku zegarmistrz Weiss z Głogówka założył na zamkowej wieży zegar. Miał cztery tarcze, żeby cała wieś widziała, która godzina."], ["In Polish you look ahead: at 3:30 it's already \"half to four\", wpół do czwartej!", "Po polsku patrzymy naprzód: o 3:30 jest już „wpół do czwartej”!"],
					["Now you can even say \"five to half to eight\". That's 7:25, and it's the best tongue-twister a clock can do!", "Umiesz nawet powiedzieć „za pięć wpół do ósmej”! To 7:25 i najlepszy łamaniec językowy, jaki potrafi zegar!"]][level - 1])
			else:
				_ask()
				Sfx.read(Words.pick(task))


func _input(e: InputEvent) -> void:
	if over or not (e is InputEventKey) or not e.pressed:
		return
	var k: int = e.physical_keycode
	var by: int = {KEY_LEFT: -5, KEY_A: -5, KEY_RIGHT: 5, KEY_D: 5, KEY_UP: 60, KEY_W: 60, KEY_DOWN: -60, KEY_S: -60}.get(k, 0)
	if by != 0:
		get_viewport().set_input_as_handled()
		add(by)
	elif k in [KEY_SPACE, KEY_ENTER] and not e.echo:
		get_viewport().set_input_as_handled()
		check()


const MID := Vector2(300, 300)
const R := 258.0
## The buttons: where, what they do, what's on them
func keys() -> Array:
	return [[Rect2(600, 60, 160, 84), 60, ["Hour +", "Godzina +"]], [Rect2(780, 60, 160, 84), -60, ["Hour −", "Godzina −"]], [Rect2(600, 164, 160, 84), 5, ["5 min +", "5 min +"]], [Rect2(780, 164, 160, 84), -5, ["5 min −", "5 min −"]], [Rect2(600, 276, 340, 100), 0, ["That's it!", "Gotowe!"]]]


func click(p: Vector2, _right: bool) -> void:
	for q: Array in keys():
		if (q[0] as Rect2).has_point(p):
			if q[1] == 0:
				check()
			else:
				add(q[1])
			return
	if p.distance_to(MID) < R:                                                   # the big hand goes there, the shorter way round
		var m := posmod(roundi(fposmod((p - MID).angle() + PI * 0.5, TAU) / TAU * 12.0), 12) * 5
		var d := posmod(m - minute, 60)
		if d != 0:
			add(d if d <= 30 else d - 60)


func paint(b: Rect2) -> void:
	var o := b.position + MID
	draw_circle(o + Vector2(4, 7), R + 26.0, Color(0, 0, 0, 0.25))
	draw_circle(o, R + 26.0, Color("6a4326"))
	draw_circle(o, R + 14.0, Color("8a5c36"))
	draw_circle(o, R, Color("f6eed8"))
	for i in 60:
		var d := Vector2.from_angle(TAU * i / 60.0 - PI * 0.5)
		draw_line(o + d * (R - (20.0 if i % 5 == 0 else 9.0)), o + d * (R - 3.0), UI.INK, 5.0 if i % 5 == 0 else 2.0, true)
	for i in 12:
		var d := Vector2.from_angle(TAU * (i + 1) / 12.0 - PI * 0.5)
		label(o + d * (R - 48.0), str(i + 1), 40, UI.INK, 80.0)
		if level == 1 and (i + 1) % 3 == 0:                                      # (what the quarters are, to begin with)
			label(o + d * (R - 92.0), ["15", "30", "45", "0"][(i + 1) / 3 - 1], 19, UI.SKY, 60.0)
	var h := Vector2.from_angle(_shown[0] / 12.0 * TAU - PI * 0.5)
	var m := Vector2.from_angle(_shown[1] / 60.0 * TAU - PI * 0.5)
	_hand(o, h, R * 0.52, 15.0, UI.RED)
	_hand(o, m, R * 0.80, 9.0, Color("24407a"))
	draw_circle(o, 16.0, UI.GOLD)
	draw_circle(o, 7.0, UI.INK)
	var mouse := get_local_mouse_position() - b.position
	for q: Array in keys():
		var r: Rect2 = q[0]
		var col: Color = UI.GREEN if q[1] == 0 else (UI.RED if absi(q[1]) == 60 else Color("24407a"))
		draw_style_box(UI.style(col.lightened(0.12) if r.has_point(mouse) else col, 16, 0.0, Color.WHITE, 3), Rect2(b.position + r.position, r.size))
		label(b.position + r.get_center(), Words.pick(q[2]), 34 if q[1] == 0 else 27, Color.WHITE, r.size.x)
	for i in NEED:
		draw_circle(b.position + Vector2(618 + i * 39, 424), 14.0, UI.GOLD if i < right else Color(0.4, 0.35, 0.3, 0.25))
	for i in LIVES:
		draw_circle(b.position + Vector2(928 - i * 31, 424), 11.0, UI.RED if i < lives else Color(0.4, 0.35, 0.3, 0.25))
	if _msg_t > 0.0:
		var f := font()
		var s := Words.pick(_msg)
		draw_style_box(UI.style(UI.PAPER, 16, 0.0, UI.GREEN if _next_t >= 0.0 else UI.RED, 4), Rect2(b.position + Vector2(600, 460), Vector2(340, 116)))
		draw_multiline_string(f, b.position + Vector2(618, 494), s, HORIZONTAL_ALIGNMENT_LEFT, 306, 24, 3, UI.INK)


func _hand(o: Vector2, d: Vector2, l: float, w: float, col: Color) -> void:
	var s := d.orthogonal()
	draw_colored_polygon(PackedVector2Array([o - d * 28.0 + s * w * 0.6, o + d * l * 0.75 + s * w, o + d * l, o + d * l * 0.75 - s * w, o - d * 28.0 - s * w * 0.6]), col)
