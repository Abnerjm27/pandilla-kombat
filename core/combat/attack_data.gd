class_name AttackData
extends Resource
## Datos de un golpe. Cada amigo se define por datos, no por código.

var key: String = ""
var display_name: String = ""
var damage: float = 30.0
var startup: int = 5
var active: int = 3
var recovery: int = 10
var hitstun: int = 18
var blockstun: int = 10
var knockback: float = 150.0
var launch: float = 0.0
var size: Vector2 = Vector2(70, 40)
var offset: Vector2 = Vector2(65, -120)
var lunge: float = 0.0
var meter: float = 6.0
var guard_damage: float = 0.0
var unblockable: bool = false
## Proyectil: si proj_speed > 0 el golpe lanza un proyectil con ese texto (ej. código).
var proj_speed: float = 0.0
var proj_text: String = ""
## Efecto especial al activarse (ej. "coffee").
var effect: String = ""


func total() -> int:
	return startup + active + recovery


func clone_with_guard(g_dmg: float) -> AttackData:
	var c := AttackData.new()
	c.key = key
	c.display_name = display_name
	c.damage = damage
	c.startup = startup
	c.active = active
	c.recovery = recovery
	c.hitstun = hitstun
	c.blockstun = blockstun
	c.knockback = knockback
	c.launch = launch
	c.size = size
	c.offset = offset
	c.lunge = lunge
	c.meter = meter
	c.guard_damage = g_dmg
	c.unblockable = unblockable
	c.proj_speed = proj_speed
	c.proj_text = proj_text
	c.effect = effect
	return c


func clone_with_damage(new_damage: float) -> AttackData:
	var c := clone_with_guard(guard_damage)
	c.damage = new_damage
	return c
