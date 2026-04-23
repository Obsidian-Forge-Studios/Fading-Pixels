extends Control

func _ready():
	# Set pivot to center (IMPORTANT for 4-direction scaling)
	$START.pivot_offset = $START.size / 2
	$OPTIONS.pivot_offset = $OPTIONS.size / 2
	$QUIT.pivot_offset = $QUIT.size / 2

	# Connect button clicks
	$START.pressed.connect(_on_start_pressed)
	$OPTIONS.pressed.connect(_on_options_pressed)
	$QUIT.pressed.connect(_on_quit_pressed)

	# Hover effects (smooth scaling)
	$START.mouse_entered.connect(func(): _hover_in($START))
	$START.mouse_exited.connect(func(): _hover_out($START))

	$OPTIONS.mouse_entered.connect(func(): _hover_in($OPTIONS))
	$OPTIONS.mouse_exited.connect(func(): _hover_out($OPTIONS))

	$QUIT.mouse_entered.connect(func(): _hover_in($QUIT))
	$QUIT.mouse_exited.connect(func(): _hover_out($QUIT))


# 🎯 Smooth scale in
func _hover_in(button):
	var t = create_tween()
	t.tween_property(button, "scale", Vector2(1.1, 1.1), 0.1)

# 🔙 Smooth scale out
func _hover_out(button):
	var t = create_tween()
	t.tween_property(button, "scale", Vector2(1, 1), 0.1)


# ▶️ Start Game
func _on_start_pressed():
	get_tree().change_scene_to_file("res://game.tscn")

# ⚙️ Options
func _on_options_pressed():
	get_tree().change_scene_to_file("res://options.tscn")

# 🚪 Quit
func _on_quit_pressed():
	get_tree().quit()
