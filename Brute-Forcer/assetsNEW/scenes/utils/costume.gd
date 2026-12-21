extends Resource
class_name Costume


## Display name of this costume.
@export var name : String
## Texture to use for this costume.
@export var graphic : Texture2D
## Material to apply to sprites using this costume's graphics.
@export var material : Material
## Sound to play when this costume is selected and for the jumpscare if this costume is used for ghosts.
@export var sound : AudioStream = preload("res://assetsNEW/sounds/ghost/cannyJumpscare.ogg")
## A custom scene to add as a child of this costume's graphic wherever it appears.
@export var custom_scene : PackedScene
## Costume to use for ghosts when this costume is in use (uncannies)
@export var ghost_costume : StringName = &"uncanny"
