@tool
class_name EnhancedButton
extends Button
## Enhanced button that:
##
## Allows reactive scaling based on mouse hover/clicking.
## Replaces the built in Label with a RichTextLabel to support BBCode.

signal focused
signal unfocused

signal _color_set(new: Color)

@export_group("Default", "default")
## Text the button will show. Leave the [Button] text box blank or this will not work correctly.
@export var default_text: String = "Button":
	set(value):
		default_text = value
		_button_text = value
@export_range(8, 128, 1) var default_font_size: int = 24:
	set(value):
		default_font_size = value
		_font_size = value
@export var default_text_color: Color = Color.WHITE:
	set(value):
		default_text_color = value
		if not disable:
			_color = default_text_color
@export var default_horizontal_alignment: HorizontalAlignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER:
	set(value):
		default_horizontal_alignment = value
		_align_h = value
@export var default_vertical_alignment: VerticalAlignment = VerticalAlignment.VERTICAL_ALIGNMENT_CENTER:
	set(value):
		default_vertical_alignment = value
		_align_v = value
@export_group("Reaction", "react")
@export var react_text: String = "[wave]Button"
@export_range(8, 128, 1) var react_font_size: int = 28
@export_group("Disable")
@export var disable: bool = false:
	set(value):
		disable = value
		_on_disable_set(value)
@export var disabled_text_color: Color = Color(0.5, 0.5, 0.5, 1.0):
	set(value):
		disabled_text_color = value
		if disable:
			_color = disabled_text_color
@export_group("Tweening")
@export var tween_settings: TweenSettings = TweenSettings.new()
@export_group("References")
@export var label: RichTextLabel

var _button_text: String:
	set(value):
		_button_text = value
		if label:
			label.text = value
var _font_size: int:
	set(value):
		_font_size = value
		if label:
			label.add_theme_font_size_override("normal_font_size", _font_size)
var _color: Color:
	set(value):
		_color = value
		_color_set.emit(value)
		if label:
			label.add_theme_color_override("default_color", _color)
var _align_h: HorizontalAlignment:
	set(value):
		_align_h = value
		if label:
			label.horizontal_alignment = _align_h
var _align_v: VerticalAlignment:
	set(value):
		_align_v = value
		if label:
			label.vertical_alignment = _align_v
var _font_size_tween: Tween
var _hover: bool = false


func _ready() -> void:
	assert(label != null, "EnhancedButton could not find RichTextLabel child.")
	_button_text = default_text
	_set_font_size_instant(default_font_size)
	_color = default_text_color
	_align_h = default_horizontal_alignment
	_align_v = default_vertical_alignment
	
	_on_disable_set(disable)


func set_color(new: Color) -> void:
	_color = new


## Connected to Button's mouse_entered signal.
func _on_mouse_entered() -> void:
	if disable:
		return
	_hover = true
	focused.emit()
	_set_font_size(react_font_size)
	_set_text(react_text)
	
	# Play button hover sound


## Connected to Button's mouse_exited signal.
func _on_mouse_exited() -> void:
	if disable:
		return
	_hover = false
	unfocused.emit()
	_set_font_size(default_font_size)
	if _button_text == react_text:
		_set_text(default_text)


## Sets RichTextLabel text to the specified value.
func _set_text(new: String) -> void:
	_button_text = new


## Tweens RichTextLabel font size to the specified value.
func _set_font_size(new: int) -> void:
	_font_size_tween = _reset_tween(_font_size_tween)
	_font_size_tween.tween_property(self, "_font_size", new, tween_settings.time)\
		.set_ease(tween_settings.ease).set_trans(tween_settings.trans)


## Sets RichTextLabel font size to the specified value without tweens.
func _set_font_size_instant(new: int) -> void:
	_font_size = new


## Helper function to prevent bloating script with tween resets.
func _reset_tween(tween: Tween) -> Tween:
	if tween:
		tween.kill()
	return create_tween()


func _on_pressed() -> void:
	# Play button pressed sound
	pass


func _on_disable_set(dis: bool) -> void:
	disabled = dis
	if dis:
		_set_text(default_text)
		_set_font_size(default_font_size)
		_color = disabled_text_color
		_hover = false
	elif _hover:
		_set_text(react_text)
		_set_font_size(react_font_size)
		_color = default_text_color # TODO change if adding hover_color property
	else:
		_set_text(default_text)
		_set_font_size(default_font_size)
		_color = default_text_color
