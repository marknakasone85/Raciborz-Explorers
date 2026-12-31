extends "res://scripts/parade.gd"
## The two ends of the story (asked, 26 December 2026: "start just at New Year's Eve, literally a minute into the next year... your grandmother left you this flat, you have one year in this city... and the character leaves Racibórz just being happy"):
## "arrival": one minute past midnight, the whole town's dancing on the Rynek, and you've just come with a suitcase and a key. "farewell": the morning train; everybody you've made friends with is on the platform, and Racibórz gets smaller in the window.
## Space, or a click, goes on; nobody has to hurry. year_end.gd says when each comes, and what's on the pages in between.

const Station := preload("res://scripts/station.gd")
const Playground := preload("res://scripts/playground.gd")
const ARRIVAL := [
	["1 January, one minute past midnight. The whole town's dancing on the Rynek!", "1 stycznia, minuta po północy. Na Rynku tańczy całe miasto!"],
	["And you've just got off the last train of the old year, with one suitcase, one key and a letter waiting for you.", "A ty prosto z ostatniego pociągu starego roku: jedna walizka, jeden klucz i list, który już czeka."],
	["The key's from Grandma. It fits a door here, on the west side of the Rynek. Let's go home!", "Klucz jest od babci. Pasuje do drzwi tutaj, po zachodniej stronie Rynku. Chodź do domu!"]]
## What they say through the window; the others only wave
const BYE := {
	"bolek": ["I'll practise every day. When you come back, I might even win!", "Będę codziennie ćwiczyć. Kiedy wrócisz, może wreszcie wygram!"], "walenty": ["Figa's packed you a nut for the journey. Her best one!", "Figa zapakowała ci na drogę orzecha. Swojego najlepszego!"],
	"krysia": ["A loaf for the journey. It's still warm!", "Chleb na drogę. Jeszcze ciepły!"], "magda": ["The whole shelter's saying goodbye. Can you hear them barking?", "Całe schronisko się żegna. Słyszysz, jak szczekają?"],
	"zuzia": ["I'm leaving your stone in the sky. Nobody else may touch it!", "Twój kamyk zostawiam na polu „niebo”. Nikt inny go nie ruszy!"], "antek": ["You're still it! Come back and catch me!", "Dalej gonisz! Wróć i mnie złap!"],
	"kuba": ["We've still got one match to play!", "Został nam jeszcze jeden mecz!"], "roza": ["A dozen pierogi, wrapped in a cloth. Only don't shake them!", "Tuzin pierogów w ściereczce. Tylko nie potrząsaj!"],
	"jadzia": ["Apples from my cellar, in a jar. Open it when you miss us.", "Jabłka z mojej piwnicy, w słoiku. Otwórz, kiedy za nami zatęsknisz."], "ania": ["The goats ate my shopping list this morning. They're sad, too.", "Kozy zjadły mi dziś listę zakupów. Im też smutno."],
	"alicja": ["Send me a postcard. One with ą and ę in it!", "Przyślij mi kartkę. Taką z ą i ę!"], "lila": ["The hedgehogs are asleep. I'll tell them in spring that you say hello.", "Jeże jeszcze śpią. Na wiosnę przekażę im pozdrowienia."],
	"gustaw": ["Liczyrzepa sends you his regards. He's still counting!", "Liczyrzepa pozdrawia. Dalej liczy!"], "zenek": ["The big one's still in the canal. I'll leave it for you!", "Ten największy dalej pływa w kanale. Zostawię go dla ciebie!"],
	"antoni": ["I'll water your plot. And I'll tell you when the radishes are up.", "Podleję twoją działkę. I dam znać, kiedy wzejdą rzodkiewki."], "stach": ["A drop of honey from every bee. That's what they said.", "Po kropelce miodu od każdej pszczoły. Tak kazały przekazać."],
	"olga": ["The bittern sends his love: booom!", "Bąk przesyła ukłony: buuum!"], "ksawery": ["A big train, that one! But it hasn't got a whistle like mine.", "Duży ten pociąg! Ale takiego gwizdka jak mój to on nie ma."],
	"beata": ["Take a deep breath. And come back for my rings!", "Głęboki wdech. I wracaj po moje krążki!"],
	"wiola": ["Shall I lift the whole train for you? Say the word, and you'll stay!", "Podnieść ci ten pociąg dźwigiem? Jedno słowo i zostajesz!"], "leszek": ["One match for the road. From the bridge that held!", "Jedna zapałka na drogę. Z tego mostu, który wytrzymał!"], "weronika": ["A piece of blue glass. Hold it up to the sun when it rains.", "Kawałek niebieskiego szkła. Spójrz przez niego, kiedy pada."],
	"baltazar": ["I'll put a light in the tower for you. Look back from the train!", "Postawię ci światło w baszcie. Wyjrzyj z pociągu!"], "cecylia": ["Here, a brick for the journey. A small one!", "Masz, cegiełka na drogę. Taka mała!"], "klementyna": ["She came along, too. No, you can't see her. But isn't it cold here?", "Ona też przyszła. Nie, nie widać jej. Ale prawda, że tu chłodno?"], "wincenty": ["Set your watch by my clock: it's time to come back!", "Nastaw zegarek według mojego zegara: pora wracać!"],
	"fryderyk": ["When you hear a piano somewhere, that's me, saying hello.", "Gdy usłyszysz gdzieś pianino, to ja się kłaniam."], "romek": ["If you need a hand moving, just ring!", "Gdyby trzeba było coś przewieźć, dzwoń!"]}
