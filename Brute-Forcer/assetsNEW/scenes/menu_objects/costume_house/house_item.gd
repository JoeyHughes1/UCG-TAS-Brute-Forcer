@tool
extends Node2D
class_name HouseObject


## The number of costumes needed to be unlocked before it can be accessed
@export var unlock_condition : StringName

## If [code]true[/code], switch to a game scene when pressed.
@export var switch_scene : bool = false:
	set(value):
		switch_scene = value
		notify_property_list_changed()
## Game scene to switch to when pressed.
@export var go_to : Master.GameScenes

@export var button : TextureButton
@export var default_visual : Node2D
@export var locked_visual : Node2D
@export var label : Label


var house : CostumeHouse


func _enter_tree() -> void:
	if owner is CostumeHouse:
		house = owner
	elif owner is HouseObject:
		house = owner.house


func _ready():
	var unlocked := false
	#var unlocked := Master.save_data.unlocks.get(unlock_condition, false) as bool
	if unlock_condition.is_empty():
		unlocked = true
	default_visual.visible = unlocked
	locked_visual.visible = not unlocked
	button.visible = unlocked
	button.pressed.connect(_pressed)
	if unlocked:
		add_to_group(&"costume_house_unlocks")


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	if label:
		label.visible = button.is_hovered()


func _pressed():
	Master.play_select_sound()
	house.switch.emit(go_to, 0)


func _validate_property(property: Dictionary) -> void:
	if property.name == "go_to" and not switch_scene:
		property.usage = PROPERTY_USAGE_NONE
