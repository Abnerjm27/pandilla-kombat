class_name StoryChapterData
extends RefCounted
## Modelo OOP inmutable de un capítulo dentro de una ruta de Modo Historia.

var number: int = 1
var title: String = ""
var subtitle: String = ""
var rival_id: String = "c2"
var partner_id: String = ""
var rival_partner_id: String = ""
var tag_mode: bool = false
var gauntlet_ids: Array[String] = []
var cpu_level: int = 1
var stage_layers: String = ""
var video_path: String = ""
var intro_lines: Array[Dictionary] = []
var outro_lines: Array[Dictionary] = []


static func line(speaker_id: String, side: String, text: String) -> Dictionary:
	return {"speaker_id": speaker_id, "side": side, "text": text}


static func create(
		p_number: int,
		p_title: String,
		p_subtitle: String,
		p_rival_id: String,
		p_cpu_level: int,
		p_stage_layers: String,
		p_video_path: String,
		p_intro_lines: Array,
		p_outro_lines: Array,
		p_tag_mode: bool = false,
		p_partner_id: String = "",
		p_rival_partner_id: String = "",
		p_gauntlet_ids: Array = []
) -> StoryChapterData:
	var c := StoryChapterData.new()
	c.number = p_number
	c.title = p_title
	c.subtitle = p_subtitle
	c.rival_id = p_rival_id
	c.cpu_level = clampi(p_cpu_level, 1, 4)
	c.stage_layers = p_stage_layers
	c.video_path = p_video_path
	c.tag_mode = p_tag_mode
	c.partner_id = p_partner_id
	c.rival_partner_id = p_rival_partner_id
	for gid in p_gauntlet_ids:
		c.gauntlet_ids.append(str(gid))
	for entry in p_intro_lines:
		if entry is Dictionary:
			c.intro_lines.append(entry)
	for entry in p_outro_lines:
		if entry is Dictionary:
			c.outro_lines.append(entry)
	return c
