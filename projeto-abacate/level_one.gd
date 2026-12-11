extends Main

var ended := false
var recovered := false
var birds: Array[Node] = []
var status: Label
var ending: PanelContainer

## Constrói a fase com o chão, personagens e desenhos existentes.
func _ready() -> void:
	$Polygon2D.color = Color("a9d9ce")
	$TileMapLayer.clear()
	# Degraus de 256 pixels respeitam o pulo de 300 pixels do jogador.
	for x in range(-2, 26):
		for y in range(2, 5):
			$TileMapLayer.set_cell(Vector2i(x, y), 1, Vector2i(1, 0) if y == 2 else Vector2i(1, 1))
	# Fecha o fim do terreno com uma parede mais alta que o alcance do pulo.
	for y in range(-6, 2):
		$TileMapLayer.set_cell(Vector2i(25, y), 1, Vector2i(1, 1))
	for x in [5, 6, 12, 13, 19, 20]:
		$TileMapLayer.set_cell(Vector2i(x, 1), 1, Vector2i(1, 0))
	$Player.position = Vector2(160, 420)
	$Camera2D.position = $Player.position
	birds = [$AvePequena, $AvePequena2, $AvePequena3]
	for i in range(3):
		# Nasce acima do degrau mais alto (y = 256) e cai até apoiar os pés.
		birds[i].position = Vector2(1850 + i * 1600, 200)
		birds[i].Hp = 4 + i * 2
		birds[i].Static = true
		birds[i].AtackDistance = 850
	$CanvasLayer/Hud.hide()
	status = Label.new()
	status.position = Vector2(20, 15)
	status.add_theme_font_size_override("font_size", 20)
	status.add_theme_color_override("font_color", Color("173c38"))
	$CanvasLayer.add_child(status)
	_sign(Vector2(130, 100), "FASE 1 · O CAMINHO DA FAMÍLIA\nSiga à direita e vença as três aves!")
	_sign(Vector2(2800, 110), "PONTO DE RECUPERAÇÃO\nVida renovada para continuar!")
	_sign(Vector2(5550, 100), "CHEGADA\nYasmin e Izack esperam por você!")
	for i in range(2):
		var villager := Sprite2D.new()
		villager.texture = load("res://Assets/2D/Characters/Villagers/%s.svg" % ["Tiomate", "DonaBrocola"][i])
		villager.scale = Vector2.ONE * (170.0 / villager.texture.get_height())
		villager.position = Vector2(5850 + i * 220, 420)
		add_child(villager)

## Atualiza o objetivo e detecta derrota ou conclusão sem fechar o jogo.
func _process(_delta: float) -> void:
	if ended:
		return
	var remaining := 0
	for bird in birds:
		if is_instance_valid(bird):
			remaining += 1
	status.text = "FASE 1   |   VIDA: %d   |   AVES: %d/3\nA/D: mover · ESPAÇO: pular · SHIFT: correr · E/clique: atirar · W: mirar acima" % [$Player.Hp, 3 - remaining]
	if $Player.Hp <= 0:
		_finish(false)
		return
	if not recovered and $Player.position.x >= 2850:
		recovered = true
		$Player.Hp = 10
		GlobalSignals.OnHpUpdatePlayer.emit(10)
	if $Player.position.y > 1500:
		$Player.position = Vector2(2850 if recovered else 160, 420)
		$Player.side_scrolling_controler_2d.velocity = Vector2.ZERO
		$Player.velocity = Vector2.ZERO
		$Player.Damage()
	if $Player.position.x >= 5700:
		if remaining == 0:
			_finish(true)
		else:
			status.text += "\nVolte e derrote as aves restantes para concluir!"

## Adiciona uma orientação textual ao cenário sem criar arte nova.
func _sign(at: Vector2, text: String) -> void:
	var label := Label.new()
	label.position = at
	label.text = text
	label.add_theme_font_size_override("font_size", 25)
	label.add_theme_color_override("font_color", Color("173c38"))
	add_child(label)

## Exibe os créditos e a dedicatória; mantém o botão ativo com o mundo pausado.
func _finish(won: bool) -> void:
	ended = true
	get_tree().paused = true
	ending = PanelContainer.new()
	ending.process_mode = Node.PROCESS_MODE_ALWAYS
	$CanvasLayer.add_child(ending)
	ending.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var column := VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 24)
	ending.add_child(column)
	var text := Label.new()
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	text.add_theme_font_size_override("font_size", 28)
	text.text = "FASE CONCLUÍDA!\nO caminho da família\n\nCréditos\nMaison K. Sakamoto\n\nPara meus filhos, Yasmin e Izack:\nque nunca faltem aventuras, coragem e alegria.\nCom todo o amor, do papai." if won else "A aventura ainda não acabou!\nRespire fundo e tente novamente."
	column.add_child(text)
	var button := Button.new()
	button.text = "Jogar novamente" if won else "Tentar novamente"
	button.custom_minimum_size.y = 55
	button.pressed.connect(_restart)
	column.add_child(button)
	button.grab_focus()

## Reinicia a fase e libera o processamento do mundo.
func _restart() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()
