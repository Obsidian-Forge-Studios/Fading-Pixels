extends CharacterBody2D

var speed = 600
var direction = 1

var bullet_scene = preload("res://bullet.tscn")

func _physics_process(delta):
	velocity.x = speed * direction
	move_and_slide()
	if Input.is_action_just_pressed("ui_accept"):
	shoot()
	
func shoot():
	var bullet = bullet_scene.instantiate()

	if $AnimatedSprite2D.flip_h:
		bullet.direction = -1
		bullet.global_position = global_position + Vector2(-30, 0)
	else:
		bullet.direction = 1
		bullet.global_position = global_position + Vector2(30, 0)

	get_tree().current_scene.add_child(bullet)
