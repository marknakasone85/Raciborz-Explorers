extends RefCounted
## Polish first, English if you like (asked, and it's "kind of key to this"): Profile.data["lang"] is "pl" or "en".
## New lines are written in both languages side by side, [English, Polish]: Words.pick([en, pl]) or Words.two(en, pl); Words.other() is the one you didn't choose, for learning words.
## PL is for what's left from the original game, whose lines are looked up by their English (Words.of).

const PL := {
	"Friend": "Przyjaciel",
	"Ask friends for a code": "Pytaj przyjaciół o kod",
	"The chapel of St Thomas": "Kaplica św. Tomasza",
	"The castle": "Zamek",
	"Shift": "Shift",
	"run": "bieg",
	"Church of the Assumption": "Kościół Wniebowzięcia NMP",
	"The station": "Dworzec",
	"The old hospital, ul. Bema": "Stary szpital, ul. Bema",
	"Getting the game ready on this computer": "Przygotowuję grę na tym komputerze",
	"Only the first time: a minute or two. It may stand still for a moment now and then; that's all right.": "Tylko za pierwszym razem: minuta lub dwie. Czasem coś na chwilę zamrze i to nic złego.",
	"Lost the connection to the host. Going back in by itself...": "Utracono połączenie z gospodarzem. Wracam sam...",
	"No answer from that game (%d tries). If their computer is still loading the town, wait until they're walking about and try again. %s": "Ta gra nie odpowiada (prób: %d). Jeśli ich komputer jeszcze wczytuje miasto, poczekaj, aż zaczną chodzić, i spróbuj znowu. %s",
	"The castle brewery": "Browar Zamkowy",
	"F   Climb down": "F   Zejdź na dół",
	"The pub": "Piwiarnia",
	"The restaurant": "Restauracja",
	"Your house": "Twój dom",
	"The Rynek": "Rynek",
	"The long bridge over the Ulga canal": "Długi most na Kanale Ulga",
	"The flooded gravel pits": "Zalane żwirownie",
	"The arboretum: the hedge maze": "Arboretum: labirynt",
	"The arboretum: the zoo and the Shady Pond": "Arboretum: mini zoo i Staw Cienisty",
	"The Ulga canal, south": "Kanał Ulga, na południu",
	"The bakery": "Piekarnia",
	"The milk bar": "Bar mleczny",
	"The photo shop": "Zakład fotograficzny", "The science centre SOWA": "Centrum nauki SOWA", "The museum": "Muzeum", "The indoor pools": "Kryta pływalnia", "The observatory": "Obserwatorium", "The school": "Szkoła", "The Strzecha": "Strzecha", "The beekeeper's": "U pszczelarza",
	"The delicatessen": "Delikatesy",
	"The bookshop": "Księgarnia",
	"St James's church": "Kościół św. Jakuba",
	"The Church of the Assumption": "Kościół Wniebowzięcia NMP",
	"Racibórz was the seat of its own dukes from the 1200s. The castle is older than the town's charter.": "Racibórz od XIII wieku miał własnych książąt. Zamek jest starszy niż prawa miejskie.",
	"The chapel of St Thomas in the castle was built around 1290. They call it the pearl of Silesian Gothic.": "Kaplicę św. Tomasza na zamku zbudowano około 1290 roku. Nazywają ją perłą śląskiego gotyku.",
	"The poet Joseph von Eichendorff was born in 1788 at Łubowice, a few kilometres down the river.": "Poeta Joseph von Eichendorff urodził się w 1788 roku w Łubowicach, kilka kilometrów w dół rzeki.",
	"The column on the Rynek, with Our Lady at the top of it, was carved in the 1720s.": "Kolumnę na Rynku, z Matką Boską na szczycie, wyrzeźbiono w latach dwudziestych XVIII wieku.",
	"After the war most of the middle of the town was rubble. People came from everywhere to build it again.": "Po wojnie większość śródmieścia była gruzem. Ludzie przyjechali zewsząd, żeby je odbudować.",
	"The Oder begins to be a river for boats here. For centuries everything heavy came and went by water.": "Tu Odra zaczyna być rzeką dla łodzi. Przez wieki wszystko, co ciężkie, przypływało i odpływało wodą.",
	"On THIS Mac: System Settings > Privacy & Security > Local Network, switch Racibórz Explorers off and on again, then quit the game and open it again.%s If that isn't it: the same on the host's Mac, or the host's firewall must let the game in. (A router's guest Wi-Fi does this too.)": "Na TYM Macu: Ustawienia systemowe > Prywatność i ochrona > Sieć lokalna: wyłącz i włącz Odkrywców Raciborza, potem zamknij grę i otwórz ją jeszcze raz.%s Jeśli to nie to: zrób to samo na Macu gospodarza albo przepuść grę przez jego zaporę. (Sieć Wi-Fi dla gości też tak robi.)",
	"On THIS computer: let Racibórz Explorers through the firewall (private networks).%s On the host's computer: a Mac needs Local Network switched on for Racibórz Explorers, a PC needs the game let through its firewall. (A router's guest Wi-Fi does this too.)": "Na TYM komputerze: przepuść Odkrywców Raciborza przez zaporę (sieci prywatne).%s U gospodarza: na Macu włącz grę w ustawieniach „Sieć lokalna”, na PC przepuść ją przez zaporę. (Sieć Wi-Fi dla gości też tak robi.)",
	" A VPN is on on this computer: switch it off while you play.": " Na tym komputerze działa VPN: wyłącz go na czas gry.",
	" Switch off any VPN.": " Wyłącz VPN, jeśli go masz.",
	"Lost the connection to the host. If their game is still going, join again: you keep your things.": "Połączenie z gospodarzem przerwane. Jeśli jego gra jeszcze trwa, dołącz ponownie: zachowasz swoje rzeczy.",
	"The host closed the game.": "Gospodarz zamknął grę.",
	"Too many wrong codes. Wait a minute, then try again.": "Za dużo błędnych kodów. Poczekaj minutę i spróbuj znowu.",
	"Wrong code. It's on the host's screen (Esc shows it in a game).": "Zły kod. Jest na ekranie gospodarza (Esc pokazuje go w grze).",
	"Wrong code: this host asks for one. It's on the host's screen (Esc shows it in a game).": "Ten gospodarz prosi o kod. Jest na jego ekranie (Esc pokazuje go w grze).",
	"That town is full (%d players).": "To miasto jest pełne (graczy: %d).",
	"That game is a different version. Put the newest one on both computers (theirs is %s).": "Ta gra ma inną wersję. Zainstalujcie najnowszą na obu komputerach (u gospodarza jest %s).",
	"This Mac is keeping the game off your Wi-Fi. If it's asking whether Racibórz Explorers may find devices on your local network, press Allow. If not: System Settings > Privacy & Security > Local Network, switch on Racibórz Explorers.": "Ten Mac nie wpuszcza gry do sieci Wi-Fi. Jeśli pyta, czy Odkrywcy Raciborza może znajdować urządzenia w sieci lokalnej, naciśnij Pozwól. Jeśli nie pyta: Ustawienia systemowe > Prywatność i ochrona > Sieć lokalna, włącz Odkrywców Raciborza.",
	"This computer is keeping the game off your network. Let Racibórz Explorers through its firewall (private networks).": "Ten komputer nie wpuszcza gry do sieci. Przepuść Odkrywców Raciborza przez zaporę (sieci prywatne).",
	"Connecting to %s...": "Łączę z %s...",
	"Couldn't host. Is the game already open in another window?": "Nie udało się otworzyć gry. Czy nie jest już otwarta w innym oknie?",
	"That game is too long ago. Join it from the list.": "Ta gra była za dawno. Dołącz do niej z listy.",
	"Type the host's address, like 192.168.1.20 (it's on the host's screen).": "Wpisz adres gospodarza, na przykład 192.168.1.20 (jest na jego ekranie).",
	"Couldn't start connecting to %s.": "Nie udało się połączyć z %s.",
	"No answer yet. Trying again... (try %d)": "Jeszcze nie odpowiada. Próbuję znowu... (próba %d)",
	"This computer isn't on a Wi-Fi or home network.": "Ten komputer nie jest w żadnej sieci Wi-Fi ani domowej.",
}
static var _patterns: Array = []


