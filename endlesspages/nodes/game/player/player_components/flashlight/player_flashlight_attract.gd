class_name PlayerFlashlightAttract
extends PlayerComponent
## Decides what the flashlight is attracted to.
##
## Attracts to enemies first, then interactibles.

signal attractor_updated(target: Node3D)

@export_group("Lock-on")
## Fraction of the light's angle an attractor must be inside to get locked onto.
@export_range(0.0, 1.0) var _lock_angle_scale: float = 0.2
## Fraction of the light's angle an attractor must stay inside to keep the lock.
## Larger than the lock angle so it doesn't flicker at the edge.
@export_range(0.0, 2.0) var _release_angle_scale: float = 0.3
## Extra distance past light_effect_range before an existing lock lets go.
@export var _release_range_margin: float = 1.0
## Layers that block the light.
@export_flags_3d_physics var _occlusion_mask: int = 1

@export_group("References")
## Where the light comes from. Usually FlashlightBase.
@export var _origin: Node3D

var _interaction: PlayerInteraction
var _camera: PlayerCameraRotation

var _interact_attractor: Node3D
var _lit_attractor: FlashlightAttractorComponent
var _current: Node3D


func init() -> void:
	super()
	_interaction = _host.get_component(PlayerInteraction)
	_camera = _host.get_component(PlayerCameraRotation)
	create_bind(_interaction.target_changed, _on_interaction_target_changed)


func physics_tick(_delta: float) -> void:
	_set_lit_attractor(_find_lit_attractor())
	_update_current()


func deactivate() -> void:
	_set_lit_attractor(null)
	_interact_attractor = null
	_update_current()


func get_attraction_position() -> Variant:
	if not is_instance_valid(_current):
		return null
	return _current.global_position


#region Lit attractors
func _find_lit_attractor() -> FlashlightAttractorComponent:
	if _player.light_state.get_state() != PlayerFlashlightController.LightState.ON:
		return null

	var lock_range := _player.stats.light_effect_range
	var release_range := lock_range + _release_range_margin

	if is_instance_valid(_lit_attractor) and _is_in_beam(_lit_attractor, _release_angle_scale, release_range):
		return _lit_attractor

	var best: FlashlightAttractorComponent = null
	var best_angle: float = INF
	for node in get_tree().get_nodes_in_group(FlashlightAttractorComponent.GROUP):
		var a := node as FlashlightAttractorComponent
		if not _is_in_beam(a, _lock_angle_scale, lock_range):
			continue
		var angle := _angle_to(a)
		if angle < best_angle:
			best = a
			best_angle = angle
	return best


func _is_in_beam(a: FlashlightAttractorComponent, angle_scale: float, max_range: float) -> bool:
	if not is_instance_valid(a) or not is_instance_valid(a.target):
		return false
	if not a.is_in_group(FlashlightAttractorComponent.GROUP):
		return false

	var from := _origin.global_position
	var to := a.target.global_position
	if from.distance_to(to) > max_range:
		return false
	if _angle_to(a) > deg_to_rad(_player.stats.light_angle * angle_scale):
		return false

	var query := PhysicsRayQueryParameters3D.create(from, to, _occlusion_mask)
	return _origin.get_world_3d().direct_space_state.intersect_ray(query).is_empty()


## Uses camera aim, not the beam itself, so being attracted doesn't hold the lock on its own.
func _angle_to(a: FlashlightAttractorComponent) -> float:
	return _camera.get_forward_vector().angle_to(a.target.global_position - _origin.global_position)


func _set_lit_attractor(new: FlashlightAttractorComponent) -> void:
	if is_instance_valid(_lit_attractor) and new == _lit_attractor:
		return
	if is_instance_valid(_lit_attractor):
		_lit_attractor.set_lit(false)
	_lit_attractor = new
	if new != null:
		new.set_lit(true)
#endregion


func _update_current() -> void:
	var next: Node3D = null
	if is_instance_valid(_lit_attractor):
		next = _lit_attractor.target
	elif is_instance_valid(_interact_attractor):
		next = _interact_attractor

	if next == _current:
		return
	_current = next
	attractor_updated.emit(_current)


func _on_interaction_target_changed(new: InteractibleComponent) -> void:
	_interact_attractor = null
	if is_instance_valid(new):
		for child in new.get_parent().get_children():
			if child is FlashlightAttractorComponent and is_instance_valid(child.target):
				_interact_attractor = child.target
				break
	_update_current()
