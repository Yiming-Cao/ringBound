extends Control

const AttackRing = preload("res://AttackRing.gd")

enum Relic { NONE, LIFE, FIRE, STONE }

## Pas deze beginwaarden aan in de Inspector om het gevecht te balanceren.
@export var starting_player_health: int = 30
@export var starting_enemy_health: int = 30
@export var damage_per_action: int = 10

@onready var home_page: Control = $HomePage
@onready var relic_page: Control = $RelicSelection
@onready var game_page: Control = $GamePage
@onready var win_page: Control = $WinPage
@onready var lose_page: Control = $LosePage
@onready var player_health_label: Label = $GamePage/Content/PlayerHealthLabel
@onready var enemy_health_label: Label = $GamePage/Content/EnemyHealthLabel
@onready var relic_label: Label = $GamePage/Content/RelicLabel
@onready var attack_rings: HBoxContainer = $GamePage/Content/AttackRings
@onready var burn_label: Label = $GamePage/Content/BurnLabel
@onready var enemy_attack_button: Button = $GamePage/Content/EnemyAttackButton

var selected_relic: Relic = Relic.NONE
var max_player_health: int
var enemy_burn: int
var enemy_damage: int
var player_health: int
var enemy_health: int
var combat_over: bool = true

func _ready() -> void:
	$HomePage/Content/StartButton.pressed.connect(_choose_relic)
	$RelicSelection/Content/LifeButton.pressed.connect(_start_combat.bind(Relic.LIFE))
	$RelicSelection/Content/FireButton.pressed.connect(_start_combat.bind(Relic.FIRE))
	$RelicSelection/Content/StoneButton.pressed.connect(_start_combat.bind(Relic.STONE))
	$RelicSelection/Content/HomeButton.pressed.connect(_show_home)
	for ring: AttackRing in attack_rings.get_children():
		ring.pressed.connect(_attack_enemy.bind(ring))
	enemy_attack_button.pressed.connect(_enemy_attacks)
	$GamePage/Content/BackButton.pressed.connect(_show_home)
	$WinPage/Content/RestartButton.pressed.connect(_choose_relic)
	$LosePage/Content/RestartButton.pressed.connect(_choose_relic)
	$WinPage/Content/HomeButton.pressed.connect(_show_home)
	$LosePage/Content/HomeButton.pressed.connect(_show_home)
	_show_home()

func _choose_relic() -> void:
	selected_relic = Relic.NONE
	_show_page(relic_page)

func _start_combat(relic: Relic) -> void:
	if not relic_page.visible or relic == Relic.NONE:
		return
	selected_relic = relic
	# Begin elk gevecht met de basiswaarden, zodat bonussen niet stapelen.
	max_player_health = starting_player_health
	var damage_bonus := 0
	enemy_burn = 0
	enemy_damage = damage_per_action
	match selected_relic:
		Relic.LIFE:
			max_player_health += 5
			relic_label.text = "Levenssteen (+5 maximale HP)"
		Relic.FIRE:
			damage_bonus = 5
			relic_label.text = "Vuurkern (+5 schade per aanval)"
		Relic.STONE:
			enemy_damage = maxi(0, enemy_damage - 2)
			relic_label.text = "Stenen huid (-2 ontvangen schade)"

	player_health = max_player_health
	enemy_health = starting_enemy_health
	combat_over = false
	for ring: AttackRing in attack_rings.get_children():
		ring.set_damage_bonus(damage_bonus)
	enemy_attack_button.text = "Laat de vijand aanvallen (-%d HP)" % enemy_damage
	_update_health_labels()
	_show_page(game_page)

func _attack_enemy(ring: AttackRing) -> void:
	if combat_over:
		return
	enemy_health = maxi(0, enemy_health - ring.damage)
	enemy_burn += ring.burn_stacks
	_update_health_labels()
	if enemy_health == 0:
		_end_combat(true)

func _enemy_attacks() -> void:
	if combat_over:
		return
	player_health = maxi(0, player_health - enemy_damage)
	_update_health_labels()
	if player_health == 0:
		_end_combat(false)

func _update_health_labels() -> void:
	player_health_label.text = "Speler: %d / %d HP" % [player_health, max_player_health]
	enemy_health_label.text = "Vijand: %d / %d HP" % [enemy_health, starting_enemy_health]
	burn_label.text = "Burn op de vijand: %d" % enemy_burn

func _end_combat(player_won: bool) -> void:
	combat_over = true
	_show_page(win_page if player_won else lose_page)

func _show_home() -> void:
	combat_over = true
	selected_relic = Relic.NONE
	_show_page(home_page)

func _show_page(page_to_show: Control) -> void:
	for page in [home_page, relic_page, game_page, win_page, lose_page]:
		page.visible = page == page_to_show
