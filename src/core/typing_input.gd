class_name TypingInput
extends RefCounted

## Turns a raw key event into a named keystroke kind.
##
## Node-free and free of gameplay rules on purpose: this layer only says WHAT
## was pressed. Whether a keystroke pays anything is decided in Simulation, so
## future mechanics (bonus keys, modifier combos, holds) can be added there
## without touching the UI.

enum Kind {
	## A deliberate character insertion. The only kind that pays today.
	CHARACTER,
	## OS key-repeat from holding a key down. Inserts text, earns nothing.
	REPEATED_CHARACTER,
	BACKSPACE,
	DELETE,
	## Enter / Return.
	SUBMIT,
	## Arrows, Home/End, Page Up/Down.
	NAVIGATION,
	## Shift, Ctrl, Alt or Meta pressed on their own.
	MODIFIER,
	## A Ctrl/Alt/Meta combination, such as the Ctrl+V paste shortcut.
	SHORTCUT,
	## Key releases.
	RELEASE,
	## Anything else: function keys, Escape, Tab, dead keys.
	OTHER,
}


static func classify(event: InputEventKey) -> Kind:
	if not event.pressed:
		return Kind.RELEASE

	# Shift is excluded on purpose: Shift+A is a capital letter, not a shortcut.
	if event.ctrl_pressed or event.alt_pressed or event.meta_pressed:
		return Kind.SHORTCUT

	match event.keycode:
		KEY_BACKSPACE:
			return Kind.BACKSPACE
		KEY_DELETE:
			return Kind.DELETE
		KEY_ENTER, KEY_KP_ENTER:
			return Kind.SUBMIT
		KEY_SHIFT, KEY_CTRL, KEY_ALT, KEY_META:
			return Kind.MODIFIER
		KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN, KEY_HOME, KEY_END, KEY_PAGEUP, KEY_PAGEDOWN:
			return Kind.NAVIGATION

	# Printable characters only: this rejects backspace (8) and delete (127).
	if event.unicode >= 32 and event.unicode != 127:
		return Kind.REPEATED_CHARACTER if event.is_echo() else Kind.CHARACTER

	return Kind.OTHER
