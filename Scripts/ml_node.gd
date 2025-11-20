extends Node
@onready var main: Node2D = $".."
@onready var player: Player = $"../Player"
@onready var client_id = randi() % 10000
@onready var action_label: Label = $"Action Label"

@export var websocket_uri = "ws://localhost:8001"
@export var enabled = false

var socket = WebSocketPeer.new()
var game_active = false
var data_buffer = null

func _ready() -> void:
	SignalBus.start_game.connect(_game_started)
	SignalBus.player_died.connect(_game_paused)
	SignalBus.game_lost.connect(_send_game_over)
	
	if enabled:
		action_label.show()
		var err = socket.connect_to_url(websocket_uri)
		
		if err != OK:
			print("Unable to connect")
			_stop_computing()
		else:
			# Wait for the socket to connect.
			await get_tree().create_timer(2).timeout

			# Send data.
			var state_init = main.get_init_state()
			_send_data(state_init)
	else:
		action_label.hide()
		print("ML Node is Disabled")
		_stop_computing()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(_delta: float) -> void:
	if game_active and data_buffer:
		_send_data(data_buffer)
		data_buffer = null
	
	socket.poll()
	
	var state = socket.get_ready_state()
	
	if state == WebSocketPeer.STATE_OPEN:
		while socket.get_available_packet_count():
			var server_data = socket.get_packet().get_string_from_utf8()
			#print("Got data from server: ", server_data)
			var parsed_data = JSON.parse_string(server_data)
			if parsed_data:
				_handle_server_response(parsed_data)
				await main.update_state()
				data_buffer = main.get_state()
			
	elif state == WebSocketPeer.STATE_CLOSED:
		var code = socket.get_close_code()
		print("WebSocket closed with code: " + str(code))
		_stop_computing()
		
func _send_data(data: Dictionary):
	data["client_id"] = client_id
	socket.send_text(JSON.stringify(data))

func _handle_server_response(parsed_data: Dictionary):
	if "action" in parsed_data.keys():
		var move_direction = parsed_data["action"]
		#print("Attempting to move ", move_direction)
		# Gets the string of the action
		var action_string = player.move_direction(move_direction)
		
		# Update Label with Action and Confidence Value
		_update_action_label(action_string, parsed_data["confidence"])
		
		# If close games signal is sent -> close games
		if main.game_over_exit == false and "close_signal" in parsed_data.keys() and parsed_data["close_signal"] == true:
			main.game_over_exit = true
			print("Game Set to close on Game Over")
		
	else:
		print("Unknown Server Response: ", parsed_data)

func _update_action_label(action: String, confidence: String) -> void:
	var action_string = "Action: %s\nConfidence: %s" % [action, confidence]
	action_label.set_text(action_string)

func _send_game_over() -> void:
	game_active = false
	var data = main.get_state()
	data["data_type"] = "GameOver"
	data["score"] = main.score
	_send_data(data)
	print("Sent Game Over")

func _stop_computing() -> void:
		set_process(false)
		set_physics_process(false)
		print("ML Node Processing stopped")

func _game_started() -> void:
	game_active = true
	
func _game_paused() -> void:
	game_active = false
