extends PlayerMovementState


func physics_update(delta: float) -> void :
    super.physics_update(delta)

    player.apply_deceleration()

    if player.input_dir:
        if Input.is_action_pressed("sprint"):
            state_machine.switch_to("Run")
        else:
            state_machine.switch_to("Walk")

        return

    if Input.is_action_just_pressed("jump") and player.is_on_floor():
        state_machine.switch_to("Jump")
        return

    if not player.is_on_floor():
        state_machine.switch_to("Fall")
        return
