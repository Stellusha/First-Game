extends Node
#iskam: add music, enemy na zemqta, enemi da se bie, mozhe bi oshte edno nivo, kill zone, fix score
#nivo se minava kato se syberat 6 parichki, ot kutiqta da izliza parichka, da se kachvash po stylba
var score = 0

@onready var score_label: Label = $Score_label

func add_point():
	score += 1
	score_label.text = "You collected " + str(score) + " coins."
