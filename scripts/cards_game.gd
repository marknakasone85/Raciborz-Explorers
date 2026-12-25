extends "res://scripts/puzzle.gd"
## Makao (asked: "maybe play card games at your house"), the card game nearly everybody in Poland knows. Put a card on the pile that has the same colour (suit) or the same value. 1: only that. 2: twos and threes make the next one take cards, a four
## makes them miss a turn. 3: with a jack you ask for a value, with an ace you change the suit. With one card left you have to call "Makao!" in time, or you take two.

const SUITS := ["♠", "♥", "♦", "♣"]
const SUIT_NAMES := [["spades", "pik"], ["hearts", "kier"], ["diamonds", "karo"], ["clubs", "trefl"]]
const VALUES := ["2", "3", "4", "5", "6", "7", "8", "9", "10", "J", "Q", "K", "A"]
var pack: Array = []
var pile: Array = []
var hands: Array = []                     # 0 you, 1 and 2 the guests; a card: [suit, value]
var names: Array = []
var turn := 0
var wait_t := 0.0
var take := 0                             # so many cards somebody has to take
var skip := 0
var suit_now := -1                        # asked for with an ace
var value_now := -1                       # with a jack
var asking := ""                          # "suit" or "value": you're choosing
var called := false                       # you've called Makao
var call_t := 0.0
var line := ["", ""]
var winner := -1
var drew := false                         # you've just taken one that fits: play it, or leave it


