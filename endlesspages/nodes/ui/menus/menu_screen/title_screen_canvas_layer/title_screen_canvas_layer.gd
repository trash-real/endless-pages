extends MenuScreen

const LEVEL: PackedScene = preload("uid://cmfdtq1nrum3s")


func _on_play_pressed() -> void:
	await _menu.close_current_menu()
	_menu.play_requested.emit()


## Quit game
func _on_quit_pressed() -> void:
	await _menu.close_current_menu()
	_menu.quit_requested.emit()
