class_name BruteForcer
extends Node

static var current: BruteForcer = null
func _enter_tree() -> void:
	current = self
func _exit_tree() -> void:
	if current == self:
		current = null

# Services
@onready var tas_player: TasPlayer = $TasPlayer
@onready var main: Main = $Main


## Early initialization
func _init() -> void:
	# Setup engine settings
	Engine.time_scale = BFSettings.SPEED_MULTIPLIER
	Engine.physics_ticks_per_second = 60 * BFSettings.SPEED_MULTIPLIER
	Engine.max_physics_steps_per_frame = 250 * BFSettings.SPEED_MULTIPLIER
	Engine.max_fps = 60

## Entrypoint for the brute forcing. Called once the game is finished loading.
func entrypoint() -> void:
	# Optional, disable rendering. Only needed if not running from command line with --headless
	#RenderingServer.render_loop_enabled = false
	
	var master = Master.current;
	if master == null:
		print("Something went wrong. Couldn't find master.")
		exit()
		return
	master.leave_scene()
	
	
	
	var start_time = Time.get_ticks_msec()
	
	var args := OS.get_cmdline_user_args()
	if args.size() == 0:
		print("Running as coordinator.")
		
		# Setup
		main._tas_simulator = TasSimulationCoordinator.new()
		main.add_child(main._tas_simulator)
		var prepare_success = await main._tas_simulator.prepare()
		if not prepare_success:
			print("TasSimulationCoordinator preparation failed.")
			exit()
			return
		
		# Run
		#print("TEMP: Waiting...")
		#await get_tree().create_timer(15, true, false, true).timeout
		print("Starting main loop...")
		await main.main()
		
		# Cleanup
		main._tas_simulator.cleanup()
	elif args.size() == 2 and args[0] == "--listen" and args[1].is_valid_int():
		# Setup
		var port = args[1].to_int()
		if port < 1024 or port > 65535:
			print("Invalid port number. Must be 1024-65535 (inclusive).")
			exit()
			return
		print("Running as listener, listening on port %d" % port)
		var listener = TasSimulationListener.new()
		add_child(listener)
		
		# Run
		await listener.listen(port)
	else:
		print("Unrecognized command line user args.")
	
	var elapsed_time = Time.get_ticks_msec()
	print("Overall elapsed time: ", elapsed_time - start_time)
	exit()

func exit():
	get_tree().quit()
