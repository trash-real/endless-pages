class_name Page
extends Node3D

signal taken(page: Page)

@export var _take_audio_event: AudioEvent
@export_group("References")
@export var _interactible: InteractibleComponent


func _ready() -> void:
	_interactible.interacted.connect(_on_interactible_interacted)


func generate(data: PageData = null) -> void:
	if not data:
		data = PageData.new()
	
	set_enabled(true)


func take_page() -> void:
	set_enabled(false)
	
	AudioSystem.play_one_shot_at_position(_take_audio_event, self.global_position)
	
	taken.emit(self)


func set_enabled(enabled: bool = true) -> void:
	visible = enabled
	_interactible.set_enabled(enabled)


func _on_interactible_interacted() -> void:
	take_page()
