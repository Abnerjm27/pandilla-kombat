import os
import wave
import numpy as np

BASE_DIR = r"C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat"
OUT_DIR = os.path.join(BASE_DIR, "assets", "sfx")
os.makedirs(OUT_DIR, exist_ok=True)
SR = 44100


def save_wav(name: str, samples: np.ndarray) -> None:
    peak = float(np.max(np.abs(samples)))
    if peak > 0.0:
        samples = samples / max(peak, 1e-6) * 0.85
    pcm = np.clip(samples * 32767.0, -32767, 32767).astype(np.int16)
    path = os.path.join(OUT_DIR, name)
    with wave.open(path, "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(SR)
        wf.writeframes(pcm.tobytes())
    print(f"Saved {name} ({len(pcm) / SR:.2f}s)")


def sweep(dur: float, f0: float, f1: float) -> np.ndarray:
    t = np.linspace(0.0, dur, int(SR * dur), endpoint=False)
    phase = 2.0 * np.pi * np.cumsum(np.linspace(f0, f1, len(t))) / SR
    return np.sin(phase)


def main() -> None:
    rng = np.random.default_rng(42)

    # 1. Whoosh ligero y pesado
    for fname, dur, f0, f1, bw in [("whoosh_light.wav", 0.14, 700.0, 220.0, 0.35),
                                   ("whoosh_heavy.wav", 0.24, 480.0, 120.0, 0.50)]:
        t = np.linspace(0.0, dur, int(SR * dur), endpoint=False)
        env = np.sin(np.pi * (t / dur)) ** 0.7 * np.exp(-3.0 * t)
        noise = rng.normal(0.0, 1.0, len(t))
        # Filtro paso-bajo simple por convolución para textura de aire
        kern = np.ones(12) / 12.0 if "heavy" in fname else np.ones(6) / 6.0
        air = np.convolve(noise, kern, mode="same")
        tone = sweep(dur, f0, f1) * 0.45
        save_wav(fname, (air * bw + tone) * env)

    # 2. Impacto ligero y pesado
    t = np.linspace(0.0, 0.14, int(SR * 0.14), endpoint=False)
    snap = rng.normal(0.0, 1.0, len(t)) * np.exp(-55.0 * t)
    body = sweep(0.14, 240.0, 65.0) * np.exp(-26.0 * t)
    save_wav("hit_light.wav", np.tanh(body * 1.4 + snap * 0.9))

    t = np.linspace(0.0, 0.28, int(SR * 0.28), endpoint=False)
    snap_h = rng.normal(0.0, 1.0, len(t)) * np.exp(-36.0 * t)
    sub_h = sweep(0.28, 190.0, 42.0) * np.exp(-12.0 * t)
    crunch = np.tanh((sub_h * 1.8 + snap_h * 1.1) * 1.6)
    save_wav("hit_heavy.wav", crunch)

    # 3. Bloqueo
    t = np.linspace(0.0, 0.14, int(SR * 0.14), endpoint=False)
    ring = (np.sin(2 * np.pi * 520.0 * t) + 0.6 * np.sin(2 * np.pi * 880.0 * t)) * np.exp(-28.0 * t)
    thud = sweep(0.14, 180.0, 90.0) * np.exp(-32.0 * t)
    save_wav("block.wav", ring * 0.6 + thud * 0.7)

    # 4. Salto
    dur = 0.16
    t = np.linspace(0.0, dur, int(SR * dur), endpoint=False)
    save_wav("jump.wav", sweep(dur, 180.0, 620.0) * np.exp(-10.0 * t) * (1.0 - np.exp(-80.0 * t)))

    # 5. Proyectil código y proyectil cartas/fichas
    dur = 0.22
    t = np.linspace(0.0, dur, int(SR * dur), endpoint=False)
    sq = np.sign(sweep(dur, 1100.0, 320.0)) * 0.4 + sweep(dur, 880.0, 260.0) * 0.6
    save_wav("proj_code.wav", sq * np.exp(-11.0 * t))

    dur = 0.18
    t = np.linspace(0.0, dur, int(SR * dur), endpoint=False)
    flick = rng.normal(0.0, 1.0, len(t)) * np.exp(-42.0 * t)
    zip_t = sweep(dur, 1400.0, 520.0) * np.exp(-16.0 * t)
    save_wav("proj_card.wav", flick * 0.7 + zip_t * 0.6)

    # 6. Teletransporte
    dur = 0.30
    t = np.linspace(0.0, dur, int(SR * dur), endpoint=False)
    mod = np.sin(2 * np.pi * 24.0 * t) * 180.0
    ph = 2.0 * np.pi * np.cumsum(380.0 + 700.0 * np.sin(np.pi * t / dur) + mod) / SR
    save_wav("teleport.wav", np.sin(ph) * np.sin(np.pi * t / dur))

    # 7. Powerup (Espresso / Pide Carta / Furia)
    dur = 0.36
    t = np.linspace(0.0, dur, int(SR * dur), endpoint=False)
    notes = np.where(t < 0.11, 523.25, np.where(t < 0.22, 659.25, 783.99))
    harm = np.sin(2 * np.pi * np.cumsum(notes) / SR) + 0.35 * np.sin(4 * np.pi * np.cumsum(notes) / SR)
    save_wav("powerup.wav", harm * np.exp(-4.5 * t) * (1.0 - np.exp(-90.0 * t)))

    # 8. Cold Brew Splash (líquido + tintineo hielo)
    dur = 0.34
    t = np.linspace(0.0, dur, int(SR * dur), endpoint=False)
    splash = np.convolve(rng.normal(0.0, 1.0, len(t)), np.ones(10) / 10.0, mode="same") * np.exp(-9.0 * t)
    ice = (np.sin(2 * np.pi * 1760.0 * t) * np.exp(-22.0 * t)
           + np.sin(2 * np.pi * 2349.0 * np.maximum(0.0, t - 0.05)) * np.exp(-22.0 * np.maximum(0.0, t - 0.05)) * (t >= 0.05))
    save_wav("puddle_splash.wav", splash * 0.75 + ice * 0.55)

    # 9. Trampa colocada y explosión de trampa
    dur = 0.18
    t = np.linspace(0.0, dur, int(SR * dur), endpoint=False)
    save_wav("trap_set.wav", (sweep(dur, 420.0, 960.0) * 0.5 + rng.normal(0.0, 0.3, len(t))) * np.exp(-18.0 * t))

    dur = 0.36
    t = np.linspace(0.0, dur, int(SR * dur), endpoint=False)
    boom = np.tanh((sweep(dur, 210.0, 48.0) * 1.6 + rng.normal(0.0, 1.0, len(t)) * np.exp(-14.0 * t)) * 1.5)
    save_wav("trap_boom.wav", boom * np.exp(-7.0 * t))

    # 10. Activación de Dominio y K.O.
    dur = 0.75
    t = np.linspace(0.0, dur, int(SR * dur), endpoint=False)
    bass = sweep(dur, 140.0, 38.0) * 1.3
    chord = (np.sin(2 * np.pi * 110.0 * t) + 0.7 * np.sin(2 * np.pi * 165.0 * t)
             + 0.5 * np.sin(2 * np.pi * 220.0 * t))
    save_wav("domain_activate.wav", np.tanh((bass + chord * 0.6) * np.exp(-3.2 * t)))

    dur = 0.65
    t = np.linspace(0.0, dur, int(SR * dur), endpoint=False)
    ko_w = np.tanh((sweep(dur, 260.0, 36.0) * 1.8 + rng.normal(0.0, 0.9, len(t)) * np.exp(-9.0 * t)) * 1.4)
    save_wav("ko.wav", ko_w * np.exp(-3.5 * t))

    # 11. Campana de inicio de ronda
    dur = 0.55
    t = np.linspace(0.0, dur, int(SR * dur), endpoint=False)
    bell = (np.sin(2 * np.pi * 880.0 * t) + 0.6 * np.sin(2 * np.pi * 1318.5 * t)
            + 0.4 * np.sin(2 * np.pi * 1760.0 * t)) * np.exp(-5.0 * t) * (1.0 - np.exp(-150.0 * t))
    save_wav("round_start.wav", bell)

    # 12. UI Hover & Click
    t = np.linspace(0.0, 0.05, int(SR * 0.05), endpoint=False)
    save_wav("ui_hover.wav", np.sin(2 * np.pi * 740.0 * t) * np.exp(-55.0 * t) * 0.45)

    t = np.linspace(0.0, 0.09, int(SR * 0.09), endpoint=False)
    save_wav("ui_click.wav", (np.sin(2 * np.pi * 587.3 * t) + 0.5 * np.sin(2 * np.pi * 880.0 * t)) * np.exp(-32.0 * t))

    # 13. Música loop (Menú y Combate, 8s exactos sin clic en bucle)
    def make_loop(bpm: float, notes_hz: list, intense: bool) -> np.ndarray:
        beat_dur = 60.0 / bpm
        total_beats = 16
        dur_l = beat_dur * total_beats
        n_samp = int(SR * dur_l)
        t_l = np.arange(n_samp) / float(SR)
        out = np.zeros(n_samp, dtype=np.float32)
        step = n_samp // total_beats
        for i in range(total_beats):
            s0 = i * step
            s1 = n_samp if i == total_beats - 1 else (i + 1) * step
            tl = np.arange(s1 - s0) / float(SR)
            f_bass = notes_hz[i % len(notes_hz)]
            bass_n = np.tanh(1.5 * np.sin(2 * np.pi * f_bass * tl)) * np.exp(-4.5 * tl) * 0.28
            out[s0:s1] += bass_n
            # Melodía synth en octava superior
            f_lead = f_bass * (2.0 if (i % 2 == 0) else 3.0)
            lead_n = np.sin(2 * np.pi * f_lead * tl) * np.exp(-6.5 * tl) * (0.14 if intense else 0.11)
            out[s0:s1] += lead_n
            if intense:
                # Bombo en 0,2 y caja ligera en 1,3
                if i % 2 == 0:
                    kick = np.sin(2 * np.pi * np.cumsum(np.linspace(130.0, 42.0, len(tl))) / SR) * np.exp(-18.0 * tl) * 0.32
                    out[s0:s1] += kick
                else:
                    hat = rng.normal(0.0, 0.12, len(tl)) * np.exp(-45.0 * tl)
                    out[s0:s1] += hat
        # Fade de 10ms en extremos para loop perfecto
        fade = int(SR * 0.01)
        out[:fade] *= np.linspace(0.0, 1.0, fade)
        out[-fade:] *= np.linspace(1.0, 0.0, fade)
        return out

    save_wav("bgm_menu.wav", make_loop(112.0, [110.0, 110.0, 130.81, 146.83, 110.0, 164.81, 146.83, 130.81], False))
    save_wav("bgm_fight.wav", make_loop(138.0, [98.0, 98.0, 116.54, 130.81, 98.0, 146.83, 130.81, 116.54], True))


if __name__ == "__main__":
    main()
