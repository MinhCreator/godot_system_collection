extends PlayerMovementState


@export var run_speed: float = 7.5


func enter() -> void :
    super.enter()

    player.speed = run_speed


func physics_update(delta: float) -> void :
    super.physics_update(delta)

    player.handle_movement(delta)

    if not player.is_on_floor():
        state_machine.switch_to("Fall")
        return

    if not player.input_dir:
        state_machine.switch_to("Idle")
        return

    if Input.is_action_just_pressed("jump"):
        state_machine.switch_to("Jump")
        return

    if not Input.is_action_pressed("sprint"):
        state_machine.switch_to("Walk")
        return
