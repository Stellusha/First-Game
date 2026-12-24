extends StaticBody2D

@export var coin_scene: PackedScene
@onready var sprite_2d: Sprite2D = $Sprite2D

var is_used := false

@onready var coin_spawn: Marker2D = $CoinSpawn


func _on_bottom_detector_body_entered(body: Node2D) -> void:
	if is_used:
		return
	if body is CharacterBody2D and body.velocity.y < 0:
		is_used = true
		bounce_box()
		spawn_coin()

func spawn_coin() -> void:
	if coin_scene == null:
		return
		
	var coin = coin_scene.instantiate()
	coin.global_position = coin_spawn.global_position
	get_parent().call_deferred("add_child", coin)
	
func bounce_box() -> void:
	var tween := create_tween()
	tween.tween_property(sprite_2d, "position:y", sprite_2d.position.y -8, 0.08)
	tween.tween_property(sprite_2d, "position:y", sprite_2d.position.y, 0.08)
