class_name StatCheck
extends Resource

@export_enum(
	"assault_attack",
	"assault_defence",
	"pilot_piloting",
	"pilot_gunner",
	"medic_first_aid"
)
var stat_key: String = "assault_attack"

@export var minimum_value: int = 0
