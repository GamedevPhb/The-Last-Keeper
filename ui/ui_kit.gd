class_name UiKit
## Shared look for every menu: rusted brass and drowned-teal slabs, PS1-sized.
## `build_theme()` is baked into res://ui/theme.tres (project setting gui/theme/custom) by tests/make_theme.gd;
## the helpers below build common widgets.

## Smallest text size anywhere (HUD, panels, book, drawn strings). At 320x240 without antialiasing,
## DejaVu Serif Condensed Bold keeps every stroke from 9 px up; at 8 px it drops strokes ("f" turns
## into "l", counters close). tests/ui_fit_test.gd fails on any visible text below it.
const FONT_SIZE := 9
const HEADING_SIZE := 14
## DejaVu has no CJK or Arabic: the theme font falls back to Noto Naskh Arabic and Droid Sans
## Fallback (ui/fonts/, see LICENSE-ASSETS.md), also without antialiasing. CJK at 9 px loses strokes,
## so its glyphs are drawn CJK_SCALE larger (9 px text -> ~12 px ideograms) with the advance and line
## height grown to match: zh_CN / ja get bigger text from one place. A fallback's taller metrics
## would also raise every Label (Font.get_height takes the tallest fallback), so at runtime the theme
## font keeps only the fallback its language needs (`use_locale()`, called by Settings); the 9 px
## layouts of the other languages stay as they are (tests/ui_fit_test.gd).
const FONT_PATH := "res://ui/fonts/DejaVuSerifCondensed-Bold.ttf"
const ARABIC_FONT_PATH := "res://ui/fonts/NotoNaskhArabic-Bold.ttf"
const CJK_FONT_PATH := "res://ui/fonts/DroidSansFallbackFull.ttf"
const CJK_SCALE := 4.0 / 3.0

const BONE := Color(0.88, 0.84, 0.7)
const SEA := Color(0.62, 0.78, 0.68)
const BRASS := Color(0.78, 0.64, 0.34)
const RUST := Color(0.36, 0.2, 0.11)
const BLOOD := Color(0.72, 0.12, 0.09)
const INK := Color(0.03, 0.05, 0.05)
## Bright cream for HUD text that must read over the scene (prompt, messages, objective).
const CREAM := Color(1.0, 0.94, 0.78)
## Secondary text (key help, hints): warm grey, opaque, still well above the dark plates.
const MUTED := Color(0.76, 0.72, 0.6)

static var _cache := {}


static func build_theme() -> Theme:
	if _cache.has("theme"):
		return _cache["theme"]
	var t := Theme.new()
	t.default_font = _build_font(_fallbacks("")) # every fallback; Settings trims them per language
	t.default_font_size = FONT_SIZE

	t.set_stylebox("panel", "PanelContainer", slab())
	t.set_stylebox("panel", "Panel", slab())

	t.set_color("font_color", "Label", BONE)
	t.set_color("font_shadow_color", "Label", Color(0, 0, 0, 1))
	t.set_constant("shadow_offset_x", "Label", 1)
	t.set_constant("shadow_offset_y", "Label", 1)
	t.set_constant("line_spacing", "Label", 1) # default 3 spreads 9 px lines too far apart at 240 lines

	for kind in ["Button", "CheckBox"]:
		t.set_color("font_color", kind, BONE)
		t.set_color("font_hover_color", kind, Color(1, 0.92, 0.66))
		t.set_color("font_focus_color", kind, Color(1, 0.92, 0.66))
		t.set_color("font_pressed_color", kind, Color(1, 0.7, 0.55) if kind == "Button" else BONE)
		t.set_color("font_hover_pressed_color", kind, Color(1, 0.8, 0.6))
		t.set_color("font_disabled_color", kind, Color(0.4, 0.42, 0.38))
	t.set_stylebox("normal", "Button", _plate(Color(0.08, 0.12, 0.11), Color(0.4, 0.5, 0.45), INK))
	t.set_stylebox("hover", "Button", _plate(Color(0.3, 0.06, 0.05), BRASS, Color(0.12, 0.02, 0.02)))
	t.set_stylebox("focus", "Button", _plate(Color(0.3, 0.06, 0.05), BRASS, Color(0.12, 0.02, 0.02)))
	t.set_stylebox("pressed", "Button", _plate(Color(0.16, 0.03, 0.03), Color(0.12, 0.02, 0.02), BRASS))
	t.set_stylebox("disabled", "Button", _plate(Color(0.05, 0.07, 0.07), Color(0.2, 0.24, 0.22), INK))

	t.set_constant("h_separation", "CheckBox", 4)
	t.set_icon("unchecked", "CheckBox", _box_icon(false))
	t.set_icon("checked", "CheckBox", _box_icon(true))
	t.set_stylebox("normal", "CheckBox", StyleBoxEmpty.new())
	t.set_stylebox("hover", "CheckBox", StyleBoxEmpty.new())
	t.set_stylebox("pressed", "CheckBox", StyleBoxEmpty.new())
	t.set_stylebox("focus", "CheckBox", _plate(Color(0.3, 0.06, 0.05, 0.5), BRASS, Color(0.12, 0.02, 0.02)))

	var groove := _flat(Color(0.02, 0.03, 0.03), RUST)
	groove.content_margin_top = 2
	groove.content_margin_bottom = 2
	t.set_stylebox("slider", "HSlider", groove)
	t.set_stylebox("grabber_area", "HSlider", _flat(Color(0.5, 0.09, 0.07), Color(0.5, 0.09, 0.07)))
	t.set_stylebox("grabber_area_highlight", "HSlider", _flat(Color(0.72, 0.14, 0.1), Color(0.72, 0.14, 0.1)))
	t.set_icon("grabber", "HSlider", _bolt(false))
	t.set_icon("grabber_highlight", "HSlider", _bolt(true))
	t.set_icon("grabber_disabled", "HSlider", _bolt(false))

	var rule := StyleBoxLine.new()
	rule.color = RUST
	rule.thickness = 1
	t.set_stylebox("separator", "HSeparator", rule)
	t.set_constant("separation", "HSeparator", 5)
	_cache["theme"] = t
	return t


