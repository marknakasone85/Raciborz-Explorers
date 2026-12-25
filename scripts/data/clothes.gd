extends RefCounted
## What hangs in your wardrobe (asked: Silesian folk dress, the Kraków costume with a peacock feather, a highlander's outfit, a football scarf, a tracksuit; warm clothes for the winter). How it looks: costume.gd. No firm's stripes, no firm's names.
## price: at Pani Stefania's stall ("" and 0: yours from the start). warm: keeps the cold out. fine: people turn round and say something nice.
const ORDER := ["home", "warm", "rain", "sport", "fan", "silesia", "krakow", "mountain", "hussar"]
const LIST := {
	"home": {"name": ["Everyday clothes", "Na co dzień"], "price": 0, "warm": false, "say": ["A checked shirt and jeans. For climbing, running and falling over.", "Koszula w kratę i dżinsy. Do wspinania, biegania i przewracania się."]},
	"warm": {"name": ["Coat, hat and mittens", "Płaszcz, czapka i rękawiczki"], "price": 0, "warm": true, "say": ["Grandma knitted the hat, the scarf and the mittens. You'll want them from December to February!", "Czapkę, szalik i rękawiczki zrobiła babcia na drutach. Przydadzą się od grudnia do lutego!"]},
	"rain": {"name": ["Yellow raincoat", "Żółty płaszcz"], "price": 14, "warm": false, "say": ["With wellingtons. Every puddle is yours!", "Do tego kalosze. Każda kałuża jest twoja!"]},
	"sport": {"name": ["Tracksuit", "Dres"], "price": 18, "warm": false, "say": ["You feel quicker in it already.", "Od razu człowiek czuje się szybszy."]},
	"fan": {"name": ["Supporter's scarf", "Szalik kibica"], "price": 12, "warm": true, "say": ["White and red, with a hat to match. Poland, go!", "Biało-czerwony, z czapką do kompletu. Polska, gola!"]},
	"silesia": {"name": ["Silesian folk dress", "Strój śląski"], "price": 46, "warm": false, "fine": true, "say": ["What people wore on Sundays round Racibórz a hundred years ago: dark cloth, a silk apron or a bright kerchief, rows of buttons.", "Tak ubierano się w niedzielę pod Raciborzem sto lat temu: ciemne sukno, jedwabny fartuch albo kolorowa chusta i rzędy guzików."]},
	"krakow": {"name": ["Kraków costume", "Strój krakowski"], "price": 52, "warm": false, "fine": true, "say": ["Striped trousers and a red cap with a peacock feather, or a flowered skirt and coral beads. The best known of all Polish costumes.", "Spodnie w paski i czerwona czapka z pawim piórem albo kwiecista spódnica i korale. Najbardziej znany polski strój ludowy."]},
	"mountain": {"name": ["Highlander's outfit", "Strój góralski"], "price": 50, "warm": true, "fine": true, "say": ["White wool from Podhale, a wide leather belt and a black hat with little shells. It's cold up there!", "Biała wełna z Podhala, szeroki skórzany pas i czarny kapelusz z muszelkami. W górach bywa zimno!"]},
	"hussar": {"name": ["Paper-winged hussar", "Husarz ze skrzydłami"], "price": 65, "warm": false, "fine": true, "say": ["Breastplate and helmet made of cardboard and silver paint. The wings are real goose feathers, says Pani Stefania. Well, some.", "Zbroja i hełm z tektury i srebrnej farby. Skrzydła są z prawdziwych gęsich piór, mówi pani Stefania. No, częściowo."]},
}
## What they say when you come along in it (the first three each day are worth a little something)
const PRAISE := {
	"silesia": [["Just like my grandmother in the photograph!", "Zupełnie jak moja babcia na zdjęciu!"], ["Now that's how you go to church on Sunday!", "Tak to się chodziło w niedzielę do kościoła!"], ["The apron, the buttons... beautiful!", "Jakie piękne guziki! Prawdziwy Śląsk!"]],
	"krakow": [["All the way from Kraków?", "Prosto z Krakowa?"], ["Will you dance the krakowiak for us?", "A zatańczysz nam krakowiaka?"], ["What colours! My day's brighter at once.", "Ale kolory! Od razu mi weselej."]],
	"mountain": [["Hey, a highlander in Racibórz!", "Hej, górale w Raciborzu!"], ["Have you brought any oscypek?", "A oscypek jest?"], ["I can hear the fiddles already!", "Aż mi w uszach gra góralska kapela!"]],
	"hussar": [["Help, a hussar! Where's your horse?", "Ratunku, husaria! A gdzie koń?"], ["Vienna's that way!", "Wiedeń jest w tamtą stronę!"], ["Those wings! May I touch them?", "Jakie skrzydła! Mogę dotknąć?"]],
}
## How you look: [folk.gd's kind, its number]. Choose in front of the mirror; nobody in the game ever says whether you're a boy or a girl
const LOOKS := [["today", 1], ["today_w", 22], ["today", 2], ["today_w", 28], ["today_w", 21], ["today_w", 25]]
