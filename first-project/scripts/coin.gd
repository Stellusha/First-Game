extends Area2D

@onready var game_manager: Node = %GameManager
@onready var animation_player_2: AnimationPlayer = $AnimationPlayer2

func _on_body_entered(body: Node2D) -> void:
	game_manager.add_point()
	animation_player_2.play("pickupAnimation")
