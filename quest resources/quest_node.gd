class_name QuestNode
extends Resource

@export var node_id: StringName
@export_multiline var description: String = ""
@export var choices: Array[QuestChoice] = []
@export var is_ending: bool = false
