extends "res://scripts/puzzle.gd"
## In the restaurant (asked: "there's some nice restaurants too"; this one's made up). 1: how do you talk to the waitress politely? 2: order for everybody, whatever they like and don't, for the money you have. 3: the bill: is it right,
## and how do you pay it with a tip?

const TALK := [
	[["Good evening! A table for how many?", "Dobry wieczór! Stolik na ile osób?"], [["Good evening! For three, please.", "Dobry wieczór! Poproszę na trzy osoby."], ["Three!", "Trzy!"], ["What's it to you?", "A co to panią obchodzi?"]]],
	[["Here's the menu. What would you like to drink?", "Proszę, oto karta. Co podać do picia?"], [["Kompot, please.", "Poproszę kompot."], ["Bring me kompot, and quickly.", "Przynieś kompot, tylko szybko."], ["I want to drink.", "Chcę pić."]]],
	[["Have you chosen?", "Czy mogę już przyjąć zamówienie?"], [["Not yet. May we have another minute, please?", "Jeszcze nie. Czy możemy prosić o chwilę?"], ["Go away.", "Niech pani idzie."], ["Dunno.", "Nie wiem."]]],
	[["Dumplings with meat or with cabbage?", "Pierogi z mięsem czy z kapustą?"], [["With cabbage, please.", "Z kapustą, poproszę."], ["All the same to me.", "Wszystko mi jedno."], ["Cabbage. Now!", "Kapusta. Już!"]]],
	[["Is everything all right?", "Czy wszystko smakuje?"], [["Yes, thank you, it's delicious!", "Tak, dziękuję, pyszne!"], ["Mhm.", "Mhm."], ["I've eaten better.", "Jadło się lepsze."]]],
	[["Oh dear, I've brought you the wrong soup!", "Ojej, to nie ta zupa!"], [["No harm done, it can happen to anybody.", "Nic nie szkodzi, każdemu może się zdarzyć."], ["How can anyone be so silly?", "Jak można się tak pomylić?"], ["I won't pay for that!", "Nie zapłacę za to!"]]],
	[["Shall I bring anything else?", "Czy podać coś jeszcze?"], [["No, thank you. The bill, please.", "Nie, dziękuję. Poproszę o rachunek."], ["Bill!", "Rachunek!"], ["No.", "Nie."]]],
]
## [name, price, meat?, soup?, sweet?]
const MENU := [[["Tomato soup", "Zupa pomidorowa"], 9, false, "soup"], [["Sour rye soup with sausage", "Żurek z kiełbasą"], 12, true, "soup"], [["Dumplings with cabbage", "Pierogi z kapustą"], 16, false, "main"], [["Dumplings with meat", "Pierogi z mięsem"], 18, true, "main"], [["Silesian roulade", "Rolada śląska"], 27, true, "main"], [["Potato pancakes", "Placki ziemniaczane"], 15, false, "main"],
	[["Cheesecake", "Sernik"], 11, false, "sweet"], [["Apple cake", "Szarlotka"], 10, false, "sweet"], [["Kompot", "Kompot"], 5, false, "drink"]]
var round_ := 0
var right := 0
var said: Array = []
var ways: Array = []                      # the answers, mixed: [text, is it the polite one]
var picked := -1
var _told_t := 0.0
var order: Array = []                     # how many of each
var budget := 60
var wish := ["", ""]
var rule := 0
var bill: Array = []                      # [what, how many, price]
var said_sum := 0
var paid := 0


func fresh() -> void:
	id = "dorota"
	free_tips = true
	round_ = 0
	right = 0
	said = range(TALK.size())
	mix(said)
	_next()


func rounds() -> int:
	return [0, 5, 3, 3][level]


func _next() -> void:
	picked = -1
	match level:
		1:
			var q: Array = TALK[said[round_]]
			task = ["What do you answer? Choose the politest!", "Co odpowiesz? Wybierz najgrzeczniejszą odpowiedź!"]
			ways = [[q[1][0], true], [q[1][1], false], [q[1][2], false]]
			mix(ways)
			Sfx.read(Words.pick(q[0]))
		2:
			order = MENU.map(func(_q: Array) -> int: return 0)
			rule = round_
			budget = [45, 58, 70][round_]
			wish = [["Two soups and one main course.", "Dwie zupy i jedno danie główne."], ["Three main courses, and none with meat.", "Trzy dania główne, żadne z mięsem."], ["Two main courses, one of them the roulade, and two sweets.", "Dwa dania główne, w tym rolada, i dwa desery."]][round_]
			task = ["%s You have %d zł." % [wish[0], budget], "%s Masz %d zł." % [wish[1], budget]]
		3:
			bill.clear()
			var pick: Array = range(MENU.size())
			mix(pick)
			for i in 3:
				bill.append([MENU[pick[i]][0], rng.randi_range(1, 2), MENU[pick[i]][1]])
			paid = 0
			said_sum = total() if rng.randf() < 0.4 else total() + [10, -10, 3, 9][rng.randi() % 4]
			task = ["Is the bill right? Add it up!", "Czy rachunek się zgadza? Policz!"]


