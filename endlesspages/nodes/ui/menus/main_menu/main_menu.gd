class_name MainMenu
extends Node
## Manages opening/closing menus in the title screen and transitioning between them.

signal menu_closed

# Settings is more of a pop-up than of a menu so it is not here.
# EXIT means that we are leaving the main menu and only want the exit transition.
enum Menu { TITLE, PLAY, EXIT, }

const MENU_SCENES: Dictionary[Menu, PackedScene] = {
	Menu.TITLE: preload("uid://bj6jtexourpfa"),
}

@export var _starting_menu: Menu

var _current_menu: MenuScreen


func _ready() -> void:
	open_menu_instant(_starting_menu)


func open_menu(new: Menu) -> void:
	close_current_menu()
	await menu_closed
	
	if new == Menu.EXIT:
		return
	
	var menu: MenuScreen = MENU_SCENES[new].instantiate()
	menu.initialize(self)
	add_child(menu)
	_current_menu = menu


func open_menu_instant(new: Menu) -> void:
	close_current_menu()
	
	var menu: MenuScreen = MENU_SCENES[new].instantiate()
	menu.initialize(self)
	add_child(menu)
	_current_menu = menu


func close_current_menu() -> void:
	if is_instance_valid(_current_menu):
		_current_menu.queue_free()
	menu_closed.emit()
