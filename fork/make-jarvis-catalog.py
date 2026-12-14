#!/usr/bin/env python3
"""Builds Jarvis's string catalog (pt-BR only) from Coucou's Localizable.xcstrings.

Coucou's catalog is never edited (it changes upstream every week). Jarvis's catalog is
generated at build time:

1. fork/l10n/pt-BR.json wins: Jarvis's own translations and rewrites, used as they are.
2. Otherwise Coucou's pt-BR text, with the brand rules below applied.
3. Otherwise (a key Coucou never translated) the English text or the key, with the rules.

Brand rules (pt-BR): Coucou → Jarvis; the Mochis (small automation agents) → assistentes;
Mochi the character → Jarvis; "OK Coucou" → "Ei, Jarvis"; Coucoudoro → Pomodoro;
Flow (dictation) → Ditado; Notetaker → gravador de reuniões; "notch" as the place where the
app lives → "ilha" (the physical notch of a screen keeps its name).

Usage: make-jarvis-catalog.py <Coucou Localizable.xcstrings> <out .xcstrings> [--report]
"""
import copy
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
LANG = "pt-BR"

# Keys whose singular "Mochi" means one of the automation agents, not the character.
AGENT_PREFIXES = ("hub.mochis", "hub.cloud", "hub.plans", "plans.", "onboarding.mochis", "hub.memory.patterns",
                  "mochi.", "hub.page.mochis", "telegram", "whatsapp.mochi", "hub.community", "hub.team")

PHRASES = [
    (r"\s*·\s*(?:github\.com/Louis-CFM/coucou|louis-cfm\.github\.io/coucou)", ""),
    (r"«\s?OK Coucou\s?»", "“Ei, Jarvis”"),
    (r"“OK Coucou”", "“Ei, Jarvis”"),
    (r"\bOK Coucou\b", "Ei, Jarvis"),
    (r"\bCoucoudoro\b", "Pomodoro"),
    (r"\bCoucou Flow\b", "Jarvis"),
    (r"\bCoucou Cloud\b", "Jarvis Cloud"),
    (r"\bCoucou\b", "Jarvis"),
    (r"\bo Notetaker\b", "o gravador de reuniões"),
    (r"\bO Notetaker\b", "O gravador de reuniões"),
    (r"\bdo Notetaker\b", "do gravador de reuniões"),
    (r"\bNotetaker\b", "Gravador de reuniões"),
    (r"\bDitado Flow\b", "Ditado"),
    (r"\bo Flow\b", "o ditado"),
    (r"\bdo Flow\b", "do ditado"),
    (r"\bcom o Flow\b", "com o ditado"),
    (r"\bFlow\b", "Ditado"),
]

# "notch" as the app's home becomes "ilha" (feminine): articles and contractions follow.
# Not when it is the physical notch of a screen ("sem notch", "com notch", "tela com o notch").
NOTCH = [
    (r"\b(?<!sem )(?<!com )([Oo]) notch\b", lambda m: ("A" if m.group(1) == "O" else "a") + " ilha"),
    (r"\bdo notch\b", "da ilha"), (r"\bDo notch\b", "Da ilha"),
    (r"\bno notch\b", "na ilha"), (r"\bNo notch\b", "Na ilha"),
    (r"\bao notch\b", "à ilha"),
    (r"\bpelo notch\b", "pela ilha"),
    (r"\bseu notch\b", "sua ilha"),
    (r"\bum notch\b", "uma ilha"),
    (r"\bpara o notch\b", "para a ilha"),
    (r"\bNotch\b", "Ilha"),
    (r"(?<!sem )(?<!com )(?<!com o )\bnotch\b(?! físico)", "ilha"),
]


def cap(word, like):
    return word[:1].upper() + word[1:] if like[:1].isupper() else word


def rebrand(key: str, text: str) -> str:
    for pattern, repl in PHRASES:
        text = re.sub(pattern, repl, text)
    agent = key.startswith(AGENT_PREFIXES)
    # Plural: always the automation agents.
    text = re.sub(r"\bMochis\b", "assistentes", text)
    # Singular, by meaning.
    if agent:
        text = re.sub(r"\bMochi\b", "assistente", text)
    else:
        text = re.sub(r"\b([Uu])m Mochi\b", lambda m: cap("o", m.group(1)) + " Jarvis", text)
        text = re.sub(r"\bMochi\b", "Jarvis", text)
    text = re.sub(r"\b([Dd])o Botan\b", r"\1o coordenador", text)
    text = re.sub(r"\b([Oo]) Botan\b", r"\1 coordenador", text)
    text = re.sub(r"\bBotan\b", "Coordenador", text)
    for pattern, repl in NOTCH:
        text = re.sub(pattern, repl, text)
    # A sentence that now starts with a lower-case word gets its capital back.
    text = re.sub(r"(^|[.!?]\s+)(assistentes|assistente|ilha|ditado)\b",
                  lambda m: m.group(1) + m.group(2)[:1].upper() + m.group(2)[1:], text)
    return text


def units(node):
    """Yields every stringUnit dict under a localization node."""
    if isinstance(node, dict):
        if "stringUnit" in node:
            yield node["stringUnit"]
        for value in node.values():
            if isinstance(value, dict):
                yield from units(value)


def main(src, out, report=False):
    catalog = json.load(open(src))
    overrides = {k: v for k, v in json.load(open(os.path.join(HERE, "l10n", "pt-BR.json"))).items()
                 if not k.startswith("_")}
    stats = {"override": 0, "upstream": 0, "fallback": 0, "changed": 0}
    for key, entry in catalog["strings"].items():
        locs = entry.setdefault("localizations", {})
        if key in overrides:
            locs[LANG] = {"stringUnit": {"state": "translated", "value": overrides[key]}}
            stats["override"] += 1
        elif LANG in locs:
            for unit in units(locs[LANG]):
                new = rebrand(key, unit.get("value", ""))
                if new != unit.get("value"):
                    stats["changed"] += 1
                    if report:
                        print(f"{key[:48]!r}: {unit['value']!r} -> {new!r}")
                unit["value"] = new
            stats["upstream"] += 1
        else:
            base = copy.deepcopy(locs.get("en")) or {"stringUnit": {"state": "translated", "value": key}}
            for unit in units(base):
                unit["value"] = rebrand(key, unit.get("value", key))
                unit["state"] = "translated"
            locs[LANG] = base
            stats["fallback"] += 1
        # Only pt-BR (and the English source) are kept.
        entry["localizations"] = {k: v for k, v in locs.items() if k in (LANG, "en")}
    # Keys Jarvis translates that Coucou's catalog doesn't have yet (strings only in code).
    for key, value in overrides.items():
        if key not in catalog["strings"]:
            catalog["strings"][key] = {"localizations": {LANG: {"stringUnit": {"state": "translated", "value": value}}}}
            stats["override"] += 1
    json.dump(catalog, open(out, "w"), ensure_ascii=False, indent=2)
    print(f"{out}: {len(catalog['strings'])} keys; {stats}", file=sys.stderr)


if __name__ == "__main__":
    args = [a for a in sys.argv[1:] if a != "--report"]
    if len(args) != 2:
        sys.exit(__doc__)
    main(args[0], args[1], report="--report" in sys.argv)
