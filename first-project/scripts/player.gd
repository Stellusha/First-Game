extends CharacterBody2D


const SPEED = 310.0
const JUMP_VELOCITY = -550.0
const DASH_SPEED = 610.0
const CLIMB_SPEED = 180.0
@onready var hurt: AudioStreamPlayer2D = $Hurt
@onready var jump: AudioStreamPlayer2D = $Jump

@export var max_health: int = 100
var health: int
var ladder_count := 0
var on_ladder := false
var is_climbing := false
var is_rolling := false
var is_hurt := false
var is_dead := false
var dash_dir := 1.0

@onready var animated_sprite = $Animated_IDLE2D

func _ready() -> void:
	health = max_health
	var game_manager = get_tree().get_first_node_in_group("game_manager")
	if game_manager:
		game_manager.set_max_health(max_health)
	if not animated_sprite.animation_finished.is_connected(_on_animation_finished):
		animated_sprite.animation_finished.connect(_on_animation_finished)

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	if is_dead or is_hurt:
		if not is_on_floor():
			velocity += get_gravity() * delta
		velocity.x = move_toward(velocity.x, 0, SPEED)
		move_and_slide()
		return
		
	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		jump.play()
		
	var direction := Input.get_axis("move_left", "move_right")
	var vertical := Input.get_axis("move_up", "move_down")
	
#	Climb
	if on_ladder and vertical != 0:
		is_climbing = true
		is_rolling = false
		
	if is_climbing:
		velocity.y = vertical * CLIMB_SPEED
		velocity.x = direction * (SPEED * 0.5)
		
		if Input.is_action_just_pressed("jump"):
			is_climbing = false
			velocity.y = JUMP_VELOCITY
			jump.play()
		move_and_slide()
		return
		
	if not is_on_floor():
		velocity += get_gravity() * delta
	
#	Dash
	if Input.is_action_just_pressed("dash") and not is_rolling:
		is_rolling = true
		dash_dir = sign(direction) if direction != 0 else (-1.0 if animated_sprite.flip_h else 1.0)
		animated_sprite.flip_h = dash_dir < 0
		animated_sprite.play("ROLL")

	if is_rolling:
		velocity.x = dash_dir * DASH_SPEED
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

func _on_animation_finished() -> void:
	if animated_sprite.animation == "ROLL":
		is_rolling = false
	
func set_on_ladder(value: bool) -> void:
	if value:
		ladder_count += 1
	else:
		ladder_count = max(0, ladder_count - 1)

	on_ladder = ladder_count > 0
	if not on_ladder:
		is_climbing = false
	
func take_damage(amount: int = 1) -> void:
	if is_dead or is_hurt:
		return
		
	health = max(0, health - amount)
	var game_manager = get_tree().get_first_node_in_group("game_manager")
	if game_manager:
		game_manager.update_health(health)
	is_rolling = false
	
	if health <=0:
		die()
	else:
		is_hurt = true
		hurt.play()
		#animated_sprite.stop()
		#if animated_sprite.sprite_frames.has_animation("HIT"):
		animated_sprite.play("HIT")
		#else:
		print("animation", animated_sprite.animation, "frames", animated_sprite.sprite_frames.get_frame_count("HIT"), "FPS", animated_sprite.sprite_frames.get_animation_speed("HIT"))
		await get_tree().create_timer(0.3).timeout
		is_hurt = false

func die() -> void:
	if is_dead:
		return
	is_dead = true
	is_hurt = false
	is_rolling = false
	animated_sprite.play("DEAD")
	await get_tree().create_timer(0.6).timeout
	get_tree().reload_current_scene()
