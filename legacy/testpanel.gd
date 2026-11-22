extends Panel


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	return ( data is Dictionary 
	and data.has("operative_id") 
	and data.get("operative_class") == "Operative"
	)
func _drop_data(_at_position: Vector2, data: Variant) -> void:
	print("Назначен оперативник: ", data["operative_id"])