var step_ := 0
var shown := 0.0                             # how long this one's been up
var lines: Array = []                        # [name or "", [en, pl], which of the actors or -1]
var speed := 0.0
var along := 8.0
var sky_t := -1.0                            # over the town
var _bursts_t := 0.0


func _begin() -> void:
	if scene == "arrival":
		_party()
		town.life.minute = 1.0
		town.life.paint_sky()
		lines = ARRIVAL.map(func(q: Array) -> Array: return ["", q, -1])
		Sfx.near("peal", -9.0)
		Sfx.near("clap")
	else:
		_platform()
	_show(0)


func _show(i: int) -> void:
	step_ = i
	shown = 0.0
	said = lines[i][1]
	Sfx.read((str(lines[i][0]) + ": " if lines[i][0] != "" else "") + Words.pick(said), [Words.pick(said)])


# ------------------------------------------------------------------ the platform
## Your friends, those you've most stars with first; never fewer than five
static func friends(life: Node) -> Array:
	var P: Dictionary = life.People.LIST
	var out: Array = P.keys().filter(func(k: String) -> bool: return int(life.stars.get(k, 0)) > 0 and P[k].has("kind"))
	out.sort_custom(func(a: String, b: String) -> bool: return int(life.stars[a]) * 100 + hash(a) % 90 > int(life.stars[b]) * 100 + hash(b) % 90)
	return out


