"""Procesa hojas de sprites 6x3 de objetos de escenario (fondo magenta #FF00FF):
  - Fila 0 (6 cuadros): idle_00..05.png (alineados a la base y=240)
  - Fila 1 (6 cuadros): throw_00..05.png (centrados en 256x256)
  - Fila 2 (6 cuadros): break_00..05.png (centrados en 256x256)

Genera PNGs RGBA de 256x256 en assets/props/<prop_id>/ y una hoja de vista previa
en tools/raw_props/<prop_id>_preview.png para verificar transparencia y recorte.
"""
import argparse
import glob
import os
from collections import deque

import numpy as np
from PIL import Image

OUT_SIZE = 256
IDLE_BASELINE = 236
IDLE_TARGET_H = 165
THROW_TARGET_MAX = 175
BREAK_TARGET_MAX = 228


def _magenta_score(rgb: np.ndarray) -> np.ndarray:
	r = rgb[..., 0].astype(np.float32)
	g = rgb[..., 1].astype(np.float32)
	b = rgb[..., 2].astype(np.float32)
	return np.minimum(r, b) - g


def _remove_magenta_bg(cell: Image.Image) -> Image.Image:
	rgb = np.asarray(cell.convert("RGB"))
	h, w, _ = rgb.shape
	dom = _magenta_score(rgb)
	r = rgb[..., 0].astype(np.float32)
	g = rgb[..., 1].astype(np.float32)
	b = rgb[..., 2].astype(np.float32)

	# Muestra adaptativa del color de fondo en los bordes de la celda (soporta #FF00FF y bandas rosa pálido)
	border_pts = np.concatenate([rgb[0, :, :], rgb[-1, :, :], rgb[:, 0, :], rgb[:, -1, :]], axis=0).astype(np.float32)
	pink_border = border_pts[(np.minimum(border_pts[:, 0], border_pts[:, 2]) - border_pts[:, 1] > 18.0) & (border_pts[:, 0] > 140.0)]
	if len(pink_border) > 10:
		bg_col = np.median(pink_border, axis=0)
	else:
		bg_col = np.array([255.0, 0.0, 255.0], dtype=np.float32)
	dist_bg = np.sqrt((r - bg_col[0]) ** 2 + (g - bg_col[1]) ** 2 + (b - bg_col[2]) ** 2)

	# Fondo magenta puro o color de fondo detectado en borde de la celda
	is_bg = ((dom > 28.0) & (r > 130.0) & (b > 130.0)) | ((dist_bg < 58.0) & (dom > 14.0))

	# Floodfill desde los bordes para limpiar el exterior y también agujeros interiores muy magenta
	visited = np.zeros((h, w), dtype=bool)
	q = deque()
	for x in range(w):
		for y in (0, h - 1):
			if is_bg[y, x] and not visited[y, x]:
				visited[y, x] = True
				q.append((y, x))
	for y in range(h):
		for x in (0, w - 1):
			if is_bg[y, x] and not visited[y, x]:
				visited[y, x] = True
				q.append((y, x))
	while q:
		cy, cx = q.popleft()
		for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
			ny, nx = cy + dy, cx + dx
			if 0 <= ny < h and 0 <= nx < w and not visited[ny, nx] and is_bg[ny, nx]:
				visited[ny, nx] = True
				q.append((ny, nx))

	# Huecos interiores únicamente si son magenta puro (#FF00FF), sin tocar reflejos violeta/rosa
	inner_bg = (dom > 155.0) & (r > 220.0) & (b > 220.0) & (g < 45.0)
	bg_mask = visited | inner_bg

	alpha = np.where(bg_mask, 0.0, 1.0).astype(np.float32)
	# Suavizado en el borde inmediato al fondo
	pad = np.pad(bg_mask, 1, constant_values=True)
	near_bg = (pad[:-2, 1:-1] | pad[2:, 1:-1] | pad[1:-1, :-2] | pad[1:-1, 2:]) & (~bg_mask)
	edge_alpha = 1.0 - np.clip((dom - 14.0) / 52.0, 0.0, 1.0)
	alpha = np.where(near_bg, np.minimum(alpha, edge_alpha), alpha)

	# Despill magenta en píxeles de borde
	clean = rgb.astype(np.float32).copy()
	despill_mask = (near_bg | (alpha < 0.98)) & (dom > 12.0)
	cap_r = np.maximum(g, b * 0.45) + 18.0
	cap_b = np.maximum(g, r * 0.45) + 18.0
	clean[..., 0] = np.where(despill_mask, np.minimum(r, cap_r), r)
	clean[..., 2] = np.where(despill_mask, np.minimum(b, cap_b), b)

	# Eliminar motas diminutas aisladas (< 24 px)
	fg = alpha > 0.25
	seen = np.zeros((h, w), dtype=bool)
	keep = np.zeros((h, w), dtype=bool)
	for y in range(h):
		for x in range(w):
			if fg[y, x] and not seen[y, x]:
				stack = [(y, x)]
				comp = []
				seen[y, x] = True
				while stack:
					cy, cx = stack.pop()
					comp.append((cy, cx))
					for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
						ny, nx = cy + dy, cx + dx
						if 0 <= ny < h and 0 <= nx < w and fg[ny, nx] and not seen[ny, nx]:
							seen[ny, nx] = True
							stack.append((ny, nx))
				if len(comp) >= 24:
					for cy, cx in comp:
						keep[cy, cx] = True
	alpha = np.where(keep, alpha, 0.0)
	out = np.dstack([clean.clip(0, 255).astype(np.uint8), (alpha * 255).clip(0, 255).astype(np.uint8)])
	return Image.fromarray(out, "RGBA")


