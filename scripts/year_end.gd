extends RefCounted
## The story round the year (asked): you come at one minute past midnight on New Year's Day, Grandma's given you the flat for a year, and when the next New Year begins, everything you've seen and everybody you've met is on three pages; then you may take the morning train home, happy, or stay a while.
## life.told["year"]: "due" (the pages are to come as soon as nothing else is on the screen), "seen" (from then on Pani Renata at the station has a ticket for you); "left": how many times you've gone home.
## Nobody's ever sent away, and nothing's ever lost: whoever comes back finds the flat as it was.

const Words := preload("res://scripts/data/words.gd")
const UI := preload("res://scripts/ui.gd")
const YEARS_END := 29                       # New Year's Eve is the twenty-ninth of the thirty days (data/year.gd)
## What you know now, by whoever it's from
const LEARNT := {
	"bolek": ["how the chess pieces move", "jak ruszają się figury szachowe"], "walenty": ["three tunes on the accordion", "trzy melodie na akordeon"], "hela": ["which mushrooms nobody may pick", "których grzybów nie wolno zrywać"],
	"stach": ["what the bees' dance means", "co znaczy taniec pszczół"], "sky": ["how to find pictures in the stars", "jak znaleźć obrazki w gwiazdach"], "klara": ["how to read secret signs", "jak czytać tajemne znaki"],
	"gustaw": ["where the name Racibórz comes from", "skąd się wzięła nazwa Racibórz"], "alicja": ["tricky Polish letters", "trudne polskie litery"], "fryderyk": ["how to play by ear", "jak grać ze słuchu"],
	"roza": ["how to close a pieróg", "jak porządnie skleić pieroga"], "jadzia": ["how to keep summer in a jar", "jak zamknąć lato w słoiku"], "zenek": ["that fish like patient people", "że ryby lubią cierpliwych"],
	"grzegorz": ["what bison like to eat", "co lubią jeść żubry"], "ruta": ["how to stay on a horse", "jak utrzymać się w siodle"], "tomek": ["the lifeguard's three rules", "trzy zasady ratownika"],
	"ewa": ["what the great dam's for", "do czego służy wielka zapora"], "kasia": ["how to count birds in flight", "jak liczyć ptaki w locie"], "antoni": ["when to sow and when to harvest", "kiedy siać, a kiedy zbierać"],
	"krysia": ["that bread's best while it's warm", "że chleb jest najlepszy, póki ciepły"], "magda": ["how to make friends with a stray", "jak zdobyć zaufanie bezpańskiego psa"], "lila": ["what a hedgehog needs", "czego potrzebuje jeż"],
	"baltazar": ["how to notice what's different", "jak zauważyć, że coś się zmieniło"], "cecylia": ["why no joint may stand above another", "dlaczego spoina nie może stać nad spoiną"], "walls": ["where the old town wall ran", "którędy biegł stary mur"],
	"klementyna": ["that not every ghost wants to frighten you", "że nie każdy duch chce straszyć"], "wincenty": ["when it's \"wpół do czwartej\"", "kiedy jest wpół do czwartej"],
	"olga": ["how to tell a bittern from a reed", "jak odróżnić bąka od trzciny"], "ksawery": ["how to drive a steam engine", "jak prowadzi się parowóz"],
	"beata": ["how to dive for a ring", "jak zanurkować po krążek"],
	"wiola": ["how a monument's put together", "jak się składa pomnik"], "weronika": ["what coloured windows are made of", "z czego robi się witraże"], "leszek": ["why a triangle's stronger than a square", "dlaczego trójkąt jest mocniejszy od kwadratu"], "finds": ["what's hidden among the blocks of flats", "co się kryje między blokami"],
	"zuzia": ["how to hop to the sky and back", "jak doskoczyć do nieba i z powrotem"], "iga": ["how light bounces off a mirror", "jak światło odbija się od lustra"], "history": ["what happened here long ago", "co się tu działo dawno temu"], "street": ["that everybody needs a friend", "że każdy potrzebuje przyjaciela"]}


# ------------------------------------------------------------------ the beginning
static func arrive(town: Node3D) -> void:
	var g: Node = preload("res://scripts/journey.gd").new()
	g.scene = "arrival"
	town.hud.play(g, true)


## In the flat, at one minute past midnight
static func arrived(town: Node3D) -> void:
	var life: Node = town.life
	life.minute = 1.0
	life.paint_sky()
	town.walker.place(town.flat.start(), town.flat.start_way())
	town.hud.tell("Your flat! It's quite empty. But there's a letter on the table.", "Twoje mieszkanie! Trochę tu pusto. Ale na stole leży list.")
	life.lead([["The letter", "List"], town.flat.table()])