func _platform() -> void:
	var life: Node = town.life
	life.minute = 580.0
	life.paint_sky()
	var P: Dictionary = life.People.LIST
	var who := friends(life)
	if town.wanderers:
		for k: String in ["heniek", "zbyszek", "lucyna", "rudi"]:
			if town.wanderers.state(k) >= 4 and not k in who:
				who.append(k)
	for k: String in ["renata", "zofia", "ola", "jozek", "marysia"]:                 # (the one who sells the tickets is always there)
		if who.size() < 5 and not k in who:
			who.append(k)
	who = who.slice(0, 16)
	for k: String in who.duplicate():                                   # (children to the front, or nobody sees them)
		var j := who.find(k)
		if P[k].has("kid") and j % 2 == 1:
			var other: String = who[j - 1]
			who[j - 1] = k
			who[j] = other
	for i in who.size():
		var q: Dictionary = P[who[i]]
		var f := _put(q["kind"], q["n"], str(q.get("age", "")))
		if q.has("kid"):
			Playground.small(f)
			Playground.dress(f, 3 if who[i] == "zuzia" else 0, who[i] == "zuzia", town.playground.warm())
		var row := i % 2
		var s := 8.0 + (0.62 + 1.18 * float(i / 2)) * (1.0 if (i / 2 + row) % 2 == 0 else -1.0) * 0.72 + 0.25 * row
		var p: Vector3 = Station.at(s, 21.9 - 1.25 * row, 0.0)
		p.y = town.floor_at(p.x, p.z)
		f.global_position = p
		f.rotation.y = atan2(-Station.D.x, -Station.D.y)
		f.state = "cheer" if i % 3 != 1 else "talk"
		actors.append([f, 0.0, 0.0, [q["name"], q["name"]]])
	for k: String in life.folk:
		life.folk[k].visible = false
	var winter: bool = life.Year.at(life.day)[2] == "winter"
	lines = [["", ["A cold, bright morning at the station. The train's in. And look who's come!" if winter else "A bright morning at the station. The train's in. And look who's come!", "Mroźny, jasny poranek na dworcu. Pociąg już stoi. I popatrz, kto przyszedł!" if winter else "Jasny poranek na dworcu. Pociąg już stoi. I popatrz, kto przyszedł!"], -1]]
	var n := 0
	for i in who.size():
		if BYE.has(who[i]) and n < 4 and (winter or who[i] != "lila"):          # (in summer her hedgehogs are awake)
			n += 1
			lines.append([P[who[i]]["name"], BYE[who[i]], i])
	if n == 0:
		lines.append([P[who[0]]["name"], ["Come back soon! There's always a place for you here.", "Wracaj szybko! Zawsze jest tu dla ciebie miejsce."], 0])
	var many := friends(life).size()
	lines.append(["", ["\"All aboard!\" The doors close, and everybody waves.", "„Proszę wsiadać, drzwi zamykać!” I wszyscy machają."], -2])
	lines.append(["", ["A year ago you came with one suitcase and one key. Now you know the whole town, and the whole town knows you." if many >= 5 else "A year ago you came with one suitcase and one key. Now you know that behind these walls there's always somebody who's glad to see you.",
		"Rok temu: jedna walizka i jeden klucz. A teraz znasz całe miasto, a całe miasto zna ciebie." if many >= 5 else "Rok temu: jedna walizka i jeden klucz. A teraz wiesz, że w tym mieście zawsze ktoś się ucieszy na twój widok."], -2])
	lines.append(["", ["Racibórz gets smaller and smaller in the window. But in your head it stays as big as it is.", "Racibórz w oknie robi się coraz mniejszy. Ale w głowie zostaje taki duży, jaki jest."], -3])
	lines.append(["", ["You're going home happy. And the key? It's still in your pocket.", "Wracasz do domu z uśmiechem. A klucz? Dalej masz go w kieszeni."], -3])
	_eye(1.0)
	cam.fov = 62.0


func _eye(k: float) -> void:
	var p: Vector3 = Station.at(along, 25.7, 0.0)
	p.y = 10.35
	var on: int = int(lines[step_][2]) if not lines.is_empty() else -1
	var to: Vector3 = Station.at(8.0, 14.0, 10.75)
	var wide := 62.0
	if on >= 0:                                                          # (whoever's speaking)
		var f: Node3D = actors[on][0]
		to = f.global_position + Vector3.UP * 1.45 * f.scale.y
		wide = 34.0
	elif on == -2:
		to = Station.at(8.0 + (along - 8.0) * 0.45, 20.5, 9.9)
	var want := Transform3D(Basis(), p).looking_at(to)
	cam.global_transform = Transform3D(Basis(cam.global_basis.get_rotation_quaternion().slerp(want.basis.get_rotation_quaternion(), k)), p)
	cam.fov = lerpf(cam.fov, wide, k)


