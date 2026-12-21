extends Node2D

func _input(event):
	if Input.is_action_just_pressed("z"):
		print("saved")
		var cfg = ConfigFile.new()
		cfg.set_value("decomposition","death_date",Time.get_datetime_dict_from_system())
		cfg.save("user://death_record.ini")
