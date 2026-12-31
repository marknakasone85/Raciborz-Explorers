extends Node3D
## Four people without a home (/root/Town/Wanderers; asked): three camp in the grass by the empty hospital in ul. Bema, one sits on the Rynek. Each has a name and a funny game of their own. Beat them three times, talk to them, and they'll listen: they go to
## St James's church, where Sister Maria gives them soup, a bath, clean clothes and help with work. Next morning the same person, tidy, stands somewhere else in the town with a job, and thanks you. They're funny and clever; nobody laughs at them. They're
## poor, so they never pay you: you win hearts, and the reward comes from Sister Maria. All made up.
## life.told["street"]: {id: 0 to 3 games won, 4 on the way (with the day in "day_id"), 5 on their feet again}

const Kit := preload("res://scripts/kit.gd")
const Words := preload("res://scripts/data/words.gd")
const CHURCH := Vector2(28.6, -43.0)
## game, where they end up, which way they look, what they say: hello, after one, two, three games, at the church, and when all's well
const WHO := {
	"heniek": {"game": "cups", "then": Vector2(-152.0, 744.0), "way": 200.0, "job": ["looks after the flowers in Park Roth", "dba o kwiaty w Parku Roth"], "say": [
		["Heniek's the name! No house, no car, no clean socks. But I've got three cups and a ball! Will you play?", "Heniek jestem! Nie mam domu ani auta, ani czystych skarpet. Ale mam trzy kubki i kulkę! Zagrasz?"],
		["You again! You know, I used to be a gardener. My roses won a medal once.", "O, znowu ty! Wiesz, że byłem kiedyś ogrodnikiem? Moje róże dostały medal."],
		["My hands shake a bit today. It's been a long time since anybody came back to talk to me.", "Trochę mi się dziś trzęsą ręce. Dawno nikt nie wracał, żeby ze mną pogadać."],
		["Three times you've beaten me! Nobody does that. Tell me, clever one: what should I do with myself?", "Trzy razy ze mną wygrać! To się nie zdarza. Powiedz mi, mądra głowo: co ja mam ze sobą zrobić?"],
		["Sister Maria's put the soup on. She says I may stay. Me!", "Siostra Maria nastawiła zupę. Mówi, że mogę zostać. Ja!"],
		["Look at me: clean socks! I look after the roses here now. You came back, and that changed everything. Thank you!", "Popatrz: czyste skarpety! Teraz dbam tu o róże. Ktoś do mnie wracał i to wszystko zmieniło. Dziękuję ci!"]]},
	"zbyszek": {"game": "nim", "then": Vector2(-203.5, -128.0), "way": 160.0, "job": ["keeps watch at the museum", "pilnuje muzeum"], "say": [
		["Zbyszek. Pleased to meet you. I'd offer you a chair, but it's a crate. Matchsticks?", "Zbyszek. Miło mi. Podałbym krzesło, ale mam tylko skrzynkę. Zagramy w zapałki?"],
		["I once counted all the bricks of this hospital. Twice, because I sneezed.", "Kiedyś policzyłem wszystkie cegły tego szpitala. Dwa razy, bo kichnąłem."],
		["I was good at school, you know. Then things went wrong, one after another, like dominoes.", "Wiesz, dobrze mi szło w szkole. Potem wszystko się posypało, jedno po drugim, jak domino."],
		["You've found my trick. So tell me yours: how do people start again?", "Znasz już moją sztuczkę. To zdradź mi swoją: jak się zaczyna od nowa?"],
		["They've given me a comb. I'd forgotten which end you hold!", "Dostałem grzebień. Zapomniałem, z której strony się go trzyma!"],
		["Good morning! I keep watch in the museum now. The mummy's very quiet company. I've you to thank for it!", "Dzień dobry! Pilnuję teraz muzeum. Mumia to bardzo spokojne towarzystwo. To dzięki tobie!"]]},
	"lucyna": {"game": "fib", "then": Vector2(-27.0, 27.0), "way": 90.0, "job": ["reads to children outside the bookshop", "czyta dzieciom przed księgarnią"], "say": [
		["Lucyna! I know a thousand stories, and one of them's always a fib. Can you tell which?", "Lucyna! Znam tysiąc historii i zawsze jedna to bujda. Zgadniesz, która?"],
		["I taught at a school for twenty years. The children called me the Owl. I liked that.", "Dwadzieścia lat uczyłam w szkole. Dzieci mówiły na mnie Sowa. Lubiłam to."],
		["My glasses are broken, so I tell stories instead of reading them. Come again, will you?", "Stłukły mi się okulary, więc zamiast czytać, opowiadam. Przyjdziesz jeszcze?"],
		["Here's one more: \"It's too late for Lucyna.\" Is that true, or is it a fib?", "To jeszcze jedno: „Dla Lucyny jest już za późno”. Prawda czy bujda?"],
		["A fib, you said! Sister Maria's looking for a pair of glasses for me.", "Bujda! I to była dobra odpowiedź. Siostra Maria szuka dla mnie okularów."],
		["New glasses! I read to children here every day. And the best story is the one about you. Thank you, dear!", "Mam nowe okulary! Codziennie czytam tu dzieciom. A najlepsza historia jest o tobie. Dziękuję ci, kochanie!"]]},
	"rudi": {"game": "caps", "then": Vector2(30.6, -11.0), "way": 200.0, "job": ["helps at the fish stall", "pomaga na straganie z rybami"], "say": [
		["Rudi, champion of the world in bottle caps! The world's this pavement. Do you dare?", "Rudi, mistrz świata w kapsle! Świat to ten chodnik. Masz odwagę?"],
		["Everybody walks past quickly. You stopped. Your shoes have good manners.", "Wszyscy szybko mijają. A ty stoisz. Twoje buty są dobrze wychowane."],
		["I had a boat once. A small one. It sank, but it sank beautifully.", "Miałem kiedyś łódkę. Małą. Zatonęła, ale zatonęła pięknie."],
		["Beaten! The world has a new champion. And the old one's cold and hungry. Any ideas, champion?", "Pokonany! Świat ma nowego mistrza. A stary mistrz jest głodny i zmarznięty. Masz jakiś pomysł?"],
		["Hot soup, and a bath! I sang so loudly that they heard me in the church.", "Gorąca zupa i kąpiel! Śpiewałem tak głośno, że było mnie słychać w kościele."],
		["I work here at the stall! I smell of fish, but it's honest fish. All because you stopped. Thank you!", "Pracuję tu na straganie! Pachnę rybą, ale uczciwą. A wszystko dlatego, że ktoś się przy mnie zatrzymał. Dziękuję ci!"]]},
}
var town: Node3D
var _day := -1
var _camp := {}