func _process(dt: float) -> void:
	dt = minf(dt, 0.1)
	t += dt
	shown += dt
	queue_redraw()
	if over:
		return
	if scene == "arrival":
		_dance(dt)
		_bursts_t -= dt
		if _bursts_t <= 0.0:
			_bursts_t = randf_range(0.35, 0.9)
			_burst()
		var door := _y(Vector2(-31.0, 12.0)) + Vector3.UP * 3.0
		var to: Vector3 = [_y(Vector2(0, 0)) + Vector3.UP * 7.0, _y(Vector2(-2, 14)) + Vector3.UP * 1.2, door][step_]
		var want := cam.global_transform.looking_at(to)
		cam.global_basis = Basis(cam.global_basis.get_rotation_quaternion().slerp(want.basis.get_rotation_quaternion(), minf(1.0, dt * 1.4)))
	else:
		var on: int = lines[step_][2]
		if on == -3:                                                      # over the roofs, higher and higher
			if sky_t < 0.0:
				sky_t = 0.0
				cam.fov = 58.0
			sky_t += dt
			var h := 46.0 + sky_t * 9.0
			cam.look_at_from_position(Vector3(70.0 + sky_t * 7.0, h, 120.0 + sky_t * 11.0), Vector3(-6, 12, 0))
		else:
			if on == -2:
				speed = minf(11.0, speed + dt * 0.85)
				along += speed * dt
			for i in actors.size():
				actors[i][0].talking = i == on and shown < 1.0 + Words.pick(said).length() * 0.055
			_eye(minf(1.0, dt * 2.6))
	if shown > 6.5 + Words.pick(said).length() * 0.055:
		_next()


func _next() -> void:
	if over or shown < 0.4:
		return
	if step_ + 1 < lines.size():
		if scene == "farewell" and lines[step_ + 1][2] == -2 and lines[step_][2] != -2:
			Sfx.near("whistle")
		_show(step_ + 1)
		return
	over = true
	var End := preload("res://scripts/year_end.gd")
	var h := hud
	var tw := town
	if scene == "arrival":
		h.close()
		End.arrived.call_deferred(tw)
	else:
		h.close()
		End.the_end.call_deferred(tw)


func _input(e: InputEvent) -> void:
	if not over and e is InputEventKey and e.pressed and not e.echo and e.physical_keycode in [KEY_SPACE, KEY_ENTER, KEY_F]:
		get_viewport().set_input_as_handled()
		_next()
	elif e is InputEventKey and e.pressed and e.physical_keycode == KEY_ESCAPE and not over:          # (all of it at once, but never out of the story half way)
		get_viewport().set_input_as_handled()
		if shown > 0.3:
			step_ = lines.size() - 1
			_next()


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and not over:
		_next()


func _draw() -> void:
	if over:
		return
	var f := get_theme_default_font()
	if scene == "farewell" and sky_t < 0.0:                                # the window of the train
		var s := StyleBoxFlat.new()
		s.draw_center = false
		s.border_color = Color(0.15, 0.17, 0.21)
		s.set_border_width_all(150)
		s.set_corner_radius_all(220)
		draw_style_box(s, Rect2(-112, -116, size.x + 224, size.y + 124))
		draw_rect(Rect2(0, size.y - 150, size.x, 150), Color(0.15, 0.17, 0.21))
		draw_rect(Rect2(60, size.y - 142, size.x - 120, 10), Color(0.34, 0.37, 0.42))
	var tall := 132.0
	draw_rect(Rect2(0, size.y - tall, size.x, tall), Color(0.03, 0.05, 0.12, 0.78))
	var who := str(lines[step_][0])
	if who != "":
		draw_string(f, Vector2(0, size.y - tall + 34), who, HORIZONTAL_ALIGNMENT_CENTER, size.x, 24, UI.GOLD)
	var text := Words.pick(said)
	var fs := 32
	while fs > 20 and f.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, size.x - 160, fs).y > 84.0:
		fs -= 1
	var high := f.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, size.x - 160, fs).y
	draw_multiline_string(f, Vector2(80, size.y - tall + (38.0 if who != "" else 12.0) + f.get_ascent(fs) + (86.0 - high) * (0.5 if who == "" else 0.25)), text, HORIZONTAL_ALIGNMENT_CENTER, size.x - 160, fs, -1, Color(1.0, 0.95, 0.80))
	draw_string(f, Vector2(0, size.y - 8), Words.two("Space: go on", "Spacja: dalej"), HORIZONTAL_ALIGNMENT_RIGHT, size.x - 24, 17, Color(1, 1, 1, 0.6))
