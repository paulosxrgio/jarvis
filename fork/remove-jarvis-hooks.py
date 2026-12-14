#!/usr/bin/env python3
"""Removes Jarvis's hook entries (commands containing "jarvis-hook") from agent settings files.

For each file: a dated backup next to it, the list of what goes, a confirmation, then the write.
Entries of Coucou ("nb-hook") and of the user are never touched.
Usage: remove-jarvis-hooks.py <settings.json> [<hooks.json> …] [--yes]
"""
import json, os, shutil, sys, time

MARKER = "jarvis-hook"

def strip(node, removed):
    """Returns node without the hook entries whose command mentions MARKER."""
    if isinstance(node, dict):
        cmd = node.get("command") or node.get("bash")
        if isinstance(cmd, str) and MARKER in cmd:
            removed.append(cmd)
            return None
        out = {}
        for k, v in node.items():
            nv = strip(v, removed)
            if nv is None and v is not None:
                continue
            if isinstance(nv, list) and not nv and isinstance(v, list) and v:
                continue  # a list emptied by the removal goes away
            out[k] = nv
        if "hooks" in node and "hooks" not in out and "matcher" in out and len(out) == 1:
            return None  # a matcher group left without hooks
        return out
    if isinstance(node, list):
        items = [strip(v, removed) for v in node]
        return [v for v in items if v is not None and v != {}]
    return node

def process(path, assume_yes):
    if not os.path.exists(path):
        return
    data = json.load(open(path))
    removed = []
    new = strip(data, removed)
    if not removed:
        print(f"{path}: nenhum hook do Jarvis.")
        return
    print(f"{path}: {len(removed)} entrada(s) do Jarvis serão removidas:")
    for c in removed:
        print("   -", c)
    if not assume_yes and input("Confirmar? [s/N] ").strip().lower() not in ("s", "sim", "y", "yes"):
        print("Nada alterado.")
        return
    backup = f"{path}.bak-{time.strftime('%Y%m%d-%H%M%S')}"
    shutil.copy2(path, backup)
    tmp = path + ".jarvis-tmp"
    json.dump(new, open(tmp, "w"), indent=2, ensure_ascii=False)
    os.replace(tmp, path)
    print(f"Feito. Backup: {backup}")

if __name__ == "__main__":
    args = [a for a in sys.argv[1:] if a != "--yes"]
    for p in args:
        process(p, "--yes" in sys.argv)
