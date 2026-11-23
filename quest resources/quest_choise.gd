class_name QuestChoice
extends Resource

@export var button_text: String = ""
@export var next_node_id: StringName
@export var score_change: int = 0
@export var earnings: Dictionary[String, int] = {}
@export var expenses: Dictionary[String, int] = {}
@export var experience: Dictionary[String, int] = {}
@export var patient_status_change: Array[int] = []
