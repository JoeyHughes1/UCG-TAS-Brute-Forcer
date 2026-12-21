extends CreditsPerson

var has_talked = false
var is_sockbug = false
var can_meditate = false

func _ready() -> void:
	_sprite.play(&"Idle")
	var time = Time.get_time_dict_from_system(true)
	var day = Time.get_date_dict_from_system(true)["weekday"]
	var dst = Time.get_datetime_dict_from_system()["dst"]
	var hour = time["hour"] + 1
	print(str(hour))
	print(str(dst))
	if dst:
		match day:
			0:
				pass
			1:
				if hour > 13 && hour < 22:
					sockbug()
			2:
				pass
			3:
				if hour > 1 && hour < 9:
					sockbug()
			4:
				if hour > 13 && hour < 22:
					sockbug()
			5:
				if hour > 13 && hour < 22:
					sockbug()
			6:
				if hour > 13 && hour < 22:
					sockbug()
	else:
		match day:
			0:
				pass
			1:
				if hour > 14 && hour < 23:
					sockbug()
			2:
				pass
			3:
				if hour > 2 && hour < 10:
					sockbug()
			4:
				if hour > 14 && hour < 23:
					sockbug()
			5:
				if hour > 14 && hour < 23:
					sockbug()
			6:
				if hour > 14 && hour < 23:
					sockbug()
	
	var hi = ConfigFile.new()
	var err = hi.load("user://hi")
	if err != OK:
		return
	can_meditate = hi.get_value("hi",":) ",false)
	if can_meditate:
		var r = randi_range(1,2)
		if r == 2: zazen()



func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		body.velocity = Vector2.ZERO
		#Speak dialogue
		if peace == false: $Talk.play()
		if has_talked == false:
			dialog_triggered.emit(dialog_key, self)
			if !is_sockbug: has_talked = true
			var hi = ConfigFile.new()
			hi.set_value("hi",":) ",true)
			hi.save("user://hi")
		else:
			var r = randi_range(1,2)
			dialog_triggered.emit(dialog_key + str("_") + str(r), self)
		
		

func zazen():
	if !is_sockbug:
		global_position = Vector2(808,432)
		dialog_key = "MENU_CreditsRobertSlime_Meditation"
		$OuchDetector/CollisionShape2D.set_deferred("disabled",true)
		_sprite.play(&"Zazen")
		peace = true

func sockbug():
	is_sockbug = true
	dialog_key = "MENU_CreditsPlaytestSockbug"
	anims = load("uid://d2k5an2tww4lw")
