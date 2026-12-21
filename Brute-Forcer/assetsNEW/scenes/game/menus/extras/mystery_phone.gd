extends Menu
class_name MysteryPhone

enum PHASES {
	IDLE,
	CALLING,
	IN_CALL
}

const TIPS_START := "TIPS_Start"
const TIPS_END := "TIPS_End"

static var tips : Array[String]

static func _static_init() -> void:
	var messages := TranslationServer.get_translation_object(TranslationServer.get_locale()).get_message_list()
	var tip_get = messages.slice(messages.find(TIPS_START) + 1, messages.find(TIPS_END))
	for i in tip_get:
		tips.append(i)

@onready var phone_output := $Music/PhoneOutput as AudioStreamPlayer

var call_timer := 0

const KEY_START := "EXTRA_Phone"
var call_key : String = ""
var call_progress := 0

var keys_left := 0

var phase : PHASES = PHASES.IDLE:
	set(value):
		match value:
			PHASES.CALLING:
				$Music/BG.volume_linear = 0.0
				$Music/Call.volume_linear = 1.0
				$Sounds/Static.volume_linear = 0.0
			PHASES.IN_CALL:
				$Music/BG.volume_linear = 0.0
				$Music/Call.volume_linear = 0.0
				if call_key == "Radio":
					$Sounds/Static.volume_linear = 0.0
				else:
					$Sounds/Static.volume_linear = 0.5
			_:
				$Music/BG.volume_linear = 1.0
				$Music/Call.volume_linear = 0.0
				$Sounds/Static.volume_linear = 0.0
		phase = value

var number : String = ""
@onready var number_text := $Polygon2D/Label as Label
@onready var sounds := $Sounds as Node
@onready var dialogue := $Dialogue as Polygon2D
@onready var dialogue_text := $Dialogue/Label as RichTextLabel
@onready var next_button := $NextDialogue as TextureButton

func _ready() -> void:
	play_music.emit(music)
	for i : TextureButton in button_group.get_children():
		i.pressed.connect(button_pressed.bind(i.name))
	number_text.text = ""
	for i : SecretKeyDisplay in $Keys.get_children():
		i.visible = Master.save_data.quest_keys[i.key_id]
		if i.visible == false:
			keys_left += 1

func _physics_process(delta: float) -> void:
	if phase == PHASES.CALLING:
		if call_timer <= 0:
			match call_key:
				"Pronouns":
					phone_output.stream = load("uid://cut7mdtlm31ny")
					phone_output.play()
					Master.isWoke = !Master.isWoke
				"Unfunny":
					phone_output.stream = load("uid://q22ripwu7ecb") #more like LOUD
					phone_output.play()
					create_tween().tween_callback(get_tree().quit).set_delay(5.0)
					#await get_tree().create_timer(5.0).timeout
					#get_tree().quit()
				"ElephantASMR":
					phone_output.stream = load("uid://g5ujfo18j6fp")
					phone_output.play()
				"Waltz":
					phone_output.stream = load("uid://lam72dxc08kr")
					phone_output.play()
				"Cheater":
					for u in Master.save_data.unlocks:
						Master.current.award_unlock(u)
				"Cracktro":
					overlay.emit(Master.GameScenes.START_CRACKTRO, 0)
				"BetaAniversary":
					phone_output.stream = load("uid://bggh4pyg4as4w")
					phone_output.play()
				"Revo83":
					phone_output.stream = load("uid://yxjyxbe7wejo")
					phone_output.play()
				"EerieFeline":
					phone_output.stream = load("uid://buhgxwmlcjruf")
					phone_output.play()
				"Beverly":
					phone_output.stream = load("uid://djk7tvtjtfeq7")
					phone_output.play()
				"Meowls":
					overlay.emit(Master.GameScenes.MEOWL_VIDEO)
				"Flintstone":
					phone_output.stream = load("uid://cpfahib7da1e8")
					phone_output.play()
				"Bandicoot":
					phone_output.stream = load("uid://c3fxvt8hducc8")
					phone_output.play()
				"Radio":
					phone_output.stream = load("uid://d0rnjlkarnjn0")
					phone_output.play()
				_:
					dialogue_text.text = tr(KEY_START + call_key + str(call_progress))
					dialogue.visible = true
			next_button.visible = true
			number_text.text = number
			phase = PHASES.IN_CALL
		else:
			call_timer -= 1

