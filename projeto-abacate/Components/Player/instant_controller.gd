extends SideScrollingControler2D

## Usa somente o eixo horizontal para não reduzir a velocidade ao mirar.
func get_direction(_reference: Node2D = parent) -> Vector2:
	return Vector2(Input.get_axis(Input_Left, Input_Right), 0) if InputEnabled else Vector2.ZERO

## Dobra a velocidade imediatamente enquanto Shift estiver pressionado.
func get_speed() -> float:
	return Speed_Walk * (2.0 if Input.is_action_pressed(Input_Sprint) else 1.0)

## Aplica diretamente a velocidade antes da colisão, sem aceleração ou inércia.
func move():
	if Active:
		velocity.x = get_direction().x * get_speed()
	else:
		velocity.x = 0
	super.move()
