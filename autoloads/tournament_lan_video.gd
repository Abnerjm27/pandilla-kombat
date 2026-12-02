extends RefCounted
## Submódulo de streaming binario de video TCP para TournamentLan.


static func build_video_ctrl_dict(lan: Node) -> Dictionary:
	return {
		"type": "video_ctrl",
		"active": lan.video_stream_active,
		"zoom_key": lan.video_zoom_key,
		"viewers": lan.video_viewer_count,
	}


static func apply_video_ctrl_dict(lan: Node, d: Dictionary) -> void:
	var act := bool(d.get("active", false))
	var zkey := str(d.get("zoom_key", ""))
	var vcnt := int(d.get("viewers", 0))
	if act == lan.video_stream_active and zkey == lan.video_zoom_key and vcnt == lan.video_viewer_count:
		return
	lan.video_stream_active = act
	lan.video_zoom_key = zkey
	lan.video_viewer_count = vcnt
	lan.video_ctrl_changed.emit()


static func recompute_video_ctrl(lan: Node, broadcast: bool) -> void:
	if lan.role != lan.Role.HOST:
		return
	var modes: Array[String] = []
	if not lan._host_watch_mode.is_empty():
		modes.append(lan._host_watch_mode)
	for pd: Dictionary in lan._peers:
		if not str(pd.get("station", "")).is_empty():
			var wm := str(pd.get("watch_mode", ""))
			if not wm.is_empty():
				modes.append(wm)
	var vcnt := modes.size()
	var act := vcnt > 0
	var zkey := ""
	if vcnt == 1 and modes[0].begins_with("zoom:"):
		zkey = modes[0].substr(5)
	var changed: bool = (act != bool(lan.video_stream_active)) or (zkey != str(lan.video_zoom_key)) or (vcnt != int(lan.video_viewer_count))
	lan.video_stream_active = act
	lan.video_zoom_key = zkey
	lan.video_viewer_count = vcnt
	if changed:
		lan.video_ctrl_changed.emit()
		if broadcast:
			var ctrl_msg := build_video_ctrl_dict(lan)
			for pd: Dictionary in lan._peers:
				if not str(pd.get("station", "")).is_empty():
					lan._send_json(pd.get("peer") as StreamPeerTCP, ctrl_msg)


static func flush_peer_out_buf(sp: StreamPeerTCP, out_buf: PackedByteArray) -> PackedByteArray:
	if sp == null or out_buf.is_empty():
		return PackedByteArray()
	var res := sp.put_partial_data(out_buf)
	var err := int(res[0])
	var sent := int(res[1])
	if err != OK:
		return PackedByteArray()
	if sent <= 0:
		return out_buf
	if sent >= out_buf.size():
		return PackedByteArray()
	return out_buf.slice(sent)


static func poll_video_host(lan: Node) -> void:
	if lan._video_server == null:
		return
	while lan._video_server.is_connection_available():
		var vp: StreamPeerTCP = lan._video_server.take_connection()
		if vp != null:
			vp.set_no_delay(true)
			lan._video_peers.append({"peer": vp, "buf": PackedByteArray(), "out_buf": PackedByteArray(), "watching": true})
	for i in range(lan._video_peers.size() - 1, -1, -1):
		var vdict: Dictionary = lan._video_peers[i]
		var vp: StreamPeerTCP = vdict["peer"]
		vp.poll()
		var vst := vp.get_status()
		if vst == StreamPeerTCP.STATUS_ERROR or vst == StreamPeerTCP.STATUS_NONE:
			lan._video_peers.remove_at(i)
			continue
		if vst == StreamPeerTCP.STATUS_CONNECTED:
			vdict["out_buf"] = flush_peer_out_buf(vp, vdict["out_buf"] as PackedByteArray)
			var avail := vp.get_available_bytes()
			if avail > 0:
				var res := vp.get_partial_data(avail)
				if int(res[0]) == OK:
					var buf: PackedByteArray = vdict["buf"]
					buf.append_array(res[1] as PackedByteArray)
					var consumed := drain_video_packets(buf, lan.MAX_VIDEO_FRAME_BYTES)
					vdict["buf"] = consumed["buf"]
					var pkts: Array = consumed["packets"]
					var latest_by_key: Dictionary = {}
					for pkt_dict: Dictionary in pkts:
						var pmeta: Dictionary = pkt_dict["meta"] as Dictionary
						if str(pmeta.get("ctrl", "")) == "watch":
							vdict["watching"] = bool(pmeta.get("watching", false))
							continue
						var key := str(pmeta.get("key", ""))
						if not key.is_empty():
							latest_by_key[key] = pkt_dict
					for key: String in latest_by_key:
						var entry: Dictionary = latest_by_key[key]
						var meta: Dictionary = entry["meta"]
						var r_idx := int(meta.get("round_idx", -1))
						var m_idx := int(meta.get("match_idx", -1))
						if r_idx < 0 and key.contains("_"):
							var k_parts := key.split("_")
							if k_parts.size() >= 2:
								r_idx = int(k_parts[0])
								m_idx = int(k_parts[1])
						var v_st := str(meta.get("station", ""))
						if r_idx >= 0 and m_idx >= 0 and not lan._is_station_owner_of_match(r_idx, m_idx, v_st):
							continue
						var jpg: PackedByteArray = entry["jpg"]
						lan.live_video_frames[key] = {"meta": meta, "jpg": jpg}
						lan.live_video_frame_received.emit(key, meta, jpg)
						relay_video_packet(lan, entry["raw"] as PackedByteArray, vdict)


