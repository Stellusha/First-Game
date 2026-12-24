extends Node
#iskam: add music, enemy na zemqta, enemi da se bie, mozhe bi oshte edno nivo, kill zone, fix score
#nivo se minava kato se syberat 6 parichki, ot kutiqta da izliza parichka, da se kachvash po stylba
var score := 0

@onready var score_label: Label = $"../../CanvasLayer/Score"
@onready var health_bar: ProgressBar = $"../../CanvasLayer/HealthBar"


func _ready() -> void:
	add_to_group("game_manager")
	score_label.text = "Coins: 0"

func add_point():
	score += 1
	score_label.text = "You collected " + str(score)

func set_max_health(max_hp: int) -> void:
	health_bar.max_value = max_hp
	health_bar.value = max_hp
	
func update_health(current_hp: int) -> void:
	health_bar.value = current_hp
