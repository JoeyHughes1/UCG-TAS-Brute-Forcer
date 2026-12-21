class_name BingballMenu
extends MinigameScene


@export var machine_infos: Dictionary[BingballGame.PinballMachine, PinballMachineInfo] = {}

@export_group("Internal References")
@export var _animations: AnimationPlayer
@export var _bg_material: ShaderMaterial
@export var _poster_1: TextureButton
@export var _poster_2: TextureButton
@export var _poster_3: TextureButton


@onready var game = BingballGame.current


var poster_machines: Array[BingballGame.PinballMachine] = [0, 0, 0]
var current_machine: int = 0


func _ready() -> void:
	game.ball_counter.balls = 0
	game.score = 0
	for child in game.flavor_display.get_children():
		child.queue_free()


func _on_prev_button_pressed() -> void:
	poster_machines[1] = machine_infos.keys()[current_machine]
	_poster_2.texture_normal = machine_infos.values()[current_machine].poster
	
	current_machine = posmod(current_machine - 1, machine_infos.keys().size())
	poster_machines[0] = machine_infos.keys()[current_machine]
	_poster_1.texture_normal = machine_infos.values()[current_machine].poster
	
	_animations.play(&"prev")


func _on_next_button_pressed() -> void:
	poster_machines[1] = machine_infos.keys()[current_machine]
	_poster_2.texture_normal = machine_infos.values()[current_machine].poster
	
	current_machine = posmod(current_machine + 1, machine_infos.keys().size())
	poster_machines[2] = machine_infos.keys()[current_machine]
	_poster_3.texture_normal = machine_infos.values()[current_machine].poster
	
	_animations.play(&"next")


func _on_poster_1_pressed() -> void:
	switch.emit(BingballGame.GameScenes.GAMEPLAY, poster_machines[0])


func _on_poster_2_pressed() -> void:
	switch.emit(BingballGame.GameScenes.GAMEPLAY, poster_machines[1])


func _on_poster_3_pressed() -> void:
	switch.emit(BingballGame.GameScenes.GAMEPLAY, poster_machines[2])