func state(id: String) -> int:
	var d: Variant = town.life.told.get("street", {})
	return clampi(int(d.get(id, 0)), 0, 5) if d is Dictionary else 0


func keep_state(id: String, n: int) -> void:
	if not town.life.told.get("street") is Dictionary:
		town.life.told["street"] = {}
	town.life.told["street"][id] = n
	town.life.save()


func helped() -> int:
	return WHO.keys().filter(func(k: String) -> bool: return state(k) >= 4).size()


func build() -> void:
	if town.map != "centre":
		return
	for id: String in WHO:
		_camp[id] = _things(id)
	_dress_all()


## Their few things: a crate to play on, cardboard, a blanket, bags
func _things(id: String) -> Node3D:
	var p: Vector2 = town.life.People.LIST[id]["at"]
	var n := Node3D.new()
	add_child(n)
	n.global_position = Vector3(p.x, town.floor_at(p.x, p.y), p.y)
	n.rotation.y = -deg_to_rad(town.life.People.LIST[id]["look"])
	var k := Kit.new()
	var wood := Color(0.55, 0.42, 0.28)
	for i in 4:                                                       # the crate, in front of them, a little to the side
		k.box(Vector3(0.95, 0.04 + i * 0.11, -0.35), Vector3(0.52, 0.09, 0.42), wood.darkened(0.05 * float(i % 2)), Kit.WOOD, 0.005)
	match WHO[id]["game"]:
		"cups":
			for i in 3:
				k.turn(Vector3(0.80 + i * 0.15, 0.475, -0.35), [[0.050, 0.0], [0.036, 0.11], [0.0001, 0.112]], Color(0.72, 0.74, 0.78), Kit.METAL, 16)
		"nim":
			for i in 8:
				k.tube([Vector3(0.78 + i * 0.045, 0.48, -0.42), Vector3(0.78 + i * 0.045, 0.48, -0.30)], 0.005, Color(0.90, 0.80, 0.58), Kit.WOOD, 5)
		"fib":
			for i in 3:
				k.box(Vector3(0.95, 0.475 + i * 0.035, -0.35), Vector3(0.24 - i * 0.02, 0.033, 0.18), [Color(0.52, 0.20, 0.18), Color(0.22, 0.34, 0.50), Color(0.30, 0.44, 0.28)][i], Kit.PAINT, 0.004)
		"caps":
			for i in 7:
				k.turn(Vector3(0.80 + 0.06 * i, 0.475, -0.42 + 0.05 * float(i % 3)), [[0.018, 0.0], [0.016, 0.006], [0.0001, 0.007]], Color.from_hsv(fposmod(i * 0.23, 1.0), 0.6, 0.8), Kit.METAL, 12)
	k.box(Vector3(-0.2, 0.0, 0.95), Vector3(1.9, 0.02, 0.85), Color(0.66, 0.52, 0.34), Kit.PAINT, 0.004)          # cardboard, a rolled blanket, two bags
	k.at_ = Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(0.45, 0.14, 0.95))
	k.turn(Vector3(0, -0.30, 0), [[0.0001, 0.0], [0.13, 0.0], [0.14, 0.03], [0.14, 0.57], [0.13, 0.60], [0.0001, 0.60]], Color(0.36, 0.42, 0.36), Kit.CLOTH, 18, Vector2.ONE, 0.03)
	k.at_ = Transform3D()
	for i in 2:
		k.ball(Vector3(-0.85 + i * 0.42, 0.16, 0.85), Vector3(0.20, 0.18, 0.18), [Color(0.28, 0.44, 0.62), Color(0.70, 0.66, 0.56)][i], Kit.CLOTH, 14, 0.08)
	k.put(n)
	var b := StaticBody3D.new()
	var c := CollisionShape3D.new()
	var x := BoxShape3D.new()
	x.size = Vector3(0.55, 0.40, 0.45)                                   # (no higher than a step: walk straight at it and you go over it)
	c.shape = x
	c.position = Vector3(0.95, 0.20, -0.35)
	b.add_child(c)
	n.add_child(b)
	return n


