extends "res://scripts/puzzle.gd"
## One of these is a fib (asked: funny games they have): Pani Lucyna tells three things, two of them true, however mad they sound. Which one has she made up? Four rounds, three must be right. All the true ones are true.
var who := "lucyna"
const TRUE := [
	["An octopus has three hearts.", "Ośmiornica ma trzy serca."], ["Wombats do cube-shaped poo.", "Wombaty robią kupy w kształcie kostek."], ["Butterflies taste with their feet.", "Motyle czują smak nogami."], ["Flamingos are pink because of what they eat.", "Flamingi są różowe od tego, co jedzą."],
	["There were sharks before there were trees.", "Rekiny są starsze niż drzewa."], ["On Venus a day is longer than a year.", "Na Wenus dzień trwa dłużej niż rok."], ["A bolt of lightning is hotter than the surface of the Sun.", "Błyskawica jest gorętsza niż powierzchnia Słońca."],
	["The Eiffel Tower is a little taller in summer than in winter.", "Wieża Eiffla latem jest trochę wyższa niż zimą."], ["In Wieliczka there's a church deep under the ground, all of salt.", "W Wieliczce, głęboko pod ziemią, jest kaplica cała z soli."], ["For a botanist a banana is a berry.", "Dla botanika banan jest jagodą."],
	["Koalas have fingerprints, like people.", "Koale mają odciski palców, tak jak ludzie."], ["Maria Skłodowska-Curie won the Nobel Prize twice.", "Maria Skłodowska-Curie dostała Nobla dwa razy."], ["An ostrich's eye is bigger than its brain.", "Oko strusia jest większe niż jego mózg."], ["Sea otters hold hands when they sleep, so as not to drift apart.", "Wydry morskie trzymają się we śnie za łapki, żeby nie odpłynąć od siebie."]]
## [the fib, what's really so] for each level
const FIBS := [[], [
	[["Giraffes lay blue eggs.", "Żyrafy znoszą niebieskie jajka."], ["Giraffes have babies, as tall as a grown man!", "Żyrafy rodzą młode, i to wysokie jak dorosły człowiek!"]], [["The Moon is made of old bread rolls.", "Księżyc jest zrobiony ze starych bułek."], ["The Moon is rock and dust.", "Księżyc to skały i pył."]],
	[["Cows give chocolate milk if they're brown.", "Brązowe krowy dają kakao."], ["All cows give white milk.", "Każda krowa daje białe mleko."]], [["In Racibórz the Oder flows uphill on Sundays.", "W niedziele Odra w Raciborzu płynie pod górę."], ["Water always flows downhill, even on Sundays.", "Woda zawsze płynie w dół, nawet w niedzielę."]],
	[["Snails are the fastest animals in Poland.", "Ślimaki to najszybsze zwierzęta w Polsce."], ["A snail needs a whole minute for a few centimetres.", "Ślimak w minutę pokonuje tylko kilka centymetrów."]]], [
	[["Penguins live at the North Pole.", "Pingwiny mieszkają na biegunie północnym."], ["They live in the south. In the north there are polar bears.", "Żyją na południu. Na północy są niedźwiedzie polarne."]], [["The Sun is the biggest planet.", "Słońce to największa planeta."], ["The Sun is a star. The biggest planet is Jupiter.", "Słońce jest gwiazdą. Największa planeta to Jowisz."]],
	[["Whales are the biggest fish.", "Wieloryby to największe ryby."], ["Whales are mammals: they breathe air and give milk.", "Wieloryby to ssaki: oddychają powietrzem i karmią mlekiem."]], [["Spiders are insects with eight legs.", "Pająki to owady z ośmioma nogami."], ["Insects have six legs. Spiders are arachnids.", "Owady mają sześć nóg. Pająki to pajęczaki."]],
	[["Bread rises because there are tiny balloons in the flour.", "Chleb rośnie, bo w mące są maleńkie baloniki."], ["It's the yeast: it breathes out bubbles of gas.", "To drożdże: wydychają bąbelki gazu."]]], [
	[["Bats are blind.", "Nietoperze są ślepe."], ["Bats can see. In the dark they use their ears as well.", "Nietoperze widzą. W ciemności używają też uszu."]], [["Bulls get angry because they see red.", "Byki złoszczą się na widok czerwonego koloru."], ["Bulls can't tell red. It's the waving that annoys them.", "Byki nie rozróżniają czerwieni. Denerwuje je machanie."]],
	[["Camels carry water in their humps.", "Wielbłądy noszą w garbach wodę."], ["There's fat in the hump, for hungry days.", "W garbie jest tłuszcz, na głodne dni."]], [["A goldfish forgets everything after three seconds.", "Złota rybka po trzech sekundach wszystko zapomina."], ["Goldfish remember things for months.", "Złote rybki pamiętają różne rzeczy przez wiele miesięcy."]],
	[["Ostriches bury their heads in the sand when they're afraid.", "Strusie ze strachu chowają głowę w piasek."], ["They run away, or lie down flat.", "Uciekają albo kładą się płasko na ziemi."]]]]
