extends Node

@export var animation_tree: AnimationTree
@export var movement_state_machine: StateMachine

var movement_transition: StringName = "parameters/MovementTransition/transition_request"


func _ready() -> void :
    movement_state_machine.state_entered.connect(_on_movement_state_entered)


func _on_movement_state_entered(state_name: String) -> void :
    animation_tree.set(movement_transition, state_name)
