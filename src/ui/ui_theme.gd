class_name UiTheme
extends RefCounted

## The one place UI colours, spacing and widget styling are defined.
##
## Pure presentation: no game rules, no state. Every screen builds its widgets
## through these helpers so the look stays consistent.

const BACKGROUND := Color("dbeafe")
const SURFACE := Color("fbfdff")
const SURFACE_SUNKEN := Color("eaf2fd")
const BORDER := Color("bcd7f7")
const BORDER_STRONG := Color("6aa8e8")

const TEXT := Color("14293f")
const MUTED := Color("5c7794")
const ACCENT := Color("1567c8")
const OWNED := Color("18855c")
const LOCKED := Color("93a9bf")

const RADIUS := 12
const PAD := 16
const GAP := 12


# ------------------------------------------------------------------ styleboxes


static func card(
	fill: Color = SURFACE,
	border: Color = BORDER,
	border_width: int = 1,
	radius: int = RADIUS,
	padding: int = PAD
) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = border
	box.set_border_width_all(border_width)
	box.set_corner_radius_all(radius)
	box.set_content_margin_all(padding)
	return box


# ---------------------------------------------------------------------- text


static func label(
	text: String,
	font_size: int,
	color: Color = TEXT,
	alignment: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT
) -> Label:
	var node := Label.new()
	node.text = text
	node.horizontal_alignment = alignment
	node.add_theme_font_size_override("font_size", font_size)
	node.add_theme_color_override("font_color", color)
	return node


static func recolor(node: Label, color: Color) -> void:
	node.add_theme_color_override("font_color", color)


# ------------------------------------------------------------------- buttons


## Solid call-to-action button, used for Buy.
static func style_primary(button: Button) -> void:
	button.add_theme_stylebox_override("normal", card(ACCENT, ACCENT, 1, 8, 10))
	button.add_theme_stylebox_override("hover", card(ACCENT.lightened(0.12), ACCENT, 1, 8, 10))
	button.add_theme_stylebox_override("pressed", card(ACCENT.darkened(0.15), ACCENT, 1, 8, 10))
	button.add_theme_stylebox_override(
		"disabled", card(SURFACE_SUNKEN, BORDER, 1, 8, 10)
	)
	button.add_theme_color_override("font_color", Color.WHITE)
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_pressed_color", Color.WHITE)
	button.add_theme_color_override("font_disabled_color", LOCKED)
	button.add_theme_font_size_override("font_size", 15)


## Quiet outlined button, used for Reset and the tab bar.
static func style_ghost(button: Button) -> void:
	button.add_theme_stylebox_override("normal", card(Color(1, 1, 1, 0.0), BORDER, 1, 8, 8))
	button.add_theme_stylebox_override("hover", card(SURFACE, BORDER_STRONG, 1, 8, 8))
	button.add_theme_stylebox_override("pressed", card(SURFACE_SUNKEN, BORDER_STRONG, 1, 8, 8))
	button.add_theme_color_override("font_color", MUTED)
	button.add_theme_color_override("font_hover_color", TEXT)
	button.add_theme_color_override("font_pressed_color", TEXT)
	button.add_theme_font_size_override("font_size", 14)


## Tab button. `active` decides whether it reads as the current screen.
static func style_tab(button: Button, active: bool) -> void:
	if active:
		button.add_theme_stylebox_override("normal", card(SURFACE, BORDER_STRONG, 2, 10, 12))
		button.add_theme_stylebox_override("hover", card(SURFACE, BORDER_STRONG, 2, 10, 12))
		button.add_theme_stylebox_override("pressed", card(SURFACE, BORDER_STRONG, 2, 10, 12))
		button.add_theme_color_override("font_color", ACCENT)
		button.add_theme_color_override("font_hover_color", ACCENT)
		button.add_theme_color_override("font_pressed_color", ACCENT)
	else:
		button.add_theme_stylebox_override(
			"normal", card(Color(1, 1, 1, 0.35), BORDER, 1, 10, 12)
		)
		button.add_theme_stylebox_override("hover", card(SURFACE, BORDER_STRONG, 1, 10, 12))
		button.add_theme_stylebox_override("pressed", card(SURFACE, BORDER_STRONG, 1, 10, 12))
		button.add_theme_color_override("font_color", MUTED)
		button.add_theme_color_override("font_hover_color", TEXT)
		button.add_theme_color_override("font_pressed_color", TEXT)
	button.add_theme_font_size_override("font_size", 16)


# ---------------------------------------------------------------- formatting


## 12483 -> "12,483"
static func group_digits(value: int) -> String:
	var digits := str(absi(value))
	var grouped := ""
	var counted := 0
	for i in range(digits.length() - 1, -1, -1):
		grouped = digits[i] + grouped
		counted += 1
		if counted % 3 == 0 and i > 0:
			grouped = "," + grouped
	return ("-" if value < 0 else "") + grouped


## Cents are only shown when there actually are any, so the headline number
## stays clean at "$1,284" but small change still reads exactly.
static func format_money(amount: float) -> String:
	var whole := int(floorf(absf(amount)))
	var cents := int(roundf((absf(amount) - float(whole)) * 100.0))
	if cents >= 100:
		whole += 1
		cents = 0
	var text := "$" + group_digits(whole)
	if cents > 0:
		text += ".%02d" % cents
	return ("-" if amount < 0.0 else "") + text


## Per-character rates always show cents: "+$2.50 / key".
static func format_rate(amount: float) -> String:
	var whole := int(floorf(absf(amount)))
	var cents := int(roundf((absf(amount) - float(whole)) * 100.0))
	if cents >= 100:
		whole += 1
		cents = 0
	return "+$%s.%02d / key" % [group_digits(whole), cents]
