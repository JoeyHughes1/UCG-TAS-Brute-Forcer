class_name TasGeneration
extends Node

## Generates a list of all shots around the given shot that are rad away
## in either dimension (float-step-wise). Doesn't touch delay.
## If step is 1, then will not skip any floating point values.
## Rad should be at least 0. Step is how many steps each rad is worth, so the
## final amount of shots is 8 * rad, regardless of step (Unless shots
## are too low- or too high-powered, in which case they won't be included and the total is less).
static func shots_around_of_rad(shot: Shot, rad: int, step: int) -> Array[Shot]:
	var final_list: Array[Shot] = []
	if rad < 0:
		return final_list
	
	if rad == 0:
		final_list.append(shot)
		return final_list
	var delay := shot.delay
	var base_vx := shot.vx
	var base_vy := shot.vy
	
	# Top and bottom edges (includes all 4 corners)
	for dx in range(-rad, rad + 1):
		var new_vx := FloatUtils.move_float(base_vx, dx * step)
		_add_shot_if_valid(final_list, new_vx, FloatUtils.move_float(base_vy, -rad * step), delay)
		_add_shot_if_valid(final_list, new_vx, FloatUtils.move_float(base_vy, rad * step), delay)
	
	# Left and right edges (excludes corners already visited above)
	for dy in range(-rad + 1, rad):
		var new_vy := FloatUtils.move_float(base_vy, dy * step)
		_add_shot_if_valid(final_list, FloatUtils.move_float(base_vx, -rad * step), new_vy, delay)
		_add_shot_if_valid(final_list, FloatUtils.move_float(base_vx, rad * step), new_vy, delay)
	
	return final_list


## Returns all the shots around (but not including) the given shot up to the given
## rad in either dimension (float-step-wise). Doesn't touch delay.
## Rad should be at least 1. Step is how many steps each rad is worth, so the
## final amount of shots is (2 * rad + 1)^2 - 1, regardless of step (Unless shots
## are too low- or too high-powered, in which case they won't be included and the total is less).
static func all_shots_around(shot: Shot, rad: int, step: int) -> Array[Shot]:
	var final_list: Array[Shot] = []
	if rad <= 0:
		return final_list
	
	var delay := shot.delay
	var base_vx := shot.vx
	var base_vy := shot.vy
	
	for dx in range(-rad, rad + 1):
		var x_step = dx * step
		for dy in range(-rad, rad + 1):
			if dx == 0 and dy == 0:
				continue
			var y_step = dy * step
			var new_vx = FloatUtils.move_float(base_vx, x_step)
			var new_vy = FloatUtils.move_float(base_vy, y_step)
			_add_shot_if_valid(final_list, new_vx, new_vy, delay)
	return final_list

static func _add_shot_if_valid(out: Array[Shot], vx: float, vy: float, delay: int) -> void:
	var candidate := Shot.new(vx, vy, delay)
	if candidate.is_valid():
		out.append(candidate)

## Generates tases with all the combos of shots that are around each of the given
## shots, within the float-step radius and step.
static func generate_tases_around(basis_tas: LevelTas, shots: Array[Shot], rad: int, step: int) -> Array[LevelTas]:
	# Pre-generate all the shots. Isn't a problem for many level tases to refer to the same shot.
	var shots_list_list: Array = [] # Array of Array[Shot]
	for shot in shots:
		shots_list_list.append(all_shots_around(shot, rad, step))
	
	return generate_all_tas_combinations(basis_tas, shots_list_list)

## Generates a list of the requested size of random level tases within the given
## search parameters.
static func generate_random_tases_in_params(basis_tas: LevelTas, search_params_list: Array[SearchParameters], count: int) -> Array[LevelTas]:
	var tases: Array[LevelTas] = []
	tases.resize(count)
	for i in range(count):
		var new_tas = LevelTas.clone(basis_tas)
		for params in search_params_list:
			new_tas.shots.append(generate_random_shot_in_params(params))
		tases[i] = new_tas
	return tases

## Generates a random shot within the given search parameters.
static func generate_random_shot_in_params(search_params: SearchParameters) -> Shot:
	var random_power := randf_range(search_params.power_min, search_params.power_max)
	var random_delay := randi_range(search_params.delay_min, search_params.delay_max)
	var random_angle := 0.0

	if search_params.has_excluded_angles():
		var lower_range := maxf(0.0, search_params.exclude_angle_min - search_params.angle_min)
		var higher_range := maxf(0.0, search_params.angle_max - search_params.exclude_angle_max)
		var total_range := lower_range + higher_range

		if total_range > 0.0:
			var barrier_val := lower_range / total_range
			var rand_float := randf()
			if rand_float <= barrier_val:
				random_angle = search_params.angle_min + rand_float * total_range
			else:
				random_angle = search_params.exclude_angle_max + (rand_float * total_range - lower_range)
		else:
			random_angle = search_params.angle_min
	else:
		random_angle = randf_range(search_params.angle_min, search_params.angle_max)

	return Shot.from_polar(random_angle, random_power, random_delay)

