extends StaticBody2D

@export var coin_scene: PackedScene
@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var bottom_detector: Area2D = $BottomDetector

var is_used := false

@onready var coin_spawn: Marker2D = $CoinSpawn

func _ready() -> void:
	if not bottom_detector.body_entered.is_connected(_on_bottom_detector_body_entered):
		bottom_detector.body_entered.connect(_on_bottom_detector_body_entered)

func _on_bottom_detector_body_entered(body: Node2D) -> void:
	print(body.name)
	if is_used:
		return
	if body is CharacterBody2D:
		is_used = true
		bounce_box()
		spawn_coin()

func spawn_coin() -> void:
	print(coin_scene)
	if coin_scene == null:
		return
		
	var coin = coin_scene.instantiate()
	get_parent().call_deferred("add_child", coin)
	coin.set_deferred("global_position", coin_spawn.global_position)
	print("coin spawned", coin_spawn.global_position)
	
func bounce_box() -> void:
	var tween := create_tween()
	tween.tween_property(sprite_2d, "position:y", sprite_2d.position.y -8, 0.08)
	tween.tween_property(sprite_2d, "position:y", sprite_2d.position.y, 0.08)
