class_name Upgrades
extends RefCounted

## The upgrade catalogue: pure data, no logic and no asset loading.
##
## Adding an upgrade means adding one entry to ALL. Nothing else in the game
## branches on a specific upgrade id.

## The keyboard the player starts with. Always considered owned, which also
## means saves written before it existed keep working untouched.
const STARTER_ID := &"basic_keyboard"

## No tint: draw the sprite exactly as the artist made it.
const NO_TINT := Color(1, 1, 1, 1)


class Definition extends RefCounted:
	var id: StringName
	var title: String
	var description: String
	var cost: float
	## How much this adds to the money earned per character.
	var bonus_per_character: float
	## Row in the keyboard sprite sheet. See ui/keyboard_sprites.gd.
	var sprite_frame: int
	## Multiplied over the sprite. NO_TINT leaves the artwork untouched.
	var tint: Color

	func _init(
		p_id: StringName,
		p_title: String,
		p_description: String,
		p_cost: float,
		p_bonus_per_character: float,
		p_sprite_frame: int,
		p_tint: Color = NO_TINT
	) -> void:
		id = p_id
		title = p_title
		description = p_description
		cost = p_cost
		bonus_per_character = p_bonus_per_character
		sprite_frame = p_sprite_frame
		tint = p_tint

	func is_starter() -> bool:
		return id == STARTER_ID


## Ordered from first to last tier. Simulation treats the last owned entry as
## the equipped keyboard, so keep this sorted by power.
static var ALL: Array[Definition] = [
	Definition.new(
		STARTER_ID,
		"Basic Keyboard",
		"The scratched board you already had.",
		0.0,
		0.0,
		0
	),
	Definition.new(
		&"better_keyboard",
		"Better Keyboard",
		"A membrane board that does not fight back.",
		25.0,
		0.25,
		1
	),
	Definition.new(
		&"mechanical_keyboard",
		"Mechanical Keyboard",
		"Every press lands with a satisfying clack.",
		100.0,
		1.00,
		2
	),
	Definition.new(
		&"rgb_keyboard",
		"RGB Gaming Keyboard",
		"Scientifically proven to add words per minute.",
		350.0,
		3.00,
		3
	),
	Definition.new(
		&"professional_keyboard",
		"Professional Keyboard",
		"Built for people who type for a living.",
		1200.0,
		8.00,
		4
	),
	Definition.new(
		&"custom_keyboard",
		"Custom Keyboard",
		"Hand-lubed switches and a machined case.",
		4000.0,
		20.00,
		2,
		Color("b48cff")
	),
	Definition.new(
		&"premium_keyboard",
		"Premium Keyboard",
		"Solid gold. Impractical. Worth it.",
		15000.0,
		50.00,
		3,
		Color("ffcf6a")
	),
	Definition.new(
		&"ultimate_keyboard",
		"Ultimate Keyboard",
		"The last keyboard you will ever need.",
		50000.0,
		150.00,
		4,
		Color("6ef0ff")
	),
]


## Returns the definition with this id, or null when there is no such upgrade.
static func find(id: StringName) -> Definition:
	for definition in ALL:
		if definition.id == id:
			return definition
	return null
