class_name QuestChoice
extends Resource

@export var button_text: String = ""
@export var next_node_id: StringName
@export var score_change: int = 0
@export var earnings: Dictionary[String, int] = {}
@export var expenses: Dictionary[String, int] = {}
@export var experience: Dictionary[String, int] = {}
@export var patient_status_change: Array[int] = []

@export_enum("None", "main_skill", "secondary_skill") var checked_skill = "None"
@export_enum("Any", "Assault", "Medic", "Pilot") var required_role = "Any"
@export var minimum_skill = 0
@export var bonus_xp = 0
@export var requirement_label: String = ""
@export_multiline var cost_hint: String = ""
@export_multiline var end_text: String = ""
