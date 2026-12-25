extends RefCounted
## Everything your flat can hold (asked: raw food, pierogi, mushrooms, honey, bread, preserves... "and then we can decide on some more"): ten shelves of six.
## A name is [English, Polish]. "price" in złoty and "at" (which shop) for what the town already sells; the others have only their names, on empty places on the shelf, until their step of PLAN.md.
## "say": one thing worth knowing. Only what's true.

const SHELVES := [
	["raw", "To cook with", "Do gotowania"], ["bread", "Bread", "Pieczywo"], ["milk", "Milk and cheese", "Mleko i sery"], ["honey", "Honey", "Miód"], ["forest", "From the forest", "Z lasu"],
	["jars", "In jars", "W słoikach"], ["sweets", "Sweets", "Słodycze"], ["cooked", "Cooked at home", "Domowe obiady"], ["silesia", "The Silesian table", "Śląski stół"], ["feasts", "For feast days", "Na święta"],
]
const LIST := {
	"flour": {"name": ["Flour", "Mąka"], "buy": "mąkę", "shelf": "raw", "price": 3, "at": "bakery", "say": ["Flour is grain ground very fine. Without it there'd be no bread, and no pierogi.", "Mąka to bardzo drobno zmielone ziarno. Bez niej nie byłoby chleba ani pierogów."]},
	"eggs": {"name": ["Eggs", "Jajka"], "buy": "jajka", "shelf": "raw", "price": 6, "at": "bakery", "say": ["Put an egg in water: a fresh one sinks, an old one floats.", "Włóż jajko do wody: świeże tonie, a stare pływa."]},
	"potatoes": {"name": ["Potatoes", "Ziemniaki"], "buy": "ziemniaki", "shelf": "raw", "price": 4, "at": "deli", "say": ["Potatoes came to Europe from South America. In Silesia people call them kartofle.", "Ziemniaki przypłynęły do Europy z Ameryki Południowej. Na Śląsku mówi się na nie kartofle."]},
	"chicken": {"name": ["Chicken", "Kurczak"], "buy": "kurczaka", "shelf": "raw", "price": 12, "at": "deli", "say": ["On Sundays many families in Poland eat chicken soup with noodles. It's called rosół.", "W niedzielę w wielu polskich domach je się rosół z kury z makaronem."]},
	"cabbage": {"name": ["Cabbage", "Kapusta"], "shelf": "raw", "gift": "harvest", "say": ["Raw, cooked, fried or sour: without cabbage there's no bigos, no gołąbki and no pierogi for Christmas Eve.", "Surowa, gotowana, smażona i kiszona: bez kapusty nie ma bigosu, gołąbków ani wigilijnych pierogów."]},
	"beetroot": {"name": ["Beetroot", "Buraki"], "shelf": "raw", "gift": "herbs", "say": ["The colour comes off on everything, your fingers too. It makes the red soup, barszcz.", "Farbuje wszystko, palce też. Robi się z nich czerwony barszcz."]},
	"ryebread": {"name": ["Rye bread", "Chleb żytni"], "buy": "chleb żytni", "shelf": "bread", "price": 5, "at": "bakery", "say": ["Dark bread is made of rye. In Poland guests used to be welcomed with bread and salt.", "Ciemny chleb piecze się z żyta. Gości witało się w Polsce chlebem i solą."]},
	"roll": {"name": ["Bread roll", "Bułka"], "buy": "bułkę", "shelf": "bread", "price": 1, "at": "bakery", "say": ["In Polish a bread roll is a bułka. In Silesia you'll also hear żymła.", "To jest bułka. Na Śląsku usłyszysz też słowo żymła."]},
	"challah": {"name": ["Plaited loaf", "Chałka"], "shelf": "bread", "gift": "krysia", "say": ["You plait it like hair, and it's soft and a little sweet. Lovely with butter.", "Zaplata się ją jak warkocz. Jest miękka i trochę słodka. Pyszna z masłem."]},
	"bagel": {"name": ["Twisted bread ring", "Obwarzanek"], "shelf": "bread", "gift": "walenty", "say": ["Two strands twisted into a ring, dipped in hot water, then baked. Kraków is famous for them.", "Dwa wałeczki skręca się w pierścień, zanurza w gorącej wodzie i piecze. Słynie z nich Kraków."]},
	"poppyroll": {"name": ["Poppy-seed roll", "Bułka z makiem"], "shelf": "bread", "gift": "krysia", "say": ["One poppy head holds thousands of tiny seeds.", "W jednej makówce mieszczą się tysiące maleńkich ziarenek."]},
	"crispbread": {"name": ["Crispbread", "Chleb chrupki"], "shelf": "bread", "gift": "wiktor", "say": ["Light, dry, and it keeps for months: good for a rucksack.", "Lekki, suchy i trwały: w sam raz do plecaka."]},
	"milk": {"name": ["Milk", "Mleko"], "buy": "mleko", "shelf": "milk", "price": 3, "at": "deli", "say": ["Leave milk somewhere warm and it goes sour. That's how white cheese begins.", "Mleko zostawione w cieple kwaśnieje. Tak zaczyna się biały ser."]},
	"butter": {"name": ["Butter", "Masło"], "buy": "masło", "shelf": "milk", "price": 5, "at": "deli", "say": ["Shake cream for long enough, and it turns into butter.", "Jeśli długo potrząsasz śmietaną, zamieni się w masło."]},
	"twarog": {"name": ["White cheese", "Twaróg"], "buy": "twaróg", "shelf": "milk", "price": 4, "at": "deli", "say": ["White cheese and potatoes: that's what goes into pierogi ruskie.", "Twaróg i ziemniaki: z tego robi się farsz do pierogów ruskich."]},
	"oscypek": {"name": ["Smoked mountain cheese", "Oscypek"], "shelf": "milk", "gift": "flag", "say": ["Made of sheep's milk by the shepherds in the Tatra mountains, and smoked. Every one has a pattern pressed into it.", "Robią go z owczego mleka bacowie w Tatrach, a potem wędzą. Każdy ma odciśnięty wzór."]},
	"cream": {"name": ["Cream", "Śmietana"], "shelf": "milk", "gift": "ruta", "say": ["Sour cream goes with almost everything here: soup, pierogi, cucumbers, strawberries.", "Śmietana pasuje u nas prawie do wszystkiego: do zupy, pierogów, mizerii i truskawek."]},
	"kefir": {"name": ["Kefir", "Kefir"], "shelf": "milk", "gift": "grzegorz", "say": ["Milk made sour and a little fizzy by tiny living grains. Cold kefir with new potatoes is a summer dinner.", "Mleko ukwaszone przez maleńkie żywe ziarenka, lekko musujące. Zimny kefir z młodymi ziemniakami to letni obiad."]},
	"linden": {"name": ["Linden honey", "Miód lipowy"], "buy": "miód lipowy", "shelf": "honey", "price": 10, "at": "deli", "say": ["Bees make it when the linden trees are in flower. In Polish, July is lipiec: the month of the linden, lipa.", "Pszczoły robią go, kiedy kwitną lipy. Od lipy wziął nazwę lipiec."]},
	"acacia": {"name": ["Acacia honey", "Miód akacjowy"], "shelf": "honey", "gift": "ania", "say": ["It's so clear you can see through it, and it stays runny for a long time.", "Jest tak jasny, że można przez niego patrzeć, i długo pozostaje płynny."]},
	"buckwheat": {"name": ["Buckwheat honey", "Miód gryczany"], "shelf": "honey", "gift": "jerzy", "say": ["Very dark, and so strong that you either love it or you don't. Good with gingerbread.", "Bardzo ciemny i tak mocny, że albo się go kocha, albo nie. Świetny do pierników."]},
	"foresthoney": {"name": ["Forest honey", "Miód leśny"], "shelf": "honey", "gift": "hela", "say": ["Dark honey, which bees gather in the forest.", "Ciemny miód, który pszczoły zbierają w lesie."]},
	"comb": {"name": ["Honeycomb", "Plaster miodu"], "shelf": "honey", "gift": "midsummer", "say": ["Bees build it of wax, in perfect hexagons: that way not a drop of room is wasted.", "Pszczoły budują go z wosku, w idealne sześciokąty: tak nie marnuje się ani odrobina miejsca."]},
	"honeybutter": {"name": ["Creamed honey", "Miód kremowany"], "shelf": "honey", "gift": "doughnuts", "say": ["Honey stirred for so long that it turns white and soft, like butter.", "Miód mieszany tak długo, aż zrobi się biały i miękki jak masło."]},
	"cep": {"name": ["Ceps", "Borowiki"], "shelf": "forest", "wild": true, "say": ["The king of the wood. Dried on a string over the stove, ceps smell of Christmas.", "Król lasu. Suszone na nitce nad piecem borowiki pachną Wigilią."]},
	"bay": {"name": ["Bay boletes", "Podgrzybki"], "shelf": "forest", "wild": true, "say": ["Bay boletes grow under pines and spruces, often until the first frost.", "Podgrzybki rosną pod sosnami i świerkami, często aż do pierwszych mrozów."]},
	"chanterelle": {"name": ["Chanterelles", "Kurki"], "shelf": "forest", "wild": true, "say": ["Chanterelles are hardly ever eaten by worms. Fried with butter and onion, they're a feast.", "Kurki prawie nigdy nie są robaczywe. Smażone na maśle z cebulą to prawdziwa uczta."]},
	"blueberries": {"name": ["Bilberries", "Jagody"], "shelf": "forest", "wild": true, "say": ["Bilberries turn your tongue blue. In much of Poland people say jagody, round Kraków borówki.", "Od jagód robi się niebieski język. W Krakowie mówi się na nie borówki."]},
	"strawberries": {"name": ["Wild strawberries", "Poziomki"], "shelf": "forest", "wild": true, "say": ["Wild strawberries are tiny, but they smell stronger than the big ones.", "Poziomki są malutkie, ale pachną mocniej niż truskawki."]},
	"hazelnuts": {"name": ["Hazelnuts", "Orzechy laskowe"], "shelf": "forest", "wild": true, "say": ["Squirrels know where the hazels are. Leave some for them!", "Wiewiórki dobrze wiedzą, gdzie rośnie leszczyna. Zostaw im trochę!"]},
	"cherries": {"name": ["Cherries in a jar", "Wiśnie w słoiku"], "shelf": "jars", "gift": "hania", "say": ["Sour cherries keep all winter in a jar, and taste of July.", "Wiśnie w słoiku wytrzymają całą zimę i dalej smakują jak lipiec."]},
	"plums": {"name": ["Plum butter", "Powidła śliwkowe"], "shelf": "jars", "gift": "kasia", "say": ["Plums cooked slowly for many hours, without any sugar at all.", "Śliwki smażone powoli przez wiele godzin, wcale bez cukru."]},
	"pears": {"name": ["Pears in a jar", "Gruszki w słoiku"], "shelf": "jars", "gift": "freedom", "say": ["Pears in syrup with a clove or two. Nobody admits to drinking the juice at the end.", "Gruszki w syropie, z goździkiem. Nikt się nie przyznaje, że na końcu wypija sok."]},
	"jam": {"name": ["Strawberry jam", "Dżem truskawkowy"], "shelf": "jars", "gift": "mother", "say": ["Strawberries, sugar and patience. The foam from the top is for the children.", "Truskawki, cukier i cierpliwość. Pianka z wierzchu jest dla dzieci."]},
	"cucumbers": {"name": ["Pickled cucumbers", "Ogórki kiszone"], "shelf": "jars", "gift": "ewa", "say": ["Pickled in salt water with dill and garlic, not in vinegar. They're alive with good bacteria.", "Kiszone w słonej wodzie z koprem i czosnkiem, a nie w occie. Żyją w nich dobre bakterie."]},
	"sauerkraut": {"name": ["Sauerkraut", "Kapusta kiszona"], "shelf": "jars", "gift": "horses", "say": ["Cabbage, salt and time. It's full of vitamin C, so sailors took barrels of it to sea.", "Kapusta, sól i czas. Ma mnóstwo witaminy C, dlatego marynarze zabierali ją w beczkach w morze."]},
	"krowki": {"name": ["Milk fudge", "Krówki"], "buy": "krówki", "shelf": "sweets", "price": 4, "at": "deli", "say": ["Krówka means little cow. The sweets are made of milk and sugar.", "Krówki robi się z mleka i cukru. Stąd ich nazwa."]},
	"applecake": {"name": ["Apple cake", "Szarlotka"], "shelf": "sweets", "gift": "bolek", "say": ["Apples, cinnamon and crumble. Poland grows more apples than almost any country in Europe.", "Jabłka, cynamon i kruszonka. Polska to jeden z największych producentów jabłek w Europie."]},
	"cheesecake": {"name": ["Cheesecake", "Sernik"], "shelf": "sweets", "gift": "iga", "say": ["Polish cheesecake is baked with fresh white cheese. Krakow's has a lattice of pastry on top.", "Polski sernik piecze się z twarogu. Sernik krakowski ma na wierzchu kratkę z ciasta."]},
	"plumcake": {"name": ["Plum cake", "Placek ze śliwkami"], "shelf": "sweets", "gift": "klara", "say": ["Baked on a big tray in September, when the plums are ripe, and cut into squares.", "Piecze się go na dużej blasze we wrześniu, gdy dojrzewają śliwki, i kroi w kwadraty."]},
	"wafers": {"name": ["Wafers", "Wafelki"], "shelf": "sweets", "gift": "nela", "say": ["Thin wafers with chocolate cream in between. Every Polish child has had some in a school bag.", "Cienkie wafle przełożone kremem kakaowym. Chyba każdy miał je kiedyś w szkolnym plecaku."]},
	"kisiel": {"name": ["Fruit kisiel", "Kisiel"], "shelf": "sweets", "gift": "wanda", "say": ["Fruit juice boiled with starch until it wobbles. You drink it warm or eat it with a spoon.", "Sok owocowy gotowany ze skrobią, aż zrobi się gęsty. Można go pić na ciepło albo jeść łyżeczką."]},
	"pierogi": {"name": ["Pierogi", "Pierogi"], "buy": "pierogi", "shelf": "cooked", "price": 8, "at": "milkbar", "say": ["One is a pieróg, two are pierogi. Nobody eats just one, so everybody says pierogi.", "Jeden to pieróg, a dwa to pierogi. Nikt nie je tylko jednego, więc wszyscy mówią: pierogi."]},
	"pancakes": {"name": ["Potato pancakes", "Placki ziemniaczane"], "shelf": "cooked", "gift": "party", "say": ["Grated potatoes, egg and a little flour, fried golden. Some eat them with sour cream, some with sugar.", "Tarte ziemniaki, jajko i trochę mąki, smażone na złoto. Jedni jedzą je ze śmietaną, inni z cukrem."]},
	"golabki": {"name": ["Stuffed cabbage", "Gołąbki"], "shelf": "cooked", "gift": "dorota", "say": ["Rice and meat rolled up in a cabbage leaf, with tomato sauce. The name means little pigeons, but there's no pigeon in them!", "Ryż i mięso zawinięte w liść kapusty, w sosie pomidorowym. Gołębi w nich nie ma, tylko nazwa taka!"]},
	"zurek": {"name": ["Sour rye soup", "Żurek"], "shelf": "cooked", "gift": "adam", "say": ["A sour soup made from fermented rye flour. At Easter it has egg and white sausage in it.", "Kwaśna zupa na zakwasie z mąki żytniej. Na Wielkanoc podaje się ją z jajkiem i białą kiełbasą."]},
	"bigos": {"name": ["Hunter's stew", "Bigos"], "shelf": "cooked", "gift": "party", "say": ["Sauerkraut, meat and mushrooms, cooked for hours. It's even better the day after.", "Kiszona kapusta, mięso i grzyby, gotowane godzinami. Na drugi dzień jest jeszcze lepszy."]},
	"kompot": {"name": ["Fruit kompot", "Kompot"], "shelf": "cooked", "gift": "tomek", "say": ["Fruit boiled in water with a little sugar. In Poland there's a jug of it on the table at almost every dinner.", "Owoce gotowane w wodzie z odrobiną cukru. Dzbanek kompotu stoi u nas na stole prawie przy każdym obiedzie."]},
	"kolocz": {"name": ["Silesian cake", "Kołocz śląski"], "shelf": "silesia", "gift": "party", "say": ["The Silesian wedding cake, with cheese, poppy seed or apple in it, and crumbs on top. Its name is protected in the whole of Europe.", "Śląskie ciasto weselne z serem, makiem albo jabłkami i z posypką. Jego nazwa jest chroniona w całej Europie."]},
	"rolada": {"name": ["Beef roulade", "Rolada śląska"], "shelf": "silesia", "gift": "party", "say": ["Beef rolled round bacon, onion and a pickled cucumber. In Silesia it's what Sunday tastes of.", "Wołowina zawinięta wokół boczku, cebuli i ogórka kiszonego. Na Śląsku tak smakuje niedziela."]},
	"kluski": {"name": ["Silesian dumplings", "Kluski śląskie"], "shelf": "silesia", "gift": "party", "say": ["Silesian dumplings have a hollow in the middle, made with the thumb: that's where the gravy goes.", "Kluski śląskie mają w środku dołek zrobiony kciukiem, żeby zmieścił się sos."]},
	"modra": {"name": ["Red cabbage", "Modra kapusta"], "shelf": "silesia", "gift": "party", "say": ["Modro means blue in Silesian. The red cabbage turns bluish while it cooks.", "Modra znaczy po śląsku niebieska. Czerwona kapusta w czasie gotowania robi się niebieskawa."]},
	"krupniok": {"name": ["Silesian groats sausage", "Krupniok"], "shelf": "silesia", "gift": "zenek", "say": ["A dark sausage with barley groats in it, fried with onion. Every Silesian butcher has a secret recipe.", "Ciemna kiszka z kaszą, smażona z cebulką. Każdy śląski rzeźnik ma na nią swój przepis."]},
	"wodzionka": {"name": ["Bread and garlic soup", "Wodzionka"], "shelf": "silesia", "gift": "grandma", "say": ["Old bread, garlic, fat and hot water: a poor man's soup from Silesia, and wonderful on a cold day.", "Stary chleb, czosnek, tłuszcz i wrzątek: śląska zupa z czasów biedy, wspaniała na mróz."]},
	"paczki": {"name": ["Doughnuts", "Pączki"], "shelf": "feasts", "gift": "igor", "say": ["On Fat Thursday, the last one before Lent, the whole of Poland eats doughnuts filled with rose jam.", "W tłusty czwartek cała Polska je pączki, najlepiej z konfiturą z róży."]},
	"painted": {"name": ["Painted eggs", "Pisanki"], "shelf": "feasts", "gift": "easter", "say": ["In Silesia the pattern is scratched into the colour with a knife, and the egg is called a kroszonka.", "Na Śląsku wzór wydrapuje się nożykiem w farbie, a takie jajko nazywa się kroszonka."]},
	"barszcz": {"name": ["Beetroot soup with little dumplings", "Barszcz z uszkami"], "shelf": "feasts", "gift": "eve", "say": ["The little dumplings in it are called uszka, little ears, because that's what they look like.", "Małe pierożki w barszczu to uszka, bo właśnie tak wyglądają."]},
	"makowki": {"name": ["Poppy-seed pudding", "Makówki"], "shelf": "feasts", "gift": "eve", "say": ["White bread, milk, poppy seed, honey and nuts, in layers. In Silesia there's no Christmas without it.", "Bułka, mleko, mak, miód i bakalie, ułożone warstwami. Bez makówek nie ma na Śląsku Wigilii."]},
	"moczka": {"name": ["Gingerbread sauce", "Moczka"], "shelf": "feasts", "gift": "eve", "say": ["Gingerbread soaked in malt beer with almonds, raisins and dried plums. Every Silesian grandmother says hers is the only right one.", "Piernik namoczony z migdałami, rodzynkami i suszonymi śliwkami. Każda śląska babcia mówi, że tylko jej moczka jest prawdziwa."]},
	"gingerbread": {"name": ["Gingerbread", "Piernik"], "shelf": "feasts", "gift": "stefan", "say": ["Gingerbread is baked with honey and spices. The most famous comes from Toruń.", "Pierniki piecze się z miodem i przyprawami. Najsłynniejsze są z Torunia."]},
}
const SHOPS := {
	"bakery": {"name": ["The bakery", "Piekarnia"], "in": "w piekarni", "who": ["Pani Krysia", "Pani Krysia"], "say": ["Good morning! Everything's still warm. What would you like?", "Dzień dobry! Wszystko jeszcze ciepłe. Co podać?"]},
	"deli": {"name": ["The food shop", "Delikatesy"], "in": "w delikatesach", "who": ["Pan Rysiek", "Pan Rysiek"], "say": ["Good morning! Have a look round, and count your coins slowly.", "Dzień dobry! Rozejrzyj się i spokojnie licz monety."]},
	"milkbar": {"name": ["The milk bar", "Bar mleczny"], "in": "w barze mlecznym", "who": ["Pani Bożenka", "Pani Bożenka"], "say": ["Pierogi, fresh from the pot! Next, please!", "Pierogi prosto z garnka! Następny, proszę!"]},
}
## How your home grows: [how many foods, what it's called]
const HOMES := [[0, "The empty flat", "Puste mieszkanie"], [6, "The first shelf", "Pierwsza półka"], [15, "The pantry", "Spiżarnia"], [35, "The kitchen", "Kuchnia"], [60, "The feast", "Uczta"]]


## What you can get so far: bought, given by a friend, or picked in the forest
static func ready() -> Array:
	return LIST.keys().filter(func(k: String) -> bool: return LIST[k].has("price") or LIST[k].has("gift") or LIST[k].has("wild"))


static func on(shelf: String) -> Array:
	return LIST.keys().filter(func(k: String) -> bool: return LIST[k]["shelf"] == shelf)


static func sold(shop: String) -> Array:
	return LIST.keys().filter(func(k: String) -> bool: return LIST[k].get("at", "") == shop)


static func home(n: int) -> int:
	var out := 0
	for i in HOMES.size():
		if n >= HOMES[i][0]:
			out = i
	return out
