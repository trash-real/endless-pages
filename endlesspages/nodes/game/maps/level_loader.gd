class_name LevelLoader
extends Node
## Handles loading/unloading 3D game levels.

static var instance: LevelLoader


func _ready() -> void:
	pass


func load_level_packed(scene: PackedScene) -> void:
	if is_instance_valid(scene) and scene is PackedScene:
		var level := scene.instantiate()
		add_child(level)
	
	# HACK
	PageManager.instance.setup()


func _enter_tree() -> void:
	if not is_instance_valid(instance):
		instance = self


func _exit_tree() -> void:
	if is_instance_valid(instance) and instance == self:
		instance = null
