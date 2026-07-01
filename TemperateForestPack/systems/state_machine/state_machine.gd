class_name StateMachine extends Node


@export var start_state: State

var states: Dictionary = {}
var current_state: State
var active: bool = false:
    set = set_active

signal state_entered(state_name: String)


func set_active(value: bool) -> void :
    active = value
    set_process_input(active)

    if not active:
        current_state = null


func get_current_state_name() -> String:
    if current_state:
        return str(current_state.name)
    return ""


func initialize() -> void :
    set_active(true)
    current_state = start_state
    current_state.enter()
    state_entered.emit(get_current_state_name())


func get_states() -> void :
    for child: State in get_children():
        if child is not State:
            push_warning("The Child, " + str(child.name) + " is not a State")
            continue

        states[child.name] = child


func _input(event: InputEvent) -> void :
    current_state.handle_input(event)


func _ready() -> void :
    get_states()
    initialize()


func _process(delta: float) -> void :
    current_state.update(delta)


func _physics_process(delta: float) -> void :
    current_state.physics_update(delta)


func switch_to(next_state_name: String) -> void :
    if not active:
        push_warning("State Machine is not active")
        return

    var next_state: State = states.get(next_state_name)

    if not next_state:
        push_warning("The State, " + str(next_state_name) + " does not exist")
        return

    current_state.exit()
    next_state.enter()

    current_state = next_state
    state_entered.emit(next_state_name)
