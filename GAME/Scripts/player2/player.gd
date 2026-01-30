extends CharacterBody2D

# Vitesse et physique
@export var speed = 300.0
@export var jump_force = -500.0
@export var gravity = 1200.0
@export var jetpack_force = -400.0
@export var air_friction = 0.97

# Tir
const bulletPath = preload("res://Scenes/bullet.tscn")
@export var bullet_speed = 600.0

@onready var animated_sprite = $AnimatedSprite2D

var weapon = false

func _physics_process(delta):
	# Activation/Désactivation de l'arme
	if Input.is_action_pressed("toggle_weapon"):
		weapon = not weapon

	# Tir
	if Input.is_action_just_pressed("shoot") and weapon:
		shoot()

	# Gravité
	if not is_on_floor():
		velocity.y += gravity * delta

	# Déplacement horizontal
	var direction = Input.get_axis("left", "right")
	velocity.x = direction * speed

	# Ralentissement en l'air
	if not is_on_floor():
		velocity.x *= air_friction

	# Orientation du sprite
	if direction != 0:
		animated_sprite.flip_h = direction < 0

	# Animations
	if is_on_floor():
		animated_sprite.play("run_weapon" if weapon else "run" if direction != 0 else "idle_weapon" if weapon else "idle")
	else:
		animated_sprite.play("fly_weapon" if weapon and Input.is_action_pressed("jump") else "fall_weapon" if weapon else "fly" if Input.is_action_pressed("jump") else "fall")

	# Saut au sol
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_force
		animated_sprite.play("jump_weapon" if weapon else "jump")

	# Jetpack en l'air
	if Input.is_action_pressed("jump") and not is_on_floor():
		velocity.y = jetpack_force

	move_and_slide()

# Fonction de tir
func shoot():
	var bullet = bulletPath.instantiate()
	#bullet.global_position = $AnimatedSprite2D/Muzzle.global_position
	# Direction vers la droite ou la gauche selon l'orientation du sprite
	#bullet.direction = Vector2(1, 0) if not animated_sprite.flip_h else Vector2(-1, 0)
	get_parent().add_child(bullet)
