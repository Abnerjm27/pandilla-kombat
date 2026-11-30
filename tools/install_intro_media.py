#!/usr/bin/env python3
"""Convierte videos (.mp4/.mov/.webm) y voces (.wav/.mp3/.m4a/.ogg) de Gemini
al formato nativo de Godot 4 (.ogv Theora y .ogg Vorbis) en assets/intros/<personaje>/.

Ejemplos:
  python tools/install_intro_media.py david --video C:/ruta/david_intro.mp4
  python tools/install_intro_media.py negro --video C:/ruta/negro.mp4 --voice C:/ruta/voz_negro.mp3
  python tools/install_intro_media.py david --voice C:/ruta/david_vs_negro.wav --vs negro
"""

import argparse
import os
import shutil
import subprocess
import sys

VALID_CHARS = ("abner", "juls", "david", "miguel", "negro", "cetina", "profe")
PROJECT_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
INTROS_DIR = os.path.join(PROJECT_ROOT, "assets", "intros")
FATALITIES_DIR = os.path.join(PROJECT_ROOT, "assets", "fatalities")


def require_ffmpeg() -> str:
    ff = shutil.which("ffmpeg")
    if not ff:
        sys.exit("Error: ffmpeg no está en PATH.")
    return ff


def convert_video(ffmpeg: str, src: str, dst: str, max_sec: float | None, mute_video: bool) -> None:
    if not os.path.isfile(src):
        sys.exit(f"Error: no existe el archivo de video: {src}")
    vf = "scale=1280:720:force_original_aspect_ratio=decrease,pad=1280:720:(ow-iw)/2:(oh-ih)/2:color=black,fps=30"
    cmd = [ffmpeg, "-y", "-i", src]
    if max_sec is not None and max_sec > 0:
        cmd.extend(["-t", f"{max_sec:.3f}"])
    cmd.extend(["-vf", vf, "-c:v", "libtheora", "-q:v", "8"])
    if mute_video:
        cmd.append("-an")
    else:
        cmd.extend(["-c:a", "libvorbis", "-q:a", "5"])
    cmd.append(dst)
    subprocess.run(cmd, check=True)
    print(f"OK video -> {dst}")


def convert_voice(ffmpeg: str, src: str, dst: str) -> None:
    if not os.path.isfile(src):
        sys.exit(f"Error: no existe el archivo de audio: {src}")
    cmd = [ffmpeg, "-y", "-i", src, "-vn", "-c:a", "libvorbis", "-q:a", "6", dst]
    subprocess.run(cmd, check=True)
    print(f"OK voz   -> {dst}")


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Convierte videos/voces de intro a .ogv / .ogg para Parche Fighter."
    )
    parser.add_argument("character", choices=VALID_CHARS, help="Directorio del personaje")
    parser.add_argument("--video", help="Ruta al video (.mp4/.webm/.mov) a convertir en intro.ogv")
    parser.add_argument("--voice", help="Ruta al audio (.wav/.mp3/.ogg/.m4a) a convertir en .ogg")
    parser.add_argument("--vs", choices=VALID_CHARS, help="Opcional: guarda voz específica para rival (voice_vs_<rival>.ogg)")
    parser.add_argument("--max-sec", type=float, default=None, help="Duración máxima en segundos para recortar el video")
    parser.add_argument("--mute-video", action="store_true", help="Quita la pista de audio del video .ogv (útil si usarás voz aparte)")
    parser.add_argument("--fatality", action="store_true", help="Instala el video como Fatality en assets/fatalities/<personaje>/fatality.ogv")
    args = parser.parse_args()

    if not args.video and not args.voice:
        parser.error("Debes pasar al menos --video o --voice.")

    ffmpeg = require_ffmpeg()
    out_dir = os.path.join(FATALITIES_DIR if args.fatality else INTROS_DIR, args.character)
    os.makedirs(out_dir, exist_ok=True)

    if args.video:
        vname = "fatality.ogv" if args.fatality else "intro.ogv"
        convert_video(ffmpeg, args.video, os.path.join(out_dir, vname), args.max_sec, args.mute_video)
    if args.voice:
        vname = f"voice_vs_{args.vs}.ogg" if args.vs else "voice.ogg"
        convert_voice(ffmpeg, args.voice, os.path.join(out_dir, vname))


if __name__ == "__main__":
    main()