func total() -> int:
	return bill.reduce(func(s: int, q: Array) -> int: return s + int(q[1]) * int(q[2]), 0)


func ordered(f: Callable) -> int:
	var n := 0
	for i in MENU.size():
		if f.call(MENU[i]):
			n += order[i]
	return n


func cost() -> int:
	var s := 0
	for i in MENU.size():
		s += order[i] * int(MENU[i][1])
	return s


func order_ok() -> bool:
	var soup := ordered(func(q: Array) -> bool: return q[3] == "soup")
	var main := ordered(func(q: Array) -> bool: return q[3] == "main")
	var sweet := ordered(func(q: Array) -> bool: return q[3] == "sweet")
	if cost() > budget:
		return false
	match rule:
		0: return soup == 2 and main == 1
		1: return main == 3 and soup == 0 and ordered(func(q: Array) -> bool: return q[2]) == 0
	return main == 2 and order[4] >= 1 and sweet == 2


func answer(i: int) -> void:
	if picked >= 0:
		return
	var ok := false
	match level:
		1: ok = ways[i][1]
		2:
			ok = order_ok()
			if not ok:
				Sfx.near("thunk")
				task = ["That's %d zł, more than you have." % cost(), "To kosztuje %d zł, a masz mniej." % cost()] if cost() > budget else ["Not quite: %s" % wish[0], "Jeszcze nie: %s" % wish[1]]
				return
		3: ok = (i == 0) == (said_sum == total())
	picked = i
	right += int(ok)
	Sfx.near("coin" if ok else "thunk")
	_told_t = 1.6 if level < 3 else 2.6


func tip() -> void:
	match level:
		1: task = ["The magic word is \"please\".", "Magiczne słowo to „proszę”."]
		2: task = ["Start with the cheapest that fits the wish.", "Zacznij od najtańszych dań, które pasują do życzenia."]
		3: task = ["First multiply each line, then add up the three.", "Najpierw pomnóż każdą linijkę, potem dodaj wszystkie trzy."]


func _spot(i: int) -> Rect2:
	if level == 1:
		return Rect2(Vector2(150, 262 + i * 100), Vector2(wide - 300, 84))
	if level == 3:
		return Rect2(Vector2(wide * 0.5 - 250 + i * 260, 480), Vector2(240, 84))
	return Rect2(Vector2(wide * 0.5 - 120, high - 86), Vector2(240, 66))


func _more(i: int, by: int) -> Vector2:
	return Vector2(wide - 210 + (110 if by > 0 else 0), 62 + i * 49)


func click(p: Vector2, _right: bool) -> void:
	if level == 2:
		for i in MENU.size():
			for by: int in [1, -1]:
				if _more(i, by).distance_to(p) < 22.0 and picked < 0:
					order[i] = clampi(order[i] + by, 0, 5)
					Sfx.near("tick")
					return
	for i in [0, 3, 1, 2][level]:
		if _spot(i).has_point(p):
			answer(i)


func step(dt: float) -> void:
	if picked >= 0:
		_told_t -= dt
		if _told_t <= 0.0:
			round_ += 1
			if round_ < rounds():
				_next()
			elif right >= rounds() - 1:
				win(["Enjoy your meal!", "Smacznego!"], [["", ""], ["Before eating, Poles wish one another \"Smacznego!\" You answer: \"Dziękuję, nawzajem!\"", "Przed jedzeniem mówimy „Smacznego!”, a odpowiadamy: „Dziękuję, nawzajem!”."], ["A Polish dinner often has two courses: first a soup, then the main dish. That's why people ask about \"the second\".", "Polski obiad ma zwykle dwa dania: najpierw zupę, potem drugie. A na koniec kompot!"], ["If you were happy, you leave about a tenth of the bill as a tip.", "Gdy wszystko smakowało, zostawia się napiwek: mniej więcej jedną dziesiątą rachunku."]][level])
			else:
				lose(["%d of %d" % [right, rounds()], "%d z %d" % [right, rounds()]], ["You need %d. Take your time: nobody's in a hurry here." % (rounds() - 1), "Potrzeba %d. Spokojnie, tu nikt się nie spieszy." % (rounds() - 1)])


