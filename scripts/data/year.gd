extends RefCounted
## The year (asked: "it could just be for one year, with time going fast... start in the winter and end in the winter... hit all of the major holidays with tasks for them and people to help... long, but not weeks to beat"): thirty days out of it, about ten minutes each.
## The dates are 2027's, so Easter and the weekdays are right. After the last one it begins again, and whoever likes plays on.
## [month, day, how the town looks, which feast (data/feasts.gd) or ""]
const DAYS := [
	[1, 1, "winter", ""], [1, 21, "winter", "grandma"], [2, 4, "winter", "doughnuts"], [2, 20, "winter", ""], [3, 20, "bare", "marzanna"], [3, 27, "bare", "easter"], [3, 29, "bare", "horses"], [4, 17, "summer", ""], [5, 2, "summer", "flag"], [5, 15, "summer", ""],
	[5, 26, "summer", "mother"], [6, 1, "summer", "children"], [6, 23, "summer", "midsummer"], [7, 5, "summer", ""], [7, 20, "summer", ""], [8, 3, "summer", ""], [8, 15, "summer", "herbs"], [9, 1, "summer", ""], [9, 12, "summer", "harvest"], [10, 3, "autumn", ""],
	[10, 20, "autumn", ""], [11, 1, "bare", "saints"], [11, 11, "bare", "freedom"], [11, 29, "bare", "wax"], [12, 4, "winter", "miners"], [12, 6, "winter", "nicholas"], [12, 18, "winter", ""], [12, 24, "winter", "eve"], [12, 31, "winter", "newyear"], [1, 6, "winter", "parade"]]
const YEAR := 2027
const MONTHS := [["", ""], ["January", "stycznia"], ["February", "lutego"], ["March", "marca"], ["April", "kwietnia"], ["May", "maja"], ["June", "czerwca"], ["July", "lipca"], ["August", "sierpnia"], ["September", "września"], ["October", "października"], ["November", "listopada"], ["December", "grudnia"]]
## "In March": Polish wants another ending
const IN := [["", ""], ["January", "styczeń"], ["February", "luty"], ["March", "marzec"], ["April", "kwiecień"], ["May", "maj"], ["June", "czerwiec"], ["July", "lipiec"], ["August", "sierpień"], ["September", "wrzesień"], ["October", "październik"], ["November", "listopad"], ["December", "grudzień"]]
const WEEK := [["Sunday", "niedziela"], ["Monday", "poniedziałek"], ["Tuesday", "wtorek"], ["Wednesday", "środa"], ["Thursday", "czwartek"], ["Friday", "piątek"], ["Saturday", "sobota"]]
## When the sun goes down, by month: minutes after midnight, as in Racibórz
const SUNSET := [0, 970, 1020, 1075, 1185, 1235, 1265, 1255, 1205, 1140, 1070, 965, 945]
## What there is only for part of the year: from month*100+day to month*100+day
const OPEN := {"pools": [401, 930], "mushrooms": [701, 1031], "berries": [615, 831], "nuts": [815, 1031], "storks": [401, 831], "hedgehogs": [401, 1101], "ice": [1201, 228], "river": [301, 1130], "umbrellas": [415, 1015], "snow": [1201, 228], "tree": [1204, 107], "lapwings": [301, 930]}
## It rained in the night: puddles to splash in (town.gd puddle(), prints.gd). day -> how many
const WET := {5: 0.8, 10: 0.55, 16: 0.7, 20: 0.75, 21: 1.0, 23: 0.7, 24: 0.9}
const SAYS := {"pools": ["The outdoor pools open in April. But the indoor ones are open all year: the door's behind the kiosk!", "Baseny na dworze otwierają się w kwietniu. Ale kryta pływalnia działa cały rok: wejście jest za budką!"], "river": ["Too cold and too slippery by the river now. In winter there's ice fishing with Pan Zenek on the canal.", "Nad rzeką jest teraz za zimno i za ślisko. Zimą łowi się spod lodu, z panem Zenkiem nad kanałem."], "hedgehogs": ["The hedgehogs are asleep until April, and mustn't be woken! But come and see me in spring: then they'll want houses.", "Jeże śpią do kwietnia i nie wolno ich budzić! Przyjdź do mnie wiosną: wtedy przydadzą im się domki."], "mushrooms": ["There are no mushrooms in the wood just now. Come back between July and October, and bring a basket!", "Teraz w lesie nie ma grzybów. Zapraszam od lipca do października, z koszykiem!"]}


