extends StateMachine.State

func enter(previous_state: State = null, data = null):
	print("Idle state")

func update(delta: float):
	if Input.is_action_pressed("move_down") or Input.is_action_pressed("move_up") or Input.is_action_pressed("move_left") or Input.is_action_pressed("move_right"):
		change_state("Run")
