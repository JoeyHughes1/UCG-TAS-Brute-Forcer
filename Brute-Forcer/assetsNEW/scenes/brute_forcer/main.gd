class_name Main
extends Node

var _tas_simulator: TasSimulationCoordinator = null

## Whether or not, when comparing wins, to prefer higher score over lower time.
static var wins_prefer_score := true

## The rng seed to use for chuckle coaster (so we don't have to wait a billion frames)
## If this is 0 then sets rng same as vanilla does
static var chuckle_coaster_rng_seed: float = 111862

## Function that will be applied if TasSimulationOptions.apply_ignore_wait_and_lose_if
## is true. See that file for more info.
static func ignore_wait_and_lose_if(level: Level, player: Player):
	return abs(player.global_position.y - (-88)) > 50

## Function that will be applied if TasSimulationOptions.apply_is_instant_lose
## is true. See that file for more info.
static func is_instant_lose(strokes: int, level: Level, player: Player):
	return player.global_position.y < 10

## The coordinator process' main entrypoint. At this point everything is loaded and ready to go.
func main() -> void:
	var sim_options := TasSimulationOptions.new()
	#sim_options.wait_after_last_shot_frames = -1
	#sim_options.result_is_best_within_wait = true
	#sim_options.apply_ignore_wait_and_lose_if = true
	#sim_options.apply_is_instant_lose = true
	
	var level_tas := LevelTas.new()
	level_tas.level_id = "4-18"
	#level_tas.shots.append(Shot.new(0, 0, 0))
	#level_tas.shots.append(Shot.new(0, 0, 0))
	#level_tas.shots.append(Shot.new(0, 0, 0))
	#level_tas.shots.append(Shot.new(0, 0, 0))
	
	# 
	
	## === Search within an angle/power/delay range for the best shot
	var params_list: Array[SearchParameters] = [
		SearchParameters.new().set_angle_around(-90, 5, 1000),
	]
	
	var algo_options = AlgorithmOptions.new()
	algo_options.maxima(6).honing_rounds(-1).default_honing_radii(0, 2).honing_gran(11, 11, true).float_honing(15, 1)
	
	
	print("\nSearching for level: ", level_tas.level_id)
	print("Basis tas initially has ** ", level_tas.shots.size(), " ** shots.")
	var results := await search_for_best(level_tas, params_list, sim_options, algo_options)
	if results.is_empty():
		print("uh oh.")
		return
	
	
	
	## === Search around a specific shot for a better result
	##var shot_to_improve := results[0].level_tas.shots[-1]
	#var shot_to_improve := Shot.new(164.2227630615234375, 60.383289337158203125, 0)
	##shot_to_improve = await around_until_better(level_tas, shot_to_improve, sim_options, 30, 1) # To resume previous
	#while shot_to_improve != null:
		#print("\n\n============================================================\n          SEARCHING AROUND SHOT FOR BETTER\n============================================================\n")
		#shot_to_improve = await around_until_better(level_tas, shot_to_improve, sim_options, 1, 1)
	
	
	## === Just do a bunch of random ones and get the best
	#var rand_params_list: Array[SearchParameters] = [
		#SearchParameters.new().set_angle(-180, 180).set_delay(0, 180).set_power(150, 175),
	#]
	#await get_top_random_results(level_tas, rand_params_list, sim_options, 2000)
	
	
	## === Search for the right chuckle coaster seed
	#find_chuckle_coaster_seed()
	
	
	## === Just play the same level tas a bunch of times (for debugging)
	#var batch: Array[LevelTas] = []
	#for i in range(500):
		#batch.append(LevelTas.clone(level_tas))
	#await _tas_simulator.simulate_batch(batch, sim_options)
	
	
	
	print("\n\n** FINISHED SUCCESSFULLY!! **\n\n")

