#!/usr/bin/env python3
"""Jarvis's catalog: every key in pt-BR, no Coucou brand left, same format arguments.

Builds the catalog with fork/make-jarvis-catalog.py into a temporary file and checks it.
"""
import json, os, re, subprocess, sys, tempfile
from collections import Counter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FORMAT = re.compile(r"%(?:\d+\$)?[-+#0]*(?:\d+|\*)?(?:\.(?:\d+|\*))?(?:hh|ll|[hljztL])?[@diuoxXfFeEgGaAcCsSp]")
BRAND = re.compile(r"Coucou|Mochi|Botan|louisraille|Louis-CFM|Coucoudoro")
# Texts that must name Coucou: the MIT attribution, and the promise never to touch its files.
BRAND_ALLOWED = {"jarvis.about.credits", "jarvis.security.promise.coucou"}

def args(s):
    return Counter(re.sub(r"%\d+\$", "%", a) for a in FORMAT.findall(s.replace("%%", "")))

def units(n, path=()):
    if isinstance(n, dict):
        if "stringUnit" in n:
            yield path, n["stringUnit"]["value"]
        for k, v in n.items():
            if isinstance(v, dict):
                yield from units(v, path + (k,))

with tempfile.TemporaryDirectory() as tmp:
    out = os.path.join(tmp, "c.xcstrings")
    subprocess.run([sys.executable, os.path.join(ROOT, "fork", "make-jarvis-catalog.py"),
                    os.path.join(ROOT, "NotchBuddy", "Resources", "Localizable.xcstrings"), out],
                   check=True, stderr=subprocess.DEVNULL)
    strings = json.load(open(out))["strings"]

errors = []
for key, entry in strings.items():
    loc = entry.get("localizations", {})
    if "pt-BR" not in loc:
        errors.append(f"sem pt-BR: {key!r}")
        continue
    for path, value in units(loc["pt-BR"]):
        if BRAND.search(value) and key not in BRAND_ALLOWED:
            errors.append(f"marca do Coucou em {key!r}: {value!r}")
        # Plural/variation units carry only their own argument; check the plain ones.
        if not path and not key.startswith("%") and FORMAT.search(key):
            if args(key) != args(value) and args(value):
                en = next((v for _, v in units(loc.get("en", {}))), key)
                if args(en) != args(value):
                    errors.append(f"argumentos diferentes em {key!r}: {value!r}")
# Every key Jarvis's code asks for exists (a missing one would show as the raw key): all keys
# of Sources/Jarvis, and the "jarvis." keys used by the integration points in Coucou's files.
import glob
for path in glob.glob(os.path.join(ROOT, "NotchBuddy", "Sources", "**", "*.swift"), recursive=True):
    own = "/Sources/Jarvis/" in path
    for key in re.findall(r'String\(localized:\s*"((?:[^"\\]|\\.)*)"', open(path).read()):
        if (own or key.startswith("jarvis.")) and key not in strings:
            errors.append(f"chave usada em {os.path.basename(path)} e ausente do catálogo: {key!r}")

if errors:
    print("\n".join(errors[:40]))
    sys.exit(f"Jarvis l10n: {len(errors)} problema(s)")
print(f"Jarvis l10n: {len(strings)} chaves, todas em pt-BR, sem marcas do Coucou")
