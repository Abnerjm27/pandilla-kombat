"""Complete clean extractor and installer for Miss English (15th fighter: base, domain, VFX, stage)."""

from __future__ import annotations

import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
import fighter_sheet_lib as fsl

PROJECT_ROOT = r"c:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat"
RAW_SRC_DIR = r"C:\Users\abner\Desktop\juegos hechos\videos\miss"
SHEETS_DIR = os.path.join(PROJECT_ROOT, "referencias_personajes", "miss_english_sheets")
OUT_BASE = os.path.join(PROJECT_ROOT, "assets", "characters", "miss_english")
OUT_DOMAIN = os.path.join(PROJECT_ROOT, "assets", "characters", "miss_english_domain")
OUT_VFX = os.path.join(PROJECT_ROOT, "assets", "vfx", "miss_english")
OUT_STAGE = os.path.join(PROJECT_ROOT, "assets", "stages", "miss_english_domain")

BASE_SHEETS: list[tuple[str, str, bool]] = [
    ("idle", "Woman_bouncing_in_fighting_stance_59102e32.jpg", False),
    ("walk", "Woman_walking_sprite_sheet_40f43b49.jpg", False),
    ("crouch", "Woman_crouching_in_defensive_guard_46bdab8c.jpg", False),
    ("jump", "Woman_jumping_anime_sprite_sheet_fe1a6b68.jpg", False),
    ("jump_fwd", "Character_jumping_sprite_sheet_a*d6c28d2b.jpg", False),
    ("jump_back", "miss_jump_back_gen.jpg", False),
    ("l1", "Character_sprite_sheet_animation*ad150945.jpg", False),
    ("l2", "Character_punching_sprite_sheet*b763b872.jpg", False),
    ("l3", "Character_executing_high_roundho*e6f63b48.jpg", False),
    ("heavy", "Character_performing_heavy_launc*4e48ab3a.jpg", False),
    ("sweep", "Character_performing_low_sliding*2c04fe63.jpg", False),
    ("air", "Character_flying_drop_kick_anima*a3938922.jpg", False),
    ("block", "Character_blocking_animation_spr*c1d0fe8e.jpg", False),
    ("hitstun", "Character_sprite_sheet_hitstun_a*e7062fc4.jpg", False),
    ("ko", "Character_knocked_out_falling_ba*4709dd44.jpg", True),
    ("intro", "Teacher_animation_sprite_sheet_p*472bca20.jpg", False),
    ("espresso", "Character_drinking_and_fighting*76d7a1e1.jpg", False),
    ("cast_sudo", "Woman_launching_energy_burst_ani*644bd9bd.jpg", False),
    ("throw", "Character_animation_sprite_sheet*0bd84bfa.jpg", False),
]

DOMAIN_SHEETS: list[tuple[str, str, bool]] = [
    ("idle", "Woman_in_anime_fighting_transfor*3e951d60.jpg", False),
    ("walk", "Character_walking_sprite_sheet_grid_a166989a.jpg", False),
    ("crouch", "Character_crouching_in_defensive*a9a8e5d0.jpg", False),
    ("jump", "Queen_character_jumping_sprite_s*91d2b67d.jpg", False),
    ("jump_fwd", "Character_sprite_sheet_vault_flip_bf00e16d.jpg", False),
    ("jump_back", "Character_leaping_backward_anima*e078e9fb.jpg", False),
    ("l1", "Character_throwing_punch_animati*318d4847.jpg", False),
    ("l2", "Character_sprite_sheet_animation*cd74819a.jpg", False),
    ("l3", "Character_executing_high_roundho*97dfb4db.jpg", False),
    ("heavy", "Character_performing_fighting_up*45415f15.jpg", False),
    ("sweep", "Royal_character_performing_slide*78a1ff21.jpg", False),
    ("air", "Character_executing_royal_drop_kick_74a41c49.jpg", False),
    ("block", "Character_blocking_animation_spr*eca67976.jpg", False),
    ("hitstun", "Character_animation_sprite_sheet_a2834d31.jpg", True),
    ("ko", "Character_knockout_animation_spr*bbad4de4.jpg", True),
    ("espresso", "Character_sprite_sheet_animation_cde7ca7d.jpg", False),
    ("cast_sudo", "Character_launching_royal_soundw*17c866c5.jpg", False),
    ("throw", "Character_animation_sprite_sheet*7a966dee.jpg", False),
]

VFX_SHEETS: list[tuple[str, str, int]] = [
    ("aura", "Anime_fighting_character_aura_sp*e8c1fb9c.jpg", 512),
    ("verb_proj", "Golden_projectile_VFX_sprite_sheet_8ab57a95.jpg", 256),
    ("exam_proj", "Sonic_projectile_VFX_sprite_sheet_cff98a85.jpg", 320),
    ("quiz_trap", "Golden_bell_ground_trap_VFX_ffad8bbf.jpg", 320),
]

STAGE_LAYERS = {
    "sky": "Sunset_sky_over_London_340693be.jpg",
    "far": "FAR_LAYER_fighting_game_silhouettes_8a780c8f.jpg",
    "mid": "Fighting_game_midground_layer_la*d245ba16.jpg",
    "floor": "Floor_layer_on_magenta_background_fb05f25c.jpg",
}


def main() -> int:
    os.makedirs(SHEETS_DIR, exist_ok=True)
    print("=== Extracting MISS ENGLISH BASE animations ===")
    for anim, pat, has_grid in BASE_SHEETS:
        src = fsl.resolve_raw(RAW_SRC_DIR, pat)
        hs = fsl.install_anim(OUT_BASE, anim, src, has_grid_lines=has_grid)
        print(f"  base/{anim:10s}: h={min(hs)}..{max(hs)}px  f0={hs[0]}")
    fsl.copy_anim(OUT_BASE, "cast_sudo", "cast_code")
    fsl.copy_anim(OUT_BASE, "cast_sudo", "coldbrew")

    print("=== Extracting MISS ENGLISH DOMAIN animations ===")
    for anim, pat, has_grid in DOMAIN_SHEETS:
        src = fsl.resolve_raw(RAW_SRC_DIR, pat)
        hs = fsl.install_anim(OUT_DOMAIN, anim, src, has_grid_lines=has_grid)
        print(f"  dom/{anim:10s}: h={min(hs)}..{max(hs)}px  f0={hs[0]}")
    fsl.copy_anim(OUT_DOMAIN, "cast_sudo", "cast_code")
    fsl.copy_anim(OUT_DOMAIN, "cast_sudo", "coldbrew")

    print("=== Extracting MISS ENGLISH VFX & Stage ===")
    fsl.install_vfx_set(RAW_SRC_DIR, OUT_VFX, VFX_SHEETS, ("quiz_trap",))
    fsl.install_domain_stage_set(RAW_SRC_DIR, OUT_STAGE, STAGE_LAYERS)

    fsl.build_audit_sheet(OUT_BASE, "MISS BASE", os.path.join(SHEETS_DIR, "audit_all_base.png"))
    fsl.build_audit_sheet(OUT_DOMAIN, "MISS DOM", os.path.join(SHEETS_DIR, "audit_all_domain.png"))
    return 0


if __name__ == "__main__":
    sys.exit(main())
