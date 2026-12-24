extends Node
#iskam: add music, enemi da se bie, mozhe bi oshte edno nivo, kill zone, fix score
#ot kutiqta da izliza parichka
var score := 0
@export var coins_to_win := 6
@export var next_level: PackedScene

@onready var health_bar: ProgressBar = $CanvasLayer/HealthBar
@onready var score_label: Label = $CanvasLayer/Score


func _ready() -> void:
	add_to_group("game_manager")
	score_label.text = "Coins: 0"

func add_point():
	score += 1
	score_label.text = "You collected " + str(score)
	if score >= coins_to_win and next_level != null:
		get_tree().call_deferred("change_scene_to_packed", next_level)

func set_max_health(max_hp: int) -> void:
	if health_bar:
		health_bar.max_value = max_hp
		health_bar.value = max_hp
	
func update_health(current_hp: int) -> void:
	if health_bar:
		health_bar.value = current_hp
