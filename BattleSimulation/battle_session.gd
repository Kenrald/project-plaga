extends Node

var sections: int = 1
var patient_status: int = 100
var enemy_count: int = 1
var kill_count: int = 0
var enemy_type = "default"

var operative_list: Array = []
var operative_stats: Dictionary = {
	"name" = null,
	"role" = null,
	"main_stat" = null,
	"secondary_stat" = null,
	"attack" = null,
	"defence" = null,
	"armor" = null,
	"weapon" = null
}
var enemy_stats: Dictionary = {
	"name" = null,
	"attack" = null,
	"defence" = null,
	"weapon" = null,
	"armor" = null
}



func _ready() -> void:
	$BattleUI/LogBG/Log.text += str("\nInitiating battle session")
	$BattleUI/LogBG/Log.text += str("\n--------")




# Called every frame. 'delta' is the elapsed time since the previous frame.
#func _process(delta: float) -> void:
#	pass
