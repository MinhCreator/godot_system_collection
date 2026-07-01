extends PlayerMovementState


func physics_update(delta: float) -> void :
    super.physics_update(delta)

    if player.is_on_floor():
        if player.input_dir:
            state_machine.switch_to("Run")
            return

        state_machine.switch_to("Idle")
        return