func fresh() -> void:
	id = ""
	task = [["", ""], ["Put down a card with the same suit or the same value.", "Połóż kartę w tym samym kolorze albo o tej samej wartości."], ["2 and 3: the next one takes cards, or adds one that fits. 4: misses a turn.", "2 i 3: następny bierze karty albo dokłada pasującą 2 lub 3. 4: traci kolejkę."], ["J: ask for a value. A: change the suit. 2, 3 and 4 as before.", "J: żądasz wartości. A: zmieniasz kolor. 2, 3 i 4 jak zwykle."]][level]
	names = [["You", "Ty"]]
	for who: String in town.party.guests().slice(0, 2):
		names.append([town.life.People.LIST[who]["name"], town.life.People.LIST[who]["name"]])
	while names.size() < 3:
		names.append([["Ola", "Ola"], ["Kuba", "Kuba"]][names.size() - 1])
	pack.clear()
	for s in 4:
		for v in 13:
			pack.append([s, v])
	for i in range(pack.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var c: Array = pack[i]
		pack[i] = pack[j]
		pack[j] = c
	hands = [[], [], []]
	for k in 5:
		for h: Array in hands:
			h.append(pack.pop_back())
	pile = [pack.pop_back()]
	while _special(pile[-1]):
		pack.push_front(pile.pop_back())
		pile.append(pack.pop_back())
	turn = 0
	take = 0
	skip = 0
	suit_now = -1
	value_now = -1
	asking = ""
	called = false
	winner = -1
	line = ["You begin!", "Zaczynasz!"]


func _special(c: Array) -> bool:
	return c[1] in [0, 1, 2, 9, 12]


func fits(c: Array) -> bool:
	var top: Array = pile[-1]
	if take > 0:                                                    # only another two or three helps
		return c[1] in [0, 1] and (c[1] == top[1] or c[0] == top[0])
	if skip > 0:
		return c[1] == 2
	if value_now >= 0:
		return c[1] == value_now or c[1] == 9
	if suit_now >= 0:
		return c[0] == suit_now or c[1] == 12
	return c[0] == top[0] or c[1] == top[1]


func _draw_cards(who: int, n: int) -> void:
	for k in n:
		if pack.is_empty():
			var top: Array = pile.pop_back()
			pack = pile
			pack.shuffle()
			pile = [top]
		if not pack.is_empty():
			hands[who].append(pack.pop_back())
	Sfx.near("step_grass", -8.0)


func _lay(who: int, c: Array) -> void:
	hands[who].erase(c)
	pile.append(c)
	suit_now = -1
	if value_now >= 0 and c[1] != 9 and who == _asker:
		value_now = -1
	Sfx.near("tick")
	if level > 1:
		if c[1] == 0:
			take += 2
		elif c[1] == 1:
			take += 3
		elif c[1] == 2:
			skip += 1
	if level > 2 and c[1] in [9, 12]:
		if who == 0:
			asking = "value" if c[1] == 9 else "suit"
			_asker = 0
			return
		var h: Array = hands[who]
		if c[1] == 12:
			suit_now = h[0][0] if not h.is_empty() else c[0]
			line = ["%s asks for %s" % [names[who][0], SUIT_NAMES[suit_now][0]], "%s żąda: %s" % [names[who][1], SUIT_NAMES[suit_now][1]]]
		else:
			var plain := h.filter(func(q: Array) -> bool: return q[1] >= 3 and q[1] <= 8)          # (5 to 10, as for you)
			value_now = plain[0][1] if not plain.is_empty() else -1
			_asker = who
			if value_now >= 0:
				line = ["%s asks for a %s" % [names[who][0], VALUES[value_now]], "%s żąda: %s" % [names[who][1], VALUES[value_now]]]
	_passed(who)


var _asker := 0
func _passed(who: int) -> void:
	if hands[who].is_empty():
		winner = who
		wait_t = 1.0
		return
	drew = false
	if who == 0:
		called = false
		call_t = 2.6 if hands[0].size() == 1 else 0.0
	turn = (who + 1) % 3
	if value_now >= 0 and turn == _asker:                            # (round once: the wish is over)
		value_now = -1
	wait_t = 1.0


## You play a card of yours
func play(i: int) -> void:
	if turn != 0 or asking != "" or winner >= 0 or wait_t > 0.0 or i < 0 or i >= hands[0].size():
		return
	if not fits(hands[0][i]):
		Sfx.near("thunk", -6.0)
		line = ["That one doesn't fit.", "Ta karta nie pasuje."]
		return
	line = ["", ""]
	_lay(0, hands[0][i])


## You take a card (or as many as you have to)
func draw_one() -> void:
	if turn != 0 or asking != "" or winner >= 0 or wait_t > 0.0:
		return
	if skip > 0:
		line = ["You miss a turn.", "Tracisz kolejkę."]
		skip = 0
	else:
		var one := take == 0
		if not drew:
			_draw_cards(0, maxi(1, take))
		take = 0
		if one and not drew and not hands[0].is_empty() and fits(hands[0][-1]):
			drew = true
			line = ["It fits! Play it, or click the pack again.", "Pasuje! Zagraj ją albo kliknij talię jeszcze raz."]
			return
	_passed(0)
	call_t = 0.0


func choose(k: int) -> void:
	if asking == "suit":
		suit_now = clampi(k, 0, 3)
	elif asking == "value":
		value_now = 3 + clampi(k, 0, 5)
	asking = ""
	_passed(0)


func makao() -> void:
	if call_t > 0.0 and not called:
		called = true
		line = ["Makao!", "Makao!"]
		Sfx.near("bikebell", -8.0)


func _other(who: int) -> void:
	var can := (hands[who] as Array).filter(fits)
	if can.is_empty():
		if skip > 0:
			line = ["%s misses a turn" % names[who][0], "%s traci kolejkę" % names[who][1]]
			skip = 0
		else:
			var n := maxi(1, take)
			line = ["%s takes: %d" % [names[who][0], n], "%s bierze: %d" % [names[who][1], n]]
			var one := take == 0
			_draw_cards(who, n)
			take = 0
			if one and fits(hands[who][-1]):                          # (and plays it at once)
				line = ["%s takes one, and plays it" % names[who][0], "%s dobiera i od razu gra" % names[who][1]]
				_lay(who, hands[who][-1])
				return
		_passed(who)
		return
	can.sort_custom(func(a: Array, b: Array) -> bool: return int(_special(a)) < int(_special(b)))
	var c: Array = can[0] if rng.randf() < 0.75 else can[rng.randi() % can.size()]
	line = ["%s plays" % names[who][0], "Gra: %s" % names[who][1]]
	_lay(who, c)
	if hands[who].size() == 1:
		line = ["%s: \"Makao!\"" % names[who][0], "%s: „Makao!”" % names[who][1]]


func tip() -> void:
	for i in hands[0].size():
		if fits(hands[0][i]):
			line = ["This one fits: %s" % name_of(hands[0][i]), "Ta pasuje: %s" % name_of(hands[0][i])]
			return
	line = ["Nothing fits: take a card from the pack.", "Nic nie pasuje: weź kartę z talii."]


func name_of(c: Array) -> String:
	return VALUES[c[1]] + SUITS[c[0]]


func step(dt: float) -> void:
	wait_t = maxf(0.0, wait_t - dt)
	if winner >= 0:
		if wait_t <= 0.0:
			var mine := winner == 0
			win(["You've won!", "Wygrana!"] if mine else ["%s has won" % names[winner][0], "Tym razem wygrywa %s" % names[winner][1]], ["All your cards are gone. Another evening they'll want their revenge!", "Wszystkie karty zagrane. Goście będą chcieli rewanżu!"] if mine else ["It was close, and everybody laughed a lot. That's what cards are for.", "Było blisko i dużo śmiechu. Po to się gra w karty."])
			_page.find_child("More", true, false).visible = false
		return
	if call_t > 0.0:
		call_t -= dt
		if call_t <= 0.0 and not called and hands[0].size() == 1:
			line = ["You didn't call \"Makao!\": two cards for you.", "Nie było „Makao!”: bierzesz dwie karty."]
			_draw_cards(0, 2)
	if turn != 0 and wait_t <= 0.0 and call_t <= 0.0 or turn != 0 and wait_t <= 0.0 and called:
		_other(turn)


## However the sheet's closed (the button, Esc, Tab): the evening's over, once
func _exit_tree() -> void:
	if over and is_instance_valid(town) and is_instance_valid(town.party) and town.party.evening:
		town.party.done.call_deferred(winner == 0)


func _card(i: int) -> Rect2:
	var n: int = hands[0].size()
	var gap := minf(100.0, (wide - 150.0) / maxf(1.0, n))
	return Rect2(Vector2(wide * 0.5 - gap * (n - 1) * 0.5 + gap * i - 46, high - 160), Vector2(92, 132))


func click(p: Vector2, _right: bool) -> void:
	if asking != "":
		for k in 4 if asking == "suit" else 6:
			if _choice(k).has_point(p):
				choose(k)
		return
	if Rect2(Vector2(wide - 210, 300), Vector2(180, 74)).has_point(p):
		makao()
		return
	if Rect2(Vector2(wide * 0.5 - 170, 170), Vector2(100, 142)).has_point(p):
		draw_one()
		return
	for i in range(hands[0].size() - 1, -1, -1):
		if _card(i).has_point(p):
			play(i)
			return


func _choice(k: int) -> Rect2:
	var n := 4 if asking == "suit" else 6
	return Rect2(Vector2(wide * 0.5 - n * 50 + k * 100 + 4, 236), Vector2(92, 92))


func _input(e: InputEvent) -> void:
	if not over and e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_SPACE:
		get_viewport().set_input_as_handled()
		makao()


func _face(q: Rect2, c: Array, lit := false) -> void:
	draw_style_box(UI.style(Color.WHITE, 10, 0.0, UI.GOLD if lit else Color(0.4, 0.4, 0.45), 5 if lit else 2), q)
	var col := Color("c9261e") if c[0] in [1, 2] else Color("1c1f2b")
	draw_string(font(), q.position + Vector2(9, 32), VALUES[c[1]], HORIZONTAL_ALIGNMENT_LEFT, 60, 28, col)
	draw_string(font(), q.position + Vector2(9, 58), SUITS[c[0]], HORIZONTAL_ALIGNMENT_LEFT, 60, 26, col)
	label(q.get_center() + Vector2(6, 20), SUITS[c[0]], 54, col, 90)


func _back(q: Rect2) -> void:
	draw_style_box(UI.style(Color("b8322a"), 10, 0.0, Color.WHITE, 4), q)
	for i in 3:
		for j in 4:
			draw_circle(q.position + q.size * Vector2((i + 0.5) / 3.0, (j + 0.5) / 4.0), 6, Color("e8b04a"))


func paint(r: Rect2) -> void:
	var a := r.position
	draw_style_box(UI.style(Color("2f7a4d"), 16, 0.0), Rect2(a + Vector2(12, 12), Vector2(wide - 24, high - 24)))
	for w in [1, 2]:
		var x: float = a.x + (150.0 if w == 1 else wide - 330.0)
		for i in mini(12, hands[w].size()):
			_back(Rect2(Vector2(x + i * 18, a.y + 56), Vector2(54, 78)))
		label(Vector2(x + 90, a.y + 36), "%s: %d" % [Words.pick(names[w]), hands[w].size()], 24, UI.GOLD if turn == w else Color.WHITE, 300)
	_back(Rect2(a + Vector2(wide * 0.5 - 170, 170), Vector2(100, 142)))
	label(a + Vector2(wide * 0.5 - 120, 330), Words.two("Take a card", "Weź kartę"), 20, Color.WHITE, 200)
	_face(Rect2(a + Vector2(wide * 0.5 + 10, 170), Vector2(100, 142)), pile[-1])
	var need := ""
	if take > 0:
		need = Words.two("Take %d, or play a 2 or 3 that fits" % take, "Weź %d albo dołóż pasującą 2 lub 3" % take)
	elif skip > 0:
		need = Words.two("Miss a turn, or play a 4", "Stracisz kolejkę albo zagraj 4")
	elif value_now >= 0:
		need = Words.two("Asked for: %s" % VALUES[value_now], "Żądanie: %s" % VALUES[value_now])
	elif suit_now >= 0:
		need = Words.two("Suit: %s" % SUITS[suit_now], "Kolor: %s" % SUITS[suit_now])
	label(a + Vector2(wide * 0.5 + 288, 200), need, 22 if need.length() < 27 else 18, UI.GOLD, 330)
	label(a + Vector2(wide * 0.5 - 330, 250), Words.pick(line), 22, Color.WHITE, 300)
	var mine := turn == 0 and wait_t <= 0.0
	label(a + Vector2(wide * 0.5, high - 188), Words.two("Your turn!", "Twój ruch!") if mine and winner < 0 else "", 26, UI.GOLD, 300)
	for i in hands[0].size():
		var q := _card(i)
		q.position += a
		var ok: bool = mine and fits(hands[0][i])
		if ok:
			q.position.y -= 12
		_face(q, hands[0][i], ok)
	if call_t > 0.0 and not called:
		draw_style_box(UI.style(UI.RED, 20, 0.0, UI.GOLD, 5), Rect2(a + Vector2(wide - 210, 300), Vector2(180, 74)))
		label(a + Vector2(wide - 120, 337), "MAKAO!", 34, Color.WHITE, 180)
	if asking != "":
		draw_style_box(UI.style(UI.PAPER, 20, 0.0, UI.GOLD, 5), Rect2(a + Vector2(wide * 0.5 - 330, 170), Vector2(660, 180)))
		label(a + Vector2(wide * 0.5, 202), Words.two("What do you ask for?", "Czego żądasz?"), 26, UI.INK, 500)
		for k in 4 if asking == "suit" else 6:
			var q := _choice(k)
			q.position += a
			draw_style_box(UI.style(Color.WHITE, 12, 0.0, UI.SKY, 3), q)
			label(q.get_center(), SUITS[k] if asking == "suit" else VALUES[3 + k], 44, Color("c9261e") if asking == "suit" and k in [1, 2] else UI.INK, 90)