static func poll_video_client(lan: Node, delta: float = 0.0) -> void:
	if lan._video_client_peer == null:
		if lan._client_was_connected and not lan.host_ip.is_empty():
			lan._video_retry_timer += delta
			if lan._video_retry_timer >= 2.0:
				lan._video_retry_timer = 0.0
				lan._video_client_peer = StreamPeerTCP.new()
				if lan._video_client_peer.connect_to_host(lan.host_ip, lan.tcp_port + lan.VIDEO_PORT_OFFSET) != OK:
					lan._video_client_peer = null
				lan._video_client_buf.clear()
				lan._video_client_out_buf.clear()
				lan._video_client_sent_watch = false
		return
	lan._video_client_peer.poll()
	var vst: int = lan._video_client_peer.get_status()
	if vst == StreamPeerTCP.STATUS_NONE or vst == StreamPeerTCP.STATUS_ERROR:
		lan._video_client_peer = null
		lan._video_client_buf.clear()
		lan._video_client_out_buf.clear()
		lan._video_client_sent_watch = false
		lan._video_retry_timer = 0.0
		return
	if vst == StreamPeerTCP.STATUS_CONNECTED:
		if not lan._video_client_sent_watch:
			lan._video_client_sent_watch = true
			lan._video_client_out_buf.append_array(lan.pack_video_packet({"ctrl": "watch", "watching": not lan._local_watch_mode.is_empty()}, PackedByteArray()))
		lan._video_client_out_buf = flush_peer_out_buf(lan._video_client_peer, lan._video_client_out_buf)
		var avail: int = lan._video_client_peer.get_available_bytes()
		if avail > 0:
			var res: Array = lan._video_client_peer.get_partial_data(avail)
			if int(res[0]) == OK:
				lan._video_client_buf.append_array(res[1] as PackedByteArray)
				var consumed := drain_video_packets(lan._video_client_buf, lan.MAX_VIDEO_FRAME_BYTES)
				lan._video_client_buf = consumed["buf"]
				var pkts: Array = consumed["packets"]
				var latest_by_key: Dictionary = {}
				for pkt_dict: Dictionary in pkts:
					var key := str(pkt_dict["meta"].get("key", ""))
					if not key.is_empty():
						latest_by_key[key] = pkt_dict
				for key: String in latest_by_key:
					var entry: Dictionary = latest_by_key[key]
					var meta: Dictionary = entry["meta"]
					var jpg: PackedByteArray = entry["jpg"]
					lan.live_video_frames[key] = {"meta": meta, "jpg": jpg}
					lan.live_video_frame_received.emit(key, meta, jpg)


static func drain_video_packets(buf: PackedByteArray, max_video_bytes: int = 524288) -> Dictionary:
	var packets: Array[Dictionary] = []
	var cur := buf
	while cur.size() >= 4:
		var total_len := cur.decode_u32(0)
		if total_len < 2 or total_len > max_video_bytes:
			cur = PackedByteArray()
			break
		if cur.size() < 4 + total_len:
			break
		var meta_len := cur.decode_u16(4)
		if 2 + meta_len > total_len:
			cur = cur.slice(4 + total_len)
			continue
		var meta_bytes := cur.slice(6, 6 + meta_len)
		var jpg := cur.slice(6 + meta_len, 4 + total_len)
		var raw := cur.slice(0, 4 + total_len)
		cur = cur.slice(4 + total_len)
		var parsed: Variant = JSON.parse_string(meta_bytes.get_string_from_utf8())
		if parsed is Dictionary:
			packets.append({"meta": parsed as Dictionary, "jpg": jpg, "raw": raw})
	return {"buf": cur, "packets": packets}


static func relay_video_packet(lan: Node, raw_pkt: PackedByteArray, ignore_peer: Dictionary) -> void:
	if lan.role != lan.Role.HOST or raw_pkt.is_empty():
		return
	for vp_dict: Dictionary in lan._video_peers:
		if vp_dict == ignore_peer or not bool(vp_dict.get("watching", true)):
			continue
		var vp: StreamPeerTCP = vp_dict.get("peer")
		if vp != null:
			vp.poll()
			if vp.get_status() == StreamPeerTCP.STATUS_CONNECTED:
				var rem := flush_peer_out_buf(vp, vp_dict["out_buf"] as PackedByteArray)
				if not rem.is_empty():
					vp_dict["out_buf"] = rem
					continue
				vp_dict["out_buf"] = flush_peer_out_buf(vp, raw_pkt)
