"""The big signs on the grey corner house by the Rynek (scripts/rynek_houses.gd): the big game's picture (its tools/signs.py), with other words: this game's for children, and nobody should be told to swim in a river.
   python3 tools/signs.py <the big game's art/signs.jpg>  -> art/signs.jpg   (needs Pillow, and a Mac's fonts)"""
from PIL import Image, ImageDraw, ImageFont, ImageFilter
import os, sys
HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); F = "/System/Library/Fonts/Supplemental/"; f = lambda n, s: ImageFont.truetype(F + n, s)
im = Image.open(sys.argv[1]).convert("RGB"); d = ImageDraw.Draw(im); W = 1024
def mid(y, t, font, col, x=W // 2): d.text((x, y), t, font=font, fill=col, anchor="mm")
m = Image.new("L", im.size, 0); ImageDraw.Draw(m).rectangle([0, 0, W, 168], fill=255); im.paste(Image.new("RGB", im.size, (250, 239, 213)), (0, 0), m.filter(ImageFilter.GaussianBlur(10))); d = ImageDraw.Draw(im)
mid(66, "PIEROGI BABCI", f("Rockwell.ttc", 92), (150, 26, 26))
mid(146, "Lepione ręcznie, z miłością.", f("Georgia Bold Italic.ttf", 50), (52, 40, 34))
d.rectangle([0, 868, W, 984], fill=(24, 62, 140))
mid(906, "Kto zje dziesięć, dostanie dokładkę!", f("Georgia Bold.ttf", 45), (255, 214, 74))
mid(955, "Racibórz  ·  tu za rogiem  ·  codziennie do ostatniego pieroga", f("Trebuchet MS Bold.ttf", 27), (240, 244, 255))
y0 = 984
d.rectangle([0, y0, W, y0 + 78], fill=(196, 30, 42)); mid(y0 + 39, "Pływaj tylko tam, gdzie jest ratownik!", f("Trebuchet MS Bold.ttf", 44), "white")
d.rectangle([20, y0 + 418, 830, y0 + 480], fill=(26, 104, 118)); mid(y0 + 449, "Na basenie, nie w rzece!", f("Georgia Bold.ttf", 44), "white", 424)
im.save(HERE + "/art/signs.jpg", quality=90, optimize=True); im.resize((512, 984)).save("/tmp/signs_look.jpg")
