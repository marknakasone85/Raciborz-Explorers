extends RefCounted
## Things for your flat (asked: "shops with things for the flat... you choose where each thing stands"). from: whose stall in the yard market: "gosia" (pottery and plants), "hubert" (furniture), "alojzy" (no money: he swaps, for jars). kind: which places suit it.
const LIST := {
	"vase": {"name": ["Vase from Bolesławiec", "Wazon z Bolesławca"], "from": "gosia", "price": 12, "kind": "small", "say": ["White clay, blue dots: stamped by hand with a little sponge. Bolesławiec has made pots like this for centuries.", "Biała glina i niebieskie kropki, stemplowane ręcznie gąbeczką. W Bolesławcu robi się takie naczynia od wieków."]},
	"teapot": {"name": ["Teapot from Bolesławiec", "Czajniczek z Bolesławca"], "from": "gosia", "price": 15, "kind": "small", "say": ["For linden tea with raspberry juice, when it's cold outside.", "Na herbatę lipową z sokiem malinowym, gdy na dworze mróz."]},
	"cockerel": {"name": ["Painted cockerel", "Malowany kogut"], "from": "gosia", "price": 9, "kind": "small", "say": ["A cockerel on the windowsill wakes nobody. This one's made of clay.", "Kogut na parapecie nikogo nie budzi. Ten jest z gliny."]},
	"plates": {"name": ["Three plates for the wall", "Trzy talerze na ścianę"], "from": "gosia", "price": 16, "kind": "wall", "say": ["In a proper kitchen the best plates hang on the wall.", "W porządnej kuchni najładniejsze talerze wiszą na ścianie."]},
	"monstera": {"name": ["Monstera", "Monstera"], "from": "gosia", "price": 14, "kind": "floor", "say": ["It has holes in its leaves so that the light gets through to the lower ones.", "Ma dziury w liściach, żeby światło dochodziło też do tych niższych."]},
	"armchair": {"name": ["Armchair", "Fotel"], "from": "hubert", "price": 34, "kind": "floor", "say": ["An armchair like the ones in every Polish flat in the 1960s. They're in fashion again.", "Taki fotel stał w latach sześćdziesiątych w co drugim polskim mieszkaniu. Znów jest modny."]},
	"lamp": {"name": ["Floor lamp", "Lampa stojąca"], "from": "hubert", "price": 22, "kind": "floor", "say": ["For reading in the evening. It comes on by itself at dusk.", "Do czytania wieczorem. Sama zapala się o zmroku."]},
	"clock": {"name": ["Grandfather clock", "Zegar stojący"], "from": "hubert", "price": 40, "kind": "floor", "say": ["Its pendulum is as long as it has to be for exactly one second.", "Jego wahadło jest akurat tak długie, żeby odmierzać sekundy."]},
	"books": {"name": ["Bookcase", "Regał z książkami"], "from": "hubert", "price": 28, "kind": "floor", "say": ["The books came with it. Pan Hubert says nobody counted them.", "Książki były w środku. Pan Hubert mówi, że nikt ich nie liczył."]},
	"aquarium": {"name": ["Aquarium", "Akwarium"], "from": "hubert", "price": 38, "kind": "floor", "say": ["Three goldfish. They do remember you: longer than three seconds, too.", "Trzy złote rybki. One cię pamiętają, i to dłużej niż trzy sekundy."]},
	"rug": {"name": ["Striped rug", "Dywan w pasy"], "from": "hubert", "price": 18, "kind": "rug", "say": ["Stripes in the colours of Łowicz, woven on a loom.", "Pasy w łowickich kolorach, tkane na krośnie."]},
	"gramophone": {"name": ["Gramophone", "Gramofon"], "from": "alojzy", "jars": 4, "kind": "floor", "say": ["No plug and no battery: you wind it up with a handle.", "Bez wtyczki i bez baterii: nakręca się go korbką."]},
	"globe": {"name": ["Globe", "Globus"], "from": "alojzy", "jars": 2, "kind": "small", "say": ["Find Racibórz: go up the Oder, almost to its beginning.", "Znajdź Racibórz: płyń Odrą w górę, prawie do samego źródła."]},
	"cuckoo": {"name": ["Cuckoo clock", "Zegar z kukułką"], "from": "alojzy", "jars": 3, "kind": "wall", "say": ["The cuckoo's late, but it means well.", "Kukułka się spóźnia, ale ma dobre chęci."]},
	"train": {"name": ["Toy train", "Kolejka"], "from": "alojzy", "jars": 3, "kind": "rug", "say": ["It goes round and round, like the narrow-gauge railway to Rudy once did, only smaller.", "Jeździ w kółko, trochę jak dawna wąskotorówka do Rud, tylko mniejsza."]},
	"guitar": {"name": ["Guitar", "Gitara"], "from": "alojzy", "jars": 3, "kind": "floor", "say": ["One string's missing. Pan Alojzy says that makes it easier.", "Brakuje jednej struny. Pan Alojzy mówi, że tak jest łatwiej."]},
}
## Places in the flat: [kind, v (across: times s, which side the door's on, if the fourth is 1), how high, u (how far in), times s?, which way it looks: degrees]
const SPOTS := {
	"f1": ["floor", -3.15, 0.018, 3.62, 1, 55.0], "f2": ["floor", -2.75, 0.018, 7.9, 1, 90.0], "f3": ["floor", 2.75, 0.018, 7.9, 1, -90.0], "f4": ["floor", 2.70, 0.018, 4.0, 1, -60.0], "f5": ["floor", -2.80, 0.018, 5.6, 1, 90.0],
	"s1": ["small", -2.35, 0.898, 10.05, 0, 180.0], "s2": ["small", 1.55, 0.898, 10.05, 0, 180.0], "s3": ["small", 0.72, 0.771, 6.02, 0, 180.0], "s4": ["small", -0.70, 0.771, 5.98, 0, 180.0],
	"w1": ["wall", 1.0, 2.80, 5.2, 1, 0.0], "w2": ["wall", 1.0, 2.80, 8.0, 1, 0.0], "w3": ["wall", -1.0, 2.80, 5.2, 1, 0.0], "w4": ["wall", -1.0, 2.80, 8.0, 1, 0.0],
	"r1": ["rug", 0.0, 0.019, 2.75, 0, 0.0], "r2": ["rug", 0.0, 0.019, 8.45, 0, 0.0],
}
