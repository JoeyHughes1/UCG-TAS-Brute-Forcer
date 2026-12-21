extends Sprite2D
class_name Dancer
var song_position_in_beats = 0
var last_reported_beat = 0
var master : Master
var currentmusic : AudioStreamPlayer
var bpm
var song_position = 0
var anim_frame = 0

@export var player_override : AudioStreamPlayer
@onready var anim: AnimationPlayer = $AnimationPlayer

# I actually hate HARDCODING </3
#ignore these values:
var skews = [18.6,0,-18.6,0]
var positions = [Vector2(640,428),Vector2(640,444),Vector2(640,428),Vector2(640,444)] 
var scales = [Vector2(0.109,0.16),Vector2(0.172,0.089),Vector2(0.109,0.16),Vector2(0.172,0.089)]


func _ready() -> void:
	texture = Master.costume.graphic
	material = Master.costume.material
	#placeholder!!
	#This is a complete fucking mess i will rewrite this
	#SH2K's note: I rewrote this a bit but I was too lazy to make it actually Good
	if player_override != null:
		currentmusic = player_override
	else:
		master = get_parent().get_parent().get_parent() as Master
		currentmusic = master.current_song
	if currentmusic != null and currentmusic.stream != null:
		if currentmusic.stream is AudioStreamSynchronized:
			bpm = currentmusic.stream.get_sync_stream(0).get_bpm()
		else:
			bpm = currentmusic.stream.get_bpm()
		bpm *= 2

#evil process be like: NOT called every frame...
func _process(delta: float) -> void:
	if currentmusic != null and currentmusic.stream != null:
		song_position = currentmusic.get_playback_position() + AudioServer.get_time_since_last_mix()
		song_position -= AudioServer.get_output_latency()
		song_position_in_beats = song_position / (60/bpm)
		song_position_in_beats += 0.5
		report_beat()

func report_beat():
	if currentmusic != null and currentmusic.stream != null:
		#I understood that Čeda reference.
		if !currentmusic.stream_paused:
			if last_reported_beat != round(song_position_in_beats):
				last_reported_beat = round(song_position_in_beats)
				anim_frame += 1
				if anim_frame == 4:
					anim_frame = 0
				anim.seek(0.2*(anim_frame-1),true)

