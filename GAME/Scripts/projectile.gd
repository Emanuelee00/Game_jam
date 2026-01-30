extends Area2D

@export var speed := 600.0
@export var damage := 1
@export var lifetime := 2.0

var direction := Vector2.RIGHT

func _ready() -> void:
	add_to_group("player_attack")
	area_entered.connect(_on_area_entered)

	await get_tree().create_timer(lifetime).timeout
	queue_free()

func _physics_process(delta: float) -> void:
	global_position += direction.normalized() * speed * delta

func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("enemy_hurtbox"):
		var enemy := area.get_parent()
		if enemy != null and enemy.has_method("take_damage"):
			enemy.take_damage(damage)
		queue_free()
