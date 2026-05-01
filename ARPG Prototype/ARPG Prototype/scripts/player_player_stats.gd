extends Node

const MAX_LEVEL: int = 99
const STAT_POINTS_PER_LEVEL: int = 5

@export var player_class: String = "Warden"

var level: int = 1
var experience: int = 0
var experience_to_next_level: int = 100
var unspent_stat_points: int = 0

var base_strength: int = 10
var base_dexterity: int = 10
var base_vitality: int = 10
var base_devotion: int = 10

var strength: int = 10
var dexterity: int = 10
var vitality: int = 10
var devotion: int = 10

var max_health: int = 0
var current_health: int = 0
var max_mana: int = 0
var current_mana: int = 0

var attack_damage: int = 0
var defense: int = 0
var attack_rating: int = 0
var dodge_chance: float = 0.0
var critical_chance: float = 0.0
var critical_damage: float = 1.5

var movement_speed_bonus: float = 0.0
var attack_speed_bonus: float = 0.0
var cast_speed_bonus: float = 0.0

var fire_resistance: int = 0
var cold_resistance: int = 0
var lightning_resistance: int = 0
var poison_resistance: int = 0
var shadow_resistance: int = 0

func _ready():
	recalculate_stats()
	current_health = max_health
	current_mana = max_mana

func recalculate_stats():
	strength = base_strength
	dexterity = base_dexterity
	vitality = base_vitality
	devotion = base_devotion

	var bonus_attack := 0
	var bonus_defense := 0
	var bonus_health := 0
	var bonus_mana := 0

	fire_resistance = 0
	cold_resistance = 0
	lightning_resistance = 0
	poison_resistance = 0
	shadow_resistance = 0

	var inventory = get_parent().get_node_or_null("Inventory")

	if inventory:
		for slot_name in inventory.equipped.keys():
			var item = inventory.equipped[slot_name]

			if item == null:
				continue

			strength += item.get("strength_bonus", 0)
			dexterity += item.get("dexterity_bonus", 0)
			vitality += item.get("vitality_bonus", 0)
			devotion += item.get("devotion_bonus", 0)

			bonus_attack += item.get("attack_bonus", 0)
			bonus_defense += item.get("defense_bonus", 0)
			bonus_health += item.get("health_bonus", 0)
			bonus_mana += item.get("mana_bonus", 0)

			fire_resistance += item.get("fire_resistance", 0)
			cold_resistance += item.get("cold_resistance", 0)
			lightning_resistance += item.get("lightning_resistance", 0)
			poison_resistance += item.get("poison_resistance", 0)
			shadow_resistance += item.get("shadow_resistance", 0)

			if item.has("modifiers"):
				apply_modifiers(item["modifiers"])

	max_health = 50 + vitality * 8 + bonus_health
	max_mana = 25 + devotion * 6 + bonus_mana

	attack_damage = 2 + strength + bonus_attack
	defense = int(dexterity / 2.0) + bonus_defense
	attack_rating = dexterity * 4

	dodge_chance = min(dexterity * 0.1, 25.0)
	critical_chance = min(dexterity * 0.08, 30.0)

	current_health = clamp(current_health, 0, max_health)
	current_mana = clamp(current_mana, 0, max_mana)

func apply_modifiers(modifiers: Array):
	for modifier in modifiers:
		var stat = modifier.get("stat", "")
		var value = modifier.get("value", 0)

		match stat:
			"strength":
				strength += value
			"dexterity":
				dexterity += value
			"vitality":
				vitality += value
			"devotion":
				devotion += value
			"fire_resistance":
				fire_resistance += value
			"cold_resistance":
				cold_resistance += value
			"lightning_resistance":
				lightning_resistance += value
			"poison_resistance":
				poison_resistance += value
			"shadow_resistance":
				shadow_resistance += value

func add_experience(amount: int):
	if level >= MAX_LEVEL:
		return

	experience += amount

	while experience >= experience_to_next_level and level < MAX_LEVEL:
		experience -= experience_to_next_level
		level_up()

func level_up():
	level += 1
	unspent_stat_points += STAT_POINTS_PER_LEVEL
	experience_to_next_level = int(experience_to_next_level * 1.25)

	recalculate_stats()

	current_health = max_health
	current_mana = max_mana

	print("Level up! Level: ", level)
	print("Unspent stat points: ", unspent_stat_points)

func add_stat_point(stat_name: String):
	if unspent_stat_points <= 0:
		print("No stat points available.")
		return

	match stat_name.to_lower():
		"strength":
			base_strength += 1
		"dexterity":
			base_dexterity += 1
		"vitality":
			base_vitality += 1
		"devotion":
			base_devotion += 1
		_:
			print("Invalid stat: ", stat_name)
			return

	unspent_stat_points -= 1
	recalculate_stats()

func can_equip_item(item_data: Dictionary) -> bool:
	if not item_data.has("requirements"):
		return true

	var req = item_data["requirements"]

	if req.has("level") and level < req["level"]:
		return false
	if req.has("strength") and strength < req["strength"]:
		return false
	if req.has("dexterity") and dexterity < req["dexterity"]:
		return false
	if req.has("vitality") and vitality < req["vitality"]:
		return false
	if req.has("devotion") and devotion < req["devotion"]:
		return false

	return true

func print_stats():
	print("Class: ", player_class)
	print("Level: ", level)
	print("XP: ", experience, "/", experience_to_next_level)
	print("Stat Points: ", unspent_stat_points)
	print("STR: ", strength)
	print("DEX: ", dexterity)
	print("VIT: ", vitality)
	print("DEV: ", devotion)
	print("Health: ", current_health, "/", max_health)
	print("Mana: ", current_mana, "/", max_mana)
	print("Attack Damage: ", attack_damage)
	print("Defense: ", defense)
