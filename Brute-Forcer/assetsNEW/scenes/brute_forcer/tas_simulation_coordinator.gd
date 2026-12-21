class_name TasSimulationCoordinator
extends Node

var _worker_pids: Array[int] = []
var _worker_connections: Array[StreamPeerTCP] = []
var _server: TCPServer = null


signal _all_workers_connected(success: bool)
signal _all_batch_results_received()

## How many more full batch responses from the workers we are waiting for.
var _responses_left := 0
var _total_batch_results: Array[TasResult] = []
var _receive_buffers: Dictionary[StreamPeerTCP, PackedByteArray] = {}
var _initialized = false

# Cache
## A cache of tas results. Keys are level tas key strings, values
## are tas result key strings
var _result_cache: Dictionary[String, String] = {}

## Simulates a batch of tases with the given sim options and returns all the results.
## Results are in no particular order, and may not match the original batch.
## Results contain a reference to the tas that they are for, so use that.
func simulate_batch(batch: Array[LevelTas], sim_options: TasSimulationOptions) -> Array[TasResult]:
	if not _initialized:
		print("Tried to simulate a batch before preparing the tas simulation coordinator.")
		return []
	
	# Find what tases are cached, grab those results and remove them from the batch
	var total_results: Array[TasResult] = []
	var batch_to_simulate: Array[LevelTas] = []
	for tas in batch:
		var cached_result_string = _result_cache.get(tas.as_key_string())
		if cached_result_string == null:
			batch_to_simulate.append(tas)
		else:
			total_results.append(TasResult.from_key_string(cached_result_string))
	var num_cached_results = total_results.size()
	var cached_phrase = "" if num_cached_results == 0 else " [color=#778899](%d cached)[/color]" % num_cached_results
	
	# Simulate the rest
	if batch_to_simulate.size() > 0:
		if BFSettings.SIMULATE_IN_PROCESS:
			return await TasPlayer.current.simulate_batch_in_process(batch_to_simulate, sim_options)
		
		# Check worker statuses
		for worker in _worker_connections:
			worker.poll()
			if worker.get_status() != StreamPeerTCP.STATUS_CONNECTED:
				print("We lost a worker.")
				_worker_connections.erase(worker)
		
		var num_workers = _worker_connections.size()
		if num_workers == 0:
			print("ERROR: No workers to simulate batch. Something has gone horribly wrong.")
			return []
		
		if batch_to_simulate.size() < num_workers:
			print_rich("Batch of %d tases" % batch_to_simulate.size(), cached_phrase, " is so small it will be run in-process.")
			return await TasPlayer.current.simulate_batch_in_process(batch_to_simulate, sim_options)
		
		_total_batch_results.clear()
		var tases_per_batch = batch_to_simulate.size()/num_workers
		_responses_left = num_workers
		
		# Send batches to workers
		var next_start = 0
		for idx in range(num_workers):
			var worker_batch = null
			if idx < num_workers - 1:
				worker_batch = batch_to_simulate.slice(next_start, next_start + tases_per_batch)
				next_start += tases_per_batch
			else:
				worker_batch = batch_to_simulate.slice(next_start)
			
			var message_to_send = TasTCPMessage.batch_request(worker_batch, sim_options).to_json()
			var worker = _worker_connections[idx]
			worker.put_data(message_to_send.to_utf8_buffer())
		
		print_rich("Simulation of %d tases has started" % batch_to_simulate.size(), cached_phrase, "..." )
		await _all_batch_results_received
		if _total_batch_results.size() == 0:
			print("Batch results received from all workers is empty. Something has gone wrong.")
		
		print("Simulation batch finished!")
		# Add simulated results to total results list
		total_results.append_array(_total_batch_results)
		
		# Add newly found results to the cache
		for result in _total_batch_results:
			_result_cache.set(result.level_tas.as_key_string(), result.as_key_string())
	else:
		print("All %d results cached. Skipping simulation." % total_results.size())
	
	return total_results

