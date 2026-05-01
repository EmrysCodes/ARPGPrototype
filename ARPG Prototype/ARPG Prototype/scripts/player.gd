extends CharacterBody3D

@export var move_speed: float = 4.0
@export var stop_distance: float = 0.15
@export var attack_range: float = 1.5
@export var attack_damage: int = 1
@export var attack_cooldown: float = 0.8

@onready var inventory = $Inventory
@onready var stats = $PlayerStats

var target_position: Vector3
var has_target: bool = false

var attack_target: Node3D = null
var loot_target: Node3D = null
var attack_timer: float = 0.0

func _ready():
	target_position = global_position

	if stats:
		stats.print_stats()

func set_move_target(new_target: Vector3):
	attack_target = null
	loot_target = null
	target_position = new_target
	has_target = true

func set_attack_target(new_target: Node3D):
	attack_target = new_target
	loot_target = null
	has_target = false

func set_loot_target(new_target: Node3D):
	attack_target = null
	loot_target = new_target
	has_target = false

func add_gold(amount: int):
	if inventory:
		inventory.add_gold(amount)
		refresh_hud()
	else:
		print("ERROR: Player is missing Inventory node.")

func add_item(item_data):
	if inventory:
		inventory.add_item(item_data)
		refresh_hud()
	else:
		print("ERROR: Player is missing Inventory node.")

func gain_experience(amount: int):
	if stats:
		stats.add_experience(amount)
		print("Gained XP: ", amount)
		refresh_hud()
	else:
		print("ERROR: Player is missing PlayerStats node.")

func refresh_hud():
	var hud = get_tree().current_scene.get_node_or_null("HUD")

	if hud:
		if hud.has_method("refresh_inventory"):
			hud.refresh_inventory()

		if hud.has_method("refresh_status"):
			hud.refresh_status()

func get_attack_damage():
	if stats:
		return stats.attack_damage

	return attack_damage

func _physics_process(delta):
	attack_timer -= delta

	if attack_target != null and is_instance_valid(attack_target):
		handle_attack_target()
	elif loot_target != null and is_instance_valid(loot_target):
		handle_loot_target()
	else:
		attack_target = null
		loot_target = null
		handle_movement()

	move_and_slide()

func handle_movement():
	if not has_target:
		velocity = Vector3.ZERO
		return

	var direction := target_position - global_position
	direction.y = 0

	if direction.length() <= stop_distance:
		has_target = false
		velocity = Vector3.ZERO
	else:
		direction = direction.normalized()
		velocity.x = direction.x * move_speed
		velocity.z = direction.z * move_speed

		look_at(Vector3(target_position.x, global_position.y, target_position.z), Vector3.UP)

func handle_attack_target():
	var direction := attack_target.global_position - global_position
	direction.y = 0

	var distance := direction.length()

	if distance > attack_range:
		direction = direction.normalized()
		velocity.x = direction.x * move_speed
		velocity.z = direction.z * move_speed

		look_at(Vector3(attack_target.global_position.x, global_position.y, attack_target.global_position.z), Vector3.UP)
	else:
		velocity = Vector3.ZERO

		look_at(Vector3(attack_target.global_position.x, global_position.y, attack_target.global_position.z), Vector3.UP)

		if attack_timer <= 0.0:
			attack_timer = attack_cooldown

			if attack_target.has_method("take_damage"):
				attack_target.take_damage(get_attack_damage(), self)

func handle_loot_target():
	if loot_target == null or not is_instance_valid(loot_target):
		loot_target = null
		velocity = Vector3.ZERO
		return

	var direction := loot_target.global_position - global_position
	direction.y = 0

	if direction.length() > 0.3:
		direction = direction.normalized()
		velocity.x = direction.x * move_speed
		velocity.z = direction.z * move_speed

		look_at(Vector3(loot_target.global_position.x, global_position.y, loot_target.global_position.z), Vector3.UP)
	else:
		velocity = Vector3.ZERO

		if loot_target.has_method("pickup"):
			loot_target.pickup(self)

		loot_target = null
