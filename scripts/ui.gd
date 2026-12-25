extends RefCounted
## How every screen looks: cream paper, navy letters, big round buttons. For children: large, few words, a picture wherever there can be one.

const INK := Color("1d2b53")
const PAPER := Color("fff8e7")
const RED := Color("d9342b")
const GOLD := Color("ffc93c")
const GREEN := Color("2f9e57")
const SKY := Color("3e7cb1")
const SOFT := Color("efe3c8")


static func style(bg: Color, round_ := 18, pad := 18.0, edge := Color.TRANSPARENT, thick := 0) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = bg
	b.set_corner_radius_all(round_)
	b.corner_detail = 10
	b.set_content_margin_all(pad)
	if thick > 0:
		b.border_color = edge
		b.set_border_width_all(thick)
	return b


static func text(s: String, size := 24, col := INK, wide := 0.0) -> Label:
	var l := Label.new()
	l.text = s
	l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	if wide > 0.0:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = wide
	return l


## White letters with a dark edge, for what's written straight on the picture of the town
static func shine(l: Label, thick := 8) -> Label:
	l.add_theme_color_override("font_color", Color.WHITE)
	l.add_theme_color_override("font_outline_color", INK)
	l.add_theme_constant_override("outline_size", thick)
	return l


static func button(s: String, f: Callable, col := SKY, size := 24, tall := 58.0) -> Button:
	var b := Button.new()
	b.text = s
	b.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	b.custom_minimum_size = Vector2(0, tall)
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", size)
	for q: Array in [["normal", col], ["hover", col.lightened(0.14)], ["pressed", col.darkened(0.15)], ["disabled", Color(0.72, 0.70, 0.66)]]:
		var st := style(q[1], 16, 12.0)
		st.content_margin_left = 22.0
		st.content_margin_right = 22.0
		st.border_color = (q[1] as Color).darkened(0.25)
		st.border_width_bottom = 5 if q[0] != "pressed" else 2
		b.add_theme_stylebox_override(q[0], st)
	var ink := INK if col.get_luminance() > 0.55 else Color.WHITE
	for k: String in ["font_color", "font_hover_color", "font_pressed_color"]:
		b.add_theme_color_override(k, ink)
	b.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.8))
	b.pressed.connect(func() -> void:
		Sfx.near("tick")
		f.call())
	return b


static func row(gap := 12) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", gap)
	return h


static func column(gap := 12) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", gap)
	return v


static func picture(t: Texture2D, size: float) -> TextureRect:
	var r := TextureRect.new()
	r.texture = t
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.custom_minimum_size = Vector2(size, size)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


static func stretch(c: Control) -> Control:
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return c