## Runs a search algorithm to find the best level tas of those built from the basis tas and the array of search parameters.
## Each search parameter object describes the search for one shot, in order. So the first item is the next shot after those in the basis tas.
## Returns an array of the best results, the "best" one being the first term, then worse from there.
## Each of the top options._maxima tases from the initial search will each be honed individually, and each of the best from those will be returned.
## This way several different local maxima will likely be returned, rather than all from just one.
func search_for_best(basis_tas: LevelTas, search_params_list: Array[SearchParameters], sim_options: TasSimulationOptions, options: AlgorithmOptions) -> Array[TasResult]:
	# Print the initial steps
	print("Searching for the next best shot.\n")
	for params in search_params_list:
		params.print_steps()
	
	# Generate the initial tases
	var tases := TasGeneration.generate_tases_from_params(basis_tas, search_params_list)
	
	# Run the initial simulations
	var start_time = Time.get_ticks_msec()
	var initial_results := await _tas_simulator.simulate_batch(tases, sim_options)
	var time = Time.get_ticks_msec() - start_time
	print("Initial batch time: ", time)
	print("Avg time per tas: ", time / float(tases.size()))
	
	# Sort them
	sort_results(initial_results)
	
	# Hone in on each of the best few groups
	var results_to_hone: Array[TasResult] = initial_results.slice(0, options._maxima)
	print_first_few("Top tases from initial search are:", results_to_hone, results_to_hone.size())
	
	# Hone the result from each group
	var honing_radii_list := HoningRadii.list_from_search_param_list(search_params_list, options._default_angle_radius, options._default_power_radius)
	var hone_finished: Array[bool] = []
	hone_finished.resize(results_to_hone.size())
	hone_finished.fill(false)
	var round_num := 0
	while options._honing_rounds < 0 or round_num < options._honing_rounds:
		round_num += 1
		print_rich("[color=#ffabc7]==============================\n          HONING ROUND ", round_num, "/" + str(options._honing_rounds) if options._honing_rounds > 0 else "", "\n==============================[/color]")
		
		var next_to_hone: Array[TasResult] = []
		var next_honing_radii_list: Array[HoningRadii] = []
		
		for idx in range(results_to_hone.size()):
			
			var last_result = results_to_hone[idx]
			if hone_finished[idx]:
				next_to_hone.append(last_result)
				print("\n===============\nHone #", idx + 1, "/", results_to_hone.size(), " - Already finished.")
				continue
			print("\n===============\nHone #", idx + 1, "/", results_to_hone.size(), " - Finding best tases around: ", last_result, "\n", last_result.level_tas, "\n")
			
			var shots_to_hone = last_result.level_tas.shots.slice(-1 * honing_radii_list.size())
			
			var around_search_params_list := SearchParameters.around_shots(
				shots_to_hone,
				honing_radii_list,
				options._honing_angle_granularity,
				options._honing_power_granularity,
				options._honing_force_no_delay
			)
			if next_honing_radii_list.is_empty(): # Radii are the same each group, we only need to mark it once
				next_honing_radii_list = HoningRadii.list_from_search_param_list(around_search_params_list)
				# Print the steps too, I guess
				for params in around_search_params_list:
					params.print_steps()
			
			# Try to search using honing radii and search parameters
			var specific_tases := TasGeneration.generate_tases_from_params(basis_tas, around_search_params_list)
			# If that has run out of accuracy, then move on to float honing: stepping around the vx and vy values bit-by-bit
			# within a certain radius and seeing if we find a better one. If we do, that becomes the next one to hone.
			# And we continue this until we see there are no shots within the float hone radius that are better. So we are at a maxima.
			var float_hone := specific_tases.size() == 1 or (specific_tases.size() <= pow(3, around_search_params_list.size())  and not options._honing_force_no_delay)
			if float_hone:
				print("*** Float honing...")
				specific_tases = TasGeneration.generate_tases_around(basis_tas, shots_to_hone, options._float_honing_rad, options._float_honing_step)
			
			var specific_results := await _tas_simulator.simulate_batch(specific_tases, sim_options)
			sort_results(specific_results)
			var found_better = is_better_result(specific_results[0], last_result)
			
			if found_better:
				print_first_few("Found better:", specific_results, 1)
				next_to_hone.append(specific_results[0])
			else:
				next_to_hone.append(last_result)
				print("Did not find any better tases.")
				if float_hone:
					print_rich("[color=green]Group finished![/color]")
					hone_finished[idx] = true
		
		# Contiune honing until all shots are bona fide local maxima
		var all_are_finished = hone_finished.all(func(is_finished): return is_finished)
		if all_are_finished:
			break
		
		honing_radii_list = next_honing_radii_list
		results_to_hone = next_to_hone
	
	sort_results(results_to_hone)
	print_first_few("Honed results from each group:", results_to_hone, options._maxima)
	return results_to_hone.slice(0, options._maxima)

## Tests all the tases that are the basis tas plus a new last shot that is around the given shot.
## A higher step means skipping more possible float values. Step 1 skips no values, is perfect granularity.
## Stops once it finds a tas that is better (according to the is_better_result)
func around_until_better(basis_tas: LevelTas, shot: Shot, sim_options: TasSimulationOptions, starting_rad: int, step: int) -> Shot:
	print("Getting result of base level tas...")
	var original_tas = LevelTas.clone(basis_tas)
	original_tas.shots.append(shot)
	var original_result = await TasPlayer.current.simulate_tas_in_process(original_tas, sim_options)
	print("Result to beat: ", original_result.verbose())
	
	var results: Array[TasResult] = []
	var current_rad := starting_rad
	
	while true:
		print("\n==================== Radius %d ====================" % current_rad)
		var batch := TasGeneration.generate_tases_with_next_shots(basis_tas, TasGeneration.shots_around_of_rad(shot, current_rad, step))
		results = await _tas_simulator.simulate_batch(batch, sim_options)
		if results.size() == 0:
			print("Something went wrong. Aborting search.")
			return null
		sort_results(results)
		
		var found_better = is_better_result(results[0], original_result)
		if found_better:
			print_rich("[color=#72fc8f]Found better result!![/color]: ", results[0].verbose())
			return results[0].level_tas.shots[-1]
		
		current_rad += 1
		print("No better tas found. Increasing radius...")
		if current_rad % 50 == 0:
			print_rich("[color=#778899]Reminder, original tas was: ", original_result.verbose(), "[/color]")
	return null