var round_ := 0
var right := 0
var lines: Array = []                      # [text, is it the fib]
var truth: Array = ["", ""]
var fibs: Array = []
var facts: Array = []
var picked := -1
var _told_t := 0.0


func fresh() -> void:
	id = "street:" + who
	round_ = 0
	right = 0
	fibs = mix((FIBS[level] as Array).duplicate())
	facts = mix(TRUE.duplicate())
	_next()


func _next() -> void:
	picked = -1
	var f: Array = fibs[round_ % fibs.size()]
	truth = f[1]
	lines = mix([[f[0], true], [facts[(round_ * 2) % facts.size()], false], [facts[(round_ * 2 + 1) % facts.size()], false]])
	task = ["Two are true. Which one have I made up?", "Dwa są prawdziwe. Które zmyśliłam?"]


func _spot(i: int) -> Rect2:
	return Rect2(Vector2(60, 100 + i * 122), Vector2(wide - 120, 106))


func answer(i: int) -> void:
	if picked >= 0:
		return
	picked = i
	var ok: bool = lines[i][1]
	right += int(ok)
	_told_t = 4.2
	Sfx.near("coin" if ok else "thunk")
	task = ["Caught me! Nobody can fool you.", "Mam cię! To znaczy: ty mnie! Ciebie nie nabiorę."] if ok else ["Ha, that one's true! I know, I couldn't believe it either.", "Ha, to akurat prawda! Wiem, też nie mogłam uwierzyć."]


func click(p: Vector2, _right: bool) -> void:
	if picked >= 0:
		if _told_t < 3.2:                                            # (not with the second half of a double click: there's something to read)
			_told_t = minf(_told_t, 0.05)
		return
	for i in 3:
		if _spot(i).has_point(p):
			answer(i)


func _input(e: InputEvent) -> void:
	if not over and e is InputEventKey and e.pressed and not e.echo and e.physical_keycode >= KEY_1 and e.physical_keycode <= KEY_3:
		get_viewport().set_input_as_handled()
		answer(e.physical_keycode - KEY_1)


func tip() -> void:
	for i in 3:
		if not lines[i][1]:
			task = ["Number %d is true, cross my heart." % (i + 1), "Numer %d to prawda, słowo honoru." % (i + 1)]
			return


func step(dt: float) -> void:
	if picked >= 0:
		_told_t -= dt
		if _told_t <= 0.0:
			round_ += 1
			if round_ < 4:
				_next()
			elif right >= 3:
				win(["Pani Lucyna gives up!", "Pani Lucyna się poddaje!"], ["If something sounds strange, don't laugh and don't believe it: look it up. Pani Lucyna used to be a teacher, you know.", "Gdy coś brzmi dziwnie, nie śmiej się i nie wierz od razu, tylko sprawdź. Pani Lucyna była kiedyś nauczycielką, wiesz?"])
			else:
				lose(["%d of 4" % right, "%d z 4" % right], ["You need 3. \"I've got more stories,\" says Pani Lucyna.", "Potrzeba 3. „Mam więcej takich historii” – mówi pani Lucyna."])


func paint(r: Rect2) -> void:
	var o := r.position
	draw_rect(Rect2(o + Vector2(12, 12), Vector2(wide - 24, high - 24)), Color("4d6a5a"))
	label(o + Vector2(wide * 0.5, 56), Words.two("One of these is a fib", "Jedno z nich to bujda"), 32, Color(1, 1, 1, 0.85), 600)
	label(o + Vector2(wide - 110, 54), "✓ %d   %d / 4" % [right, mini(4, round_ + 1)], 24, Color.WHITE, 180)
	for i in 3:
		var q := _spot(i)
		q.position += o
		var col := Color("fff6df")
		if picked >= 0:
			col = Color("ffb0a0") if lines[i][1] else Color("c4ecc0")
		draw_style_box(UI.style(col, 20, 0.0, UI.GOLD if i == picked else Color(0, 0, 0, 0.3), 5 if i == picked else 2), q)
		label(q.position + Vector2(46, 53), str(i + 1), 40, UI.RED, 60)
		draw_multiline_string(font(), q.position + Vector2(90, 46 if Words.pick(lines[i][0]).length() > 58 else 62), Words.pick(lines[i][0]), HORIZONTAL_ALIGNMENT_LEFT, q.size.x - 120, 27, 2, UI.INK)
	if picked >= 0:
		draw_style_box(UI.style(Color.WHITE, 16, 0.0), Rect2(o + Vector2(60, 474), Vector2(wide - 120, 84)))
		draw_multiline_string(font(), o + Vector2(84, 508), Words.pick(truth), HORIZONTAL_ALIGNMENT_CENTER, wide - 168, 25, 2, UI.INK)