## The UI font, shared by every Control (the project theme's default font, so changing its fallbacks
## reaches the whole UI) and by the Label3D signs.
static func font() -> Font:
	var theme := ThemeDB.get_project_theme()
	if theme and theme.default_font is FontVariation:
		return theme.default_font
	if not _cache.has("font"):
		_cache["font"] = _build_font(_fallbacks(""))
	return _cache["font"]


## DejaVu with every fallback, for text in any script whatever the language (the language picker).
static func font_all() -> Font:
	if not _cache.has("font_all"):
		_cache["font_all"] = _build_font(_fallbacks(""))
	return _cache["font_all"]


## Keeps on the theme font only the fallback `locale` needs ("" = all of them).
static func use_locale(locale: String) -> void:
	var main := font() as FontVariation
	if main:
		main.fallbacks = _fallbacks(locale)


static func _fallbacks(locale: String) -> Array[Font]:
	var language := locale.get_slice("_", 0)
	var list: Array[Font] = []
	if language == "" or language == "ar":
		list.append(_arabic_font())
	if language == "" or language in ["zh", "ja"]:
		if not _cache.has("cjk"):
			var cjk := FontVariation.new()
			cjk.base_font = load(CJK_FONT_PATH)
			cjk.variation_transform = Transform2D.IDENTITY.scaled(Vector2(CJK_SCALE, CJK_SCALE))
			# the transform scales the outlines only: widen each glyph and raise the line by the same amount
			cjk.spacing_glyph = roundi(FONT_SIZE * (CJK_SCALE - 1.0))
			cjk.spacing_top = roundi(FONT_SIZE * (CJK_SCALE - 1.0))
			_cache["cjk"] = cjk
		list.append(_cache["cjk"])
	return list


## Noto Naskh Arabic with DejaVu's line metrics. Naskh reserves room for stacked marks (at 9 px:
## 10 px up, 6 down, against DejaVu's 9 + 3), so every Arabic line cost a third more height and
## the 320x240 panels overflowed. Only the line box changes (ascent/descent of each size cache, read
## by Font.get_height and by shaped text alike; a FontVariation's spacing would not reach
## get_height through the fallback): glyphs keep their size and the deepest marks may touch the
## 1 px line gap. The FontFile is shared, so this reaches the baked theme too.
static func _arabic_font() -> Font:
	var arabic: FontFile = load(ARABIC_FONT_PATH)
	if not _cache.has("arabic_metrics"):
		var main: FontFile = load(FONT_PATH)
		for size in range(1, 129):
			arabic.set_cache_ascent(0, size, main.get_ascent(size))
			arabic.set_cache_descent(0, size, main.get_descent(size))
		_cache["arabic_metrics"] = true
	return arabic


static func _build_font(fallbacks: Array[Font]) -> FontVariation:
	var main := FontVariation.new()
	main.base_font = load(FONT_PATH)
	main.fallbacks = fallbacks
	return main


## Big bevelled frame with rivets in the corners, used for every panel.
static func slab() -> StyleBoxTexture:
	return _nine("slab", 20, 7, Color(0.045, 0.075, 0.07, 0.96), BRASS, RUST, true, 9)


