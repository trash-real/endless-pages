class_name Map
extends Node3D

@export var page_generation_settings: PageGenerationSettings
@export var player_spawn_locations: Array[Node3D]
@export var enemy_spawn_locations: Array[Node3D]

const PLAYER_SCENE: PackedScene = preload("uid://ub6136cfun7q")


func spawn_player(stats: PlayerStats) -> Player:
	var location: Node3D = null
	if not player_spawn_locations.is_empty():
		location = player_spawn_locations.pick_random()
	else:
		push_error("No player spawn locations found.")
	
	var player: Player = PLAYER_SCENE.instantiate()
	player.setup(stats)
	add_child(player)
	player.global_position = location.global_position if is_instance_valid(location) else Vector3.ZERO
	player.global_rotation = location.global_rotation if is_instance_valid(location) else Vector3.ZERO
	
	player.enable()
	return player


## Closest enemy spawn that's at least min_distance from avoid.
## If none are far enough, falls back to the farthest spawn.
func pick_enemy_spawn(avoid: Vector3, min_distance: float) -> Vector3:
	if enemy_spawn_locations.is_empty():
		return Vector3.ZERO
	
	var closest_valid: Node3D = null
	var closest_dist: float = INF
	var farthest: Node3D = null
	var farthest_dist: float = -INF
	
	for location in enemy_spawn_locations:
		var dist := location.global_position.distance_to(avoid)
		if dist >= min_distance and dist < closest_dist:
			closest_valid = location
			closest_dist = dist
		if dist > farthest_dist:
			farthest = location
			farthest_dist = dist
	
	return (closest_valid if closest_valid != null else farthest).global_position
