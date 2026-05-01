extends CharacterBody3D

@export var monster_level: int = 1
@export var max_health: int = 3
@export var xp_reward: int = 25

var health: int

@onready var mesh: MeshInstance3D = $BodyMesh
@onready var loot_dropper = $LootDropper

func _ready():
	health = max_health
	add_to_group("enemies")
	randomize()

func take_damage(amount: int, attacker = null):
	health -= amount
	print("Enemy took ", amount, " damage. Health: ", health)

	flash()

	if health <= 0:
		die(attacker)

func die(attacker = null):
	if attacker and attacker.has_method("gain_experience"):
		attacker.gain_experience(xp_reward)

	if loot_dropper and loot_dropper.has_method("drop_loot"):
		loot_dropper.drop_loot(global_position)
	else:
		print("WARNING: Enemy has no LootDropper.")

	queue_free()

func flash():
	if mesh == null:
		print("ERROR: Enemy is missing BodyMesh.")
		return

	var mat = mesh.get_active_material(0)

	if mat == null:
		print("No material on enemy mesh!")
		return

	mat = mat.duplicate()
	mesh.set_surface_override_material(0, mat)

	mat.albedo_color = Color(1, 0.2, 0.2)

	await get_tree().create_timer(0.1).timeout

	if is_instance_valid(mesh):
		mat.albedo_color = Color(1, 1, 1)
