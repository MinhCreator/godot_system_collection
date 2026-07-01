extends PlayerMovementState


func enter() -> void :
    super.enter()

    player.jump()


func physics_update(delta: float) -> void :
    super.physics_update(delta)

    if player.is_on_floor():
        if player.input_dir:
            if Input.is_action_pressed("sprint"):
                state_machine.switch_to("Run")
            else:
                state_machine.switch_to("Walk")

            return

        state_machine.switch_to("Idle")
        return
