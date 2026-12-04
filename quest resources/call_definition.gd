class_name CallDefinition
extends Resource

enum CallType {
	QUEST,
	STAT_CHECK,
	AUTOBATTLER
}

@export var call_type: CallType = CallType.QUEST

@export var battle_definition: BattleDefinition

@export_multiline var description: String = ""
@export_multiline var patient_status: String = ""
@export var image: Texture2D

@export var quest_definition: QuestDefinition

@export var stat_requirements: Array[StatCheck] = []

@export_multiline var stat_success_end_text: String = ""
@export_multiline var stat_failure_end_text: String = ""
