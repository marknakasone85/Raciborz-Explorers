extends RefCounted
## What grows on your own plot (asked: "a small garden you plant in the spring, water in the summer, and harvest to sell at the market"). seed: what the seeds cost; days: how many watered days until it's ripe; from, to: the months you can sow in; pays: at the yard market.
const LIST := {
	"radish": {"name": ["Radishes", "Rzodkiewki"], "of": "rzodkiewek", "seed": 1, "days": 2, "from": 3, "to": 9, "pays": 6, "col": Color(0.86, 0.16, 0.30), "say": ["The quickest of all: sown today, eaten in four weeks.", "Najszybsze ze wszystkich: dziś siejesz, za cztery tygodnie jesz."]},
	"carrot": {"name": ["Carrots", "Marchewki"], "of": "marchewek", "seed": 2, "days": 4, "from": 3, "to": 7, "pays": 10, "col": Color(0.95, 0.50, 0.12), "say": ["The leaves are up in the light, the best of it's down in the dark.", "Na górze natka, a to, co najlepsze, siedzi w ziemi."]},
	"strawberry": {"name": ["Strawberries", "Truskawki"], "of": "truskawek", "seed": 3, "days": 5, "from": 3, "to": 5, "pays": 14, "col": Color(0.88, 0.14, 0.16), "say": ["Straw under the plants keeps the berries clean and dry.", "Słoma pod krzaczkami sprawia, że owoce są czyste i suche."]},
	"potato": {"name": ["Potatoes", "Ziemniaki"], "of": "ziemniaków", "seed": 2, "days": 6, "from": 4, "to": 6, "pays": 14, "col": Color(0.78, 0.62, 0.38), "say": ["You put one in the ground and take ten out.", "Wkładasz do ziemi jeden, a wyjmujesz dziesięć."]},
	"sunflower": {"name": ["Sunflowers", "Słoneczniki"], "of": "słoneczników", "seed": 2, "days": 6, "from": 4, "to": 6, "pays": 13, "col": Color(0.98, 0.78, 0.14), "say": ["When they're young, sunflowers turn their heads after the sun.", "Młode słoneczniki obracają głowy za słońcem."]},
	"pumpkin": {"name": ["Pumpkins", "Dynie"], "of": "dyń", "seed": 4, "days": 8, "from": 5, "to": 7, "pays": 22, "col": Color(0.94, 0.52, 0.10), "say": ["A pumpkin is thirsty: it's nearly all water.", "Dynia lubi pić, bo prawie cała jest z wody."]},
}