## Where each one stands today, and what they look like
func _dress_all() -> void:
	for id: String in WHO:
		var s := state(id)
		if s == 4 and int(town.life.told["street"].get("day_" + id, 0)) != town.life.stamp():
			s = 5
			keep_state(id, 5)
		var f: Node3D = town.life.folk[id]
		var q: Dictionary = town.life.People.LIST[id]
		var p: Vector2 = q["at"] if s < 4 else ((CHURCH + Vector2(WHO.keys().find(id) * 1.1 - 1.6, 1.6)) if s == 4 else WHO[id]["then"])
		f.global_position = Vector3(p.x, town.floor_at(p.x, p.y), p.y)
		f.set_meta("way", -deg_to_rad(float(q["look"]) if s < 4 else (180.0 if s == 4 else float(WHO[id]["way"]))))
		f.rotation.y = f.get_meta("way")
		if _camp.has(id):
			_camp[id].visible = s < 4
			for c: Node in _camp[id].get_children():
				if c is StaticBody3D:
					c.process_mode = Node.PROCESS_MODE_INHERIT if s < 4 else Node.PROCESS_MODE_DISABLED
		_look(f, id, s)


func _look(f: Node3D, id: String, s: int) -> void:
	if f.has_meta("rough") and is_instance_valid(f.get_meta("rough")):
		(f.get_meta("rough") as Node).queue_free()
	var grey: StandardMaterial3D = null
	if s < 5:                                                          # a grey film of dust over everything
		grey = StandardMaterial3D.new()
		grey.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		grey.albedo_color = Color(0.30, 0.25, 0.18, 0.36)
		grey.roughness = 1.0
	for m: Node in f.find_children("*", "MeshInstance3D", true, false):
		(m as MeshInstance3D).material_overlay = grey if m != f._real else null          # (not over a real head: it would show the cards its hair is painted on)
	if f._real:                                                        # dust on the face, hair that nobody has cut
		f._real.set_instance_shader_parameter("skin", Color(0.60, 0.44, 0.34) if s < 5 else Color(0.78, 0.58, 0.46))
		f._real.set_instance_shader_parameter("beard", 0.0 if id == "lucyna" else (1.0 if s < 5 else 0.12))
		f._real.set_instance_shader_parameter("hair", {"heniek": Color(0.46, 0.42, 0.36), "zbyszek": Color(0.26, 0.20, 0.15), "lucyna": Color(0.62, 0.60, 0.57), "rudi": Color(0.62, 0.30, 0.13)}[id])
		preload("res://scripts/heads.gd").hat(f, 0.196 if s < 5 or id != "lucyna" else 9.0)
	var n := Node3D.new()
	f._head.add_child(n)
	f.set_meta("rough", n)
	var k := Kit.new()
	var she := id == "lucyna"
	if s < 5:
		var hair: Color = {"heniek": Color(0.46, 0.42, 0.36), "zbyszek": Color(0.26, 0.20, 0.15), "lucyna": Color(0.62, 0.60, 0.57), "rudi": Color(0.62, 0.30, 0.13)}[id]
		if not she and f._real == null:                                # a beard that's grown as it liked
			for i in 60:
				var a := (float(i % 15) / 14.0 - 0.5) * 2.9
				var y := 0.088 - 0.020 * float(i / 15)
				var o := Vector3(sin(a) * 0.076, y - 0.022 * cos(a), -cos(a) * 0.088 - 0.012)
				k.limb([o, o + Vector3(sin(a) * 0.012, -0.030, -0.010), o + Vector3(sin(a + i) * 0.014, -0.060 - 0.02 * float(i % 3), -0.004)], [0.012, 0.009, 0.002], hair.darkened(0.08 * float(i % 3)), Kit.CLOTH, 5)
		for i in 26:                                                   # hair sticking out from under the hat
			var a := PI * 0.5 + (float(i) / 25.0) * PI
			var o := Vector3(cos(a) * 0.082, 0.190, -sin(a) * -0.085)
			k.limb([o, o + Vector3(cos(a) * 0.035, -0.025, 0.030), o + Vector3(cos(a) * 0.055, -0.080 - 0.02 * float(i % 3), 0.040)], [0.014, 0.010, 0.002], hair, Kit.CLOTH, 5)
		var hat: Color = {"heniek": Color(0.42, 0.34, 0.24), "zbyszek": Color(0.24, 0.32, 0.40), "lucyna": Color(0.52, 0.24, 0.30), "rudi": Color(0.28, 0.40, 0.28)}[id]
		k.turn(Vector3(0, 0.200, 0.004), [[0.112, 0.0], [0.116, 0.022], [0.110, 0.030], [0.106, 0.070], [0.070, 0.112], [0.0001, 0.124]], hat, Kit.CLOTH, 22, Vector2(0.92, 1.05), 0.05)
		k.box(Vector3(0.045, 0.222, -0.112), Vector3(0.045, 0.040, 0.012), hat.lightened(0.35), Kit.CLOTH, 0.004)          # a patch
	elif she:                                                         # new glasses
		for e: float in [-1.0, 1.0]:
			var pts: Array = []
			for i in 15:
				pts.append(Vector3(e * 0.0335 + cos(TAU * i / 14.0) * 0.026, 0.162 + sin(TAU * i / 14.0) * 0.021, -0.112))
			k.tube(pts, 0.0024, Color(0.60, 0.16, 0.18), Kit.GLAZE, 6)
		k.tube([Vector3(-0.009, 0.166, -0.114), Vector3(0.009, 0.166, -0.114)], 0.0022, Color(0.60, 0.16, 0.18), Kit.GLAZE, 5)
	else:                                                              # a clean flat cap
		var cap: Color = {"heniek": Color(0.30, 0.44, 0.26), "zbyszek": Color(0.14, 0.20, 0.34), "rudi": Color(0.90, 0.90, 0.88)}[id]
		k.turn(Vector3(0, 0.212, 0.0), [[0.108, 0.0], [0.116, 0.016], [0.108, 0.050], [0.060, 0.072], [0.0001, 0.076]], cap, Kit.CLOTH, 24, Vector2(0.94, 1.08))
		k.ball(Vector3(0, 0.216, -0.124), Vector3(0.070, 0.007, 0.048), cap.darkened(0.12), Kit.CLOTH, 14)
	k.put(n)


