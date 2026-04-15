extends StateMachine.State

func enter(previous_state: State = null, data = null):
	print("Run state")

func update(delta: float):
	if !Input.is_action_pressed("move_down") and !Input.is_action_pressed("move_up") and !Input.is_action_pressed("move_left") and !Input.is_action_pressed("move_right"):
		change_state("Idle")
