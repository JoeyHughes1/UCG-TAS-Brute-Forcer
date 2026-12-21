extends CreditsPerson

var kill = false
var ghost = false

func _ready():
	#HANDLE DECOMPOSITION
	set_decomposition()


#func _input(event):
	#if Input.is_action_just_pressed("z"):
		#die()

func _on_ouch_detector_body_entered(body: Node2D) -> void:
	if body is Player:
		if !kill:
			dialog_triggered.emit(dialog_key + "_O", self)
			_sprite.play(&"Hurt")
			_sprite.frame = 0
			_sprite.frame_progress = 0.0
		else:
			body.velocity = Vector2.ZERO
			die()

func prepare_for_death():
	$CollisionShape2D.set_deferred("disabled",true)
	kill = true

func die():
		$AudioStreamPlayer.play()
		$Sprite2D.play("Dead")
		get_tree().call_group("Roberts","shock")
		var obituary = ConfigFile.new()
		obituary.set_value("death_date","death_date_unix",Time.get_unix_time_from_system())
		obituary.set_value("death_date","has_died",true)
		obituary.set_value("obituary","obituary","A sad day indeed. The dearly loved Apple John of Golfing fame has left this earth. His wife and son will surely miss him. But he would not have wanted us to cry, Apple John would want us to keep on going, keep on striving to be the best we can be. Rest in Piece, Apple John.")
		obituary.set_value("obituary","date_of_death",Time.get_datetime_dict_from_system())
		remove_collision()
		obituary.save("user://obituary.rip")

func remove_collision():
	$CollisionShape2D.set_deferred("disabled",true)
	$OuchDetector/CollisionShape2D.set_deferred("disabled",true)

func set_decomposition():
	#Load the death date record
	var obituary = ConfigFile.new()
	var err = obituary.load("user://obituary.rip")
	if err != OK:
		return
	var death_date = obituary.get_value("death_date","death_date_unix",Time.get_unix_time_from_system())
	var week = -518400
	var current_time = Time.get_unix_time_from_system()
	var has_died = obituary.get_value("death_date","has_died",false)
	
	if has_died:
		remove_collision()
		get_tree().call_group("Roberts","shock")
		#Set decomposition based on date
		if death_date - current_time < week * 3:
			print("buried")
			$Sprite2D.set_modulate(Color(1,1,1,0.5))
			$CollisionShape2D.disabled = true
			$StaticBody2D/CollisionShape2D.disabled = true
			for rob in get_tree().get_nodes_in_group("Roberts"):
				rob.position.y = 9999999
			get_tree().call_group("Goobert","therapy")
			var time = Time.get_datetime_dict_from_system()
			if time["hour"] > 22 or time["hour"] < 6:
				global_position = Vector2(1384,136)
				pass
			else:
				global_position.y = 9999999
			
		elif death_date - current_time < week * 2:
			print("skeleton")
			$Sprite2D.play("Skeleton")
		elif death_date - current_time < week:
			print("rotten")
			$Sprite2D.play("Decomposition")
		else:
			$Sprite2D.play("Dead")
			print("dead")


func _on_jump_pad_body_entered(body):
	prepare_for_death()