func _process(_dt: float) -> void:
	if town.life and town.map == "centre" and _day != town.life.day:
		_day = town.life.day
		_dress_all()


# ------------------------------------------------------------------ talking
func talk(id: String) -> void:
	var life: Node = town.life
	if id == "maria":
		var here: Array = WHO.keys().filter(func(k: String) -> bool: return state(k) == 4)
		var ready_: Array = WHO.keys().filter(func(k: String) -> bool: return state(k) == 3)
		var n := helped()
		town.hud.say("Siostra Maria", [["The door's always open: soup, a bath, clean clothes, and somebody who listens. Do you know anyone who needs that? Some people live by the old hospital.", "Drzwi są zawsze otwarte: zupa, kąpiel, czyste ubranie i ktoś, kto wysłucha. Znasz kogoś, kto tego potrzebuje? Kilka osób mieszka przy starym szpitalu."],
			["They're inside, eating soup. Come and look for them tomorrow!", "Są w środku i jedzą zupę. Zajrzyj do nich jutro!"], ["All four are on their feet again. You didn't walk past. That's the whole secret.", "Cała czwórka stanęła na nogi. Jedno dziecko nie przeszło obok nich obojętnie. To cały sekret."], ["Somebody out there trusts you now. Tell them to come!", "Ktoś już ci zaufał. Powiedz mu, żeby przyszedł!"]][2 if n >= WHO.size() and here.is_empty() else (1 if not here.is_empty() else (3 if not ready_.is_empty() else 0))])
		return
	var q: Dictionary = WHO[id]
	var nm: String = life.People.LIST[id]["name"]
	var s := state(id)
	if s >= 4:
		town.hud.say(nm, q["say"][s])
		return
	if not life.told.has("how_street") and not life.told.has("how_all"):          # first of all: how this works
		town.hud.how("street", talk.bind(id))
		return
	var hearts := "♥ ".repeat(s) + "♡ ".repeat(3 - s)
	var ways: Array = []
	if s == 3:
		ways.append(["Go to St James's church. They'll help you there!", "Idź do kościoła św. Jakuba. Tam ci pomogą!", _to_church.bind(id)])
	ways.append(["Let's play!" if s < 3 else "One more game", "Gramy!" if s < 3 else "Jeszcze jedna partia", town.hud.how.bind("street_" + q["game"], _play.bind(id, mini(3, s + 1)))])
	ways.append(["Tell me about yourself", "Opowiedz mi o sobie", func() -> void: town.hud.say(nm, _tale(id))])
	town.hud.ask(["%s   %s" % [nm, hearts], "%s   %s" % [nm, hearts]], q["say"][s], ways)


