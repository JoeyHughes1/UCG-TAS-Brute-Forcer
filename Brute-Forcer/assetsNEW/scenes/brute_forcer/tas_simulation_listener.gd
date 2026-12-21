class_name TasSimulationListener
extends Node

signal _finished()

var _connection: StreamPeerTCP = null

var _receive_buffer: PackedByteArray = []
var _initialized = false

func listen(server_port: int) -> void:
	# Set up connection
	_connection = StreamPeerTCP.new()
	
	var err := _connection.connect_to_host("127.0.0.1", server_port)
	if err != OK:
		print("Couldn't connect to master process.")
		return
	
	_initialized = true
	
	await _finished

func _handle_message(message: TasTCPMessage) -> void:
	if message.kind == TasTCPMessage.Kind.FINISH:
		print("Received a request to close. Exiting...")
		_finished.emit()
	elif message.kind == TasTCPMessage.Kind.BATCH_REQUEST:
		var results = await TasPlayer.current.simulate_batch_in_process(message.tas_batch, message.tas_sim_options)
		var message_to_send = TasTCPMessage.batch_results(results).to_json()
		_connection.put_data(message_to_send.to_utf8_buffer())
		return

func _receive_packet(data: PackedByteArray) -> void:
	_receive_buffer.append_array(data)
	
	var newline_index = _receive_buffer.find(TasTCPMessage.NEWLINE_DELIMETER_BYTE, _receive_buffer.size() - data.size())
	if newline_index != -1:
		var full_message_bytes = _receive_buffer.slice(0, newline_index)
		_receive_buffer = _receive_buffer.slice(newline_index + 1)
		var full_message = full_message_bytes.get_string_from_utf8()
		#print("Received a message with data: ", full_message)
		var typed_message = TasTCPMessage.from_json(full_message)
		if typed_message != null:
			# Not awaited, as to not hold up _process
			_handle_message(typed_message)

func _process(delta: float) -> void:
	if not _initialized:
		return
	
	_connection.poll()
	var connection_status := _connection.get_status()
	if connection_status == StreamPeerTCP.STATUS_ERROR or connection_status == StreamPeerTCP.STATUS_NONE:
		print("Lost connection to host, exiting.")
		_finished.emit()
		return
	
	if connection_status != StreamPeerTCP.STATUS_CONNECTED:
		return
	
	var available_bytes = _connection.get_available_bytes()
	if available_bytes <= 0:
		return
	
	var data := _connection.get_data(available_bytes)
	if data[0] != OK:
		print("Error in getting data: ", data[0])
		return
	
	_receive_packet(data[1])
