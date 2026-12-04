extends Control
## Spinner giratorio vectorial estilo Path of the Crystal para la pantalla de carga.

@export var color_spinner: Color = Color(0.0313726, 0.407843, 0.803922, 1.0)
@export var grosor: float = 8.0
@export var radio: float = 40.0
@export var velocidad: float = 1.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	pivot_offset = size * 0.5
	resized.connect(func() -> void:
		pivot_offset = size * 0.5)


func _process(delta: float) -> void:
	rotation_degrees = fmod(rotation_degrees + (360.0 / maxf(0.1, velocidad)) * delta, 360.0)


func _draw() -> void:
	var centro := size * 0.5
	draw_arc(centro, radio, 0.0, 4.7, 64, color_spinner, grosor, true)