def _find_cuts(bg_ratio: np.ndarray, count: int) -> list[int]:
	length = len(bg_ratio)
	cuts = [0]
	for i in range(1, count):
		approx = int(round(length * i / count))
		win = max(12, length // (count * 5))
		lo = max(cuts[-1] + 20, approx - win)
		hi = min(length - 20, approx + win)
		if lo >= hi:
			cuts.append(approx)
		else:
			sub = bg_ratio[lo:hi]
			best = lo + int(np.argmax(sub))
			cuts.append(best)
	cuts.append(length)
	return cuts


def _bbox(img: Image.Image) -> tuple[int, int, int, int] | None:
	a = np.asarray(img)[..., 3]
	ys, xs = np.where(a > 24)
	if len(xs) == 0:
		return None
	return int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1


def _place_frame(img: Image.Image, row_idx: int, ref_scale: float | None = None) -> tuple[Image.Image, float]:
	bb = _bbox(img)
	canvas = Image.new("RGBA", (OUT_SIZE, OUT_SIZE), (0, 0, 0, 0))
	if bb is None:
		return canvas, 1.0
	x0, y0, x1, y1 = bb
	crop = img.crop((x0, y0, x1, y1))
	cw, ch = crop.size
	if ref_scale is not None:
		sc = ref_scale
	elif row_idx == 0:
		sc = min(float(IDLE_TARGET_H) / max(1, ch), 210.0 / max(1, cw))
	elif row_idx == 1:
		sc = float(THROW_TARGET_MAX) / max(1, max(cw, ch))
	else:
		sc = float(BREAK_TARGET_MAX) / max(1, max(cw, ch))
	nw = max(1, int(round(cw * sc)))
	nh = max(1, int(round(ch * sc)))
	if nw > OUT_SIZE - 8 or nh > OUT_SIZE - 8:
		fit = min((OUT_SIZE - 8) / nw, (OUT_SIZE - 8) / nh)
		nw = max(1, int(round(nw * fit)))
		nh = max(1, int(round(nh * fit)))
	resized = crop.resize((nw, nh), Image.Resampling.LANCZOS)
	ox = (OUT_SIZE - nw) // 2
	if row_idx == 0:
		oy = max(4, IDLE_BASELINE - nh)
	else:
		oy = (OUT_SIZE - nh) // 2
	canvas.paste(resized, (ox, oy), resized)
	return canvas, sc


ROW_COLS_OVERRIDE = {
	"debate_podium": [8, 6, 6],
	"throne_brazier": [8, 6, 6],
}


def process_prop(sheet_path: str, prop_id: str, out_root: str) -> None:
	sheet = Image.open(sheet_path).convert("RGB")
	arr = np.asarray(sheet)
	dom = _magenta_score(arr)
	bg_px = (dom > 32.0) & (arr[..., 0] > 130) & (arr[..., 2] > 130)
	row_cuts = _find_cuts(bg_px.mean(axis=1), 3)
	row_cols = ROW_COLS_OVERRIDE.get(prop_id, [6, 6, 6])

	out_dir = os.path.join(out_root, prop_id)
	os.makedirs(out_dir, exist_ok=True)
	anim_names = ["idle", "throw", "break"]

	preview = Image.new("RGBA", (6 * 128, 3 * 128), (24, 24, 34, 255))
	for r_idx, anim in enumerate(anim_names):
		ncols = int(row_cols[r_idx])
		row_bg = bg_px[row_cuts[r_idx]:row_cuts[r_idx + 1], :]
		col_cuts = _find_cuts(row_bg.mean(axis=0), ncols)
		raw_cells = []
		for c_idx in range(min(6, ncols)):
			cell = sheet.crop((col_cuts[c_idx], row_cuts[r_idx], col_cuts[c_idx + 1], row_cuts[r_idx + 1]))
			cleaned = _remove_magenta_bg(cell)
			if _bbox(cleaned) is not None:
				raw_cells.append(cleaned)

		# Escala uniforme para idle y throw basada en el primer cuadro / mayor dimensión de la fila
		ref_sc = None
		if r_idx == 0:
			hs = []
			ws = []
			for rc in raw_cells:
				bb = _bbox(rc)
				if bb:
					ws.append(bb[2] - bb[0])
					hs.append(bb[3] - bb[1])
			if hs:
				ref_sc = min(float(IDLE_TARGET_H) / max(1, max(hs)), 210.0 / max(1, max(ws)))
		elif r_idx == 1:
			mx = 1
			for rc in raw_cells:
				bb = _bbox(rc)
				if bb:
					mx = max(mx, bb[2] - bb[0], bb[3] - bb[1])
			ref_sc = float(THROW_TARGET_MAX) / mx

		for c_idx, rc in enumerate(raw_cells):
			placed, _ = _place_frame(rc, r_idx, ref_sc)
			out_file = os.path.join(out_dir, f"{anim}_{c_idx:02d}.png")
			placed.save(out_file)
			thumb = placed.resize((128, 128), Image.Resampling.LANCZOS)
			preview.paste(thumb, (c_idx * 128, r_idx * 128), thumb)

	prev_path = os.path.join(os.path.dirname(sheet_path), f"{prop_id}_preview.png")
	preview.save(prev_path)
	print(f"[OK] {prop_id} -> {out_dir} (preview: {prev_path})")


def main() -> int:
	ap = argparse.ArgumentParser()
	ap.add_argument("--raw-dir", default=r"tools/raw_props")
	ap.add_argument("--out-dir", default=r"assets/props")
	args = ap.parse_args()

	sheets = sorted(
		p for p in glob.glob(os.path.join(args.raw_dir, "*_sheet.*"))
		if os.path.splitext(p)[1].lower() in (".png", ".jpg", ".jpeg", ".webp")
	)
	if not sheets:
		print(f"No se encontraron hojas *_sheet.* en {args.raw_dir}")
		return 1
	for sp in sheets:
		base = os.path.basename(sp)
		prop_id = base.split("_sheet.")[0]
		process_prop(sp, prop_id, args.out_dir)
	return 0


if __name__ == "__main__":
	raise SystemExit(main())
