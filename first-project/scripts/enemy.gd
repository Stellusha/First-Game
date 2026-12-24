extends Node2D

const SPEED = 60

var direction = 1
var is_dead = false

@onready var kill_zone: Area2D = $KillZone
@onready var ray_cast_right = $KillZone/RayCastRight
@onready var ray_cast_left = $KillZone/RayCastLeft
@onready var animated_sprite = $AnimatedSprite2D
@onready var head_detector: Area2D = $HeadDetector

func _ready() -> void:
	if not kill_zone.body_entered.is_connected(_on_kill_zone_body_entered):
		kill_zone.body_entered.connect(_on_kill_zone_body_entered)
	if not head_detector.body_entered.is_connected(_on_head_detector_body_entered):
		head_detector.body_entered.connect(_on_head_detector_body_entered)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if is_dead:
		return
	if ray_cast_right.is_colliding():
		direction = -1
		animated_sprite.flip_h = true
	if ray_cast_left.is_colliding():
		direction = 1
		animated_sprite.flip_h = false
	position.x += direction * SPEED * delta
	
func _on_head_detector_body_entered(body: Node2D) ->void:
	if is_dead:
		return
	if body is CharacterBody2D and body.velocity.y > 0:
		body.velocity.y = -250.0
		animated_sprite.play("DAMAGE")
		await animated_sprite.animation_finished
		queue_free()

func _on_kill_zone_body_entered(body: Node2D) -> void:
	if is_dead:
		return
	print("Enemy touched: ", body.name, " | has take_damage: ", body.has_method("take_damage"))
	if body.has_method("take_damage"):
		body.take_damage(25)
		
