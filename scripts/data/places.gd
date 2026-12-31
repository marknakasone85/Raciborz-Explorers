extends RefCounted
## The places on the map: [map file, [English, Polish], x, z, which way you look when you get there (0 north, 90 east), [a line about it, in Polish]]. The first visit to each pays a little.
## Their lines are true (from the original game, whose sources are in its files). BOOK: what the books in the bookshop say.

const LIST := [
	["centre", ["The Rynek", "Rynek"], -6.0, 44.0, 0.0, ["The market square, with the column of Our Lady from the 1720s.", "Główny plac miasta. Na środku stoi kolumna z Matką Boską z lat dwudziestych XVIII wieku."]],
	["centre", ["St James's church", "Kościół św. Jakuba"], 22.0, -39.0, 80.0, ["The Dominicans' old church on the Rynek. The door's open.", "Stary kościół dominikanów przy Rynku. Drzwi są otwarte."]],
	["centre", ["The Church of the Assumption", "Kościół Wniebowzięcia NMP"], 12.0, 104.0, 100.0, ["The parish church, the oldest in the town. You can go in, and up the tower.", "Kościół farny, najstarszy w mieście. Możesz wejść do środka i na wieżę."]],
	["centre", ["ul. Długa", "Ulica Długa"], -128.0, 30.0, -68.0, ["Long Street: the street of shops.", "Ulica pełna sklepów. Naprawdę jest długa!"]],
	["centre", ["The courtyard behind the Rynek", "Podwórko za Rynkiem"], 55.0, 38.0, 0.0, ["Flats all round, a ping-pong table in the middle, and it smells of pierogi.", "Dookoła bloki, pośrodku stół do ping-ponga i pachnie pierogami."]],
	["centre", ["The yard market", "Targ w podwórku"], -92.0, 77.0, 180.0, ["Clothes, pots, furniture, and a man who only takes jars.", "Ubrania, garnki, meble i pan, który przyjmuje tylko słoiki."]],
	["centre", ["Pani Jadzia's garden", "Ogródek pani Jadzi"], -111.0, 764.5, 180.0, ["Cabbages, beans, an apple tree and very many jars.", "Kapusta, fasola, jabłoń i bardzo dużo słoików."]],
	["centre", ["The museum", "Muzeum"], -207.0, -122.0, -32.0, ["In an old nuns' church, with a real mummy from Egypt. The door's open.", "W dawnym kościele sióstr dominikanek. W środku jest prawdziwa egipska mumia. Drzwi są otwarte."]],
	["centre", ["The Zamkowy bridge", "Most Zamkowy"], 172.0, -248.0, 25.0, ["Over the Oder, to the castle.", "Przez Odrę, prosto do zamku."]],
	["centre", ["The Matka Polka monument", "Pomnik Matki Polki"], 118.0, -232.5, 0.0, ["A mother of bronze, 6.7 metres high, by the bridge. She was put together from thirty pieces.", "Matka z brązu przy moście, wysoka na 6,7 metra. Złożono ją z trzydziestu części."]],
	["centre", ["The Piast castle", "Zamek Piastowski"], 48.0, -392.0, 8.0, ["The dukes of Racibórz lived here. The chapel of St Thomas is open.", "Tu mieszkali książęta raciborscy. Kaplica św. Tomasza jest otwarta."]],
	["centre", ["The castle brewery", "Browar Zamkowy"], 44.5, -450.5, -30.0, ["Great copper kettles. There's been a brewery here since at least 1567.", "Wielkie miedziane kotły. Browar działał tu już w 1567 roku."]],
	["centre", ["The old open-air theatre", "Stary amfiteatr"], -26.4, -357.4, -105.0, ["A little open-air theatre by the river. Pan Gustaw plays with his puppets here.", "Mały amfiteatr nad rzeką. Pan Gustaw pokazuje tu teatrzyk kukiełek."]],
	["centre", ["The H2Ostróg pools", "Baseny H2Ostróg"], -19.0, -645.6, -55.0, ["Behind the castle. The indoor pools are open all year. From April to September there are slides, a water castle and lily pads outside, too.", "Za zamkiem. Kryta pływalnia działa cały rok, a od kwietnia do września czekają też zjeżdżalnie, wodny zamek i liście lilii na dworze."]],
	["centre", ["The science centre SOWA", "Centrum nauki SOWA"], -1041.0, 868.0, 90.0, ["Racibórz has a small science centre: everything in it may be touched.", "Racibórz ma małe centrum nauki. Wszystkiego wolno tu dotykać."]],
	["centre", ["The observatory", "Obserwatorium"], -980.0, 886.0, 0.0, ["A yellow wooden house that has listened to the Earth since 1929.", "Żółty drewniany dom, który od 1929 roku słucha Ziemi."]],
	["centre", ["The station", "Dworzec"], 401.0, 241.0, 58.0, ["The new station, open since 2024.", "Nowy dworzec, otwarty w 2024 roku."]],
	["centre", ["The prison tower", "Baszta Więzienna"], 38.0, 328.0, -58.0, ["A tower from 1574, and a piece of the old town wall.", "Baszta z 1574 roku i kawałek dawnych murów miejskich."]],
	["centre", ["Park Roth", "Park Roth"], -170.0, 752.0, 0.0, ["A pond with fountains, a stage, and the twin towns' coats of arms.", "Staw z fontannami, scena i herby miast partnerskich."]],
	["centre", ["The playground", "Plac zabaw"], -245.7, 671.8, 180.0, ["Swings, three slides, a seesaw, hopscotch, and somebody who's always up for tag.", "Huśtawki, trzy zjeżdżalnie, klasy i ktoś, kto zawsze ma ochotę na berka."]],
	["centre", ["The old hospital", "Stary szpital"], -38.0, 622.0, -140.0, ["Red brick from long ago, in ul. Bema. It stands empty, but cats live round it.", "Stary budynek z czerwonej cegły przy ulicy Bema. Stoi pusty, ale mieszkają tu koty."]],
	["centre", ["The allotments", "Ogródki działkowe"], -694.0, -462.5, 0.0, ["Huts, cherry trees and beans. One of the plots is yours!", "Altanki, wiśnie i fasola. Jedna z działek jest twoja!"]],
	["centre", ["The Strzecha culture house", "Dom Kultury „Strzecha”"], -690.0, -470.0, 65.0, ["Poles in Racibórz met here when the town belonged to Germany.", "Tu spotykali się raciborscy Polacy, gdy miasto należało do Niemiec."]],
	["centre", ["The water tower", "Wieża ciśnień"], -48.0, 1172.0, 116.0, ["Eight sides of brick in ul. 1 Maja.", "Ośmioboczna, ceglana wieża przy ulicy 1 Maja."]],
	["centre", ["St Nicholas's church", "Kościół św. Mikołaja"], -664.0, -618.0, -43.0, ["Red brick and one tall tower, from 1902, in Stara Wieś.", "Czerwona cegła i jedna wysoka wieża, z 1902 roku. Stara Wieś."]],
	["centre", ["St John the Baptist's church", "Kościół św. Jana Chrzciciela"], 296.0, -616.0, -41.0, ["The big church over the river, in Ostróg, from the 1860s.", "Duży kościół za rzeką, na Ostrogu, z lat sześćdziesiątych XIX wieku."]],
	["centre", ["The Sacred Heart church", "Kościół Najświętszego Serca"], -826.0, 994.0, -122.0, ["A round church with a dome, from 1935.", "Okrągły kościół z kopułą, z 1935 roku."]],
	["centre", ["St Paschal's church", "Kościół św. Paschalisa"], 954.0, 794.0, 180.0, ["The Franciscans' church in Płonia. Paschal was a shepherd before he became a friar.", "Kościół franciszkanów w Płoni. Święty Paschalis był pasterzem, zanim został zakonnikiem."]],
	["centre", ["The Pentecostal church", "Kościół zielonoświątkowy"], 706.0, -636.0, 100.0, ["In ul. Cecylii, a quiet street in Ostróg. Other Christians pray here, with a lot of singing.", "Przy ulicy Cecylii, w spokojnej części Ostroga. Modlą się tu zielonoświątkowcy, i to ze śpiewem."]],
	["centre", ["The Pieczka square", "Skwer ks. Pieczki"], 37.0, 143.0, 0.0, ["A little square behind the parish church, named after one of the town's priests.", "Mały skwer za farą, nazwany imieniem raciborskiego księdza."]],
	["centre", ["The castle park", "Park Zamkowy"], -290.0, -690.0, 90.0, ["Old trees behind the pools. In here it's quiet, except for the woodpeckers.", "Stare drzewa za basenami. Cicho tu, tylko dzięcioły stukają."]],
	["east", ["The bridge over the Ulga canal", "Most nad Kanałem Ulga"], -545.0, -1265.0, 99.0, ["The canal leads the Oder's floods round the town.", "Kanał prowadzi wodę powodziową bokiem, żeby omijała miasto."]],
	["east", ["Obora", "Obora"], -155.5, -1141.0, 120.0, ["The forest quarter: this way to the arboretum.", "Leśna dzielnica. Tędy idzie się do arboretum."]],
	["east", ["The canal allotments", "Działki nad kanałem"], -500.0, 280.0, -135.0, ["Little huts, beans and flowers.", "Altanki, fasola i kwiaty."]],
	["east", ["The gravel lakes", "Zalane żwirownie"], -560.0, 560.0, 100.0, ["Lakes where people used to dig gravel.", "Jeziorka w miejscu, gdzie kiedyś kopano żwir."]],
	["east", ["The church in Brzezie", "Kościół w Brzeziu"], 388.0, 778.0, 153.0, ["The brick church on the hill, with the village round it.", "Ceglany kościół na wzgórzu, a wokół niego domy."]],
	["east", ["The Widok hill", "Wzgórze Widok"], 1752.0, 1664.0, -58.0, ["Widok means view. Climb up, and you'll see why.", "Stąd widać całe miasto."]],
	["east", ["The ranch", "Ranczo"], 1893.0, 74.5, 0.0, ["A sand arena, barrels and a horse called Kasztan. Lay out your own track!", "Ujeżdżalnia, beczki i koń Kasztan. Ułóż tu własny tor!"]],
	["east", ["The village shop by the canal", "Sklep nad Kanałem Ulga"], -377.5, -1201.0, 90.0, ["Fishing rods, worms and good advice. The jetty is just below.", "Wędki, robaki i dobre rady. Pomost jest tuż obok."]],
	["east", ["The bison farm", "Zagroda żubrów"], 1889.0, 83.5, -90.0, ["Real bison, in the woods of Brzezie. Don't feed them!", "Prawdziwe żubry w lesie w Brzeziu. Nie karm ich!"]],
	["east", ["The great dam", "Wielka zapora"], -1092.0, 1603.0, -80.0, ["The Racibórz Dolny reservoir. In September 2024 it held back the great flood on the Oder.", "Zbiornik Racibórz Dolny. We wrześniu 2024 roku zatrzymał wielką powódź na Odrze."]],
	["east", ["The lakes behind the dam", "Jeziorka za zaporą"], -566.0, 1564.0, 180.0, ["Old gravel pits full of water. Swans, herons and beavers live here.", "Dawne wyrobiska żwiru pełne wody. Żyją tu łabędzie, czaple i bobry."]],
	["east", ["The hedge maze", "Labirynt"], 466.0, -1916.0, 90.0, ["In the arboretum. The real garden like this one opened there in 2012: it's called the Enchanted Garden.", "W arboretum. Prawdziwy zielony labirynt otwarto tam w 2012 roku: nazywa się Zaczarowany Ogród."]],
	["east", ["The animals and the Shady Pond", "Zwierzęta i Staw Cienisty"], 405.0, -1641.5, 80.0, ["The petting zoo: goats, sheep, ponies, deer and rabbits. The pond lies under the oaks.", "Mini zoo: kozy, owce, kucyki, daniele i króliki. Staw leży pod dębami."]],
	["east", ["The toboggan run", "Tor saneczkowy"], 378.0, -1656.0, -118.0, ["Down through the oaks of Obora!", "W dół, między dębami Obory!"]],
	["north", ["The Łężczok reserve", "Rezerwat Łężczok"], 26.0, 62.0, -90.0, ["Eight ponds, dug by monks in the 13th century. More than half of Poland's kinds of birds have been seen here.", "Osiem stawów z XIII wieku. Widziano tu ponad połowę gatunków ptaków żyjących w Polsce."]],
	["north", ["The tower and the bird hide", "Wieża i czatownia"], -205.0, 36.0, 200.0, ["Climb up and look over the ponds. Whisper!", "Wejdź na górę i popatrz na stawy. Tylko szeptem!"]],
	["north", ["The Sobieski Oak", "Dąb Sobieskiego"], -300.0, 49.0, 180.0, ["Over 400 years old and 33 metres tall. How many children does it take to hug it?", "Ma ponad 400 lat i 33 metry wysokości. Ilu dzieci potrzeba, żeby go objąć?"]],
	["north", ["Rudy: the little railway", "Rudy: kolejka wąskotorowa"], 252.0, 26.0, 60.0, ["A station from 1899 and a real steam engine. You may drive it!", "Stacja z 1899 roku i prawdziwy parowóz. Możesz go poprowadzić!"]],
	["north", ["The halt at Paproć", "Przystanek Paproć"], 408.0, -254.0, 0.0, ["A bench in the forest, where the little train stops.", "Ławka w środku lasu, przy której staje kolejka."]],
	["south", ["The castle in Tworków", "Zamek w Tworkowie"], 0.0, 34.0, 0.0, ["A ruin since the great fire of 1931. Go in under the arches, climb the tower, and mind the White Lady: she likes to play!", "Ruiny od wielkiego pożaru w 1931 roku. Przejdź pod arkadami, wejdź na wieżę i uważaj na Białą Damę: lubi się bawić!"]],
	["south", ["The Trzeciok pond", "Staw Trzeciok"], -300.0, -36.0, -80.0, ["At the end of the avenue of lindens in the castle's park. Ducks, swans and quiet.", "Na końcu lipowej alei w zamkowym parku. Kaczki, łabędzie i cisza."]],
	["south", ["The church in Tworków", "Kościół w Tworkowie"], -78.0, 346.0, 60.0, ["St Peter and Paul's. The lords of the castle are buried here, in painted coffins.", "Kościół św. Piotra i Pawła. Spoczywają tu dawni panowie zamku, w malowanych trumnach."]],
]
const BOOK := [
	["Racibórz had its own dukes from the 1200s. The castle is older than the town's charter.", "Racibórz miał własnych książąt od XIII wieku. Zamek jest starszy niż prawa miejskie."],
	["The chapel of St Thomas in the castle was built around 1290. People call it the pearl of Silesian Gothic.", "Kaplicę św. Tomasza na zamku zbudowano około 1290 roku. Nazywa się ją perłą śląskiego gotyku."],
	["The poet Joseph von Eichendorff was born in 1788 at Łubowice, a few kilometres down the river.", "Poeta Joseph von Eichendorff urodził się w 1788 roku w Łubowicach, kilka kilometrów w dół rzeki."],
	["After the war most of the middle of the town was rubble. People came from everywhere to build it again.", "Po wojnie środek miasta leżał w gruzach. Odbudowali go ludzie, którzy przyjechali z różnych stron."],
	["For centuries everything heavy came and went by water, on the Oder.", "Przez wieki wszystko, co ciężkie, wożono Odrą, po wodzie."],
]
static var arrive: Array = []             # where to stand when the other map has loaded


static func near(map: String, p: Vector3, been: Array, n: int) -> Array:
	var l: Array = LIST.filter(func(q: Array) -> bool: return q[0] == map and not q[1][0] in been)
	l.sort_custom(func(a: Array, b: Array) -> bool: return Vector2(a[2] - p.x, a[3] - p.z).length() < Vector2(b[2] - p.x, b[3] - p.z).length())
	return l.slice(0, n)
