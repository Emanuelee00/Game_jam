extends CharacterBody2D

@export var speed := 80.0
@export var gravity := 1500.0

var dir := 1

func _ready() -> void:
	randomize()
	dir = [-1, 1].pick_random()

func _physics_process(delta: float) -> void:
	velocity.y += gravity * delta
	velocity.x = dir * speed
	move_and_slide()
