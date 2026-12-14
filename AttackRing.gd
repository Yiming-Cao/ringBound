extends Button

@export var base_damage: int
@export var burn_stacks: int = 0

@onready var ring_name: String = text
var damage: int

func _ready() -> void:
	set_damage_bonus(0)

func set_damage_bonus(bonus: int) -> void:
	damage = base_damage + bonus
	text = "%s\n%d schade" % [ring_name, damage]
	if burn_stacks > 0:
		text += "\n+%d Burn" % burn_stacks