## Prepares this simulation coordinator for use.
func prepare() -> bool:
	if _initialized:
		print("Tried to initialize the simulation coordinator twice.")
		return false
	
	if BFSettings.SIMULATE_IN_PROCESS:
		print("** Simulating in-process. Workers will not be created.")
		_initialized = true
		return true
	
	# Start TCP Server
	_server = TCPServer.new()
	var err := _server.listen(BFSettings.SERVER_PORT, "127.0.0.1")
	if err != OK:
		print("Failed to start TCP server: ", err)
		cleanup()
		return false
	_worker_connections.clear()
	
	# Start child processes
	var exe_path := OS.get_executable_path()
	var project_path := ProjectSettings.globalize_path("res://")
	var args := [
		"--headless",
		"--path", project_path,
		"--quiet",
		"--",
		"--listen", str(BFSettings.SERVER_PORT)
	]
	_worker_pids.clear()
	_worker_pids.resize(BFSettings.WORKERS_TO_CREATE)
	for i in range(BFSettings.WORKERS_TO_CREATE):
		var pid =  OS.create_process("cmd.exe", [
			"/c",
			exe_path + " " + " ".join(args) + ">nul 2>&1"
		])
		if pid == -1:
			print("Creating a child process failed.")
			cleanup()
			return false
		
		print("Worker created with pid: ", pid)
		_worker_pids[i] = pid
	
	# Wait for them all to boot and load and connect
	var connection_timeout = get_tree().create_timer(45, true, false, true)
	var emit_fail = _all_workers_connected.emit.bind(false)
	connection_timeout.timeout.connect(emit_fail)
	
	_initialized = true
	
	var success = await _all_workers_connected
	if not success:
		print("Not all workers connected before the timeout.")
		return false
	
	connection_timeout.timeout.disconnect(emit_fail)
	print("All workers connected!")
	return true

func cleanup():
	_initialized = false
	if BFSettings.SIMULATE_IN_PROCESS:
		return
	
	for worker in _worker_connections:
		worker.poll()
		var status = worker.get_status()
		if status == StreamPeerTCP.STATUS_CONNECTED:
			var data = TasTCPMessage.finish().to_json()
			worker.put_data(data.to_utf8_buffer())

func _handle_message(message: TasTCPMessage) -> void:
	if message.kind == TasTCPMessage.Kind.BATCH_RESULTS:
		_total_batch_results.append_array(message.results_batch)
		mark_response_received()

## Handles receiving a single packet from a certain stream. Manages the buffers
## and calling _handle_message once we've received a full message
func _receive_packet(data: PackedByteArray, stream: StreamPeerTCP) -> void:
	var receive_buffer: PackedByteArray = _receive_buffers.get(stream, PackedByteArray())
	receive_buffer.append_array(data)
	_receive_buffers.set(stream, receive_buffer)
	
	var newline_index = receive_buffer.find(TasTCPMessage.NEWLINE_DELIMETER_BYTE)
	if newline_index != -1:
		var full_message_bytes = receive_buffer.slice(0, newline_index)
		_receive_buffers.set(stream, receive_buffer.slice(newline_index + 1))
		var full_message_string = full_message_bytes.get_string_from_utf8()
		#print("Received a message with data: ", full_message_string)
		var typed_message = TasTCPMessage.from_json(full_message_string)
		if typed_message != null:
			# Not awaited, as to not hold up _process
			_handle_message(typed_message)
		else:
			print("Error parsing from JSON into a message.")
			if _responses_left > 0:
				mark_response_received()
	

func _process(_delta: float) -> void:
	if not _initialized or BFSettings.SIMULATE_IN_PROCESS:
		return
	
	if _server.is_connection_available():
		var peer := _server.take_connection()
		_worker_connections.push_back(peer)
		print("Worker connected, now have %d workers." % _worker_connections.size())
		if _worker_connections.size() == BFSettings.NUM_WORKER_PROCESSES:
			_all_workers_connected.emit(true)
	
	if _responses_left > 0:
		for worker in _worker_connections:
			if _responses_left <= 0:
				return
			worker.poll()
			if worker.get_status() != StreamPeerTCP.STATUS_CONNECTED:
				print("We lost a worker. Will be missing some results.")
				mark_response_received()
				_worker_connections.erase(worker)
				_receive_buffers.erase(worker)
				continue
			var available_bytes = worker.get_available_bytes()
			if available_bytes <= 0:
				continue
			
			var data := worker.get_data(available_bytes)
			if data[0] != OK:
				print("Error in getting data: ", data[0])
				mark_response_received()
				continue
			
			_receive_packet(data[1], worker)

func mark_response_received() -> void:
	_responses_left -= 1
	if _responses_left <= 0:
		_all_batch_results_received.emit()
