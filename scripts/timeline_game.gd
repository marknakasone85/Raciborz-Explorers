extends "res://scripts/puzzle.gd"
## The story of Poland in the right order: click what came first, then what came next. Level 1: five things, 2: six, 3: seven. A wrong one goes back and costs a heart; there are four.
const EVENTS := [[966, ["Prince Mieszko is baptised: Poland begins", "Chrzest księcia Mieszka: początek Polski"], 1], [1108, ["Racibórz is written about for the first time", "Pierwsza wzmianka o Raciborzu"], 3], [1364, ["King Kazimierz founds the university in Kraków", "Król Kazimierz zakłada uniwersytet w Krakowie"], 2],
	[1410, ["The battle of Grunwald, against the Teutonic Knights", "Bitwa pod Grunwaldem z Krzyżakami"], 1], [1543, ["Copernicus: the Earth goes round the Sun", "Kopernik: Ziemia krąży wokół Słońca"], 1], [1683, ["King Sobieski and the winged hussars at Vienna", "Król Sobieski i husaria pod Wiedniem"], 2],
	[1791, ["The Constitution of 3 May", "Konstytucja 3 maja"], 1], [1795, ["Poland vanishes from the map for 123 years", "Polska znika z mapy na 123 lata"], 3], [1903, ["Maria Skłodowska-Curie's first Nobel Prize", "Pierwszy Nobel Marii Skłodowskiej-Curie"], 2], [1918, ["Poland is free again", "Polska znów jest wolna"], 1],
	[1978, ["A Pole becomes Pope: John Paul II", "Polak zostaje papieżem: Jan Paweł II"], 2], [1989, ["The first partly free elections: the end of communism", "Pierwsze częściowo wolne wybory: koniec komunizmu"], 1], [2004, ["Poland joins the European Union", "Polska wchodzi do Unii Europejskiej"], 2]]
var cards: Array = []                      # those still to be placed
var line: Array = []
var hearts := 4
var _bad := -1
var _bad_t := 0.0


func fresh() -> void:
	id = "feast:timeline"
	var n: int = [0, 5, 6, 7][level]
	cards = mix(EVENTS.duplicate()).slice(0, n)
	if level == 2 and not cards.any(func(e: Array) -> bool: return e[0] == 1918):          # (it's what the day's about)
		cards[0] = EVENTS[9]
	line.clear()
	hearts = 4
	task = ["What came first? Click it, then the next, up to today.", "Co było najpierw? Kliknij, a potem następne, aż do dziś."]


func first() -> int:
	var b := 0
	for i in cards.size():
		if cards[i][0] < cards[b][0]:
			b = i
	return b


func _spot(i: int) -> Rect2:
	return Rect2(Vector2(500, 34 + i * 78), Vector2(450, 70))


func click(p: Vector2, _right: bool) -> void:
	for i in cards.size():
		if _spot(i).has_point(p):
			pick(i)
			return


func pick(i: int) -> void:
	if i == first():
		line.append(cards[i])
		cards.remove_at(i)
		Sfx.near("coin")
		if cards.is_empty():
			win(["That's how it was!", "Tak właśnie było!"], ["In Racibórz the years ran differently: it was Polish, then Czech, Austrian, Prussian and German, and came back to Poland in 1945. Its first mention is from 1108.", "Racibórz miał własną drogę: był polski, potem czeski, austriacki, pruski i niemiecki, a do Polski wrócił w 1945 roku. Pierwszy raz wspomniano o nim w 1108 roku."])
	else:
		hearts -= 1
		_bad = i
		_bad_t = 0.7
		Sfx.near("thunk")
		if hearts <= 0:
			lose(["The years have got mixed up", "Lata się pomieszały"], ["Try again: knights come before kings with wigs, and trains before the Pope.", "Spróbuj jeszcze raz: rycerze są przed królami w perukach, a pociągi przed papieżem."])


func tip() -> void:
	task = ["This one comes next: %s." % cards[first()][1][0], "Teraz pora na to: %s." % cards[first()][1][1]]


func step(dt: float) -> void:
	_bad_t = maxf(0.0, _bad_t - dt)


func paint(r: Rect2) -> void:
	var o := r.position
	draw_rect(Rect2(o + Vector2(12, 12), Vector2(wide - 24, high - 24)), Color("efe3c8"))
	draw_line(o + Vector2(70, 40), o + Vector2(70, high - 40), UI.RED, 8.0)
	for i in line.size():
		var y := 60 + i * 76
		draw_circle(o + Vector2(70, y), 15, UI.RED)
		draw_circle(o + Vector2(70, y), 8, Color.WHITE)
		label(o + Vector2(134, y), str(line[i][0]), 28, UI.RED, 90)
		draw_multiline_string(font(), o + Vector2(186, y - 5), Words.pick(line[i][1]), HORIZONTAL_ALIGNMENT_LEFT, 290, 18, 2, UI.INK)
	for i in cards.size():
		var q := _spot(i)
		q.position += o + Vector2(8.0 * sin(_bad_t * 50.0) if i == _bad else 0.0, 0)
		draw_style_box(UI.style(UI.SKY if i != _bad or _bad_t <= 0.0 else UI.RED, 16, 0.0), q)
		draw_multiline_string(font(), q.position + Vector2(18, 30 if Words.pick(cards[i][1]).length() > 40 else 43), Words.pick(cards[i][1]), HORIZONTAL_ALIGNMENT_LEFT, 420, 21, 2, Color.WHITE)
	label(o + Vector2(wide - 100, high - 34), "♥".repeat(hearts), 32, UI.RED, 180)
