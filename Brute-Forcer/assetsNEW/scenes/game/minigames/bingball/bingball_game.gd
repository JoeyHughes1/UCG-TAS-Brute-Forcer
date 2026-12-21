class_name BingballGame
extends Minigame


enum GameScenes {
	MENU = 0,
	GAMEPLAY = 1,
}

enum PinballMachine {
	STONKS,
}


@export_group("Internal References")
@export var flavor_display: SubViewport
@export var ball_counter: BallCounter
@export var score_display: SevenSegmentDisplay


static var current: BingballGame


func _enter_tree() -> void:
	current = self

func _ready() -> void:
	super()
	switch_scene(GameScenes.MENU)

func _exit_tree() -> void:
	if current == self:
		current = null


func _process(_delta: float) -> void:
	score_display.value = score
