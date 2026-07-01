class_name State extends Node


@onready var state_machine: StateMachine = self.get_parent()


func enter() -> void :
    pass


func exit() -> void :
    pass


func update(_delta: float) -> void :
    pass


func physics_update(_delta: float) -> void :
    pass


func handle_input(_event: InputEvent) -> void :
    pass
