class_name EnemyDirector
extends Node
## Brings enemies into the round as pages are collected and manages them.

signal player_caught(by: EnemyProfile)

const SCREEN_ENEMY_LAYER: int = 8

var _roster: Array[EnemyProfile] = []
var _map: Map
var _player: Player
var _cores: Array[EnemyCore] = []

var _triggers: Array[SpawnTrigger] = []
var _alive: Dictionary[EnemyProfile, int] = {}

var _next_index: int = 0
var _caught: bool = false
var _screen_layer: CanvasLayer


## Called by Session once the map and player exist.
func setup(roster: Array[EnemyProfile], map: Map, player: Player) -> void:
	_roster = roster
	_map = map
	_player = player
	_screen_layer = CanvasLayer.new()
	_screen_layer.layer = SCREEN_ENEMY_LAYER
	add_child(_screen_layer)
	_activate_ready(0)


## Called by Session on every page.
func on_page_collected(total: int) -> void:
	for t in _triggers:
		t.page_collected(total)
	_activate_ready(total)


func _process(delta: float) -> void:
	if _caught or Constraints.has(Constraint.Type.WORLD_FROZEN):
		return
	for t in _triggers:
		t.tick(delta)


func _activate_ready(pages_collected: int) -> void:
	while _next_index < _roster.size() and _should_activate(_next_index, pages_collected):
		_activate(_roster[_next_index])
		_next_index += 1


## Placeholder: first enemy at round start, one more per page.
func _should_activate(roster_index: int, pages_collected: int) -> bool:
	return roster_index < pages_collected


func _activate(profile: EnemyProfile) -> void:
	_alive[profile] = 0
	for rule in profile.spawn_rules:
		var trigger := rule.create_trigger(profile)
		trigger.spawn_requested.connect(_try_spawn.bind(profile))
		_triggers.append(trigger)
		trigger.start()


func _try_spawn(profile: EnemyProfile) -> void:
	if _caught:
		return
	if profile.max_alive > 0 and _alive[profile] >= profile.max_alive:
		return
	_spawn(profile)


func _spawn(profile: EnemyProfile) -> void:
	var root := profile.scene.instantiate()
	var core := EnemyCore.find_in(root)
	assert(core != null, "%s's scene has no EnemyCore." % profile.name)
	core.setup(profile, _player)
	core.player_caught.connect(_on_player_caught)
	
	match profile.type:
		EnemyProfile.EnemyType.WORLD:
			_map.add_child(root)
			(root as Node3D).global_position = _map.pick_enemy_spawn(
				_player.global_position, profile.spawn_min_distance)
		EnemyProfile.EnemyType.SCREEN:
			_screen_layer.add_child(root)
	
	_cores.append(core)
	core.enable()
	
	_alive[profile] += 1
	root.tree_exiting.connect(func() -> void:
		_alive[profile] -= 1
		_cores.erase(core)
	)


func _on_player_caught(core: EnemyCore) -> void:
	if _caught:
		return
	_caught = true
	for c in _cores:
		c.disable()
	player_caught.emit(core.profile)
