class_name ChaserBrain
extends EnemyBrain
## Rises from the ground and hunts the player, faster the further away they are.
## Light blinds and slows it. Enough light sends it back underground for good.

enum State { EMERGING, CHASING, BLINDED, DYING }

const TRANSITIONS: Dictionary = {
	State.EMERGING: [State.CHASING],
	State.CHASING: [State.BLINDED],
	State.BLINDED: [State.CHASING, State.DYING],
	State.DYING: [],
}

@export_group("Emerging")
@export var emerge_tween_settings: TweenSettings

@export_group("Chasing")
## Speed when the player is at or inside near_distance.
@export var near_speed: float = 2.5
## Speed when the player is at or beyond far_distance. Player runs at 5.0.
@export var far_speed: float = 7.0
@export var near_distance: float = 5.0
@export var far_distance: float = 30.0
@export var catch_distance: float = 1.2
## Speed multiplier at level 20 (1.0 at level 0).
@export var max_level_speed_scale: float = 1.5

@export_group("Light")
## Speed multiplier while lit.
@export_range(0.0, 1.0) var blinded_speed_scale: float = 0.35
## Seconds of light needed to send it back underground.
@export var exposure_to_die: float = 2.0
## Exposure lost per second while not lit. 0 = light damage is permanent.
@export var exposure_recovery: float = 1.0

@export_group("Dying")
@export var die_tween_settings: TweenSettings

@export_group("References")
@export var _attractor: FlashlightAttractorComponent
@export var _visual: Node3D
@export var _sprite: AnimatedSprite3D

var state: StateMachine = StateMachine.new(State.EMERGING, TRANSITIONS)

var _mover: NavMover3D
var _body: Node3D
var _exposure: float = 0.0
var _level_scale: float = 1.0
var _started: bool = false

var _scale_tween: Tween


func init() -> void:
	super()
	_mover = _host.get_component(NavMover3D)
	_body = _host.node as Node3D
	
	state.changed.connect(_on_state_changed)
	create_bind(_attractor.lit_changed, _on_lit_changed)
	
	print("Chaser spawned")


func activate() -> void:
	_level_scale = lerpf(1.0, max_level_speed_scale, _core.profile.level / 20.0)
	if not _started:
		_started = true
		_enter(state.get_state())
	else:
		_on_lit_changed(_attractor.lit)


func tick(delta: float) -> void:
	match state.get_state():
		State.CHASING:
			_exposure = maxf(0.0, _exposure - exposure_recovery * delta)
			_chase(1.0)
		State.BLINDED:
			_exposure += delta
			if _exposure >= exposure_to_die:
				state.request(State.DYING)
				return
			_chase(blinded_speed_scale)


func _chase(speed_scale: float) -> void:
	var distance := _body.global_position.distance_to(_core.player.global_position)
	if distance <= catch_distance:
		_core.catch_player()
		return
	var t := clampf(inverse_lerp(near_distance, far_distance, distance), 0.0, 1.0)
	_mover.speed = lerpf(near_speed, far_speed, t) * _level_scale * speed_scale


#region States
func _on_state_changed(_from: int, to: int) -> void:
	_enter(to)


func _enter(s: int) -> void:
	match s:
		State.EMERGING:
			_mover.stop()
			_sprite.animation = "standing"
			await emerge_scale_in().finished
			state.request(State.CHASING)
		State.CHASING:
			_attractor.set_attractable(true)
			_mover.follow(_core.player)
			_sprite.animation = "walk"
		State.BLINDED:
			_sprite.animation = "blinded"
		State.DYING:
			_attractor.set_attractable(false)
			_mover.stop()
			_sprite.animation = "dead"
			await die_scale_out().finished
			_core.despawn()
#endregion


#region Tweening
func emerge_scale_in() -> Tween:
	_visual.scale = Vector3.ZERO
	_scale_tween = Shortcuts.recreate_tween(_scale_tween, self)
	_scale_tween.tween_property(_visual, "scale", Vector3.ONE, emerge_tween_settings.time)\
		.set_ease(emerge_tween_settings.ease).set_trans(emerge_tween_settings.trans)
	return _scale_tween


func die_scale_out() -> Tween:
	_visual.scale = Vector3.ONE
	_scale_tween = Shortcuts.recreate_tween(_scale_tween, self)
	_scale_tween.tween_property(_visual, "scale", Vector3.ZERO, die_tween_settings.time)\
		.set_ease(die_tween_settings.ease).set_trans(die_tween_settings.trans)
	return _scale_tween
#endregion


#region Signals
func _on_lit_changed(lit: bool) -> void:
	state.request(State.BLINDED if lit else State.CHASING)
#endregion