## Thin version of the slab for HUD strips: a near-black face so text reads over fog and lamplight.
static func bar() -> StyleBoxTexture:
	return _plate(Color(0.012, 0.018, 0.018, 0.84), Color(0.5, 0.4, 0.22), INK)


## `bar()` with tight margins, as the "normal" stylebox of a one-line HUD Label (it hugs the text).
static func tag() -> StyleBoxTexture:
	var box := bar()
	box.content_margin_left = 4
	box.content_margin_right = 4
	box.content_margin_top = 2
	box.content_margin_bottom = 1
	return box


static func _plate(face: Color, hi: Color, lo: Color) -> StyleBoxTexture:
	var key := "plate%s%s%s" % [face, hi, lo]
	var box := _nine(key, 12, 3, face, hi, lo, false, 3)
	box.content_margin_top = 3
	box.content_margin_bottom = 3
	return box


static func _nine(key: String, size: int, margin: int, face: Color, hi: Color, lo: Color, rivets: bool, content: int) -> StyleBoxTexture:
	var box := StyleBoxTexture.new()
	if not _cache.has(key):
		var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
		for y in size:
			for x in size:
				var c := face
				if (x + y) % 2 == 0:
					c = face.darkened(0.18)
				if x == 0 or y == 0 or x == size - 1 or y == size - 1:
					c = INK
				elif x == 1 or y == 1:
					c = hi
				elif x == size - 2 or y == size - 2:
					c = lo
				elif rivets and (x == 2 or y == 2 or x == size - 3 or y == size - 3):
					c = lo.darkened(0.45)
				img.set_pixel(x, y, c)
		if rivets:
			for corner: Vector2i in [Vector2i(3, 3), Vector2i(size - 5, 3), Vector2i(3, size - 5), Vector2i(size - 5, size - 5)]:
				img.set_pixel(corner.x, corner.y, hi.lightened(0.2))
				img.set_pixel(corner.x + 1, corner.y, hi)
				img.set_pixel(corner.x, corner.y + 1, hi)
				img.set_pixel(corner.x + 1, corner.y + 1, lo.darkened(0.5))
		_cache[key] = ImageTexture.create_from_image(img)
	box.texture = _cache[key]
	box.set_texture_margin_all(margin)
	box.set_content_margin_all(content)
	return box


static func _flat(fill: Color, border: Color) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = border
	box.set_border_width_all(1)
	box.set_content_margin_all(1)
	return box


static func _box_icon(checked: bool) -> ImageTexture:
	var key := "box%s" % checked
	if not _cache.has(key):
		var img := Image.create(9, 9, false, Image.FORMAT_RGBA8)
		img.fill(INK)
		for i in range(1, 8):
			for j in range(1, 8):
				img.set_pixel(i, j, Color(0.07, 0.1, 0.09))
		for i in 9:
			img.set_pixel(i, 0, RUST)
			img.set_pixel(0, i, RUST)
		if checked:
			for i in range(2, 7):
				img.set_pixel(i, i, BLOOD)
				img.set_pixel(8 - i, i, BLOOD)
		_cache[key] = ImageTexture.create_from_image(img)
	return _cache[key]


static func _bolt(lit: bool) -> ImageTexture:
	var key := "bolt%s" % lit
	if not _cache.has(key):
		var img := Image.create(5, 9, false, Image.FORMAT_RGBA8)
		img.fill(INK)
		for y in range(1, 8):
			for x in range(1, 4):
				img.set_pixel(x, y, BRASS if lit else Color(0.5, 0.42, 0.24))
		for y in range(1, 8):
			img.set_pixel(3, y, RUST)
		_cache[key] = ImageTexture.create_from_image(img)
	return _cache[key]


static func style(fill: Color, border: Color) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = border
	box.set_border_width_all(1)
	box.set_content_margin_all(6)
	return box


static func label(text: String, width := 0, color := BONE) -> Label:
	var item := Label.new()
	item.text = text
	item.add_theme_font_size_override("font_size", FONT_SIZE)
	item.add_theme_color_override("font_color", color)
	if color.get_luminance() < 0.3:
		item.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
	if width > 0:
		item.custom_minimum_size.x = width
		item.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return item


static func heading(text: String) -> Label:
	var item := label(text, 0, BRASS)
	item.add_theme_font_size_override("font_size", HEADING_SIZE)
	item.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return item


static func button(text: String, action: Callable) -> Button:
	var item := Button.new()
	item.text = text
	item.add_theme_font_size_override("font_size", FONT_SIZE)
	item.pressed.connect(action)
	return item


static func panel() -> PanelContainer:
	return PanelContainer.new()
