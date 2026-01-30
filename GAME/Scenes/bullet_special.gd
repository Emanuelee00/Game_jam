extends Area2D

@export var speed := 700.0
@export var damage := 3
@export var lifetime := 1000.0
 

var direction: Vector2 = Vector2.RIGHT

func _ready() -> void:
	add_to_group("player_attack")
	area_entered.connect(_on_area_entered)
	get_tree().create_timer(lifetime).timeout.connect(queue_free)

func _process(delta: float) -> void:
	global_position += direction.normalized() * speed * delta

func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("enemy_hurtbox"):
		var enemy := area.get_parent()
		if enemy != null and enemy.has_method("take_damage"):
			enemy.take_damage(damage)
