class_name EnemyCore
extends Node
## The enemy equivalent of [Player].
##
## Must be a child of the enemy's root node. The root can be any node type.
## CharacterBody3D for 3D enemies, Control for 2D enemies, etc.

signal player_caught(core: EnemyCore)

var profile: EnemyProfile
var player: Player
var components: ComponentHost

## Frames between component ticks.
var think_interval: int = 1:
	set(value):
		think_interval = maxi(value, 1)
		_frames_until_think = randi_range(1, think_interval)  # stagger enemy ticks

var _pending_delta: float = 0.0
var _frames_until_think: int = 1


static func find_in(root: Node) -> EnemyCore:
	for child in root.get_children():
		if child is EnemyCore:
			return child
	return null


## Called before adding to tree.
func setup(p: EnemyProfile, pl: Player) -> void:
	profile = p
	player = pl


func _ready() -> void:
	components = ComponentHost.new(owner)
	# only set up components when the root node is ready
	owner.ready.connect(_on_owner_ready, CONNECT_ONE_SHOT)


func _on_owner_ready() -> void:
	components.setup()
	Constraints.changed.connect(components.refresh_all)


func _exit_tree() -> void:
	if Constraints.changed.is_connected(components.refresh_all):
		Constraints.changed.disconnect(components.refresh_all)
	disable()


## Called after adding to tree and positioning.
func enable() -> void:
	components.start()


func disable() -> void:
	components.stop()


func despawn() -> void:
	owner.queue_free()


func _process(delta: float) -> void:
	_pending_delta += delta
	_frames_until_think -= 1
	if _frames_until_think > 0:
		return
	_frames_until_think = think_interval
	components.tick(_pending_delta)
	_pending_delta = 0.0


## movement every physics frame
func _physics_process(delta: float) -> void:
	components.physics_tick(delta)
	if components.running and owner is CharacterBody3D:
		(owner as CharacterBody3D).move_and_slide()


func catch_player() -> void:
	player_caught.emit(self)