func _tale(id: String) -> Array:
	return {"heniek": ["I've slept under every tree in this town. The lime trees are the softest. But in winter all trees are hard.", "Spałem już pod każdym drzewem w tym mieście. Najmilsze są lipy. Ale zimą każde drzewo jest twarde."],
		"zbyszek": ["In the evening I read the numbers on the lamp posts. Number 47's my favourite. It flickers, like me.", "Wieczorami czytam numery na latarniach. Najbardziej lubię czterdziestkę siódemkę. Mruga, tak jak ja."],
		"lucyna": ["The hardest thing isn't the cold. It's when nobody says good morning. You did!", "Najgorszy nie jest chłód. Najgorzej, gdy nikt nie mówi dzień dobry. A ty mówisz!"],
		"rudi": ["People think I'm sleeping. I'm not: I'm training my eyelids for the Olympics.", "Ludzie myślą, że śpię. A ja trenuję powieki na olimpiadę."]}[id]


func _where(id: String) -> Array:
	return {"heniek": ["Park Roth, by the flowers", "Park Roth, przy kwiatach"], "zbyszek": ["outside the museum", "przed muzeum"], "lucyna": ["outside the bookshop on the Rynek", "przed księgarnią na Rynku"], "rudi": ["at the fish stall on the Rynek", "przy straganie z rybami na Rynku"]}[id]


func _play(id: String, level: int) -> void:
	var g: Control = load("res://scripts/%s_game.gd" % WHO[id]["game"]).new()
	g.level = level
	town.hud.play(g, true)


## Beaten (puzzle.gd): another heart
func beaten(id: String, level: int) -> void:
	if state(id) < 3 and level > state(id):
		keep_state(id, level)


func _to_church(id: String) -> void:
	keep_state(id, 4)
	town.life.told["street"]["day_" + id] = town.life.stamp()
	var n := helped()
	var got: int = town.life.won("street", 3 if n >= 4 else (2 if n >= 2 else 1), 14)
	var nm: String = town.life.People.LIST[id]["name"]
	var pl: Array = town.life.People.LIST[id]["pl"]
	town.hud.card(["%s listens to you" % nm, "Słucha cię"], ["%s gets up, picks up the bags, and is quiet for a moment. \"To the church? Me? ...If you say so, I'll try.\" Sleep, and tomorrow look for %s here: %s. From Sister Maria, for a good deed: + %d zł." % [nm, nm, _where(id)[0], got],
		"%s wstaje, zbiera torby i przez chwilę milczy. „Do kościoła? Ja? ...Skoro ty tak mówisz, to spróbuję”. Prześpij się, a jutro poszukaj %s tutaj: %s. Od siostry Marii, za dobry uczynek: + %d zł." % [nm, pl[0], _where(id)[1], got]], "", _dress_all)
