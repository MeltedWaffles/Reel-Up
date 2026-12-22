class_name Player extends CharacterBody2D

const SPEED = 300.0
const JUMP_VELOCITY = -700.0
const ACCEL = 6000.0

var on_rope := false

@onready var rod_tip: Marker2D = $RodTip

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	if Input.is_action_just_pressed("player_jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var direction := Input.get_axis("player_left", "player_right")

	if on_rope:
		if direction:
			if velocity.x * direction < SPEED:
				velocity.x = move_toward(velocity.x, direction * SPEED, ACCEL * delta)
		elif is_on_floor():
			velocity.x = move_toward(velocity.x, 0, 300.0 * delta)
	else:
		velocity.x = move_toward(velocity.x, direction * SPEED, ACCEL * delta)

	move_and_slide()
