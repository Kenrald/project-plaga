extends Control

@export_enum("Assault", "Medic", "Pilot") var operative_class := "Assault"
@export var operative_id := 1

var is_draggable = false
var is_in_cursor = false
var delay = 10
var mouse_offset = 0

var panel_style = StyleBoxFlat.new()

var is_random_generated = false

@export var base_scale = 0.8

var origin_point
var snap_position


const FIRST_NAMES: Array[String] = [
	"Alex", "Maya", "Mateo", "Sofia", "Jordan",
	"Camila", "Diego", "Ava", "Kai", "Elena",
	"Marcus", "Isabella", "Javier", "Grace", "Adrian",
	"Valentina", "Noah", "Mia", "Luis", "Chloe",
	"Daniel", "Gabriela", "Ethan", "Lucia", "Andre",
	"Naomi", "Carlos", "Zoe", "Julian", "Amara",
	"Angel", "Emily", "Rafael", "Luna", "Isaiah",
	"Olivia", "Nico", "Daniela", "Elijah", "Leilani",
	"Gabriel", "Natalie", "Victor", "Aria", "Samuel",
	"Yuna", "Miguel", "Layla", "Darius", "Evelyn",
	"Kevin", "Ximena", "Malcolm", "Jasmine", "Henry",
	"Marisol", "Anthony", "Hana", "Omar", "Bella",
	"Vincent", "Priya", "David", "Selena", "Emilio",
	"Sarah", "Justin", "Fatima", "Patrick", "Reina",
	"Jonathan", "Aaliyah", "Robert", "Rosa", "George",
	"Mina", "Xavier", "Taylor", "Antonio", "Nia",
	"Steven", "Yuki", "Thomas", "Karina", "Wesley",
	"Anika", "Christopher", "Carmen", "Eric", "Mei",
	"Mario", "Gabrielle", "Harold", "Anahi", "Benny",
	"Joon", "Derek", "Mariah", "Francisco", "Sasha"
]

#assault skills
var attack = 0
var defence = 0
#medic skills
var first_aid = 0
var combat = 0
#pilot skills
var piloting = 0
var gunner = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	origin_point = global_position
	
	$".".scale = Vector2(base_scale, base_scale)
	

	#sets the name from the list
	if is_random_generated == true:
		var operator_name = FIRST_NAMES.pick_random()
		$OperativeCard/MarginContainer/VBoxContainer/Name.text = operator_name
		if operative_class == "Assault":
			attack = randi_range(30, 80)
			defence = randi_range(30, 80)
		elif operative_class == "Medic":
			first_aid = randi_range(30, 80)
			combat = randi_range(30, 80)
		elif operative_class == "Pilot":
			piloting = randi_range(30, 80)
			gunner = randi_range(30, 80)
	
	
	#sets the role tag
	$OperativeCard/MarginContainer/VBoxContainer/Role.text = operative_class
	
	#sets the stats tag based on role
	if operative_class == "Assault":
		$OperativeCard/MarginContainer/VBoxContainer/Stats.text = "Attack - " + str(attack) + "\nDefence - " + str(defence)
	elif operative_class == "Medic":
		$OperativeCard/MarginContainer/VBoxContainer/Stats.text = "First Aid - " + str(first_aid) + "\nCombat support - " + str(combat)
	elif operative_class == "Pilot":
		$OperativeCard/MarginContainer/VBoxContainer/Stats.text = "Piloting - " + str(piloting) + "\nGunner - " + str(gunner)
		
	change_bg_color()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	#handles mouse movement
	if is_draggable == true:
		var tween = get_tree().create_tween()
		tween.tween_property(self, "position", get_global_mouse_position() - mouse_offset, delay * delta)
	#snaps to snap position and sets origin point
	elif is_draggable == false and snap_position != null:
		var tween = get_tree().create_tween()
		tween.tween_property(self, "position", snap_position - $Area2D.position, delay * delta)
		origin_point = snap_position
	#returns to origin point if new snap position is not found
	elif is_draggable == false and snap_position == null:
		var tween = get_tree().create_tween()
		tween.tween_property(self, "position", origin_point - $Area2D.position, delay * delta)
	
func _input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("left_mouse_button") and is_in_cursor == true:
		is_draggable = true
		mouse_offset = get_global_mouse_position() - global_position
	if Input.is_action_just_released("left_mouse_button"):
		is_draggable = false
	if Input.is_action_pressed("right_mouse_button") and is_in_cursor == true:
		pass
	
	
func change_bg_color():
	panel_style.set_corner_radius_all(3)
	if operative_class == "Assault":
		panel_style.bg_color = Color("82000032")
		print(panel_style.bg_color)
	if operative_class == "Medic":
		panel_style.bg_color = Color("00820032")
		print(panel_style.bg_color)
	elif operative_class == "Pilot":
		panel_style.bg_color = Color("00008232")
		print(panel_style.bg_color)
	$OperativeCard.add_theme_stylebox_override("panel", panel_style)
	
func _on_mouse_entered() -> void:
	is_in_cursor = true
	$".".scale = Vector2(1.1 * 0.8, 1.1 * 0.8)
	z_index = 1

func _on_mouse_exited() -> void:
	is_in_cursor = false
	$".".scale = Vector2.ONE * base_scale
	z_index = 0

func _on_area_2d_area_entered1(area: Area2D) -> void:
	var slot = area #as OperativeSlotArea
	if slot == null:
		return
	if slot.assigned_role_slot == operative_class or slot.assigned_role_slot == "Any":
		if slot.is_occupied == false and slot.card_slot_status == "active":
			snap_position = area.global_position
			slot.is_occupied = true
			slot.occupied_card_id = operative_id
			base_scale = slot.slot_base_scale

func _on_area_2d_area_exited1(area: Area2D) -> void:
	var slot = area #as OperativeSlotArea
	if slot == null:
		return
	if slot.occupied_card_id == operative_id and slot.assigned_role_slot == "active":
		slot.is_occupied = false
		slot.occupied_card_id = null
		print("slot occupancy cleared")