## Prints and returns the top few results from simulating random tases in the
## given search parameters.
func get_top_random_results(basis_tas: LevelTas, search_params_list: Array[SearchParameters], sim_options: TasSimulationOptions, tas_count: int, results_to_keep: int = 5) -> Array[TasResult]:
	var results: Array[TasResult] = []
	var num_batches := 1 if tas_count <= 1000 else ceili(tas_count / 1000.0)
	print("\n\n=== Going to simulate %d random tases over %d batches === " % [tas_count, num_batches])
	
	for i in range(num_batches):
		print("==================== Batch %d / %d ====================" % [i+1, num_batches])
		var batch_size = 1000 if i < num_batches - 1 else (tas_count - 1000 * (num_batches - 1))
		var batch := TasGeneration.generate_random_tases_in_params(basis_tas, search_params_list, batch_size)
		var next_results := await _tas_simulator.simulate_batch(batch, sim_options)
		if next_results.size() == 0:
			print("Something went wrong. Aborting random search.")
			return []
		results.append_array(next_results)
		sort_results(results)
		if i < num_batches - 1:
			print_first_few("Top %d from random search so far:" % results_to_keep, results, results_to_keep)
		results = results.slice(0, results_to_keep)
	
	print_first_few("Top %d overall:" % results_to_keep, results, results_to_keep)
	return results


static func print_first_few(label: String, results: Array[TasResult], num_to_print: int):
	print()
	print_rich("[color=#72fc8f]%s[/color]" % label)
	for i in range(mini(num_to_print - 1, results.size() - 1), -1, -1):
		print(i + 1, "th result: ", results[i].verbose(), "\n")

static func sort_results(arr: Array[TasResult]) -> void:
	arr.sort_custom(is_better_result)

## Is true only if the first tas is better than the right tas. If they tie, returns false.
static func is_better_result(left: TasResult, right: TasResult):
	# Return value answers: "Is left better?"
	
	# This whole thing assumes same number of strokes.
	
	# If one won and the other didn't the one that won is always better,
	# since we are going for minimum strokes
	if left.is_won() != right.is_won():
		return left.is_won()
	
	# If they both didn't win, the one with the higher evaluation score wins
	if not left.is_won():
		# If they got the same eval score approx, choose higher level bonus
		if is_equal_approx(left.eval_score, right.eval_score):
			# If they got the same level bonus, choose faster time
			if left.score == right.score:
				# If they got the same time, do the one with the PRECISE higher score
				if left.time == right.time:
					return left.eval_score > right.eval_score
				return left.time < right.time
			return left.score > right.score
		return left.eval_score > right.eval_score
	
	# If they both won...
	if wins_prefer_score:
		# Prefer highest score
		if left.score != right.score:
			return left.score > right.score
		# If score is a tie, prefer lowest time
		if left.time == right.time:
			# If time is a tie, do something custom for the level maybe.
			return false
			#return left.level_tas.shots[0].power() < right.level_tas.shots[0].power() # for 2-12
		return left.time < right.time
	else:
		# Prefer lower time
		if left.time != right.time:
			return left.time < right.time
		# If time is a tie, prefer higher score
		if left.score == right.score:
			# If score is a tie, do something custom for the level maybe.
			return false
		return left.score > right.score

static func find_chuckle_coaster_seed() -> void:
	var rng = RandomNumberGenerator.new()
	var seed: int = 10 # lowest possible is 11
	while true:
		seed += 1
		rng = RandomNumberGenerator.new()
		rng.seed = hash(seed)
		var first_wave_is_good := true
		for i in range(4):
			var slot := next(rng)
			if slot > 1:
				first_wave_is_good = false
				break
		
		if not first_wave_is_good:
			continue
		
		print("Seed: %d passes first random wave." % seed)
		#break
		
		var second_wave_is_good := true
		for i in range(8):
			var coin_slot := next(rng)
			var bad_slot := next(rng)
			if coin_slot > 1 or bad_slot == 0:
				second_wave_is_good = false
				break
		if not second_wave_is_good:
			continue
		
		print("Found a good seed!: ", seed)
		break

static func next(rng: RandomNumberGenerator) -> int:
	return rng.randi_range(0, 3)
