#!/usr/bin/env python3
"""Every SF Symbol Jarvis's own code uses must exist on the deployment target (macOS 15).

The table gives the macOS version each symbol appeared in (SF Symbols app → Inspector →
Availability). A symbol missing from the table fails the test: check it in the SF Symbols
app, then add it here.
"""
import glob, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DEPLOYMENT = 15.0
INTRODUCED = {
    # SF Symbols 1–2 (macOS 11)
    "app": 11, "backward.fill": 11, "bell": 11, "bell.fill": 11, "bitcoinsign.circle": 11, "bolt": 11,
    "bubble.left": 11, "calendar": 11, "capsule": 11, "checkmark": 11, "checkmark.circle": 11,
    "checkmark.circle.fill": 11, "chevron.left.forwardslash.chevron.right": 11, "chevron.right": 11,
    "circle.dotted": 11, "cpu": 11, "creditcard": 11, "cursorarrow": 11, "display": 11, "display.2": 11,
    "doc.text": 11, "ellipsis": 11, "envelope": 11, "exclamationmark.triangle.fill": 11, "forward.fill": 11,
    "gearshape": 11, "hand.raised": 11, "hourglass": 11, "laptopcomputer": 11, "message": 11, "mic": 11,
    "moon.zzz": 11, "music.note": 11, "paintbrush": 11, "paperplane": 11, "pause.fill": 11, "pin": 11,
    "pin.fill": 11, "play.fill": 11, "questionmark.bubble": 11, "shield": 11, "sparkle": 11, "sparkles": 11,
    "speaker.fill": 11, "speaker.wave.2.fill": 11, "square.grid.2x2": 11, "terminal": 11, "timer": 11,
    "triangle.fill": 11, "xmark": 11,
    "doc.on.doc": 11, "checkmark.shield": 11, "cursorarrow.motionlines": 11, "pause.circle": 11, "info.circle": 11,
    "keyboard": 11, "puzzlepiece.extension": 11, "arrow.triangle.2.circlepath": 11, "rectangle.dashed": 11,
    "accessibility": 11, "gearshape.2": 11, "magnifyingglass": 11, "waveform": 11,
    # SF Symbols 3 (macOS 12)
    "rectangle.3.group": 12,
    "shield.lefthalf.filled": 12, "chart.line.uptrend.xyaxis": 12,
    # SF Symbols 4 (macOS 13)
    "point.3.connected.trianglepath.dotted": 13, "brain": 13, "gauge.with.dots.needle.33percent": 13,
}

used = set()
for path in glob.glob(os.path.join(ROOT, "NotchBuddy", "Sources", "Jarvis", "**", "*.swift"), recursive=True):
    src = open(path).read()
    used |= set(re.findall(r'(?:systemName|symbol):\s*"([a-z0-9.]+)"', src))
    used |= set(re.findall(r'return\s+"([a-z0-9]+(?:\.[a-z0-9]+)*)"\s*$', src, re.M)) & set(INTRODUCED)
    # Ternaries such as `isPlaying ? "pause.fill" : "play.fill"`
    used |= set(re.findall(r'\?\s*"([a-z0-9.]+)"\s*:\s*"[a-z0-9.]+"', src)) | set(re.findall(r'\?\s*"[a-z0-9.]+"\s*:\s*"([a-z0-9.]+)"', src))

errors = [f"símbolo sem versão registrada: {s}" for s in sorted(used) if s not in INTRODUCED]
errors += [f"{s} exige macOS {INTRODUCED[s]}" for s in sorted(used) if INTRODUCED.get(s, 0) > DEPLOYMENT]
if errors:
    sys.exit("\n".join(errors))
print(f"Jarvis SF Symbols: {len(used)} símbolos, todos disponíveis no macOS {int(DEPLOYMENT)}")
