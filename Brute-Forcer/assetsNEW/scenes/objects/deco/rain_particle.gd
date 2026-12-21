extends Node2D


@export var distance: float
@export var speed: float


@onready var droplet: Sprite2D = %Droplet
@onready var splash: GPUParticles2D = $Splash


func _ready() -> void:
	droplet.position.y = randf_range(0.0, -distance)


func _process(delta: float) -> void:
	droplet.position.y += speed * delta
	if droplet.position.y >= 0.0:
		splash.emitting = true
		droplet.position.y = -distance