static func pick(q: Array) -> String:
	return str(q[1] if lang() == "pl" else q[0])


static func other(q: Array) -> String:
	return str(q[0] if lang() == "pl" else q[1])


static func two(en: String, pl: String) -> String:
	return pl if lang() == "pl" else en


static func lang() -> String:
	return str(Profile.data.get("lang", "pl"))


## The line in the chosen language
static func of(s: String) -> String:
	if s == "" or lang() != "pl":
		return s
	if PL.has(s):
		return PL[s]
	if _patterns.is_empty():
		for k: String in PL:
			if "%d" in k or "%s" in k:
				var re := RegEx.new()
				var p := "^" + _escape(k).replace("%%", "%").replace("%d", "(-?\\d+)").replace("%s", "(.+?)") + "$"
				if re.compile(p) == OK:
					_patterns.append([re, PL[k]])
	for q: Array in _patterns:
		var m: RegExMatch = (q[0] as RegEx).search(s)
		if m:
			var parts: Array = []
			for i in range(1, m.get_group_count() + 1):
				parts.append(of(m.get_string(i)))
			var out: String = q[1]
			for v: String in parts:                  # (fill in each %d or %s in turn)
				var at := mini(out.find("%d") if out.find("%d") >= 0 else 99999, out.find("%s") if out.find("%s") >= 0 else 99999)
				if at >= out.length():
					break
				out = out.substr(0, at) + v + out.substr(at + 2)
			return out.replace("%%", "%")
	return s


static func _escape(s: String) -> String:
	var out := ""
	for c in s:
		out += ("\\" + c) if c in ".^$*+?()[]{}|\\" else c
	return out


## Every fixed line on every screen in Polish too (Godot translates a label whose whole text matches)
static func setup() -> void:
	var t := Translation.new()
	t.locale = "pl"
	for k: String in PL:
		if not ("%d" in k or "%s" in k):
			t.add_message(k, PL[k])
	TranslationServer.add_translation(t)
	TranslationServer.set_locale(lang())
