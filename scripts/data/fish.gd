extends RefCounted
## The fish of the canal and the Oder. "bait": what each takes (worm, corn, spoon, twister); "deep": 0 near the top, 1 in the middle, 2 at the bottom; "weeds": it hides there; "min": shorter ones go back (the sizes of the anglers' rules: pike and zander
## 50 cm, catfish 70, perch 20 as in the Racibórz club's competitions; the rest differ from water to water); "safe": always goes back; "kg": złoty for a kilo; "pull": how hard it fights; col: back, belly, fins; "tall": how high the body is for its length.

const LIST := {
	"bleak": {"name": ["Bleak", "Ukleja"], "in": ["canal", "oder"], "cm": [10, 17], "min": 0, "bait": ["worm"], "deep": 0, "pull": 0.15, "kg": 30, "col": ["5d8a96", "eef4f4", "c9d2d0"], "tall": 0.20, "say": ["Little silver fish that live in big shoals just under the surface.", "Małe srebrne rybki. Pływają wielkimi stadami tuż pod powierzchnią."]},
	"roach": {"name": ["Roach", "Płoć"], "in": ["canal", "oder"], "cm": [14, 32], "min": 15, "bait": ["worm", "corn"], "deep": 1, "pull": 0.25, "kg": 20, "col": ["5f7d84", "f0f2ee", "d9542c"], "tall": 0.30, "say": ["You know it by its red eye and red fins. Every angler in Poland began with a roach.", "Poznasz ją po czerwonym oku i czerwonych płetwach. Chyba każdy wędkarz zaczynał od płoci."]},
	"bream": {"name": ["Bream", "Leszcz"], "in": ["canal", "oder"], "cm": [25, 55], "min": 0, "bait": ["corn", "worm"], "deep": 2, "pull": 0.40, "kg": 14, "col": ["6e6a4c", "d8cf9c", "6a6a62"], "tall": 0.42, "say": ["Flat as a plate. It digs in the mud with a mouth that slides out like a little trunk.", "Płaski jak talerz. Szuka jedzenia w mule, a jego pyszczek wysuwa się jak mała trąbka."]},
	"perch": {"name": ["Perch", "Okoń"], "in": ["canal", "oder"], "cm": [15, 36], "min": 20, "bait": ["worm", "spoon"], "deep": 1, "weeds": true, "pull": 0.35, "kg": 28, "col": ["6b7d3a", "e9e6c4", "e0602a"], "tall": 0.31, "bars": true, "say": ["Green with dark stripes, and a back fin with sharp spines. Careful!", "Zielony w ciemne paski, z kolczastą płetwą na grzbiecie. Uwaga na palce!"]},
	"tench": {"name": ["Tench", "Lin"], "in": ["canal"], "cm": [22, 48], "min": 30, "bait": ["worm", "corn"], "deep": 2, "weeds": true, "pull": 0.50, "kg": 26, "col": ["4d5f26", "b59a3c", "3c4424"], "tall": 0.32, "say": ["Golden green and slippery, with tiny scales. It loves quiet water full of plants.", "Złotozielony i śliski, ma maleńkie łuski. Lubi spokojną, zarośniętą wodę."]},
	"carp": {"name": ["Carp", "Karp"], "in": ["canal"], "cm": [28, 72], "min": 35, "bait": ["corn"], "deep": 2, "pull": 0.70, "kg": 22, "col": ["7a5c28", "dcb35c", "8a4a24"], "tall": 0.36, "say": ["In Poland carp is eaten on Christmas Eve. Some people keep a scale in their purse, so that money never runs out.", "Karpia je się w Wigilię. Niektórzy noszą w portfelu jego łuskę, żeby pieniędzy nigdy nie zabrakło."]},
	"pike": {"name": ["Pike", "Szczupak"], "in": ["canal", "oder"], "cm": [38, 92], "min": 50, "bait": ["spoon"], "deep": 1, "weeds": true, "pull": 0.80, "kg": 26, "col": ["55662c", "e8e4c0", "9a6a34"], "tall": 0.17, "spots": true, "say": ["It waits among the weeds without moving, then shoots out like an arrow. It has hundreds of teeth.", "Czeka bez ruchu w wodorostach, a potem rusza jak strzała. Ma setki zębów."]},
	"zander": {"name": ["Zander", "Sandacz"], "in": ["oder"], "cm": [36, 82], "min": 50, "bait": ["twister"], "deep": 2, "pull": 0.70, "kg": 34, "col": ["6c705a", "eceade", "8a8a78"], "tall": 0.20, "bars": true, "say": ["It hunts at dusk: its big glassy eyes see in dark water. Cooks say it's one of the best fish there are.", "Poluje o zmroku, bo jego wielkie szkliste oczy widzą w ciemnej wodzie. Kucharze bardzo go cenią."]},
	"catfish": {"name": ["Catfish", "Sum"], "in": ["oder"], "cm": [55, 150], "min": 70, "bait": ["worm", "twister"], "deep": 2, "pull": 1.0, "kg": 16, "col": ["3a3a34", "c9c2a8", "2e2e2a"], "tall": 0.19, "beard": true, "say": ["Poland's biggest river fish: it can grow longer than two metres. It feels its way with six whiskers.", "Największa ryba polskich rzek: bywa dłuższy niż dwa metry. Drogę wyczuwa sześcioma wąsami."]},
	"bitterling": {"name": ["Bitterling", "Różanka"], "in": ["canal"], "cm": [5, 8], "min": 0, "safe": true, "bait": ["worm"], "deep": 1, "weeds": true, "pull": 0.08, "kg": 0, "col": ["5c8a9a", "f2d2d6", "e07a6a"], "tall": 0.40, "say": ["Tiny, pink and rare: it lays its eggs inside living mussels! It always goes straight back.", "Maleńka, różowa i rzadka: składa ikrę do żywych małży! Zawsze od razu ją wypuszczamy."]},
}
const BAITS := {"worm": ["Worm", "Robak"], "corn": ["Sweetcorn", "Kukurydza"], "spoon": ["Spoon", "Błystka"], "twister": ["Twister", "Twister"]}


static func weight(id: String, cm: int) -> float:                 # kilos, roughly right for the shape
	return pow(cm / 100.0, 3.0) * 30.0 * (float(LIST[id]["tall"]) + 0.05)


static func worth(id: String, cm: int) -> int:
	return clampi(roundi(weight(id, cm) * float(LIST[id]["kg"])), 1, 40)


## May you keep it?
static func ok(id: String, cm: int) -> bool:
	return not LIST[id].get("safe", false) and cm >= int(LIST[id]["min"])
