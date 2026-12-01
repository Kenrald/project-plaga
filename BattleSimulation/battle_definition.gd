class_name BattleDefinition
extends Resource

@export var section_enemies: Dictionary[int, int] = {
	0: 0,
	1: 3,
	2: 5,
	999: 0
}

@export var enemy_definition: EnemyDefinition
@export var initial_patient_status: float = 100.0
@export var difficulty_check_for_medics: int = 100
@export var patient_status_negative_modifier_on_heal: int = 100
@export var experience_gain: int = 250

@export_multiline var end_text_success := ""
@export_multiline var end_text_failure := ""
