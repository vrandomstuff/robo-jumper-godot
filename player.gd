extends CharacterBody2D

const SPEED := 350.0
const JUMP := 450.0
const GRAVITY := 980.0
const JETPACK_VELOCITY := 600.0
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
var jetpackUses := 3
func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += GRAVITY * delta

	if Input.is_action_pressed("jump") and is_on_floor(): 
		velocity.y = -JUMP
	if Input.is_action_just_pressed("jetpack") and jetpackUses != 0:
		velocity.y = -JETPACK_VELOCITY
		jetpackUses -= 1
	var dir := clampf(Input.get_axis("left", "right") + Input.get_axis("ui_left", "ui_right"), -1.0, 1.0)
	if dir < 0:
		sprite.flip_h = true
	elif dir > 0:
		sprite.flip_h = false
	velocity.x = dir * SPEED

	move_and_slide()
	if dir != 0:
		sprite.play("walk")
	else:
		sprite.stop()
		
	
