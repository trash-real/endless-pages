class_name Map
extends Node3D

@export var page_generation_settings: PageGenerationSettings
@export var spawn_locations: Array[Node3D]

const PLAYER_SCENE: PackedScene = preload("uid://ub6136cfun7q")


func spawn_player(stats: PlayerStats) -> void:
	var location: Node3D = null
	if not spawn_locations.is_empty():
		location = spawn_locations.pick_random()
	
	var player: Player = PLAYER_SCENE.instantiate()
	player.setup(stats)
	add_child(player)
	player.global_position = location.global_position if is_instance_valid(location) else Vector3.ZERO
	player.global_rotation = location.global_rotation if is_instance_valid(location) else Vector3.ZERO
	
	player.enable()
