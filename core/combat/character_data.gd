class_name CharacterData
extends Resource
## Definición de un personaje (amigo): stats, movimientos, Expansión de Dominio y Fatality.

var id: String = ""
var display_name: String = ""
var color: Color = Color.WHITE
var accent: Color = Color.BLACK
var max_hp: float = 1000.0
var walk_speed: float = 330.0
var jump_v: float = -1000.0
var dmg_mult: float = 1.0
var moves: Dictionary = {}
## domain: {name, tagline, duration, dmg_mult, speed_mult, combo: Array[{name,dmg}], palette: Dictionary}
var domain: Dictionary = {}
var fatality_name: String = "Remate Final"
## Estilo de fatality: "" (genérico) o "fork_bomb".
var fatality_style: String = ""
## Carpeta en res://assets/characters/<sprite_dir>/ si tiene sprites PNG.
var sprite_dir: String = ""
## Frase de entrada previa al combate (y réplicas opcionales por rival id).
var intro_line: String = ""
var intro_vs: Dictionary = {}
## Si es true, este personaje no entra en los selectores/libros de Modo Historia (sí en Versus y Torre Arcade).
var exclude_from_story: bool = false
