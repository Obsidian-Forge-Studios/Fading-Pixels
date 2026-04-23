extends CharacterBody2D

@export var speed: float = 200
@export var sprint_speed: float = 350
@export var gravity: float = 900
@export var fire_rate: float = 0.15
@export var melee_cooldown: float = 0.5

var health = 10
var is_dead: bool = false
var is_hurt: bool = false

var is_shooting: bool = false
var can_shoot: bool = true

var is_melee: bool = false
var can_melee: bool = true

@onready var anim = $AnimatedSprite2D


func _ready():
	add_to_group("player")


func _physics_process(delta):

	if is_dead:
		return

	var direction = Input.get_axis("ui_left", "ui_right")
	var is_sprinting = Input.is_action_pressed("Sprint") and not is_shooting and not is_melee

	# movement
	var current_speed = sprint_speed if is_sprinting else speed
	velocity.x = direction * current_speed

	# gravity
	if not is_on_floor():
		velocity.y += gravity * delta
	else:
		velocity.y = 0

	move_and_slide()

	# shoot
	if Input.is_action_pressed("ui_accept") and can_shoot and not is_hurt:
		shoot()

	# melee
	if Input.is_action_just_pressed("melee") and can_melee and not is_hurt:
		melee()

	# flip
	if direction != 0:
		anim.flip_h = direction < 0

	# stop override during hurt
	if is_hurt:
		return

	# lock animations during actions
	if is_shooting or is_melee:
		return

	# animations
	if direction == 0:
		anim.play("Idle")
	else:
		if is_sprinting:
			anim.play("Run")
		else:
			anim.play("Walk")


# DAMAGE SYSTEM
func take_damage(amount):

	if is_dead:
		return

	health -= amount
	print("Player HP:", health)

	if health > 0:
		play_hurt()
	else:
		die()


func play_hurt():
	is_hurt = true
	velocity.x = 0

	anim.play("hurt")
	await anim.animation_finished

	is_hurt = false


func die():
	is_dead = true
	velocity = Vector2.ZERO

	anim.play("Dead")
	print("PLAYER DEAD 💀")


# SHOOT
func shoot():
	can_shoot = false
	is_shooting = true

	anim.play("shoot 1")

	await get_tree().create_timer(fire_rate).timeout

	can_shoot = true
	is_shooting = false


# MELEE (NOW DAMAGES ZOMBIE 💥)
func melee():
	can_melee = false
	is_melee = true

	anim.play("melee attack")

	await get_tree().create_timer(0.2).timeout

	# DAMAGE ENEMIES
	var enemies = get_tree().get_nodes_in_group("zombieff")

	for enemy in enemies:
		if enemy and is_instance_valid(enemy):
			var dist = global_position.distance_to(enemy.global_position)

			if dist < 60:
				if enemy.has_method("take_damage"):
					enemy.take_damage(1)
					print("HIT ZOMBIE 🧟‍♂️💥")

	await get_tree().create_timer(melee_cooldown).timeout

	can_melee = true
	is_melee = false
	
