extends Menu

const SPLASH_START := "SPLASH_Start"
const SPLASH_END := "SPLASH_End"

@onready var animator := $AnimationPlayer as AnimationPlayer
@onready var version_label := $VersionNumber as Label
@onready var splash_text: Label = $SplashText

const IDLE_TIME := 900

var idle_timer := 0

static var splashes : PackedStringArray

static func _static_init() -> void:
	var messages := TranslationServer.get_translation_object(TranslationServer.get_locale()).get_message_list()
	splashes = messages.slice(messages.find(SPLASH_START) + 1, messages.find(SPLASH_END))

func _ready():
	#TODO: CHANGE LATER
	#get_parent().main_hud_change(true)
	super._ready()
	splash_text.text = tr(splashes[randi() % splashes.size()])
	version_label.text = Utils.version_text + "\nSH2K + Canny Crew, 2026"

func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed(&"Click"):
		if animator.current_animation == &"TitleAppear":
			%TitleHit.stop()
			%TitleImpact.play()
			animator.play(&"AllAppear")
		else:
			switch.emit(Master.GameScenes.MAIN_MENU)
			return
	if idle_timer > IDLE_TIME:
		switch.emit(Master.GameScenes.ATTRACT_DEMO)
		return
	else:
		idle_timer += 1

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	match anim_name:
			&"TitleAppear":
				animator.play(&"AllAppear")
			_:
				pass
