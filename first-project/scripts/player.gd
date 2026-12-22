extends CharacterBody2D

#iskam: dash, hit, die, enemy na zemqta, enemi da se bie, mozhe bi oshte edno nivo, kill zone
#nivo se minava kato se syberat 6 parichki, ot kutiqta da izliza parichka, da se kachvash po stylba
const SPEED = 310.0
const JUMP_VELOCITY = -400.0
var direction := Input.get_axis("move_left", "move_right")
var dash := Input.is_action_just_pressed("dash")
var is_rolling = false

@onready var animated_sprite = $Animated_IDLE2D

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	
	var direction := Input.get_axis("move_left", "move_right")
	var dash := Input.is_action_just_pressed("dash")
	var is_rolling = false
	
	if direction > 0:
		animated_sprite.flip_h = false
	elif direction < 0:
		animated_sprite.flip_h = true
	
	if is_on_floor():
		if direction == 0:
			animated_sprite.play("IDLE")
		else:
			animated_sprite.play("RUN")
	else:
		animated_sprite.play("JUMP")
		
	if dash:
		if is_rolling:
			animated_sprite.play("ROLL")
		
	
	
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()
