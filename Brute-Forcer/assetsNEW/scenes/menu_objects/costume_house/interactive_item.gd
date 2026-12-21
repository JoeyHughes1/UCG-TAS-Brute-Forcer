@tool
class_name InteractiveHouseObject
extends HouseObject


func _validate_property(property: Dictionary) -> void:
	if property.name == "switch_scene":
		property.usage = PROPERTY_USAGE_NONE
	elif property.name == "go_to":
		property.usage = PROPERTY_USAGE_NONE
