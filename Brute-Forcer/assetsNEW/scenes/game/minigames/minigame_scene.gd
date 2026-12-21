extends Node2D
class_name MinigameScene

var parent : Minigame

## Leave the current scene, swapping to the new scene.
## Value of "going_to" depends on special enums for each minigame.
signal switch(going_to : int, with_state : int)

## The state of this scene.
## Used when it enters to define different behavior.
var state := 0
