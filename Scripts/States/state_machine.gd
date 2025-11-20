class_name StateMachine extends Node

@export var starting_state: State
@onready var timer: Timer = $Timer

var current_state: State
var states: Dictionary = {}

func _ready() -> void: 
	var parent = get_parent()
	for child in get_children():
		if child is State:
			states[child.name.to_lower()] = child
			child.character = parent
			child.player = parent.player
			child.state_machine = self
			
func change_state(state_name: String, _reason: String = "") -> void:
	#var character_name = get_parent().get_type_string()
	#if current_state:
		#print("%s: Change Request from: %s to %s. Reason: %s" % [character_name, current_state.name, state_name.capitalize(), _reason])
	if state_name.to_lower() in states.keys():
		var next_state: State = states[state_name] 
		if current_state: 
			current_state.Exit()
			# Prevent carryover timers
			timer.stop()
			
		current_state = next_state
		current_state.Enter()
			
		#print("Changed to State: " + current_state.name)
	else:
		print("Unknown State: ", state_name)

func start_timer(timeout: float, repeat: bool = false) -> void:
	timer.one_shot = !repeat
	timer.start(timeout)

func _on_timer_timeout() -> void:
	if current_state:
		current_state.Timeout()
