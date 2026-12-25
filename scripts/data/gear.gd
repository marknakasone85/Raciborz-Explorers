extends RefCounted
## Things to earn money with (asked: "the fishing rod could be something you buy at a shop in the village, and the same with the camera... keep them at your house or carry them around, maybe some limit of items you can carry").
## price, where it's sold ("photo", "tackle"), space: how much room it takes on your back. "in": it lives inside another thing and takes none. Your back holds ROOM, with the rucksack BIG.

const ROOM := 4
const BIG := 7
const LIST := {
	"camera": {"name": ["Camera", "Aparat"], "price": 24, "at": "photo", "space": 1, "say": ["C lifts it to your eye. Pan Edek buys good pictures.", "C podnosi go do oka. Pan Edek kupuje dobre zdjęcia."]},
	"rod": {"name": ["Fishing rod", "Wędka"], "price": 20, "at": "tackle", "space": 2, "say": ["Long and springy. With this you catch fish from a jetty.", "Długa i sprężysta. Łowi się nią ryby z pomostu."]},
	"net": {"name": ["Landing net", "Podbierak"], "price": 12, "at": "tackle", "space": 1, "say": ["You lift heavy fish out of the water with it. Without one they slip off.", "Wyjmuje się nim z wody ciężkie ryby. Bez niego się zrywają."]},
	"box": {"name": ["Tackle box", "Pudełko z przynętą"], "price": 5, "at": "tackle", "space": 1, "say": ["Worms and sweetcorn, always fresh. Most fish like one or the other.", "Zawsze świeże robaki i kukurydza. Większość ryb lubi jedno albo drugie."]},
	"spoon": {"name": ["Spoon lure", "Błystka"], "price": 9, "at": "tackle", "space": 0, "in": "box", "say": ["It glitters like a little fish. Pike and perch go for it.", "Błyszczy jak mała rybka. Nabierają się na nią szczupaki i okonie."]},
	"twister": {"name": ["Rubber twister", "Twister"], "price": 9, "at": "tackle", "space": 0, "in": "box", "say": ["A rubber tail that wriggles along the bottom. For zander.", "Gumowy ogonek, który wije się przy dnie. Na sandacza."]},
	"rucksack": {"name": ["Big rucksack", "Duży plecak"], "price": 35, "at": "tackle", "space": 0, "say": ["Now you can carry everything at once!", "Teraz zmieścisz wszystko naraz!"]},
}
