class_name TasTCPMessage
extends Node

const NEWLINE_DELIMETER_BYTE = 10

enum Kind {
	## The message is a signal that the session is finished and the listener should exit
	FINISH,
	## The message contains a batch that the listener should simulate
	BATCH_REQUEST,
	## The message contains the results from a batch that was simulated
	BATCH_RESULTS
}

## What kind of message this is.
var kind: Kind

## If kind is BATCH_REQUEST, this holds the tases to run
var tas_batch: Array[LevelTas]

## If kind is BATCH_REQUEST, this holds the simulation options
var tas_sim_options: TasSimulationOptions

## If kind is BATCH_RESULTS, this holds the results from the simulations
var results_batch: Array[TasResult]

func to_primitives() -> Dictionary:
	var tas_batch_primitives: Array[Dictionary] = []
	for tas in tas_batch:
		tas_batch_primitives.append(tas.to_primitives())
	var results_batch_primitives: Array[Dictionary] = []
	for result in results_batch:
		results_batch_primitives.append(result.to_primitives())
	return {
		"kind": kind,
		"tas_batch": tas_batch_primitives,
		"tas_sim_options": tas_sim_options.to_primitives() if tas_sim_options != null else null,
		"results_batch": results_batch_primitives
	}

## Returns this message as JSON (with a \n suffix)
func to_json() -> String:
	return JSON.stringify(to_primitives()) + "\n"

static func from_dict(dict: Dictionary) -> TasTCPMessage:
	var raw_kind = dict.get("kind")
	if raw_kind == null or (raw_kind is not float and raw_kind is not int) or int(raw_kind) < 0 or int(raw_kind) > Kind.size():
		print("TasTCPMessage JSON did not have valid kind")
		return null
	
	var new_msg = TasTCPMessage.new()
	new_msg.kind = raw_kind
	
	if new_msg.kind == Kind.BATCH_REQUEST:
		var raw_batch = dict.get("tas_batch")
		if raw_batch == null or raw_batch is not Array:
			print("BATCH_REQUEST TasTCPMessage JSON did not have a valid tas_batch")
			return null
		
		var final_batch: Array[LevelTas] = []
		for elem in raw_batch:
			if elem is not Dictionary:
				print("BATCH_REQUEST TasTCPMessage JSON tas_batch had a non-object")
				return null
			final_batch.append(LevelTas.from_dict(elem))
		new_msg.tas_batch = final_batch
		
		var raw_sim_options = dict.get("tas_sim_options")
		if raw_sim_options == null or raw_sim_options is not Dictionary:
			print("BATCH_REQUEST TasTCPMessage JSON did not have a valid tas_sim_options")
			return null
		var final_sim_options = TasSimulationOptions.from_dict(raw_sim_options)
		new_msg.tas_sim_options = final_sim_options
		
	elif new_msg.kind == Kind.BATCH_RESULTS:
		var raw_batch = dict.get("results_batch")
		if raw_batch == null or raw_batch is not Array:
			print("BATCH_RESULTS TasTCPMessage JSON did not have a valid results_batch")
			return null
		
		var final_batch: Array[TasResult] = []
		for elem in raw_batch:
			if elem is not Dictionary:
				print("BATCH_RESULTS TasTCPMessage JSON results_batch had a non-object")
				return null
			final_batch.append(TasResult.from_dict(elem))
		new_msg.results_batch = final_batch
	
	return new_msg

static func from_json(json: String) -> TasTCPMessage:
	var parsed = JSON.parse_string(json)
	if parsed is not Dictionary:
		print("TasTCPMessage JSON was not an object.")
		return null
	
	return from_dict(parsed)


static func finish() -> TasTCPMessage:
	var new_msg = TasTCPMessage.new()
	new_msg.kind = Kind.FINISH
	return new_msg

static func batch_request(batch: Array[LevelTas], sim_options: TasSimulationOptions):
	var new_msg = TasTCPMessage.new()
	new_msg.kind = Kind.BATCH_REQUEST
	new_msg.tas_batch = batch
	new_msg.tas_sim_options = sim_options
	return new_msg

static func batch_results(results: Array[TasResult]):
	var new_msg = TasTCPMessage.new()
	new_msg.kind = Kind.BATCH_RESULTS
	new_msg.results_batch = results
	return new_msg