func button_pressed(name : String) -> void:
	sounds.get_node(name).play()
	match name:
		"delete":
			if number_text.text.length() == 0:
				return
			else:
				number = number.left(number.length() - 1)
				number_text.text = number
		"call":
			if number_text.text.length() == 0:
				return
			else:
				for i : TextureButton in button_group.get_children():
					i.disabled = true
				number_text.text = "CALLING..."
				call_timer = randi_range(180, 300)
				match number:
					"67": #fuck you
						call_key = "Unfunny"
					"1312": #ACAB (Woke)
						call_key = "Pronouns"
					"9653": #WOKE
						call_key = "Pronouns"
					"1225574663":#1CALLPHONE
						call_key = "First"
					"22745453":#Zinglo
						call_key = "Zinglo"
					"2787827693":#ARTSTCROWD
						call_key = "Waltz"
					"5535374268":#55ELEPHANT
						call_key = "ElephantASMR"
					"3862243287":#DUMBCHEATR
						call_key = "Cheater"
					"7737334263":#77-FREE-GAME
						call_key = "Cracktro"
					"20240328", "28032024", "03282024":# original playtest2 itch.io release
						call_key = "BetaAniversary"
					"2083":
						call_key = "Revo83"
					"19800522", "22051980", "05221980":#pacman release date
						call_key = "EerieFeline"
					"1234567890":
						call_key = "New"
					"824", "2284653", "8622669":#UCG, CAT-GOLF, UNCANNY
						call_key = "UCG"
					"58259777":#LUCKY777
						call_key = "Winner"
					"1847463757":#1TIP4MEPLS
						call_key = "Tipperson"
					"5512251255":
						call_key = "Beverly"
					"1993984628":#199-EXTINCT
						call_key = "Meowls"
					"18009222":#1-800-YABBA
						call_key = "Flintstone"
					"09091996":
						call_key = "Bandicoot"
					"9605":
						call_key = "Radio"
					"876862371":#"U-R-NUMBER-1"
						call_key = "Congrats"
					"47346455":
						if Master.save_data.QUEST_PROGRESS == 2 and keys_left <= 0:
							Master.save_data.QUEST_PROGRESS += 1
						call_key = str(Master.save_data.QUEST_PROGRESS) + "Friend"
						if Master.save_data.QUEST_PROGRESS == 1 or Master.save_data.QUEST_PROGRESS == 3 or Master.save_data.QUEST_PROGRESS == 5:
							Master.save_data.QUEST_PROGRESS += 1
							Master.save_data.write_save()
					_:
						call_key = "N/A"
				phase = PHASES.CALLING
		_:
			if number_text.text.length() == 10:
				return
			else:
				number = number + name
				number_text.text = number

func _on_next_dialogue_pressed() -> void:
	call_progress += 1
	if call_key == "Tipperson":
		call_key = tips.pick_random().get_slice("-", 0).erase(0, 11) + "-"
	if !dialogue.visible or tr(KEY_START + call_key + str(call_progress)) == KEY_START + call_key + str(call_progress):
		call_progress = 0
		number = ""
		number_text.text = ""
		dialogue.visible = false
		next_button.visible = false
		phone_output.stop()
		phone_output.stream = null
		phase = PHASES.IDLE
		for i : TextureButton in button_group.get_children():
			i.disabled = false
	else:
		dialogue_text.text = tr(KEY_START + call_key + str(call_progress)).format({"number" : str(keys_left)})
