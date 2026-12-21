extends Collectible
class_name ModifierCollectible


var mod = 0

var editorMods = {
	HARD = 0,
	BURST = 1,
	TELEKINESIS = 2,
	BUDDY = 3,
	PARRY = 4,
	JUMPY = 5,
	DIZZY = 6,
	MISSILIES =  7,
	STICKY = 8,
	GOD = 9
}

func _ready() -> void:
	super()
	graphic.frame = mod
	$AnimationPlayer.seek(randf_range(0,1))


func _on_collected() -> void:
	if mod == 0:
		level.mods += ", hard_mode"
		popup.scoreText.text = tr("GAME_ModHard") + "!"
	elif mod == 1:
		level.mods += ", burst"
		popup.scoreText.text = tr("GAME_ModBurst") + "!"
	elif mod == 2:
		level.mods += ", telekinesis"
		popup.scoreText.text = tr("GAME_ModMind") + "!"
	elif mod == 3:
		level.mods += ", buddy"
		popup.scoreText.text = tr("GAME_ModBuddy") + "!"
		level.addBuddy()
	elif mod == 4:
		level.mods += ", parry"
		popup.scoreText.text = tr("GAME_ModParry") + "!"
	elif mod == 5:
		level.mods += ", jumpy"
		popup.scoreText.text = tr("GAME_ModJumpy") + "!"
	elif mod == 6:
		level.mods += ", dizzy"
		popup.scoreText.text = tr("GAME_ModDizzy") + "!"
	elif mod == 7:
		level.mods += ", missiles"
		popup.scoreText.text = tr("GAME_ModMissiles") + "!"
		level.addMissile()
	elif mod == 8:
		level.mods += ", sticky"
		popup.scoreText.text = tr("GAME_ModSticky") + "!"
	elif mod == 9:
		level.mods += ", god"
		popup.scoreText.text = tr("GAME_ModGod") + "!"
	elif mod == 10:
		level.mods += ", bort"
		popup.scoreText.text = "Borts" + "!"
		level.addBorts()
	elif mod == 11:
		level.mods += ", bees"
		popup.scoreText.text = "Bees" + "!"
		level.addBees()
	level.updateMods()
	popup.popup()
