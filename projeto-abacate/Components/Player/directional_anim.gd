extends PlayerAnim

const DOWN := 4
const DOWN_DIAGONAL := 5
var lower_markers: Dictionary = {}

## Deriva as poses inferiores da pose frontal e acelera somente a locomoção.
func _ready() -> void:
	super._ready()
	animation_tree.tree_root = animation_tree.tree_root.duplicate(true)
	var tree := animation_tree.tree_root as AnimationNodeBlendTree
	var player: AnimationPlayer = $AnimationPlayer
	var library := AnimationLibrary.new()
	player.add_animation_library("Aim", library)
	# Libera as saídas antes de inserir as novas camadas.
	tree.disconnect_node("output", 0)
	var previous := "FireUp"
	for pose in [DOWN, DOWN_DIAGONAL]:
		var angle := PI / 2.0 if pose == DOWN else PI / 4.0
		var animation := player.get_animation("Player/FireFront").duplicate(true) as Animation
		# Gira os dois alvos das mãos em torno do ombro; mantém pernas e tronco.
		var pivot := Vector2(-30, -220)
		for track in range(animation.get_track_count()):
			var path := String(animation.track_get_path(track))
			for key in range(animation.track_get_key_count(track)):
				if path.ends_with("ArmLTarget:position") or path.ends_with("ArmRTarget:position"):
					var value: Vector2 = animation.track_get_key_value(track, key)
					animation.track_set_key_value(track, key, pivot + (value - pivot).rotated(angle))
				elif path.ends_with("EspingardaRotation:rotation"):
					animation.track_set_key_value(track, key, angle)
		var name := "Lower%d" % pose
		library.add_animation(name, animation)
		var clip := AnimationNodeAnimation.new()
		clip.animation = "Aim/" + name
		tree.add_node(name + "Clip", clip)
		var blend := AnimationNodeBlend2.new()
		blend.filter_enabled = true
		for target in ["ArmLTarget:position", "ArmRTarget:position", "ArmRTarget/EspingardaRotation:rotation"]:
			blend.set_filter_path(NodePath("AnimViewport/Animations/Targets/" + target), true)
		tree.add_node(name, blend)
		tree.connect_node(name, 0, previous)
		tree.connect_node(name, 1, name + "Clip")
		previous = name
		var marker := Marker2D.new()
		marker.position = pivot + (front_spawn_point.position - pivot).rotated(angle)
		marker.rotation = angle
		sprite.add_child(marker)
		lower_markers[pose] = marker
	tree.connect_node("output", 0, previous)
	# O TimeScale fica antes das poses de mira para acelerar apenas a passada.
	tree.add_node("RunRate", AnimationNodeTimeScale.new())
	tree.disconnect_node("Falling", 0)
	tree.connect_node("RunRate", 0, "Speed")
	tree.connect_node("Falling", 0, "RunRate")

## Sincroniza as pernas com a corrida e vira o desenho pela entrada atual.
func _process(delta: float) -> void:
	super._process(delta)
	var horizontal := Input.get_axis("left", "right")
	if horizontal != 0:
		sprite.scale.x = abs(sprite.scale.x) * sign(horizontal)
	var running: bool = Input.is_action_pressed("sprint") and abs(parent.velocity.x) > 0
	animation_tree.set("parameters/RunRate/scale", 2.0 if running else 1.0)

## Seleciona as poses existentes ou as duas novas poses inferiores.
func SetFirePosition(position: FirePositions) -> Marker2D:
	# Vira antes de obter o marcador para que o tiro acompanhe a tecla atual.
	var horizontal := Input.get_axis("left", "right")
	if horizontal != 0:
		sprite.scale.x = abs(sprite.scale.x) * sign(horizontal)
	# Limpa sempre as camadas inferiores para não manter a pose anterior.
	for pose in [DOWN, DOWN_DIAGONAL]:
		animation_tree.set("parameters/Lower%d/blend_amount" % pose, 1.0 if int(position) == pose else 0.0)
	if int(position) in [DOWN, DOWN_DIAGONAL]:
		super.SetFirePosition(FirePositions.None)
		return lower_markers[int(position)]
	return super.SetFirePosition(position)
