class_name EvaluationFunctions
@warning_ignore_start("unused_parameter", "unused_variable")

## Gets the evaluation function for a given level ID. Or the default_eval_func if not found
static func func_for(level_id: String) -> Callable:
	var eval_func = _eval_functions.get(level_id, null)
	if eval_func == null:
		#print("Couldn't find evaluation function for: ", level_id, ", using default.")
		return default_eval_func
	return eval_func as Callable

static var default_eval_func = func(won: bool, time: int, strokes: int, level: Level, player: Player):
	return 0

## The functions that will be called to evaluate the state of the game into a score once the
## simulation finishes on a win or on ready.
## Parameters passed in: if the player won (bool, true is a win), time (int elapsed frames),
## strokes (int num of strokes made), level (node), player (node).
static var _eval_functions: Dictionary[String, Callable] = {
	"1-16": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		if not level.key_is_collected("Collectibles/Key"):
			return 0
		if player.position.x < 120:
			return 0
		if level.key_door_is_hit("Blocks/KeyDoor5"): # Waste of the key
			return 0
		if level.key_door_is_hit("Blocks/KeyDoor4"):
			return 10000 - player.gdist()
		if player.position.x < 240 and player.position.y < 287.5:
			return player.position.y + 480
		return 3000 - player.gdist(),
	"1-17": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		#if level.key_door_is_hit("Blocks/KeyDoor8"):
			#return 2000 - player.gdist()
		#if player.has_keys.is_empty():
			#return -9999
		#return 500 - player.gdist(),
		var ppos = player.position
		if not level.key_is_collected("Collectibles/Key7"):
			return -999
		if level.key_door_is_hit("Blocks/KeyDoor8"):
			return 51000 - player.gdist()
		if ppos.x < 248 and ppos.y < 275:
			return 500 - player.dist_to(200, 300)
		return 3000 - player.dist_to(352, 416),
	"1-5": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		#return level.level_bonus - player.gdist()/20.0,
		var ppos = player.position
		if ppos.x > 75:
			return -9999
		if not level.any_block_is_hit(names("Blocks/DBlocks/DBlock", [2,10,11])):
			return -999
		return 1000 - player.gdist(),
	"1-6": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		var ppos = player.position
		if ppos.x < 0:
			return 1000 - player.dist_to(0, -200) + (level.level_bonus/10.0)
		if level.block_is_hit("Blocks/DBlock17"):
			if ppos.y < 15:
				return 30000 + ppos.y
			else:
				return 100000 - player.gdist()
		if ppos.y > 15:
			# Not sure how this would be possible without the block being hit but still
			return 110000 - player.gdist()
		return 10000 - player.dist_to(80, -22.5),
	"1-7": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		# This one changed like 50 times, this level sucked to do lmfao.
		var ppos = player.position
		if ppos.x < 159.784 or ppos.y > 96.1 or not level.block_is_hit("Blocks/DBlock12"):
			return -9999
		return 1000 - player.high_if_right_of(159.784) + player.high_if_above(96.1),
		#if level.block_is_hit("Blocks/DBlock7"):
			#if not level.block_is_hit("Blocks/DBlock2"):
				#return 0
			#if ppos.y > 99:
				#return 0
			#return 800 + ppos.x + (99 - ppos.y)*2
		#if level.block_is_hit("Blocks/DBlock11"):
			#if not level.block_is_hit("Blocks/DBlock4"):
				#return 0
			#if ppos.y > 99:
				#return 0
			#return 500 + ppos.x + (99 - ppos.y)*2
		#if level.block_is_hit("Blocks/DBlock"):
			#return 100 + ppos.x
		#return 0
		#if strokes == 4:
			#if ppos.x < -100 or ppos.y < 25:
				#return 0
			#if ppos.y < 96:
				#return 1000 + ppos.y
			#if level.block_is_hit("Blocks/DBlock"):
				#return 100000 + ppos.x
			#return 20200 - player.dist_to(64, 96)
		#return 0
		
		#if ppos.y < -95:
			#return (-1000) - player.dist_to(-180, -95) # At the top, should be approaching sandpit
		#if ppos.x < -127.5 and ppos.y < 0:
			#return (-500) - player.dist_to(-165, 35) #First little square of sandpit, be going down and left
		#if ppos.x < -100 and ppos.y > 65:
			#return -9999 # little elbow at bottom left, no good
		#if ppos.x < -100:
			#return -1 * player.dist_to(-78, 42.5) # Horizontal corridor, be going right
		#if ppos.x < -30:
			#return 250 - player.dist_to(50, 117) # Vertical corridor, be going somewhat down and right
		#if ppos.y > 75 and ppos.x < 143:
			#var bump = 500
			#var y_score = 200 - ppos.y
			#var x_score = ppos.x
			#var first_column_score = 1000 if level.any_block_is_hit(names("Blocks/DBlock", ["",4,8,13,15])) else 0
			#var second_column_score = 1000 if level.any_block_is_hit(names("Blocks/DBlock", [2,5,9,11,14])) else 0
			#var third_column_score = 1000 if level.any_block_is_hit(names("Blocks/DBlock", [3,6,7,10,12])) else 0
			#return bump + y_score + x_score + first_column_score + second_column_score + third_column_score # Near the blocks, go to the right and break blocks
		#if ppos.x >= 143:
			#return 10000 - player.dist_to(120, -60) # Vertical corridor, be going somewhat down and right
		#return 30000 - player.gdist() # Near the flag, go in!
	"1-15": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		if not level.key_is_collected("Collectibles/Keys/Key6") or not level.key_door_is_hit("Blocks/KeyDoor2") or not level.key_is_collected("Collectibles/Keys/Key7"):
			# I know these can all be collected in one shot, if any of them aren't done it's a failure for sure
			return -9999
		if not level.key_door_is_hit("Blocks/KeyDoor3"):
			return -600 - player.dist_to_pos(level.pos_of("Blocks/KeyDoor3"))
		if not level.key_is_collected("Collectibles/Keys/Key8"):
			return 0 - player.dist_to_pos(level.pos_of("Collectibles/Keys/Key8"))
		if not level.key_door_is_hit("Blocks/KeyDoor4"):
			return 600 - player.dist_to_pos(level.pos_of("Blocks/KeyDoor4"))
		if not level.key_is_collected("Collectibles/Keys/Key4"):
			return 1200 - player.dist_to_pos(level.pos_of("Collectibles/Keys/Key4"))
		if not level.key_door_is_hit("Blocks/KeyDoor5"):
			return 1800 - player.dist_to_pos(level.pos_of("Blocks/KeyDoor5"))
		if not level.key_is_collected("Collectibles/Keys/Key3"):
			return 2400 - player.dist_to_pos(level.pos_of("Collectibles/Keys/Key3"))
		if not level.key_door_is_hit("Blocks/KeyDoor7"):
			return 3000 - player.dist_to_pos(level.pos_of("Blocks/KeyDoor7"))
		return 4000 - player.gdist(),
	"2-2": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		var ppos = player.global_position
		if ppos.y > 65:
			return 1 - player.dist_to(-125, 65)
		if ppos.y > -80:
			return 200 - player.dist_to(125, -80)
		return 450 - player.gdist(),
	"2-3": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		var ppos = player.global_position
		if ppos.y < -125:
			return -9999
		if ppos.x > -75:
			return player.high_if_left_of(200)
		return 800 + player.high_if_below(-200) + player.high_if_left_of(-75)/1.5,
	"2-6": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		var ppos = player.global_position
		if !level.block_is_hit("Blocks/Destructibles/DBlock2"):
			return -9999
		if ppos.y < -125:
			return -999
		if ppos.x > -110:
			if ppos.y < 175:
				return 0
			return player.high_if_left_of(300)
		if not level.block_is_hit("Blocks/Destructibles/DBlock3"):
			return 800 + player.high_if_above(300)
		return 2000 - player.gdist(),
	"2-8": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		var ppos = player.position
		if level.is_collectible_collected("Collectibles/StopToken4"):
			return -999
		if level.is_collectible_collected("Collectibles/SpeedToken3"):
			return 5000 - player.gdist()
		if level.block_is_hit("Blocks/DBlock5"):
			return 1000 - player.gdist()
		return 200 - player.gdist(),
	"2-11": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		var ppos = player.position
		if not level.key_door_is_hit("Blocks/KeyDoor3"):
			return 0
		if not level.block_is_hit("Blocks/DBlock2"):
			return 400 - player.dist_to_pos_of("Blocks/DBlock2")
		if ppos.y < 75:
			if ppos.x < 130:
				return 1000 - player.dist_to(135, -285)
			return 1600 - player.dist_to_pos_of("Gimmicks/JumpPad")
		return 3000 - player.gdist(),
	"2-13": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		var ppos = player.position
		if strokes == 2:
			return (250 - time) * 1000 - (300 - level.level_bonus)
		if strokes == 3:
			if not level.is_collectible_collected("Collectibles/StopToken6"):
				return -9999
			if level.level_bonus <= 620:
				return -9998
			return (level.level_bonus - 620) * 100 + (350 - time)
		if strokes == 4:
			if not level.key_is_collected("Collectibles/Key"):
				return -9999
			if ppos.x > 140 and ppos.y < -175:
				return -999
			if level.key_door_is_hit("Collectibles/KeyDoor"):
				return (2000 - player.gdist()) * 10000
			if level.is_collectible_collected("Collectibles/StopToken8"):
				return 600 - time
			if not level.all_collectibles_collected(["Collectibles/Coin30", "Collectibles/Coin31", "Collectibles/Coin32", "Collectibles/Coin33"]):
				var next_coin_num: int = 0
				while level.is_collectible_collected("Collectibles/Coin3" + str(next_coin_num)):
					next_coin_num += 1
				#next_coin_num now holds the index of the first uncollected coin top-down
				var next_coin_path = "Collectibles/Coin3" + str(next_coin_num)
				var bonus := 200 * next_coin_num
				return (2000 + bonus - player.dist_to_pos_of(next_coin_path)) * 10
			return (2000 - player.dist_to_pos_of("Collectibles/KeyDoor")) * 150
		return -99999,
	"2-14": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		var ppos = player.position
		if not level.key_is_collected("Collectibles/Key7"):
			return 0
		if not level.block_is_hit("Blocks/KeyDoor2"):
			return 400 - player.dist_to_pos_of("Blocks/KeyDoor2")
		if not level.key_is_collected("Collectibles/Key6"):
			return 800 - player.dist_to_pos_of("Collectibles/Key6")
		if not level.block_is_hit("Blocks/KeyDoor"):
			if ppos.x > -320:
				return 1200 - player.dist_to(-350, 100)
			else:
				return 1900 - player.dist_to_pos_of("Blocks/KeyDoor")
		return 3500 - player.gdist(),
	"2-15": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		#var ppos = player.position
		#if strokes == 1:
			#if not level.is_collectible_collected("Gimmicks/StopToken"):
				#return -999
			#return 100 - time
		#if not level.key_is_collected("Collectibles/Key"):
			#return -9999
		#if level.is_collectible_collected("Gimmicks/StopToken4"):
			#return (400 - time) * 100 + level.level_bonus/100.0
		#if ppos.y > 145 or abs(ppos.x - 192) < 1:
			#return -9998
		#if not level.key_door_is_hit("Blocks/KeyDoor"):
			#return -9999
			#return (500 - player.dist_to_pos_of("Blocks/KeyDoor")) * 5000
		#return (500 - player.gdist()) * 100000,
		return 500 - player.gdist(),
		#return 500 - player.dist_to(260, -110),
		#if not level.is_collectible_collected("Gimmicks/StopToken4") or not level.key_is_collected("Collectibles/Key"):
			#return -999
		#return level.level_bonus * 100.0 + (300 - time) / 100.0,
	"2-16": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		if player.position.x > -200:
			return -9999
		if strokes == 2:
			return 8000 - player.gdist()
		return 500 - time,
	"2-12": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		if player.position.y < -215:
			return -9999
		return 500 - player.gdist(),
	
	
	"3-2": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		var ppos = player.position
		if not level.block_is_hit("Blocks/DBlock"):
			return -999999
		var on_right = ppos.x > 175
		var on_left = ppos.x < -175
		var on_up = ppos.y < -175
		var on_down = ppos.y > 175
		var not_in_middle = on_left or on_right or on_up or on_down
		if not not_in_middle:
			return -1000 - player.dist_to_pos_of("Collectibles/StopToken")
		if level.is_collectible_collected("Collectibles/StopToken"):
			return 0 - time
		if ppos.x > 175 and ppos.y > -135:
			return -9999
		
		if on_right:
			return 100 - (player.dist_to(170, -210))/100.0
		if on_up:
			return 400 - (player.dist_to(-210, -170))/100.0
		if on_left:
			return 800 - (player.dist_to(-170, 210))/100.0
		return 2000 - player.gdist(),
	"3-4": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		var ppos = player.position
		if strokes == 1:
			if ppos.x < -190 or (ppos.x < 60 and ppos.y > 60):
				return -9999
			if level.is_green():
				return -player.dist_to_pos_of("Gimmicks/SwitchBlock3")
			if level.is_red():
				if (ppos.x < 60 and ppos.y > -65):
					return -9999
				return 500 - (player.dist_to_pos_of("Gimmicks/SwitchBlock5"))/10.0
		elif strokes == 2:
			if level.is_green() or ppos.x < 190:
				return -9999
			return 2000 - player.gdist()
		return -999999,
	"3-7": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		var ppos = player.position
		if not level.key_door_is_hit("Blocks/KeyDoor4"):
			return -9999 - player.dist_to_pos_of("Blocks/KeyDoor4")
		return 500 - player.gdist(),
	"3-8": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		var ppos = player.position
		var l1 := level.any_block_is_hit(names("Blocks/DBlock", [2,4,5,7,8,10,11,13]))
		var l2 := level.any_block_is_hit(names("Blocks/DBlock", [15,19,20,24,25,29,30]))
		var l3 := level.any_block_is_hit(names("Blocks/DBlock", [53,54,39,40,46,47,60,61]))
		if l1:
			return (500 - player.gdist()) * 100
		if l2:
			return (500 - player.gdist()) * 10
		if l3:
			return (500 - player.gdist())
		return -9999,
	"3-9": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		var ppos = player.position
		if not level.any_block_is_hit(names("Blocks/DBlock", [3,4])):
			return -999
		return 500 - player.gdist(),
	"3-10": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		var ppos = player.global_position
		# Starting area
		if player.is_in_box(75, 300, -300, 80):
			return -999
		if ppos.y < 0:
			return -998
		# left alcove
		if player.is_in_box(-300, -50, 15, 140):
			return -99
		
		if ppos.x > 0 and ppos.y >= 110 and ppos.y <= 210:
			return 500 - player.dist_to(100, 240)
		if ppos.y >= 110:
			if ppos.y > 210:
				return 4000 - player.dist_to(-200, 175)
			else:
				return 9000 - player.gdist()
		return ppos.y,
	"3-11": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		var ppos = player.position
		if strokes == 1:
			if ppos.x > -400:
				return 500 - player.dist_to(-315, -140)
			return -9999
		elif strokes == 2:
			if not level.key_is_collected("Gimmicks/JumpPadRed/RedKey") or ppos.x < -50:
				return -999
			return 500 - time
		elif strokes == 3:
			if not level.key_is_collected("Gimmicks/JumpPadGreen/GreenKey"):
				return 500 - player.dist_to_pos_of("Gimmicks/JumpPadGreen/GreenKey")
			return 5000 - time
		elif strokes == 4:
			if not level.key_is_collected("Gimmicks/JumpPadGreen/GreenKey"):
				return -999
			return 500 - time
		elif strokes == 5:
			if not level.key_is_collected("Gimmicks/JumpPadBlue/BlueKey"):
				return 500 - player.dist_to_pos_of("Gimmicks/JumpPadBlue/BlueKey")
			return 5000 - time
		elif strokes == 6:
			if not level.key_is_collected("Gimmicks/JumpPadBlue/BlueKey"):
				return -999
			return 500 - time
		elif strokes == 7:
			if not level.key_door_is_hit("Gimmicks/KeyDoorBlue") or ppos.y < 75:
				return -999999
			return 9000 - (time) - (player.dist_to(-447.5,447.5)/4)
		elif strokes == 8:
			return 500 - player.gdist()
		return -999999,
	"3-12": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		var ppos = player.position
		if strokes == 1:
			if ppos.y < 175 and ppos.x < 195:
				return -99999
			if ppos.x > 195:
				return 30000 - player.gdist()
			if level.is_collectible_collected("Collectibles/StopToken6"):
				return -9999
			if not level.is_collectible_collected("Collectibles/StopToken9"):
				return -9999
			return 5000 - time - (player.dist_to_pos_of("Collectibles/StopToken8"))/100.0
		if strokes == 2:
			if not level.is_collectible_collected("Collectibles/StopToken8"):
				return -9999
			return 500 - time + ppos.x/10.0 - absf(ppos.y - level.pos_of("Collectibles/StopToken8").y)
		return -999,
	"3-13": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		var ppos = player.position
		var dog = level.get_dog("Gimmicks/DogGolf")
		var dpos = dog.global_position
		if level.dog_goal_hit("Gimmicks/DogGoal"):
			return (3100 - (time)/10.0) * 1000 - (player.gdist() * 5)
		
		if level.is_green() and dpos.x < 0:
			return -99999
		if dpos.y > 30:
			return 8000 - dog.dist_to_goal("Gimmicks/DogGoal")
		if level.is_green():
			return dog.dist_to(110, 82)
		if level.is_red():
			return dog.dist_to(-12, 88)
		return -999,
	"3-14": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		var ppos = player.position
		var dog = level.get_dog("Gimmicks/DogGolf")
		var dpos = dog.global_position
		if not level.dog_goal_hit("Gimmicks/DogGoal"):
			return 0 - dog.dist_to_goal("Gimmicks/DogGoal") - time/20.0
		
		return 100000 - (time * 100) - player.dist_to(-240, 112)/10.0,
	"3-15": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		return 100 - player.gdist(),
	"3-16": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		var ppos = player.global_position
		#var dog_a = level.get_dog("Gimmicks/DogGolf")
		#var goal_a = level.get_dog_goal("Gimmicks/DogGoal")
		#var dog_b = level.get_dog("Gimmicks/DogGolf2")
		#var goal_b = level.get_dog_goal("Gimmicks/DogGoal2")
		if level.dog_goal_hit("Gimmicks/DogGoal"):
			return 400 - time
		if level.dog_goal_hit("Gimmicks/DogGoal2"):
			return 3000 - player.gdist()
		return -999,
	"3-17": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		var ppos = player.global_position
		if strokes == 1:
			if not level.key_is_collected("Collectibles/Key"):
				return -9999
			if ppos.y < 0:
				return 800 - player.dist_to_pos_of("Tiles/JumpPad")
			return (1600 - time) * 100 + level.level_bonus/10.0
		if strokes == 2:
			if ppos.y < 0:
				return -99999
			if not level.key_is_collected("Collectibles/Key2"):
				return -99998
			if level.key_door_is_hit("Blocks/KeyDoor"):
				return 25000 - player.gdist()
			if level.level_bonus <= 605:
				return -999 # searching for higher scoring ones right now
			
			return (7000 + level.level_bonus) - player.dist_to_pos_of("Blocks/KeyDoor")/50.0
		return -99,
	"3-18": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		return player.global_position.y,
	"4-1": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		var ppos = player.global_position
		if player.is_in_box(-260, -150, -550, -390):
			return -99999
		if ppos.x < -250:
			return -99999
		if ppos.y > 285:
			if ppos.x < 350:
				return -2000 - player.dist_to(435, 350)
			return 0 - player.dist_to(400, 220)
		if ppos.y > 80:
			return 800 - player.dist_to(-150, 25)/10.0
		if ppos.x < 115 and not player.is_in_box(-40, 115, -90, 80):
			if ppos.y > -90:
				return 2800 - player.dist_to(-90, -140)/10.0
			return 6800 - player.dist_to(210, -80)/10.0
		return 67900 - player.gdist(),
	"4-3": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		var in_third = player.is_in_box(-360, -210, -140, 360)
		var in_fourth = player.is_in_box(-200, 360, 120, 390)
		var in_last = player.is_in_box(-200, 75, 25, 100)
		if in_third:
			return 0 - player.dist_to_pos_of("Gimmicks/Portal6")
		if in_fourth:
			return 3000 - player.dist_to_pos_of("Gimmicks/Portal8")
		if in_last:
			return 6000 - player.gdist()
		return -99999,
	"4-4": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		if level.is_collectible_collected("Collectibles/StopToken"):
			return -9999
		return 500 - player.gdist(),
	"4-5": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		var ppos = player.global_position
		if strokes == 1:
			if ppos.y < -128:
				return (1000 + player.high_if_above(-128)) * 10.0
			if ppos.y < 2 and ppos.x < 128:
				return 6000 + player.high_if_above(2) + (1000 if level.is_red() else 0)
		if strokes == 2:
			if ppos.x > -128:
				return -99999
			if ppos.y > -160:
				if level.is_blue():
					return (1000 + player.high_if_below(-160)) * 256.0
				return -99999
			if ppos.y < -256:
				return -9999
			if level.is_green():
				return -9998
			if level.is_red():
				return 1000 - time + player.high_if_above(-160)/120.0
			if level.is_blue():
				return (1500 + player.high_if_below(-256)) * 64.0
		if strokes == 3:
			if ppos.x > -404:
				return -9999
			return 650 - time
		return -99999,
	"4-6": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		var ppos = player.global_position
		if player.is_in_box(-496, -272, -496, -272):
			return 500 - time
		return -999,
	"4-7": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		var ppos = player.global_position
		if level.is_collectible_collected("Collectibles/StopToken"):
			return 5000 - time
		if ppos.x > 128:
			return 2000 - player.gdist()
		return -999,
	"4-8": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		var ppos = player.global_position
		if ppos.x > 168:
			return 2000 - player.gdist()
		return 500 - player.dist_to(200, -352),
	"4-9": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		var ppos = player.global_position
		if strokes == 1:
			if not level.is_collectible_collected("Collectibles/StopToken"):
				return -99999
			return 500 - time
		return 500 - player.gdist(),
	"4-10": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		var ppos = player.global_position
		if ppos.y > 144:
			return 100 - player.dist_to(208, 80)
		if ppos.y > 48:
			return 1000 - player.dist_to(-208, -16)
		if ppos.y > -48:
			return 2000 - player.dist_to(208, -112)
		if ppos.y > -144:
			return 3000 - player.dist_to(-208, -208)
		return 5000 - player.gdist(),
	"4-11": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		var ppos = player.global_position
		var dist_factor = 1 - player.gdist()/860.0 # 1 if right next to goal, 0 if far as possible
		var time_factor = 1 - time/7200.0 # 1 if just started level, 0 if hit simulation limit
		var goodness = time_factor * 7200 + dist_factor # 0 - 7201
		if level.any_block_is_hit(names("Blocks/DBlock", [77, 86])):
			return 16000 + goodness
		if level.any_block_is_hit(names("Blocks/DBlock", [55, 56, 64, 74, 67, 85])):
			return 8000 + goodness
		if level.any_block_is_hit(names("Blocks/DBlock", [40, 46, 57, 54, 63, 73, 84])):
			return goodness
		return level.level_bonus/100.0,
	"4-12": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		var ppos = player.global_position
		if not level.key_is_collected("Gimmicks/Key"):
			return -99999
		if ppos.y < 0:
			return -999
		if not level.key_door_is_hit("Gimmicks/KeyDoor"):
			return 6000 - player.dist_to_pos_of("Gimmicks/KeyDoor")
		return 11000 - player.gdist(),
	#"4-13": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		#return 500 - player.gdist(),
	"4-14": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		var progress_bonus := 0
		if level.any_key_door_is_hit(names("Blocks/KeyDoor", [4, 5, 6])):
			progress_bonus = 12000
		elif level.any_key_door_is_hit(names("Blocks/KeyDoor", [14, 18, 24])):
			progress_bonus = 8000
		elif level.any_key_door_is_hit(names("Blocks/KeyDoor", [15, 19, 25])):
			progress_bonus = 5000
		elif level.any_key_door_is_hit(names("Blocks/KeyDoor", [9, 10, 11])):
			progress_bonus = 2000
		return progress_bonus - player.gdist(),
	"4-15": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		var ppos = player.global_position
		if strokes == 1:
			if not level.key_is_collected("Collectibles/Key2") or not level.key_is_collected("Collectibles/Key3"):
				return -99999
			if not level.key_door_is_hit("Blocks/KeyDoor7"):
				return -99998
			if not level.key_door_is_hit("Blocks/KeyDoor6"):
				return -999 - player.dist_to_pos_of("Blocks/KeyDoor6")
		if strokes == 2:
			if not level.key_is_collected("Collectibles/Key5"):
				return -99999
			if not level.key_is_collected("Collectibles/Key4"):
				return 500 - player.dist_to_pos_of("Collectibles/Key4")
			if not level.key_door_is_hit("Blocks/KeyDoor8"):
				return 2000 - player.dist_to_pos_of("Blocks/KeyDoor8")
			if not level.key_door_is_hit("Blocks/KeyDoor9"):
				if ppos.y > 176:
					return 4000 - player.dist_to(-112, 136)
				return 6000 - player.dist_to_pos_of("Blocks/KeyDoor9")
			return 10000 - player.gdist()
		if strokes == 3:
			return 500 - player.gdist()
		return -999,
	"4-16": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		var ppos = player.global_position
		if strokes == 1:
			if ppos.y > 60:
				return 500 - player.dist_to(160, -16)
			return 4000 - player.gdist()
		return 500 - player.gdist(),
	"4-17": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		var ppos = player.global_position
		if strokes == 1:
			if player.is_in_box(-64, 580, 128, 480):
				return 5000 - player.dist_to(192, 304)
			if level.is_green():
				return -9999
			return 1000 - player.dist_to_pos_of("Gimmicks/Portal")
		if strokes == 2:
			if not level.is_blue():
				return -999
			if ppos.x > 128:
				return 500 - player.dist_to(88, 448)
			if ppos.y < 288:
				return -99
			return 3000 - player.dist_to_pos_of("FakeGoal")
		if strokes == 3:
			if player.dist_to_pos_of("FakeGoal") > 34:
				return -9999
			return 800 - time
		if strokes == 4:
			if ppos.y > 288:
				return -9999
			if ppos.y > 128:
				return 500 - player.dist_to(-232, 16)
			if ppos.x < -32:
				if player.is_in_box(-192, -32, -320, 0):
					return 10000 - player.dist_to(64, -64)*8.0
				return 3000 - player.dist_to(-144, -256)
			return 99999 - time
		if strokes == 5:
			if ppos.y < -384:
				return 10000 - player.gdist()
			if ppos.x < 0:
				return -9999
			if ppos.x < 160:
				return 100 - player.dist_to(224, -240)
			if ppos.x < 384:
				return 3000 - player.dist_to(464, 24)
			return 6000 - player.dist_to(384, -448)
		if strokes == 6:
			return 100 - (ppos.x - (-512))
		return 500 - player.gdist(),
	"5-4": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		var ppos = player.global_position
		var balls_sent = level.golf_balls_sent()
		if strokes == 1:
			if balls_sent < 2:
				return -999
			return 500 - time
		return -9999,
	"5-5": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		var ppos = player.global_position
		var balls_sent = level.golf_balls_sent()
		if strokes == 1:
			if not level.golf_ball_is_sent("HorseGoals/HorseGoal") or not level.golf_ball_is_sent("HorseGoals/HorseGoal3"):
				return -9999
			if balls_sent == 2:
				var to_right := 500 - player.dist_to_pos_of("HorseGoals/HorseGoal2")
				var to_down := 500 - player.dist_to_pos_of("HorseGoals/HorseGoal4")
				return maxf(to_right, to_down)
			if balls_sent == 4:
				return 10000 - time
			if level.golf_ball_is_sent("HorseGoals/HorseGoal2"):
				return 2000 - player.dist_to_pos_of("HorseGoals/HorseGoal4")
			elif level.golf_ball_is_sent("HorseGoals/HorseGoal4"):
				return 2000 - player.dist_to_pos_of("HorseGoals/HorseGoal2")
			return -99997
		return -99998,
	"5-6": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		var ppos = player.global_position
		var balls_sent = level.golf_balls_sent()
		if strokes == 1:
			if not level.all_golf_balls_sent(names("HorseGoals/HorseGoal", [4,5,6])):
				return -99999
			if balls_sent == 6:
				return 100000 - time*10
			if balls_sent > 3:
				return (balls_sent - 3) * 5000 - player.dist_to_closest_active_unsent_golf_ball()
			return 2000 - player.dist_to_closest_active_unsent_golf_ball()
		return -99998,
	"5-7": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		var ppos = player.global_position
		var balls_sent = level.golf_balls_sent()
		if strokes == 1:
			return 1000 * balls_sent - player.dist_to_closest_active_unsent_golf_ball()
		return -99998,
	"5-8": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		var ppos = player.global_position
		var balls_sent = level.golf_balls_sent()
		if strokes == 1:
			if not level.all_golf_balls_sent(names("HorseGoals/HorseGoal", ["", 2, 3])):
				return -9999
			return 500 + 500*(balls_sent - 3) - player.dist_to_pos_of("HorseGoals/HorseGoal6")
		if strokes == 2:
			if not level.all_golf_balls_sent(names("HorseGoals/HorseGoal", [4, 5, 6])):
				return -9999
			if balls_sent == 6:
				return 500 - player.dist_to_pos_of("HorseGoals/HorseGoal8")
			return 2000 - player.dist_to_closest_active_unsent_golf_ball()
		return -99998,
	"5-9": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		var ppos = player.global_position
		var balls_sent = level.golf_balls_sent()
		if strokes == 1:
			#if not level.golf_ball_is_sent("HorseGoals/HorseGoal"):
				#return -9999
			#return 500 - player.dist_to(-48, -264)
			if not level.golf_ball_is_sent("HorseGoals/HorseGoal3"):
				return -9999
			#var block_bonus := 1000 if level.block_is_hit("Blocks/DBlock15") else 0
			var block_bonus := 0
			return 500 + block_bonus - player.dist_to_pos_of("HorseGoals/HorseGoal")
		elif strokes == 2:
			if level.golf_ball_is_sent("HorseGoals/HorseGoal2"):
				return 2000 - player.dist_to(-40, 24)
			return 500 - player.dist_to_pos_of("HorseGoals/HorseGoal2")
		elif strokes == 3:
			return 1000 - player.dist_to_pos_of("HorseGoals/HorseGoal")
		return -99998,
	"5-10": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		var ppos = player.global_position
		var balls_sent = level.golf_balls_sent()
		if strokes == 1:
			#if not level.golf_ball_is_sent("HorseGoals/HorseGoal"):
				#return -9999
			#return 500 - player.dist_to(-48, -264)
			return 500 * balls_sent - player.dist_to_closest_active_unsent_golf_ball()
		return -99998,
	"5-11": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		var ppos = player.global_position
		var balls_sent = level.golf_balls_sent()
		if strokes == 1:
			if not level.golf_ball_is_sent("HorseGoals/HorseGoal2"):
				return -9999
			return 10000 - player.dist_to_pos_of("HorseGoals/HorseGoal3")*10.0 - (time/400.0)
		if strokes == 2:
			if not level.golf_ball_is_sent("HorseGoals/HorseGoal3"):
				return -9999
			return 1000 - player.dist_to_pos_of("HorseGoals/HorseGoal4")
		if strokes == 3:
			if not level.golf_ball_is_sent("HorseGoals/HorseGoal5"):
				return 500 - player.dist_to_pos_of("Gimmicks/JumpPad3")
			return 99999 - time
		return -99998,
	"5-12": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		var ppos = player.global_position
		var balls_sent = level.golf_balls_sent()
		var top_coins = names("Collectibles/Smiley4/SmileyCoin", [2,4,16,15,"",3,9,10])
		if strokes == 1:
			if balls_sent < 4 or level.is_green():
				return -9999
			if not level.all_collectibles_collected(top_coins):
				return -999 + level.num_collectibles_collected(top_coins)
			return 1000 - player.dist_to(-128, 128)
		return -99998,
	"5-13": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		var ppos = player.global_position
		var balls_sent = level.golf_balls_sent()
		if strokes == 1:
			return 500 * balls_sent - player.dist_to_closest_active_unsent_golf_ball()
		return -99998,
	"5-14": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		var ppos = player.global_position
		var balls_sent = level.golf_balls_sent()
		if strokes == 1:
			if balls_sent == 7:
				if level.is_yellow():
					return 5000 - player.dist_to(226, 231)
				return 9000 - player.dist_to_closest_active_unsent_golf_ball()
			return 500 * balls_sent - player.dist_to_closest_active_unsent_golf_ball()
		return -99998,
	"5-15": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		var ppos = player.global_position
		var balls_sent = level.golf_balls_sent()
		if strokes == 1:
			if balls_sent == 0:
				return -99999
			if level.all_golf_balls_sent(names("HorseGoals/HorseGoal", ["", 3])):
				return 5000 - player.dist_to_pos_of("Gimmicks/Portal2")
			if level.golf_ball_is_sent("HorseGoals/HorseGoal"):
				return 800 - player.dist_to_pos_of("HorseGoals/HorseGoal3")
			if level.golf_ball_is_sent("HorseGoals/HorseGoal3"):
				return 800 - player.dist_to_pos_of("HorseGoals/HorseGoal")
			return -9999
		return -99998,
	"5-16": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		var ppos = player.global_position
		var balls_sent = level.golf_balls_sent()
		if strokes == 1:
			#return 500 * balls_sent - player.dist_to_closest_active_unsent_golf_ball()
			if not level.golf_ball_is_sent("HorseGoals/HorseGoal2"):
				return -99999
			if balls_sent == 4:
				return 100000 - time
			if level.golf_ball_is_sent("HorseGoals/HorseGoal4"):
				if level.golf_ball_is_sent("HorseGoals/HorseGoal3"):
					return 10000 - player.dist_to_pos_of("HorseGoals/HorseGoal")
				return 5000 - player.dist_to_pos_of("HorseGoals/HorseGoal3")
			return 500 - player.dist_to_pos_of("HorseGoals/HorseGoal4")
		if strokes == 2:
			if not level.golf_ball_is_sent("HorseGoals/HorseGoal4"):
				return -99999
			if balls_sent == 4:
				return 100000 - time
			if level.golf_ball_is_sent("HorseGoals/HorseGoal3"):
				return 7000 - player.dist_to_pos_of("HorseGoals/HorseGoal")
			return 1000 - player.dist_to_pos_of("HorseGoals/HorseGoal3")
		return -99998,
	"5-17": func(won: bool, time: int, strokes: int, level: Level, player: Player):
		var ppos = player.global_position
		var balls_sent = level.golf_balls_sent()
		if strokes == 1:
			return 970 + 1000 * balls_sent - player.dist_to_closest_active_unsent_golf_ball()
		if strokes == 2:
			var balls = [
				"HorseGoals/HorseGoal1-15",
				"HorseGoals/HorseGoal1-14",
				"HorseGoals/HorseGoal2-4",
				"HorseGoals/HorseGoal1-5",
				"HorseGoals/HorseGoal3-5",
				"HorseGoals/HorseGoal1-9",
			]
			if not level.all_golf_balls_sent(balls):
				return -999
			return 970 + 1000 * balls_sent - player.dist_to_closest_active_unsent_golf_ball()
		return -99998,
}

static func names(prefix: String, suffices: Array) -> Array:
	return suffices.map(func(suf): return prefix + str(suf))
