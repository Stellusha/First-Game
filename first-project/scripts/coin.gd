extends Area2D

@onready var game_manager: Node = %GameManager


func _on_body_entered(body):
	print("+1 coin!")
	queue_free()