func paint(r: Rect2) -> void:
	var a := r.position
	draw_style_box(UI.style(Color("7a2a24"), 14, 0.0), Rect2(a + Vector2(12, 12), Vector2(wide - 24, high - 24)))
	draw_style_box(UI.style(Color("fbf4e2"), 10, 0.0, UI.GOLD, 3), Rect2(a + Vector2(30, 30), Vector2(wide - 60, high - 60)))
	match level:
		1:
			var c := a + Vector2(140, 140)                                # the waitress
			draw_circle(c, 52, Color("e8b894"))
			draw_arc(c + Vector2(0, -6), 54, PI, TAU, 30, Color("5a3a20"), 20.0, true)
			for s: float in [-1.0, 1.0]:
				draw_circle(c + Vector2(s * 18, -2), 5, UI.INK)
			draw_arc(c + Vector2(0, 8), 20, 0.3, PI - 0.3, 14, UI.RED, 4.0, true)
			draw_style_box(UI.style(Color.WHITE, 22, 0.0, UI.SKY, 4), Rect2(a + Vector2(230, 84), Vector2(wide - 300, 116)))
			label(a + Vector2(230 + (wide - 300) * 0.5, 142), Words.pick(TALK[said[round_]][0]), 28, UI.INK, wide - 330)
			for i in 3:
				var q := _spot(i)
				q.position += a
				var col := UI.SKY
				if picked >= 0:
					col = UI.GREEN if ways[i][1] else (UI.RED if i == picked else Color(0.6, 0.62, 0.66))
				draw_style_box(UI.style(col, 18, 0.0), q)
				label(q.get_center(), Words.pick(ways[i][0]), 26, Color.WHITE, q.size.x - 30)
		2:
			for i in MENU.size():
				var y := a.y + 62 + i * 49
				var q: Array = MENU[i]
				draw_string(font(), Vector2(a.x + 60, y + 9), Words.pick(q[0]), HORIZONTAL_ALIGNMENT_LEFT, 420, 25, UI.INK)
				draw_string(font(), Vector2(a.x + 490, y + 9), Words.two("meat", "mięso") if q[2] else "", HORIZONTAL_ALIGNMENT_LEFT, 90, 18, Color("a8462c"))
				draw_string(font(), Vector2(a.x + 600, y + 9), "%d zł" % q[1], HORIZONTAL_ALIGNMENT_LEFT, 90, 25, UI.RED)
				for by: int in [1, -1]:
					var c := a + _more(i, by)
					draw_circle(c, 19, UI.GREEN if by > 0 else UI.RED)
					label(c, "+" if by > 0 else "–", 26, Color.WHITE, 40)
				label(a + (_more(i, 1) + _more(i, -1)) * 0.5, str(order[i]), 28, UI.INK, 60)
			label(a + Vector2(wide * 0.5, 492), Words.two("%s You have %d zł." % [wish[0], budget], "%s Masz %d zł." % [wish[1], budget]), 21, UI.SKY, wide - 100)          # (always there, whatever she says at the top)
			label(a + Vector2(160, high - 54), Words.two("Together: %d zł" % cost(), "Razem: %d zł" % cost()), 27, UI.GREEN if cost() <= budget else UI.RED, 260)
			var q := _spot(0)
			q.position += a
			draw_style_box(UI.style(UI.GREEN, 18, 0.0), q)
			label(q.get_center(), Words.two("Order!", "Zamawiam!"), 28, Color.WHITE, 240)
		3:
			var f := Rect2(a + Vector2(wide * 0.5 - 250, 50), Vector2(500, 400))
			draw_style_box(UI.style(Color.WHITE, 6, 0.0, Color(0.7, 0.7, 0.7), 2), f)
			label(Vector2(f.get_center().x, f.position.y + 34), Words.two("THE BILL", "RACHUNEK"), 28, UI.INK, 400)
			for i in bill.size():
				var q: Array = bill[i]
				var y := f.position.y + 96 + i * 62
				draw_string(font(), Vector2(f.position.x + 26, y), "%d × %s" % [q[1], Words.pick(q[0])], HORIZONTAL_ALIGNMENT_LEFT, 350, 23, UI.INK)
				draw_string(font(), Vector2(f.end.x - 130, y), Words.two("%d zł each" % q[2], "po %d zł" % q[2]), HORIZONTAL_ALIGNMENT_LEFT, 120, 21, UI.SKY)
			draw_line(Vector2(f.position.x + 20, f.position.y + 276), Vector2(f.end.x - 20, f.position.y + 276), UI.INK, 2.0)
			label(Vector2(f.get_center().x, f.position.y + 320), Words.two("Together: %d zł" % said_sum, "Razem: %d zł" % said_sum), 36, UI.RED, 400)
			if picked >= 0:
				label(Vector2(f.get_center().x, f.position.y + 366), Words.two("Really: %d zł" % total(), "Naprawdę: %d zł" % total()), 26, UI.GREEN, 400)
			for i in 2:
				var q := _spot(i)
				q.position += a
				var good: bool = (i == 0) == (said_sum == total())
				var col := UI.SKY if picked < 0 else (UI.GREEN if good else (UI.RED if i == picked else Color(0.6, 0.62, 0.66)))
				draw_style_box(UI.style(col, 18, 0.0), q)
				label(q.get_center(), [Words.two("It's right", "Zgadza się"), Words.two("There's a mistake", "Jest błąd")][i], 27, Color.WHITE, 230)
	label(a + Vector2(wide - 110, 48 if level != 2 else high - 54), "✓ %d   %d / %d" % [right, mini(round_ + 1, rounds()), rounds()], 20, UI.GREEN, 170)
