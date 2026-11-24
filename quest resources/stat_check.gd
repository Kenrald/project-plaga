class_name StatCheck
extends Resource

@export_enum(
	"assault_attack_stat",
	"assault_defence_stat",
	"pilot_piloting_stat",
	"medic_first_aid_stat"
)
var stat_key: String = "assault_attack_stat"

@export var minimum_value: int = 0
