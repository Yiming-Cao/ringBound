extends Control

## Pas deze beginwaarden aan in de Inspector om het gevecht te balanceren.
@export var starting_player_health: int = 30
@export var starting_enemy_health: int = 30
@export var damage_per_action: int = 10

@onready var home_page: Control = $HomePage
@onready var game_page: Control = $GamePage
@onready var win_page: Control = $WinPage
@onready var lose_page: Control = $LosePage
@onready var player_health_label: Label = $GamePage/Content/PlayerHealthLabel
@onready var enemy_health_label: Label = $GamePage/Content/EnemyHealthLabel

var player_health: int
var enemy_health: int
var combat_over: bool = false

func _ready() -> void:
	$HomePage/Content/StartButton.pressed.connect(_start_combat)
	$GamePage/Content/AttackButton.pressed.connect(_attack_enemy)
	$GamePage/Content/EnemyAttackButton.pressed.connect(_enemy_attacks)
	$GamePage/Content/BackButton.pressed.connect(_show_home)
	$WinPage/Content/RestartButton.pressed.connect(_start_combat)
	$LosePage/Content/RestartButton.pressed.connect(_start_combat)
	$WinPage/Content/HomeButton.pressed.connect(_show_home)
	$LosePage/Content/HomeButton.pressed.connect(_show_home)
	_reset_combat()
	_show_page(home_page)

func _start_combat() -> void:
	_reset_combat()
	_show_page(game_page)

func _reset_combat() -> void:
	player_health = starting_player_health
	enemy_health = starting_enemy_health
	combat_over = false
	_update_health_labels()

func _attack_enemy() -> void:
	if combat_over:
		return
	enemy_health = maxi(0, enemy_health - damage_per_action)
	_update_health_labels()
	if enemy_health == 0:
		_end_combat(true)

func _enemy_attacks() -> void:
	if combat_over:
		return
	player_health = maxi(0, player_health - damage_per_action)
	_update_health_labels()
	if player_health == 0:
		_end_combat(false)

func _update_health_labels() -> void:
	player_health_label.text = "Speler: %d / %d HP" % [player_health, starting_player_health]
	enemy_health_label.text = "Vijand: %d / %d HP" % [enemy_health, starting_enemy_health]

func _end_combat(player_won: bool) -> void:
	combat_over = true
	_show_page(win_page if player_won else lose_page)

func _show_home() -> void:
	combat_over = true
	_show_page(home_page)

func _show_page(page_to_show: Control) -> void:
	for page in [home_page, game_page, win_page, lose_page]:
		page.visible = page == page_to_show
