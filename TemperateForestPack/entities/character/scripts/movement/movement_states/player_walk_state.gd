extends PlayerMovementState


@export var walk_speed: float = 2.0


func enter() -> void :
    super.enter()

    player.speed = walk_speed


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

    if Input.is_action_pressed("sprint"):
        state_machine.switch_to("Run")
        return
