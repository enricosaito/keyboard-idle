class_name KeyboardSprites
extends RefCounted

## Slices the keyboard sprite sheet into individual keyboards.
##
## assets/Kb_base.png is a vertical strip. Measured from the artwork itself:
## frames repeat every 112px and each keyboard occupies 106px starting at y=3.
## Frames 0-4 are complete keyboards; later rows are loose decal overlays that
## the game does not use yet.

const SHEET_PATH := "res://assets/Kb_base.png"
const FRAME_WIDTH := 272
const FRAME_HEIGHT := 106
const FRAME_PITCH := 112
const FIRST_FRAME_Y := 3
const FRAME_COUNT := 5

## Width divided by height of a single frame, used to lay out image boxes
## without ever distorting the artwork.
const ASPECT := float(FRAME_WIDTH) / float(FRAME_HEIGHT)

static var _cache: Dictionary = {}


## Returns the texture for a sprite sheet row. Frames are cached because the
## upgrade cards and the keyboard screen ask for the same ones repeatedly.
static func frame(index: int) -> AtlasTexture:
	var clamped := clampi(index, 0, FRAME_COUNT - 1)
	if _cache.has(clamped):
		return _cache[clamped]

	var texture := AtlasTexture.new()
	texture.atlas = load(SHEET_PATH)
	texture.region = Rect2(
		0, FIRST_FRAME_Y + clamped * FRAME_PITCH, FRAME_WIDTH, FRAME_HEIGHT
	)
	_cache[clamped] = texture
	return texture


## A TextureRect showing one keyboard, scaled to fit its box without
## distortion and filtered for crisp pixel art.
static func make_view(definition: Upgrades.Definition, height: float) -> TextureRect:
	var view := TextureRect.new()
	view.texture = frame(definition.sprite_frame)
	view.modulate = definition.tint
	view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	view.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	view.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	view.custom_minimum_size = Vector2(height * ASPECT, height)
	view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return view


## Repoints an existing view at another keyboard.
static func apply(view: TextureRect, definition: Upgrades.Definition) -> void:
	view.texture = frame(definition.sprite_frame)
	view.modulate = definition.tint