## Days are counted on and on (life.day); which date of DAYS that is stands here (asked, 30 December 2026: more time to roam, and starting at a month): [a day, its date (1 to 30, 31 is the next New Year), free days since].
## A free day keeps the date and moves only the weekday and the number on; the next day goes on from there by itself. life.gd keeps it with the save ("cal").
static var base := [1, 1, 0]


static func slot(day: int) -> int:
	return maxi(1, int(base[1]) + day - int(base[0]))


static func spare(day: int) -> int:                                  # the how-manieth free day after its date, 0: the date itself
	return int(base[2]) if day == int(base[0]) else 0


static func at(day: int) -> Array:
	return DAYS[posmod(slot(day) - 1, DAYS.size())]


static func round_(day: int) -> int:                               # which year of yours: 0, 1...
	return (slot(day) - 1) / DAYS.size()


## How many more free days fit in before the next date comes
static func room_for(day: int) -> int:
	var next := _noon(slot(day) + 1)
	var now := _noon(slot(day))
	return (int((next - now) / 86400.0) if next > now else 10) - 1 - spare(day)


## The first date of a month, in the same year of yours
static func first_of(month: int, day: int) -> int:
	for i in DAYS.size():
		if DAYS[i][0] == month:
			return round_(day) * DAYS.size() + i + 1
	return 1


## Its feasts, by their names
static func feasts_in(month: int) -> Array:
	return DAYS.slice(0, 29).filter(func(d: Array) -> bool: return d[0] == month and d[3] != "").map(func(d: Array) -> String: return d[3])


## (always the same year: only in 2027 is Fat Thursday a Thursday)
static func unix(day: int) -> int:
	return _noon(slot(day)) + spare(day) * 86400


static func _noon(slot_: int) -> int:
	var d: Array = DAYS[posmod(slot_ - 1, DAYS.size())]
	return int(Time.get_unix_time_from_datetime_dict({"year": YEAR + int(posmod(slot_ - 1, DAYS.size()) == DAYS.size() - 1), "month": d[0], "day": d[1], "hour": 12, "minute": 0, "second": 0}))


static func weekday(day: int) -> int:                               # 0 is Sunday
	return int(Time.get_datetime_dict_from_unix_time(unix(day))["weekday"])


static func text(day: int) -> Array:                                 # ["Friday, 1 January", "piątek, 1 stycznia"]
	var d: Dictionary = Time.get_datetime_dict_from_unix_time(unix(day))
	return ["%s, %d %s" % [WEEK[d["weekday"]][0], d["day"], MONTHS[d["month"]][0]], "%s, %d %s" % [WEEK[d["weekday"]][1], d["day"], MONTHS[d["month"]][1]]]


static func open(what: String, day: int) -> bool:
	var d := at(day)
	var m := int(d[0]) * 100 + int(d[1])
	var q: Array = OPEN[what]
	return (m >= q[0] and m <= q[1]) if q[0] <= q[1] else (m >= q[0] or m <= q[1])


static func sunset(day: int) -> int:
	return SUNSET[at(day)[0]]


static func feast(day: int) -> String:
	return at(day)[3] if spare(day) == 0 else ""


## How many days until this feast comes round
static func until(day: int, id: String) -> int:
	for i in DAYS.size():
		if feast(day + i) == id:
			return i
	return 99


## How wet the streets are on this day, 0 to 1
static func wet(day: int) -> float:
	if spare(day) > 0:                                                # (on free days it rains now and then, too)
		return 0.65 if (day * 7 + spare(day)) % 5 == 0 and at(day)[2] != "winter" else 0.0
	return float(WET.get(posmod(slot(day) - 1, DAYS.size()) + 1, 0.0))
