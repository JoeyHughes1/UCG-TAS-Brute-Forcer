extends Node2D
class_name SlotMachine

@export var level : Level
@export var slots : Array[Slot]
@export var eyes : Array[Sprite2D]
@export var blue_anim : AnimationPlayer
@export var skull : Node2D
@export var skull_num := 30

@onready var marquee := $MarqueeText as Label

var stopped := 0

func _ready() -> void:
	if level == null and owner is Level:
		level = owner
	if slots.size() == 3:
		for i in slots:
			i.stopped.connect(check_slots)
	for i in eyes:
		i.visible = false
	for i : Spawner in skull.get_children():
		i.visible = false

func check_slots():
	stopped += 1
	if slots.size() == 3 and stopped == slots.size():
		if slots[0].frame == slots[1].frame and slots[0].frame == slots[2].frame:
			match slots[0].frame:
				0:
					marquee.text = tr("GAME_SlotsJackpot")
					$Sounds/jackpot.play()
					level.level_bonus += 10000
				1:
					marquee.text = tr("GAME_SlotsHappy")
					$Sounds/happy.play()
					level.level_bonus += 4000
				2:
					marquee.text = tr("GAME_SlotsOk")
					$Sounds/ok.play()
					level.level_bonus += 2000
				3:
					marquee.text = tr("GAME_SlotsQuestion")
					$Sounds/question.play()
					level.level_bonus += randi_range(1, 10000)
				4:
					marquee.text = tr("GAME_SlotsPhone").format({"number" : "58259777"})
					$Sounds/phone.play()
					level.level_bonus += 2000
				5:
					marquee.text = tr("GAME_SlotsCherry")
					$Sounds/cherry.play()
					level.level_bonus += 5000
				6:
					marquee.text = tr("GAME_SlotsEye")
					$Sounds/eye.play()
					level.level_bonus += 2000
					for i in eyes:
						i.visible = true
				7:
					marquee.text = tr("GAME_SlotsBlue")
					$Sounds/blue.play()
					level.level_bonus += 2000
					blue_anim.play(&"Blue")
				8:
					marquee.text = tr("GAME_SlotsSad")
					$Sounds/sad.play()
					level.level_bonus += 1500
				9:
					marquee.text = tr("GAME_SlotsSkull")
					$Sounds/skull.play()
					level.level_bonus += 2000
					for i : Spawner in skull.get_children():
						i.visible = true
						i.max_baddies = skull_num
		elif slots[0].frame == 0 and slots[0].frame == slots[1].frame and slots[2].frame != slots[0].frame:
			marquee.text = tr("GAME_SlotsClose")
			$Sounds/close.play()
			level.level_bonus += 1000
		elif happy_check(slots[0].frame) and happy_check(slots[1].frame) and happy_check(slots[2].frame):
			marquee.text = tr("GAME_SlotsGood")
			$Sounds/good.play()
			level.level_bonus += 3000
		elif slots[0].frame == slots[1].frame and slots[2].frame != slots[0].frame:
			marquee.text = tr("GAME_SlotsBad")
			$Sounds/bad.play()
			level.level_bonus += 500
		else:
			marquee.text = tr("GAME_SlotsLose")
			$Sounds/lose.play()
			level.level_bonus += 1

func happy_check(slot : int) -> bool:
	if slot == 0 or slot == 1 or slot == 2 or slot == 5 or slot == 6:
		return true
	return false
