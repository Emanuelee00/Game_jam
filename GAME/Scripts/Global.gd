extends Node

signal score_changed(new_score: int)
signal mask_changed(new_id: int)


var selected_mask_id: int = 1
var score: int = 0
var highest_y: float = INF

const MASKS := {
	1: { # SPEED / DASH
		"name": "Runner",
		"speed_mult": 1.35,
		"jump_mult": 1.0,
		"double_jump": false,
		"dash": true,
		"dash_speed_mult": 2.4,
		"dash_time": 0.14,
		"dash_cooldown": 0.6,
		"shield": false,
		"shoot_cooldown_mult": 1.0,
	},
	2: { # DOUBLE JUMP
		"name": "Acrobat",
		"speed_mult": 1.05,
		"jump_mult": 1.0,
		"double_jump": true,
		"dash": false,
		"dash_speed_mult": 2.0,
		"dash_time": 0.12,
		"dash_cooldown": 0.8,
		"shield": false,
		"shoot_cooldown_mult": 1.0,
	},
	3: { # HIGH JUMP
		"name": "High Jump",
		"speed_mult": 1.0,
		"jump_mult": 1.25,
		"double_jump": false,
		"dash": false,
		"dash_speed_mult": 2.0,
		"dash_time": 0.12,
		"dash_cooldown": 0.8,
		"shield": false,
		"shoot_cooldown_mult": 1.0,
	},
	4: { # SHIELD
		"name": "Shield",
		"speed_mult": 0.95,
		"jump_mult": 1.0,
		"double_jump": false,
		"dash": false,
		"dash_speed_mult": 2.0,
		"dash_time": 0.12,
		"dash_cooldown": 0.8,
		"shield": true,
		"shoot_cooldown_mult": 1.0,
	},
	5: { # FAST SHOOT
		"name": "Gunslinger",
		"speed_mult": 1.1,
		"jump_mult": 1.0,
		"double_jump": false,
		"dash": true,
		"dash_speed_mult": 2.2,
		"dash_time": 0.12,
		"dash_cooldown": 0.7,
		"shield": false,
		"shoot_cooldown_mult": 0.6,
	},
}


func reset_score() -> void:
	score = 0
	highest_y = INF
	emit_signal("score_changed", score)


func add_score(amount: int) -> void:
	score += amount
	emit_signal("score_changed", score)

func set_mask(id: int) -> void:
	if not MASKS.has(id):
		id = 1
	selected_mask_id = id
	emit_signal("mask_changed", selected_mask_id)
	print("Global: selected_mask_id =", selected_mask_id)


func get_mask_data(id: int) -> Dictionary:
	return MASKS.get(id, MASKS[1])


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
