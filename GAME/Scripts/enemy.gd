extends CharacterBody2D

@export var speed_min := 80.0
@export var speed_max := 160.0
@export var change_time_min := 0.6
@export var change_time_max := 1.4
@export var max_hp := 5

var hp := 0
var velocity_dir := Vector2.ZERO
var timer := 0.0
var next_change := 1.0

@export var life_bar_path: NodePath
@onready var life_bar: ProgressBar = get_node_or_null(life_bar_path)


func _ready() -> void:
	randomize()
	hp = max_hp

	if life_bar == null:
		push_error("LifeBar NON TROUVÉE — vérifie le NodePath dans l’Inspector")
		return

	life_bar.max_value = float(max_hp)
	life_bar.value = float(hp)

	_pick_new_direction()

func _physics_process(delta: float) -> void:
	timer += delta
	if timer >= next_change:
		_pick_new_direction()

	velocity = velocity_dir
	move_and_slide()

func _pick_new_direction() -> void:
	timer = 0.0
	next_change = randf_range(change_time_min, change_time_max)

	var angle := randf_range(0.0, TAU)
	var spd := randf_range(speed_min, speed_max)
	velocity_dir = Vector2.RIGHT.rotated(angle) * spd

func take_damage(amount: int) -> void:
	hp = max(hp - amount, 0)
	print("Enemy HP:", hp)

	if is_instance_valid(life_bar):
		life_bar.value = hp

	if hp <= 0:
		queue_free()

func _on_hitbox_area_entered(area: Area2D) -> void:
	if area.is_in_group("player_attack"):
		take_damage(1)


func _on_hitbox_body_entered(body: Node2D) -> void:
	pass # Replace with function body.
