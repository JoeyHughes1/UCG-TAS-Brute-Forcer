class_name ModButton
extends PanelContainer


signal enabled()
signal disabled()
signal ordered_up()
signal ordered_down()


@export_group("Internal References")
@export var _disable_button: Button
@export var _enable_button: Button
@export var _order_buttons: Control
@export var _name: Label
@export var _author: Label
@export var _version: Label


var mod: ModLoader.Mod:
	set(value):
		mod = value
		
		_name.text = mod.name
		_author.text = mod.author
		_version.text = mod.version
		
		update()


func update() -> void:
	if mod.id in ModLoader.enabled:
		_disable_button.show()
		_order_buttons.show()
		_enable_button.hide()
	else:
		_enable_button.show()
		_disable_button.hide()
		_order_buttons.hide()


func _on_disable_pressed() -> void:
	ModLoader.enabled.erase(mod.id)
	update()
	disabled.emit()


func _on_enable_pressed() -> void:
	ModLoader.enabled.append(mod.id)
	update()
	enabled.emit()


func _on_order_up_pressed() -> void:
	var i = ModLoader.enabled.find(mod.id)
	if i > 0:
		var prev = ModLoader.enabled[i - 1]
		ModLoader.enabled[i - 1] = mod.id
		ModLoader.enabled[i] = prev
		ordered_up.emit()


func _on_order_down_pressed() -> void:
	var i = ModLoader.enabled.find(mod.id)
	if i < ModLoader.enabled.size() - 1:
		var next = ModLoader.enabled[i + 1]
		ModLoader.enabled[i + 1] = mod.id
		ModLoader.enabled[i] = next
		ordered_down.emit()
