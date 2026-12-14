#!/usr/bin/env python3
"""Synthesises Jarvis's interface sounds (original, no Coucou sound is used).

Short, quiet tones in the spirit of macOS system sounds: a sine with a soft second partial, a
2 ms attack and an exponential decay. Each file keeps the name the app plays it by
(SoundEngine.swift loads sounds/<name>.wav), so no code changes.

Usage: python3 fork/branding/make-sounds.py <out dir>   (standard library only)
"""
import math, os, struct, sys, wave

RATE = 44100

def tone(notes, length=0.18, decay=18.0, gain=0.22, gap=0.0):
    """notes: list of (frequency Hz, start s). Returns float samples."""
    total = max(s for _, s in notes) + length
    out = [0.0] * int(total * RATE)
    for f, start in notes:
        s0 = int(start * RATE)
        for i in range(int(length * RATE)):
            t = i / RATE
            env = min(1.0, t / 0.002) * math.exp(-decay * t)
            v = math.sin(2 * math.pi * f * t) + 0.25 * math.sin(2 * math.pi * 2 * f * t) + 0.08 * math.sin(2 * math.pi * 3 * f * t)
            if s0 + i < len(out):
                out[s0 + i] += gain * env * v / 1.33
    return out

def sweep(f0, f1, length=0.16, gain=0.16, decay=14.0):
    out, phase = [], 0.0
    for i in range(int(length * RATE)):
        t = i / RATE
        f = f0 + (f1 - f0) * (t / length)
        phase += 2 * math.pi * f / RATE
        env = min(1.0, t / 0.004) * math.exp(-decay * t)
        out.append(gain * env * math.sin(phase))
    return out

# note frequencies
C5, D5, E5, F5, G5, A5, B5 = 523.25, 587.33, 659.25, 698.46, 783.99, 880.0, 987.77
C6, E6, G6 = 1046.5, 1318.5, 1568.0
G4, A4, E4, C4 = 392.0, 440.0, 329.63, 261.63

SOUNDS = {
    "approval": tone([(E5, 0), (A5, 0.09)], length=0.32, decay=9),       # needs you: two rising notes
    "question": tone([(A5, 0), (E6, 0.08)], length=0.28, decay=10),
    "finish":   tone([(C5, 0), (E5, 0.07), (G5, 0.14)], length=0.35, decay=8),  # done: soft major arpeggio
    "error":    tone([(E4, 0), (C4, 0.1)], length=0.3, decay=9),
    "approve":  tone([(G5, 0), (C6, 0.06)], length=0.2, decay=16),
    "open":     sweep(600, 900, 0.12, 0.10),
    "close":    sweep(900, 600, 0.12, 0.10),
    "hover":    tone([(C6, 0)], length=0.06, decay=60, gain=0.06),
    "peek":     tone([(G5, 0)], length=0.08, decay=40, gain=0.08),
    "tick":     tone([(E6, 0)], length=0.04, decay=90, gain=0.07),
    "blip":     tone([(A5, 0)], length=0.07, decay=50, gain=0.09),
    "pop":      tone([(D5, 0)], length=0.09, decay=40, gain=0.12),
    "attach":   tone([(C5, 0), (G5, 0.05)], length=0.14, decay=22),
    "gulp":     sweep(500, 260, 0.14, 0.14),
    "send":     sweep(700, 1300, 0.14, 0.10),
    "search":   tone([(E5, 0), (G5, 0.05)], length=0.12, decay=28, gain=0.1),
    "greet":    tone([(G5, 0), (C6, 0.09)], length=0.3, decay=10, gain=0.14),
    "greeting": tone([(C5, 0), (G5, 0.09), (C6, 0.18)], length=0.32, decay=10, gain=0.12),
    "work":     tone([(A4, 0)], length=0.12, decay=30, gain=0.08),
    "think":    tone([(F5, 0), (A5, 0.1)], length=0.16, decay=22, gain=0.07),
    "rate":     tone([(B5, 0)], length=0.1, decay=35, gain=0.08),
    "love":     tone([(E5, 0), (G5, 0.07), (B5, 0.14)], length=0.25, decay=12, gain=0.1),
    "proud":    tone([(C5, 0), (E5, 0.06), (G5, 0.12), (C6, 0.18)], length=0.3, decay=10, gain=0.1),
    "wink":     tone([(A5, 0), (D5, 0.07)], length=0.12, decay=30, gain=0.08),
    "annoyed":  tone([(F5, 0), (E5, 0.08)], length=0.14, decay=25, gain=0.08),
    "dizzy":    sweep(800, 400, 0.3, 0.08, 6),
    "slap":     tone([(G4, 0)], length=0.06, decay=70, gain=0.12),
    "sleep":    sweep(500, 300, 0.4, 0.06, 5),
    "yawn":     sweep(400, 260, 0.35, 0.06, 5),
}

def write(path, samples):
    with wave.open(path, "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(RATE)
        w.writeframes(b"".join(struct.pack("<h", int(max(-1, min(1, s)) * 32767)) for s in samples))

def main(out):
    os.makedirs(out, exist_ok=True)
    for name, samples in SOUNDS.items():
        write(os.path.join(out, name + ".wav"), samples)
    print(len(SOUNDS), "sounds written to", out)

if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "NotchBuddy/JarvisResources/sounds")
