class_name ArtistLine
extends Resource


@export var text: String

@export_group("Flying", "fly_")
@export var fly_animation: StringName = &"idle"
@export var fly_position: Vector2
@export var fly_time: float = 1.0
@export var fly_sprite_flip: bool = false

@export_group("Talking", "talk_")
@export var talk_animation: StringName = &"talk"
@export var talk_time: float = 2.0
@export var talk_sprite_flip: bool = false
