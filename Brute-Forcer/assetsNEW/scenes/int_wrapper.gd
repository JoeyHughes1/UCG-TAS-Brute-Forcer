class_name IntWrapper

var obj
# Garbage data to make python pass by reference
var filler : int

func _init(wrapped_obj):
	obj = wrapped_obj
	filler = 69

func add(other : IntWrapper):
	obj += other.obj

func mult(other : IntWrapper):
	obj *= other.obj

func smoothMove(start, end, duration : float):
	var t : float
	var start_time = Time.get_ticks_msec()
	while t <= 1.0:
		var current_time = Time.get_ticks_msec()
		t = (current_time - start_time) / (duration * 1000)
		if t > 1.0:
			obj = end
			return
		obj = (end * t) + (start * (1 - t))
