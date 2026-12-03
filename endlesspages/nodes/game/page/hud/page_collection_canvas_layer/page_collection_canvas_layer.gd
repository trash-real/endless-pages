class_name PageCollectionCanvasLayer
extends CanvasLayer

@export_group("Tweening")
@export var _number_tween_settings_list: Array[TweenSettings]

@export_group("References")
@export var _page_count_container: BoxContainer
@export var _page_count_text_old: RichTextLabel
@export var _page_count_text_new: RichTextLabel
@export var _pages_required_text: RichTextLabel
@export var _fade_up_anim: UIFadeUpAnimator

var _count_tween: Tween
var _newest_page: Page

const COUNT_START_POS: Vector2 = Vector2(0.0, -23.0)
const COUNT_END_POS: Vector2 = Vector2(0.0, 22.0)
const FADE_OUT_BUFFER: float = 0.5


func _update_count(count: int) -> void:
	_page_count_text_old.text = str(count - 1)
	_page_count_text_new.text = str(count)
	_page_count_container.offset_transform_position = COUNT_START_POS


## Called by Session.
func show_page_collected(page: Page, count: int) -> void:
	_newest_page = page
	if _count_tween:
		_count_tween.kill()
	
	_update_count(count)
	
	if _should_continue(page):
		await _fade_up_anim.fade_in().finished
	
	if _should_continue(page):
		await _tween_page_count().finished
	
	if _should_continue(page):
		await get_tree().create_timer(FADE_OUT_BUFFER).timeout
	
	if _should_continue(page):
		_fade_up_anim.fade_out()


func set_required_pages(amount: int) -> void:
	_pages_required_text.text = str(amount)


func _tween_page_count() -> Tween:
	var settings: TweenSettings = _number_tween_settings_list.pick_random()
	
	_count_tween = create_tween()
	_count_tween.tween_property(_page_count_container, "offset_transform_position", COUNT_END_POS, settings.time)\
		.set_ease(settings.ease).set_trans(settings.trans)
	
	return _count_tween


func _should_continue(page: Page) -> bool:
	if page == _newest_page:
		return true
	else:
		return false