## The twenty-ninth is New Year's Eve: how far along in the year you are, for the page "What now?"; empty once it's over
static func how_far(life: Node) -> Array:
	var s: int = life.Year.slot(life.day)
	if life.told.has("year") or s > YEARS_END or life.guest():
		return []
	var left: int = YEARS_END - s
	if left == 0:
		return ["Your year in Racibórz: the last day. New Year's Eve!", "Twój rok w Raciborzu: ostatni dzień. Sylwester!"]
	return ["Your year in Racibórz: date %d of %d. No hurry: at bedtime you can ask for a free day." % [s, YEARS_END], "Twój rok w Raciborzu: data %d z %d. Bez pośpiechu: przed snem możesz wybrać wolny dzień." % [s, YEARS_END]]


# ------------------------------------------------------------------ the end
## Is it New Year's Eve, or past it? (feasts.gd when the bells have rung; life.gd when you go to bed without them)
static func over(life: Node) -> void:
	if not life.told.has("year") and not life.guest() and life.Year.slot(life.day) >= YEARS_END:
		life.told["year"] = "due"
		life.save()


static func _names(l: Array) -> String:
	return ", ".join(l)


## Three pages: what you did, whom you've met, what you know now
static func pages(town: Node3D, n := 0) -> void:
	var hud: CanvasLayer = town.hud
	var life: Node = town.life
	hud.open("year")
	var pl := Words.lang() == "pl"
	var v: VBoxContainer = hud._sheet([Words.two("Happy New Year! This was your year", "Szczęśliwego Nowego Roku! Oto twój rok"), Words.two("Whom you've met", "Kogo znasz"), Words.two("What you know now, and didn't a year ago", "Co wiesz teraz, a rok temu jeszcze nie")][n], 1120, false)
	match n:
		0:
			var some := RegEx.create_from_string(":\\s*[1-9]")
			for q: Array in preload("res://scripts/parade.gd").tally(town):
				if some.search(q[0]):                                      # (nobody wants to read about what they haven't done)
					v.add_child(UI.text(Words.pick(q), 25, UI.INK))
			var pics: Array = town.snaps.album.duplicate()
			pics.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["stars"]) > int(b["stars"]))
			var r := UI.row(12)
			for q: Dictionary in pics:
				var tx: Texture2D = town.snaps.texture(q["id"])
				if tx and r.get_child_count() < 4:
					var p := UI.picture(tx, 150)
					p.custom_minimum_size.x = 250
					r.add_child(p)
			if r.get_child_count() > 0:
				v.add_child(UI.text(Words.two("Your best pictures:", "Twoje najlepsze zdjęcia:"), 21, Color(UI.INK, 0.7)))
				v.add_child(r)
		1:
			var all: Array = life.People.FRIENDS.filter(func(k: String) -> bool: return int(life.stars.get(k, 0)) > 0 and life.People.LIST.has(k))
			for k: String in ["krysia", "dorota"]:
				if int(life.stars.get(k, 0)) > 0:
					all.append(k)
			for q: Array in [[3, ["The best of friends:", "Najlepsi przyjaciele:"]], [2, ["Good friends:", "Dobrzy przyjaciele:"]], [1, ["You've played together:", "Wspólna zabawa:"]]]:
				var some: Array = all.filter(func(k: String) -> bool: return int(life.stars[k]) == q[0]).map(func(k: String) -> String: return Words.pick(life.People.name_of(k)))
				if not some.is_empty():
					v.add_child(UI.text("★".repeat(q[0]) + "  " + Words.pick(q[1]), 25, UI.GREEN))
					v.add_child(UI.text(_names(some), 22, UI.INK, 1040))
			if all.is_empty():
				v.add_child(UI.text(Words.two("You've walked about on your own this year. There's somebody with a game on every corner: go up to them and press F.", "Ten rok upłynął na samotnych spacerach. A tu na każdym rogu ktoś ma dla ciebie grę: podejdź i naciśnij F."), 25, UI.INK, 1040))
			else:
				v.add_child(UI.text(Words.two("That's %d people who'd open their door to you at midnight." % all.size() if all.size() > 1 else "That's somebody who'd open their door to you at midnight.", "Tyle osób otworzy ci drzwi nawet o północy: %d." % all.size() if all.size() > 1 else "Ta osoba otworzy ci drzwi nawet o północy."), 23, UI.SKY, 1040))
		2:
			var g := GridContainer.new()
			g.columns = 2
			g.add_theme_constant_override("h_separation", 30)
			g.add_theme_constant_override("v_separation", 5)
			var some: Array = LEARNT.keys().filter(func(k: String) -> bool: return int(life.stars.get(k, 0)) > 0)
			for k: String in some.slice(0, 18):
				g.add_child(UI.text("✓  " + Words.pick(LEARNT[k]), 22, UI.INK, 510))
			if some.is_empty():
				v.add_child(UI.text(Words.two("That the first year goes by quickly. The second one's yours, too!", "Że pierwszy rok szybko mija. Drugi też jest twój!"), 25, UI.INK, 1040))
			else:
				v.add_child(g)
			v.add_child(UI.text(Words.two("Grandma's voice on the telephone: \"I knew it. You came to fill the shelves, and look what's filled up instead!\"", "Głos babci w telefonie: „Wiedziałam. Miały się zapełnić półki, a zobacz, ile się zapełniło w tobie!”"), 23, UI.SKY, 1040))
	var b := UI.button(Words.two("Go on", "Dalej"), func() -> void:
		hud.close()
		if n < 2:
			pages(town, n + 1)
		else:
			life.told["year"] = "seen"
			life.save()
			choice(town), UI.GREEN, 28, 68)
	b.name = "Next"
	v.add_child(b)
	if n == 0:
		Sfx.near("clap")
	Sfx.read(Words.two("This was your year in Racibórz.", "Oto twój rok w Raciborzu.") if n == 0 else "")


