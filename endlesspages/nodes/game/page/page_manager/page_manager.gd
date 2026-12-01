class_name PageManager
extends Node
## Handles randomly generating pages in a map.

static var instance: PageManager

signal page_taken(page: Page)

@export var settings: PageGenerationSettings

var _all_pages: Array[Page]
var _pool: Array[Page]
var _generated: Array[Page]

var _total_collected: int = 0
var _last_collected: Page
var _pages_until_refresh: int = 0


func _ready() -> void:
	instance = self


func reset() -> void:
	_last_collected = null
	_total_collected = 0


func setup() -> void:
	# Get all pages in array
	var all = get_tree().get_nodes_in_group("Page")
	for page in all:
		if page is Page:
			_all_pages.push_back(page)
	
	refresh()


func refresh() -> void:
	print("Refresh")
	# Set all pages to inactive
	disable_all_pages()
	
	# Reset pages needed until refresh
	_pages_until_refresh = settings.pages_until_refresh
	
	# Reset page arrays
	_pool.clear()
	_generated.clear()
	
	# Get new page location pool
	refresh_pool()
	
	# Generate pages
	generate()


func disable_all_pages() -> void:
	for page in _all_pages:
		if page is Page:
			page.set_enabled(false)
			if page.taken.is_connected(_on_page_taken):
				page.taken.disconnect(_on_page_taken)


func refresh_pool() -> void:
	var candidates := _all_pages.duplicate()
	candidates.shuffle()
	var n := candidates.size()
	if settings.total_possible_locations > 0:
		n = mini(settings.total_possible_locations, n)
	_pool = candidates.slice(0, n)


func generate() -> void:
	var pool := _pool.duplicate()
	pool.erase(_last_collected)
	pool.shuffle()
	for page in pool.slice(0, mini(settings.max_pages_to_generate, pool.size())):
		_generated.push_back(page)
		page.generate()
		page.taken.connect(_on_page_taken)


func get_total_collected() -> int:
	return _total_collected


func _on_page_taken(page: Page) -> void:
	_total_collected += 1
	_last_collected = page
	
	page_taken.emit(page)
	
	_pages_until_refresh -= 1
	if _pages_until_refresh <= 0:
		refresh()
