extends CharacterBody2D


const SPEED = 310.0
const JUMP_VELOCITY = -400.0
const DASH_SPEED = 610.0
@onready var hurt: AudioStreamPlayer2D = $Hurt
@onready var jump: AudioStreamPlayer2D = $Jump

@export var max_health: int = 3
var health: int

var is_rolling := false
var is_hurt := false
var is_dead := false

@onready var animated_sprite = $Animated_IDLE2D
@onready var dash_timer: Timer = $Timer

func _ready() -> void:
	health = max_health
	dash_timer.one_shot = true
	if not dash_timer.timeout.is_connected(_on_timer_timeout):
		dash_timer.timeout.connect(_on_timer_timeout)
	

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	if is_dead or is_hurt:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		move_and_slide()
		return
		
	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		jump.play()

#	Dash
	if Input.is_action_just_pressed("dash") and not is_rolling:
		is_rolling = true
		dash_timer.start()

	# Get the input direction and handle the movement/deceleration.
	var direction := Input.get_axis("move_left", "move_right")
	
	if is_rolling:
		var dash_dir := -1.0 if animated_sprite.flip_h else 1.0
		velocity.x = dash_dir * DASH_SPEED
		animated_sprite.play("ROLL")
	else:
		if direction:
			velocity.x = direction * SPEED
		else:
			velocity.x = move_toward(velocity.x, 0, SPEED)
	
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
			
	move_and_slide()
	
	
func take_damage(amount: int = 1) -> void:
	if is_dead or is_hurt:
		return
		
	health -= amount
	is_rolling = false
	dash_timer.stop()
	
	if health <=0:
		die()
	else:
		is_hurt = true
		animated_sprite.play("HIT")
		hurt.play()
		await get_tree().create_timer(0.3).timeout
		is_hurt = false

func die() -> void:
	is_dead = true
	is_hurt = false
	is_rolling = false
	animated_sprite.play("DEAD")

func _on_timer_timeout() -> void:
	is_rolling = false
