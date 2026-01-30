extends CharacterBody2D

# Vitesse et physique
@export var speed = 300.0
@export var jump_force = -500.0
@export var gravity = 1200.0
@export var jetpack_force = -400.0
@export var air_friction = 0.97  # Ajuste pour un ralentissement plus doux en l'air

@onready var animated_sprite = $AnimatedSprite2D

func _physics_process(delta):
	# Gravité
	if not is_on_floor():
		velocity.y += gravity * delta

	# Déplacement horizontal (au sol et en l'air)
	var direction = Input.get_axis("left", "right")
	velocity.x = direction * speed

	# Ralentissement en l'air
	if not is_on_floor():
		velocity.x *= air_friction

	# Orientation du sprite (gauche/droite) selon la direction
	if direction != 0:
		animated_sprite.flip_h = direction < 0

	# Animations
	if is_on_floor():
		if direction != 0:
			animated_sprite.play("run")
		else:
			animated_sprite.play("idle")
	else:
		if Input.is_action_pressed("jump"):
			animated_sprite.play("fly")
		else:
			animated_sprite.play("fall")

	# Saut au sol
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_force
		animated_sprite.play("jump")

	# Jetpack en l'air (si la touche est maintenue)
	if Input.is_action_pressed("jump") and not is_on_floor():
		velocity.y = jetpack_force

	move_and_slide()