## The morning train, or a while longer
static func choice(town: Node3D) -> void:
	var life: Node = town.life
	var parade: bool = life.Year.feast(life.day + 1) == "parade"
	var today_: bool = life.Year.feast(life.day) == "parade" and not town.feasts.done_today()
	var stay := ["I'll stay a while longer", "Zostanę jeszcze trochę"]
	if parade or today_:
		stay = ["I'll stay for the great parade on 6 January!", "Zostanę na wielką paradę 6 stycznia!"] if parade else ["The great parade's today: I'm staying!", "Dziś wielka parada: zostaję!"]
	town.hud.ask(["And now?", "I co teraz?"], ["Your year's over. A train goes home in the morning. But the key's yours: you can go today, tomorrow or never, and come back whenever you like.", "Twój rok się skończył. Rano jedzie pociąg do domu. Ale klucz jest twój: możesz pojechać dziś, jutro albo wcale i wrócić, kiedy zechcesz."], [
		[stay[0], stay[1], func() -> void: town.hud.tell("Then welcome! When you want to go home, Pani Renata at the station has a ticket for you.", "To zostajemy! Kiedy zechcesz wracać do domu, pani Renata na dworcu ma dla ciebie bilet.")],
		["Take the morning train home", "Wracam porannym pociągiem do domu", farewell.bind(town)]])


## Pani Renata, once the year's over
static func ticket(town: Node3D) -> void:
	town.hud.ask(["Pani Renata", "Pani Renata"], ["A ticket home? I've kept one for you, by the window. But nobody's in a hurry here.", "Bilet do domu? Odłożyłam dla ciebie jeden, przy oknie. Ale nikomu się tu nie spieszy."], [
		["Not yet!", "Jeszcze nie!", func() -> void: pass], ["Yes, please: home", "Poproszę: do domu", farewell.bind(town)]])


static func farewell(town: Node3D) -> void:
	town.life.alight()
	if town.playground:
		town.playground.stop_tag()
	var g: Node = preload("res://scripts/journey.gd").new()
	g.scene = "farewell"
	town.hud.play(g, true)


## The last page. Whatever you press now, the next time you're back in your flat, on another morning
static func the_end(town: Node3D) -> void:
	var life: Node = town.life
	var hud: CanvasLayer = town.hud
	life.told["left"] = int(life.told.get("left", 0)) + 1
	if not life.guest():
		life.next_day()
		life.new_morning()
	town.walker.place(town.flat.start(), town.flat.start_way())
	life.paint_sky()
	life.save()
	hud.open("end")
	var v: VBoxContainer = hud._sheet(Words.two("The end", "Koniec"), 860, false)
	v.add_child(UI.text(Words.two("That was one year in Racibórz. Thank you for spending it here!", "To był jeden rok w Raciborzu. Dziękujemy za wspólny czas!"), 29, UI.INK, 780))
	v.add_child(UI.text(Words.two("The town's real. If you're ever near it, go and look: the Rynek, the castle and the Oder are waiting.", "To miasto istnieje naprawdę. Jeśli będziesz w okolicy, zajrzyj: Rynek, zamek i Odra czekają."), 24, UI.SKY, 780))
	var b := UI.button(Words.two("Come back to Racibórz", "Wróć do Raciborza"), func() -> void:
		hud.close()
		hud.tell("You're back! Everything's just as you left it.", "Znowu w domu! Wszystko czeka tak, jak było."), UI.GREEN, 28, 70)
	b.name = "Back"
	v.add_child(b)
	var q := UI.button(Words.two("To the first screen", "Ekran początkowy"), func() -> void:
		hud.get_tree().paused = false
		life.save()
		Net.leave(), UI.SKY, 22, 56)
	q.name = "Leave"
	v.add_child(q)
	Sfx.near("clap")
	Sfx.read(Words.two("The end", "Koniec"))
