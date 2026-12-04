"""Audita todas las secuencias de auras en assets/vfx/ según la Regla 6 de AGENTS.md."""

from __future__ import annotations

import pathlib
import sys
from PIL import Image
import numpy as np


VFX_ROOT = pathlib.Path("assets/vfx")

# Auras que aún contienen aro/disco sólido de piso en perspectiva (pendientes de Fase 2).
FLOOR_RING_AURAS: set[str] = set()


def discover_aura_groups() -> dict[str, list[pathlib.Path]]:
    groups: dict[str, list[pathlib.Path]] = {}
    for p in sorted(VFX_ROOT.rglob("*aura*.png")):
        stem = p.stem
        if "_" in stem and stem.rsplit("_", 1)[1].isdigit():
            key = f"{p.parent.relative_to(VFX_ROOT).as_posix()}/{stem.rsplit('_', 1)[0]}"
        else:
            key = p.relative_to(VFX_ROOT).as_posix()
        groups.setdefault(key, []).append(p)
    return groups


def audit_group(key: str, files: list[pathlib.Path]) -> dict[str, object]:
    arrs = [np.array(Image.open(f).convert("RGBA"), dtype=np.float32) for f in files]
    sizes = {(a.shape[1], a.shape[0]) for a in arrs}

    diffs: list[float] = []
    for i in range(len(arrs) - 1):
        union = ((arrs[i][:, :, 3] > 20) | (arrs[i + 1][:, :, 3] > 20)).sum()
        if union > 0:
            diffs.append(float(np.abs(arrs[i] - arrs[i + 1]).mean(axis=2).sum() / union))
    motion = float(np.mean(diffs)) if diffs else 0.0

    top_clip = max(float((a[:3, :, 3] > 30).any(axis=0).mean()) for a in arrs)
    side_clip = max(
        max(
            float((a[:, :3, 3] > 30).any(axis=1).mean()),
            float((a[:, -3:, 3] > 30).any(axis=1).mean()),
        )
        for a in arrs
    )

    y_mins: list[int] = []
    y_maxs: list[int] = []
    for a in arrs:
        ys = np.where(a[:, :, 3] > 30)[0]
        if len(ys):
            y_mins.append(int(ys.min()))
            y_maxs.append(int(ys.max()))
    headroom = min(y_mins) if y_mins else 512
    bot_jitter = (max(y_maxs) - min(y_maxs)) if y_maxs else 0

    issues: list[str] = []
    if len(files) != 8:
        issues.append(f"frames={len(files)}")
    if sizes != {(512, 512)}:
        issues.append(f"size={sorted(sizes)}")
    if motion < 55.0:
        issues.append(f"low_motion({motion:.1f})")
    if top_clip > 0.0:
        issues.append(f"top_clip({top_clip*100:.1f}%)")
    if side_clip > 0.0:
        issues.append(f"side_clip({side_clip*100:.1f}%)")
    if headroom < 60:
        issues.append(f"low_headroom(y={headroom})")
    if bot_jitter > 10:
        issues.append(f"bot_jitter({bot_jitter}px)")
    if key in FLOOR_RING_AURAS:
        issues.append("floor_ring_fase2")

    return {
        "key": key,
        "frames": len(files),
        "motion": motion,
        "headroom": headroom,
        "bot_jitter": bot_jitter,
        "top_clip": top_clip,
        "side_clip": side_clip,
        "issues": issues,
    }


def main() -> int:
    groups = discover_aura_groups()
    print(f"{'AURA':<28} {'N':>2} {'MOT':>5} {'YMIN':>4} {'JIT':>3} {'STATUS'}")
    ok_count = 0
    for key, files in sorted(groups.items()):
        r = audit_group(key, files)
        issues: list[str] = r["issues"]  # type: ignore[assignment]
        status = "OK" if not issues else ", ".join(issues)
        if not issues:
            ok_count += 1
        print(
            f"{key:<28} {r['frames']:>2} {r['motion']:5.1f} {r['headroom']:4d} {r['bot_jitter']:3d} {status}"
        )
    print(f"\nResumen: {ok_count}/{len(groups)} cumplen 100% Regla 6; {len(groups) - ok_count} con observaciones.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
