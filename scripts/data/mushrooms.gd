extends RefCounted
## The mushrooms in the Obora wood. "kind": good (into the basket), no (not poisonous, but nobody wants it), poison. "look": what to look at. "level": from which game on it grows. "food": what it becomes at home.
## The two rules, said every time: nobody eats a mushroom an expert hasn't seen; and wild mushrooms aren't for small children at all. (Sanepid's own advice: PLAN.md has the pages.)

const LIST := {
	"cep": {"name": ["Cep", "Borowik szlachetny"], "kind": "good", "level": 1, "food": "cep", "look": ["A brown cap like a bun, a sponge underneath, and a thick pale stem with a fine white net.", "Brązowy kapelusz jak bułka, pod spodem gąbka, gruby jasny trzon z delikatną białą siateczką."]},
	"bay": {"name": ["Bay bolete", "Podgrzybek brunatny"], "kind": "good", "level": 1, "food": "bay", "look": ["A chestnut cap, and a sponge underneath that goes blue where you press it.", "Kasztanowy kapelusz, a gąbka pod spodem sinieje, gdy ją naciśniesz."]},
	"chanterelle": {"name": ["Chanterelle", "Kurka"], "kind": "good", "level": 1, "food": "chanterelle", "look": ["Yellow as an egg yolk all over. Thick ridges run down its stem.", "Cała żółta jak żółtko. Grube listewki spływają na trzon."]},
	"fly": {"name": ["Fly agaric", "Muchomor czerwony"], "kind": "poison", "level": 1, "look": ["Red, with white dots. Pretty to look at, and poisonous.", "Czerwony, w białe kropki. Piękny, ale trujący."]},
	"butter": {"name": ["Slippery jack", "Maślak zwyczajny"], "kind": "good", "level": 2, "food": "", "look": ["A slimy brown cap, a yellow sponge, and a ring on the stem.", "Śliski brązowy kapelusz, żółta gąbka i pierścień na trzonie."]},
	"bitter": {"name": ["Bitter bolete", "Goryczak żółciowy"], "kind": "no", "level": 2, "look": ["It looks like a cep! But the net on its stem is dark, and the sponge turns pink. One of them makes the whole pot bitter.", "Wygląda jak borowik! Ale siateczka na trzonie jest ciemna, a gąbka różowieje. Jeden zepsuje smak całego garnka."]},
	"false": {"name": ["False chanterelle", "Lisówka pomarańczowa"], "kind": "no", "level": 2, "look": ["It looks like a chanterelle, but it's orange, and has thin gills close together.", "Podobna do kurki, ale pomarańczowa i ma cienkie, gęste blaszki."]},
	"death": {"name": ["Death cap", "Muchomor sromotnikowy"], "kind": "poison", "level": 3, "look": ["The most dangerous of all. A greenish cap, white gills, a ring, and a white bag round its foot. Never touch it.", "Najgroźniejszy ze wszystkich. Zielonkawy kapelusz, białe blaszki, pierścień i biała pochwa u podstawy. Nigdy go nie zbieraj."]},
}
const RULES := [["Nobody eats a mushroom that an expert hasn't seen. At the Sanepid office they look at them for nothing!", "Nikt nie je grzyba, którego nie obejrzał ktoś, kto się zna. W Sanepidzie sprawdzą je za darmo!"],
	["And wild mushrooms aren't for small children at all. These go into Grandma's jars.", "A małe dzieci w ogóle nie jedzą leśnych grzybów. Te trafią do słoików babci."]]
