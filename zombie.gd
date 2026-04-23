extends CharacterBody2D

@export var speed: float = 60
@export var health: int = 3
@export var attack_range: float = 40
@export var attack_damage: int = 1
@export var attack_cooldown: float = 0.75

var can_attack: bool = true
var is_attacking: bool = false
var is_dead: bool = false

var player: Node2D = null

@onready var anim = $AnimatedSprite2D


func _ready():
	player = get_tree().get_first_node_in_group("player")
	add_to_group("enemy")


func _physics_process(delta):

	if is_dead or is_attacking:
		return

	if not player or not is_instance_valid(player):
		return

	var distance = global_position.distance_to(player.global_position)

	# attack
	if distance <= attack_range and can_attack:
		attack()
		return

	# movement
	var direction = sign(player.global_position.x - global_position.x)
	velocity.x = direction * speed
	move_and_slide()

	# flip
	if direction != 0:
		anim.flip_h = direction < 0

	# animation
	anim.play("Walk zombie")


func attack():

	if not can_attack or is_dead:
		return

	is_attacking = true
	can_attack = false
	velocity.x = 0

	anim.play("Attack zombie")

	await get_tree().create_timer(0.5).timeout

	if player and is_instance_valid(player):
		if player.has_method("take_damage"):
			player.take_damage(attack_damage)

	await anim.animation_finished

	is_attacking = false

	await get_tree().create_timer(attack_cooldown).timeout
	can_attack = true


# 💥 TAKE DAMAGE
func take_damage(amount):

	if is_dead:
		return

	health -= amount
	print("Zombie HP:", health)

	anim.play("Hurt zombie")

	if health <= 0:
		die()


# ☠️ DIE
func die():
	is_dead = true
	velocity = Vector2.ZERO

	anim.play("Dead zombie")

	await anim.animation_finished

	queue_free()
	#testtrtttttttttts
