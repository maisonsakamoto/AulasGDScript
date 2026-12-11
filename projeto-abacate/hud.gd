extends Control

@onready var PlayerVidas: Label = $"HBoxContainer/Player-vida"
@onready var BossVidas: Label = $"HBoxContainer2/Boss-vida"

func _ready() -> void:
	GlobalSignals.OnHpUpdatePlayer.connect(UpdateHpPlayer)
	GlobalSignals.OnHpUpdateBoss.connect(UpdateHpBoss)

func UpdateHpPlayer(hp : int):
	PlayerVidas.text = str(hp)

func UpdateHpBoss(hp : int):
	BossVidas.text = str(hp)
