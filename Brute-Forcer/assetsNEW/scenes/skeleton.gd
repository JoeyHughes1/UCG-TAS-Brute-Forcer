extends AnimatedSprite2D
#ok so name it skeleton (number)
@export var probability := 1
@export var skeletons := 1
#func _physics_process(delta: float) -> void:
	#if randi_range(1,probability) == 1:
		#play("skeleton" + str(randi_range(1,skeletons)))
