class_name Hotbars
extends Control

@onready var player: Player = get_tree().get_first_node_in_group("player")

@onready var inventory = $Inventory

@onready var health_bar = $HealthContainer/HealthBar
@onready var stamina_bar = $StaminaContainer/StaminaBar

# Called every frame. 'delta' is the elapsed time since the previous frame.
func load_inventory(inv: Array[Item]) -> void:
	for i in range(5):
		var slot: TextureRect = inventory.get_node("slot{0}".format([i]))
		if i < inv.size():
			slot.texture = inv[i].image
		else:
			slot.texture = null

func _process(delta: float) -> void:
	if player.locked_in:
		inventory.visible = false
	health_bar.value = player.health
	stamina_bar.value = player.stamina
	

func _ready() -> void:
	health_bar.max_value = player.max_health
	stamina_bar.max_value = player.max_stamina
	player.inventory_changed.connect(load_inventory)
	load_inventory(player.inventory)
