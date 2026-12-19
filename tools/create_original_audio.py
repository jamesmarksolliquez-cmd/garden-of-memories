"""Generate small original, loopable Garden of Memories WAV assets using stdlib only."""
from __future__ import annotations

import math
import random
import struct
import wave
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
RATE = 22050


def midi(note: int) -> float:
    return 440.0 * (2.0 ** ((note - 69) / 12.0))


def save_wave(path: Path, samples: list[float]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(path), "wb") as out:
        out.setnchannels(2)
        out.setsampwidth(2)
        out.setframerate(RATE)
        frames = bytearray()
        for sample in samples:
            value = max(-1.0, min(1.0, sample))
            packed = struct.pack("<h", int(value * 32767))
            frames.extend(packed)
            frames.extend(packed)
        out.writeframes(frames)


def make_music(name: str, chords: list[tuple[int, int, int]], melody: list[int], tempo: float = 1.0) -> None:
    seconds_per_chord = 4.0 * tempo
    duration = seconds_per_chord * len(chords)
    chord_freqs = [(midi(root), midi(third), midi(fifth)) for root, third, fifth in chords]
    melody_freqs = [midi(note) for note in melody]
    frames = int(duration * RATE)
    result: list[float] = []
    for frame in range(frames):
        t = frame / RATE
        chord_index = min(len(chords) - 1, int(t / seconds_per_chord))
        chord = chord_freqs[chord_index]
        pad = sum(math.sin(2 * math.pi * f * t + i * 0.17) for i, f in enumerate(chord)) / 3
        pad += 0.22 * math.sin(2 * math.pi * chord[0] * 0.5 * t)
        note_duration = 1.0 * tempo
        note_index = int(t / note_duration) % len(melody_freqs)
        note_time = t % note_duration
        envelope = min(1.0, note_time * 10.0) * math.exp(-note_time * 1.6)
        bell = math.sin(2 * math.pi * melody_freqs[note_index] * t) * envelope
        bell += 0.22 * math.sin(2 * math.pi * melody_freqs[note_index] * 2 * t) * envelope
        pulse = math.sin(2 * math.pi * 1.5 * t) * 0.003
        result.append(pad * 0.12 + bell * 0.055 + pulse)
    save_wave(ROOT / "assets" / "audio" / "music" / f"{name}.wav", result)


def make_sfx(name: str, notes: list[int], duration: float = 0.32, gain: float = 0.34) -> None:
    count = int(duration * RATE)
    frequencies = [midi(note) for note in notes]
    result: list[float] = []
    for frame in range(count):
        t = frame / RATE
        note_index = min(len(frequencies) - 1, int(t / (duration / len(frequencies))))
        local = t - note_index * (duration / len(frequencies))
        envelope = min(1.0, local * 50.0) * math.exp(-local * 8.0) * (1.0 - frame / count * 0.35)
        tone = math.sin(2 * math.pi * frequencies[note_index] * t)
        tone += 0.12 * math.sin(2 * math.pi * frequencies[note_index] * 2 * t)
        result.append(tone * envelope * gain)
    save_wave(ROOT / "assets" / "audio" / "sfx" / f"{name}.wav", result)


def make_water_refill_sfx() -> None:
    duration = 0.55
    count = int(duration * RATE)
    rng = random.Random(42)
    result: list[float] = []
    for frame in range(count):
        t = frame / RATE
        env = min(1.0, t * 14.0) * math.exp(-t * 2.8)
        pitch = 380.0 + 520.0 * (t / duration)
        splash = math.sin(2 * math.pi * pitch * t) * 0.55 + (rng.random() * 2.0 - 1.0) * 0.18
        chime = math.sin(2 * math.pi * midi(79) * t) * 0.25 if t > 0.24 else 0.0
        result.append((splash + chime) * env * 0.30)
    save_wave(ROOT / "assets" / "audio" / "sfx" / "refill_water.wav", result)


def main() -> None:
    make_music("menu_theme", [(55, 59, 62), (50, 54, 57), (52, 55, 59), (48, 52, 55)], [74, 71, 69, 66, 67, 69, 71, 74, 72, 69, 67, 64, 67, 69, 71, 67])
    make_music("garden_theme", [(60, 64, 67), (55, 59, 62), (57, 60, 64), (53, 57, 60)], [72, 76, 74, 71, 69, 72, 76, 79, 77, 74, 72, 69, 67, 72, 76, 72], 1.12)
    make_music("interior_theme", [(60, 64, 67), (57, 60, 64), (53, 57, 60), (55, 59, 62)], [67, 72, 71, 69, 67, 64, 69, 72, 71, 69, 67, 64, 65, 69, 67, 64], 1.28)
    make_music("festival_theme", [(62, 66, 69), (57, 61, 64), (59, 62, 66), (55, 59, 62)], [74, 78, 81, 78, 76, 79, 83, 81, 78, 81, 86, 83, 81, 78, 76, 74], 0.92)
    make_sfx("plant", [67, 72], 0.24)
    make_sfx("water", [76, 81, 84], 0.42)
    make_sfx("harvest", [72, 76, 79, 84], 0.46)
    make_sfx("purchase", [67, 74, 79], 0.30)
    make_sfx("interact", [72, 76], 0.20)
    make_sfx("ui_hover", [79], 0.08, 0.14)
    make_sfx("door", [64, 67, 72], 0.28, 0.26)
    make_sfx("weed", [62, 69], 0.22, 0.28)
    make_sfx("cook", [67, 71, 74, 79], 0.42, 0.30)
    make_sfx("reward", [72, 76, 79, 84, 88], 0.65, 0.36)
    make_sfx("quest", [72, 76, 79, 84, 88], 0.70)
    make_sfx("level_up", [67, 74, 79, 86, 91], 0.80)
    make_water_refill_sfx()


if __name__ == "__main__":
    main()