#           [[[[[[[ Legal comment ]]]]]]]
#⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣴⠛⠛⠲⢦⣀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
#⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠹⣄⠀⠀⠀⠈⠳⣦⡀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
#⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣤⠴⠒⠒⠒⠒⠒⠻⢦⡀⠀⠀⠀⠈⠻⣦⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
#⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠘⢧⣀⠀⠀⠀⠀⠀⠀⣀⣙⣷⣤⣀⣀⣀⣈⣳⡄⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
#⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠈⠉⣳⣶⡶⠟⠛⠋⠉⠉⠉⠉⠉⠉⠉⠛⠻⠷⣦⣄⠀⠀⠀⠀⠀⠀⠀⠀⠀
#⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣀⣴⠟⠋⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠙⠿⣦⡀⠀⠀⠀⠀⠀⠀
#⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣠⣾⠛⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠈⠻⣦⡀⠀⠀⠀⠀
#⠀⠀⠀⠀⠀⠀⠀⠀⢀⣾⠟⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠘⢿⣄⠀⠀⠀
#⠀⠀⠀⠀⣀⠀⠀⢠⡿⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠈⢻⡆⠀⠀
#⢀⡀⠀⣾⣿⣆⢠⡿⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣾⣶⣦⣤⣀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢀⣀⣠⣴⣿⡄⠀
#⣾⣿⣶⣽⣿⣿⣿⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢸⣿⣿⣿⣿⣿⣿⣷⣦⣤⣀⣠⣤⣶⣾⣿⣿⣿⣿⣿⣧⠀
#⠿⠿⠿⣿⣿⣿⡏⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢀⡽⠉⠛⠛⢿⣿⣿⣿⣿⣿⡿⠿⠟⠻⡟⠉⠉⣿⠀
#⠀⠀⣾⣿⡿⢿⡇⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢸⡇⠀⠀⠀⣿⣿⠂⣹⡵⣿⣷⠀⠀⠀⣽⠀⠀⣿⡇
#⠀⠀⠈⠋⠀⢸⡇⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢳⡀⠀⠀⢀⣠⠞⠋⠛⠿⣄⡀⢀⡼⠃⠀⠀⣿⠁
#⠀⠀⠀⠀⠀⠸⣧⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠈⢙⡶⠋⠀⠀⠀⠀⠀⠈⠙⢧⡀⠀⠀⢠⡿⠀
#⠀⠀⠀⠀⠀⠀⢻⡆⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢰⣯⣀⡀⠀⠀⠀⠀⠀⠀⠀⠈⢳⡄⠀⣼⠃⠀
#⠀⠀⠀⠀⠀⠀⠈⢿⣄⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠙⢯⡉⠙⠓⠒⠒⠒⠶⢶⡶⠶⠿⣾⠏⠀⠀
#⠀⠀⠀⠀⠀⠀⠀⠈⠻⣦⡀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠹⣄⠀⠀⠀⣠⠴⠋⠀⢠⣾⠋⠀⠀⠀
#⠀⠀⠀⠀⠀⠀⠀⠀⠀⠈⠻⣦⣀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠈⢳⡤⠞⠁⠀⣀⣴⠟⠁⠀⠀⠀⠀
#⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠈⠙⠷⣦⣄⣀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢀⣠⣴⠾⠋⠁⠀⠀⠀⠀⠀⠀
#⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠉⠛⠻⠷⢶⣤⣤⣤⣤⣤⣤⣤⡴⠶⠟⠛⠉⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
# Shine bright like a diamond
# Shine bright like a diamond
# Find light in the beautiful sea, I choose to be happy
# You and I, you and I, we're like diamonds in the sky
# You're a shooting star I see, a vision of ecstasy
# When you hold me, I'm alive, we're like diamonds in the sky
# I knew that we'd become one right away
# Oh, right away
# At first sight I felt the energy of sun rays
# I saw the life inside your eyes
# So shine bright, tonight, you and I
# We're beautiful like diamonds in the sky
# Eye to eye, so alive
# We're beautiful like diamonds in the sky
# Shine bright like a diamond (whoa)
# Shine bright like a diamond (whoa)
# Shining bright like a diamond
# We're beautiful like diamonds in the sky
# Shine bright like a diamond (whoa)
# Shine bright like a diamond (whoa)
# Shining bright like a diamond
# We're beautiful like diamonds in the sky
# Palms rise to the universe as we moonshine and molly
# Feel the warmth, we'll never die, we're like diamonds in the sky
# You're a shooting star I see, a vision of ecstasy
# When you hold me, I'm alive, we're like diamonds in the sky
# At first sight I felt the energy of sun rays
# I saw the life inside your eyes
# So shine bright, tonight, you and I
# We're beautiful like diamonds in the sky
# Eye to eye, so alive
# We're beautiful like diamonds in the sky
# Shine bright like a diamond (whoa)
# Shine bright like a diamond (whoa)
# Shining bright like a diamond
# We're beautiful like diamonds in the sky
# Shine bright like a diamond (whoa)
# Shine bright like a diamond (whoa)
# Shining bright like a diamond
# We're beautiful like diamonds in the sky
# Shine bright like a diamond
# Shine bright like a diamond
# Shine bright like a diamond
# So shine bright, tonight, you and I
# We're beautiful like diamonds in the sky
# Eye to eye, so alive
# We're beautiful like diamonds in the sky
# Shine bright like a diamond (whoa)
# Shine bright like a diamond (whoa)
# Shine bright like a diamond, oh-oh, yeah
# Shine bright like a diamond (whoa)
# Shine bright like a diamond (whoa)
# Shine bright like a diamond
# Shine bright like a diamond
