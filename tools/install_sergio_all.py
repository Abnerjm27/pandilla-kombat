"""Complete clean extractor and installer for Sergio (14th fighter: base, domain, VFX, stage)."""

from __future__ import annotations

import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
import fighter_sheet_lib as fsl

PROJECT_ROOT = r"c:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat"
RAW_SRC_DIR = r"C:\Users\abner\Desktop\juegos hechos\videos\sergio"
SHEETS_DIR = os.path.join(PROJECT_ROOT, "referencias_personajes", "sergio_sheets")
OUT_BASE = os.path.join(PROJECT_ROOT, "assets", "characters", "sergio")
OUT_DOMAIN = os.path.join(PROJECT_ROOT, "assets", "characters", "sergio_domain")
OUT_VFX = os.path.join(PROJECT_ROOT, "assets", "vfx", "sergio")
OUT_STAGE = os.path.join(PROJECT_ROOT, "assets", "stages", "sergio_domain")

BASE_SHEETS: list[tuple[str, str, bool]] = [
    ("idle", "Character_idle_animation_sprite*40c74589.jpg", False),
    ("walk", "Man_walking_fighting_game_sprite_f199f425.jpg", False),
    ("crouch", "Character_sprite_sheet_crouching*dcf0c970.jpg", False),
    ("jump", "Character_jumping_animation_spri*59498b10.jpg", False),
    ("jump_fwd", "Character_vault_animation_sprite*5ecdd169.jpg", False),
    ("jump_back", "sergio_jump_back_gen.jpg", True),
    ("l1", "Character_performing_left_jab_an*93b40f07.jpg", False),
    ("l2", "Character_animation_sprite_sheet*b2731aca.jpg", False),
    ("l3", "Character_executing_high_roundho*60cb5962.jpg", False),
    ("heavy", "Man_executing_palm_uppercut_84f677d8.jpg", False),
    ("sweep", "Character_sliding_sweep_kick_spr*6a3cbd02.jpg", False),
    ("air", "Man_performing_flying_drop_kick_66e5d35b.jpg", False),
    ("block", "Character_blocking_animation_spr*a9b4d2d4.jpg", False),
    ("hitstun", "Character_hitstun_animation_spri*dfea540c.jpg", False),
    ("ko", "Character_knockdown_animation_sp*170c34cd.jpg", False),
    ("intro", "Character_fighting_sprite_sheet*6e89c33e.jpg", False),
    ("espresso", "Character_sprite_sheet_animation_2ed7402e.jpg", False),
    ("cast_sudo", "Character_casting_neon_turquoise*8900c775.jpg", False),
    ("throw", "Man_throwing_object_sprite_sheet_20710ff9.jpg", False),
]

DOMAIN_SHEETS: list[tuple[str, str, bool]] = [
    ("idle", "Man_transforming_into_anime_fighter_b09ed910.jpg", False),
    ("walk", "Character_walking_animation_spri*3a24e1cc.jpg", False),
    ("crouch", "sergio_domain_crouch_gen.jpg", False),
    ("jump", "Character_jumping_sprite_sheet_a*360a2c7e.jpg", False),
    ("jump_fwd", "Character_vaults_forward_in_flip_4678212a.jpg", False),
    ("jump_back", "Character_leaping_backward_anima*a6a49cb6.jpg", False),
    ("l1", "Character_executing_left_slash_jab_6b6dec4d.jpg", False),
    ("l2", "Character_sprite_sheet_punching*6e8bdb7c.jpg", False),
    ("l3", "Character_performing_spinning_ro*66b50b95.jpg", False),
    ("heavy", "Character_executing_heavy_cresce*17394114.jpg", False),
    ("sweep", "Character_performing_cyber_slide*b1d99a93.jpg", False),
    ("air", "Character_executing_aerial_drop*58dea8e4.jpg", False),
    ("block", "Character_blocking_animation_spr*699339f9.jpg", False),
    ("hitstun", "Character_hitstun_animation_spri*8cb440d9.jpg", False),
    ("ko", "Character_knocked_out_animation*49649397.jpg", False),
    ("espresso", "Character_sprite_sheet_animation*d330c2dd.jpg", False),
    ("cast_sudo", "Character_launching_neon_shockwa*7af55706.jpg", False),
    ("throw", "Character_animating_stage_object*e23ba76c.jpg", False),
]

VFX_SHEETS: list[tuple[str, str, int]] = [
    ("aura", "Anime_character_aura_sprite_sheet_0ab82d03.jpg", 512),
    ("freq_proj", "Projectile_VFX_sprite_sheet_anim*c60c704f.jpg", 256),
    ("crescendo_proj", "Projectile_VFX_sprite_sheet_anim*5de72066.jpg", 320),
    ("synth_trap", "Neon_cross_floor_trap_sprite_732de0a7.jpg", 320),
]

STAGE_LAYERS = {
    "sky": "Futuristic_gothic_sky_with_aurora_7a6d8e3c.jpg",
    "far": "Anime_fighting_game_FAR_LAYER_adb1d122.jpg",
    "mid": "Cathedral_pillars_on_magenta_bac*50499e9a.jpg",
    "floor": "Gothic_cathedral_walkway_on_mage*287f9054.jpg",
}


def main() -> int:
    os.makedirs(SHEETS_DIR, exist_ok=True)
    print("=== Extracting SERGIO BASE animations ===")
    for anim, pat, has_grid in BASE_SHEETS:
        src = fsl.resolve_raw(RAW_SRC_DIR, pat)
        hs = fsl.install_anim(OUT_BASE, anim, src, has_grid_lines=has_grid)
        print(f"  base/{anim:10s}: h={min(hs)}..{max(hs)}px  f0={hs[0]}")
    fsl.copy_anim(OUT_BASE, "cast_sudo", "cast_code")
    fsl.copy_anim(OUT_BASE, "cast_sudo", "coldbrew")

    print("=== Extracting SERGIO DOMAIN animations ===")
    for anim, pat, has_grid in DOMAIN_SHEETS:
        src = fsl.resolve_raw(RAW_SRC_DIR, pat)
        hs = fsl.install_anim(OUT_DOMAIN, anim, src, has_grid_lines=has_grid)
        print(f"  dom/{anim:10s}: h={min(hs)}..{max(hs)}px  f0={hs[0]}")
    fsl.copy_anim(OUT_DOMAIN, "cast_sudo", "cast_code")
    fsl.copy_anim(OUT_DOMAIN, "cast_sudo", "coldbrew")

    print("=== Extracting SERGIO VFX & Stage ===")
    fsl.install_vfx_set(RAW_SRC_DIR, OUT_VFX, VFX_SHEETS, ("synth_trap",))
    fsl.install_domain_stage_set(RAW_SRC_DIR, OUT_STAGE, STAGE_LAYERS)

    fsl.build_audit_sheet(OUT_BASE, "SERGIO BASE", os.path.join(SHEETS_DIR, "audit_all_base.png"))
    fsl.build_audit_sheet(OUT_DOMAIN, "SERGIO DOM", os.path.join(SHEETS_DIR, "audit_all_domain.png"))
    return 0


if __name__ == "__main__":
    sys.exit(main())
