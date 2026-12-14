extends Control

# These pages are ordinary controls in Main.tscn, so their text and buttons
# can be edited directly in the Godot scene tree and Inspector.
@onready var home_page: Control = $HomePage
@onready var game_page: Control = $GamePage
@onready var win_page: Control = $WinPage
@onready var lose_page: Control = $LosePage

func _ready() -> void:
	$HomePage/Content/StartButton.pressed.connect(_show_game_page)
	$GamePage/Content/PreviewWinButton.pressed.connect(_show_win_page)
	$GamePage/Content/PreviewLoseButton.pressed.connect(_show_lose_page)
	$GamePage/Content/BackButton.pressed.connect(_show_home_page)
	$WinPage/Content/BackButton.pressed.connect(_show_game_page)
	$LosePage/Content/BackButton.pressed.connect(_show_game_page)
	_show_home_page()

func _show_home_page() -> void:
	_show_page(home_page)

func _show_game_page() -> void:
	_show_page(game_page)

func _show_win_page() -> void:
	_show_page(win_page)

func _show_lose_page() -> void:
	_show_page(lose_page)

func _show_page(page_to_show: Control) -> void:
	for page in [home_page, game_page, win_page, lose_page]:
		page.visible = page == page_to_show