## Generates evenly spaced tases for all the search params. The list is the search params for each shot.
## First element being for the first shot after the shots defined in the basis_tas, then
## the next for the shot after that, etc. This generates all the level tases for all the combinations
## of shots that can be made under all those search params. For each possible first shot, there is a tas
## with that shot and each possible next shot. And for each of those, there's a tas with that and each possible next one, etc.
## The number of tases blows up incredibly quickly with more shots, so be careful.
static func generate_tases_from_params(basis_tas: LevelTas, search_params_list: Array[SearchParameters]) -> Array[LevelTas]:
	# Pre-generate all the shots. Isn't a problem for many level tases to refer to the same shot.
	var shots_list_list: Array = [] # Array of Array[Shot]
	for params in search_params_list:
		shots_list_list.append(generate_shots_from_params(params))
	
	return generate_all_tas_combinations(basis_tas, shots_list_list)

## Generates all tases where the next shots are a combination of the shots in the
## shots list list. The shots list list must be an Array of Array[Shot]. Each element
## Is the possible shots for that next shot index.
static func generate_all_tas_combinations(basis_tas: LevelTas, shots_list_list: Array) -> Array[LevelTas]:
	var final_list: Array[LevelTas] = []
	for shots_list in shots_list_list:
		if final_list.is_empty():
			final_list.append_array(generate_tases_with_next_shots(basis_tas, shots_list))
		else:
			var new_tases: Array[LevelTas] = []
			for tas in final_list:
				new_tases.append_array(generate_tases_with_next_shots(tas, shots_list))
			final_list = new_tases
	return final_list

## Creates a list of new LevelTas objects where each is the basis_tas with the next shot
## being a shot from the array.
static func generate_tases_with_next_shots(basis_tas: LevelTas, shots: Array[Shot]) -> Array[LevelTas]:
	var tases: Array[LevelTas] = []
	tases.resize(shots.size())
	var idx = 0
	for shot in shots:
		var new_tas = LevelTas.clone(basis_tas)
		new_tas.shots.append(shot)
		tases[idx] = new_tas
		idx += 1
	
	return tases

## Generates shots described by the search parameters, evenly spaced.
static func generate_shots_from_params(search_params: SearchParameters) -> Array[Shot]:
	var angles: Array[float] = []
	if not search_params.has_excluded_angles():
		angles = _generate_float_range(
			search_params.angle_min,
			search_params.angle_max,
			search_params.angle_step
		)
	else:
		angles.append_array(_generate_float_range(
			search_params.angle_min,
			search_params.exclude_angle_min,
			search_params.angle_step
		))
		angles.append_array(_generate_float_range(
			search_params.exclude_angle_max,
			search_params.angle_max,
			search_params.angle_step
		))
	var powers := _generate_float_range(
		search_params.power_min,
		search_params.power_max,
		search_params.power_step
	)
	var delays := _generate_int_range(
		search_params.delay_min,
		search_params.delay_max,
		search_params.delay_step
	)
	
	var shots: Array[Shot] = []
	
	var total_combinations := angles.size() * powers.size() * delays.size()
	shots.resize(total_combinations)
	
	var idx := 0
	for delay in delays:
		if delay < 0:
			continue
		for power in powers:
			if power > Player.MAX_DRAG + 0.001 or power < Player.DRAG_CANCEL:
				continue
			for angle in angles:
				var new_shot = Shot.from_polar(angle, power, delay)
				shots[idx] = new_shot
				idx += 1
	shots.resize(idx)
	
	return shots

## Generates a list of float vals from min to max (inclusive).
## If min == max or step == 0, returns an array with just [min].
static func _generate_float_range(min_val: float, max_val: float, step: float) -> Array[float]:
	var result: Array[float] = []
	if _is_equal(min_val, max_val) or _is_zero(step) or _is_equal(min_val, min_val + step):
		result.append(min_val)
		return result
	
	var size := floori(((max_val - min_val) / step) + 0.00001) + 1
	result.resize(size)
	for i in range(size):
		result[i] = min_val + (i * step)
	return result


## Generates a list of integer vals from min to max (inclusive) with a given step.
## If min == max or step == 0, returns an array with just [min].
static func _generate_int_range(min_val: int, max_val: int, step: int) -> Array[int]:
	var result: Array[int] = []
	if min_val == max_val or step == 0:
		result.append(min_val)
		return result
	
	@warning_ignore("integer_division")
	var size := ((max_val - min_val) / step) + 1
	result.resize(size)
	for i in range(size):
		result[i] = min_val + (i * step)
	return result

#const TOLERANCE = 0.00000001

static func _is_equal(a: float, b: float) -> bool:
	return a == b
	#return is_equal_approx(a, b)
	#return abs(a - b) < TOLERANCE

static func _is_zero(a: float) -> bool:
	return a == 0
	#return is_zero_approx(a)
	#return abs(a) < TOLERANCE
