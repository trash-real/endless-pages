class_name PlayerAudio
extends PlayerComponent
## Handles all player-related audio.

@export var _flashlight_click_in_event: AudioEvent
@export var _flashlight_click_out_event: AudioEvent
@export var _step_event: AudioEvent
@export var _step_player: AudioStreamPlayer3D

var _input: InputComponent
var _bob: PlayerCameraBob


func init() -> void:
	super()
	
	_input = _host.get_component(InputComponent)
	_bob = _host.get_component(PlayerCameraBob)
	
	create_bind(_input.light_pressed, _on_light_pressed)
	create_bind(_input.light_released, _on_light_released)
	create_bind(_bob.stepped, _on_stepped)


func _on_light_pressed() -> void:
	AudioSystem.play_one_shot_nondirectional(_flashlight_click_in_event)


func _on_light_released() -> void:
	AudioSystem.play_one_shot_nondirectional(_flashlight_click_out_event)


func _on_stepped() -> void:
	_step_player.stream = _step_event.stream
	_step_player.bus = _step_event.bus
	_step_player.volume_db = _step_event.volume_db
	_step_player.play()
