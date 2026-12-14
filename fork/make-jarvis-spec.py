#!/usr/bin/env python3
"""Builds NotchBuddy/jarvis.json, the XcodeGen spec of Jarvis, from upstream's project.yml.

Why a generator instead of a hand-written spec: Coucou's project.yml changes almost every day
(new sources, resources, packages). Jarvis takes its Mac target as it is and changes only what
makes Jarvis a separate app:

- the name, the bundle identifier, the URL scheme and the usage descriptions (in pt-BR);
- its own asset catalog (icon, menu bar icon) and its own sounds, so none of Coucou's protected
  artwork or sounds is ever built into Jarvis (LICENSE-ASSETS.md);
- pt-BR as the only language;
- no iPhone link (no PHONE_LINK, no iCloud entitlements) and no Developer ID profile of the
  upstream author; signing with your own team (JARVIS_TEAM_ID) or ad hoc;
- the JARVIS compilation condition.

Every other target (App Store, iPhone, widgets) is left out.

Usage: python3 fork/make-jarvis-spec.py <project.dump.json> <out jarvis.json>
The dump comes from `xcodegen dump --spec project.yml --type json` (scripts/jarvis/build.sh).
"""
import json
import os
import sys

BUNDLE_ID = "io.github.paulosxrgio.Jarvis"
NAME = "Jarvis"
UPSTREAM_TARGET = "NotchBuddy"

USAGE = {
    "NSAppleEventsUsageDescription":
        "O Jarvis controla o Spotify e o app Música, abre o terminal de cada sessão e prepara e-mails no Mail.",
    "NSMicrophoneUsageDescription":
        "O Jarvis usa o microfone quando você dita um texto ou pede para gravar uma reunião.",
    "NSAudioCaptureUsageDescription":
        "O Jarvis grava o som do Mac apenas enquanto você registra uma reunião, para transcrever o que os outros participantes dizem.",
    "NSBluetoothAlwaysUsageDescription":
        "O Jarvis usa o Bluetooth apenas quando você conecta um acessório nas Configurações.",
    "NSSpeechRecognitionUsageDescription":
        "O Jarvis transforma sua voz em texto no seu próprio Mac.",
    "NSAccessibilityUsageDescription":
        "O Jarvis lê o título da janela ativa para anexá-la como contexto e cola o texto ditado onde você está digitando.",
    "NSContactsUsageDescription":
        "O Jarvis procura o endereço de e-mail de um contato quando você pede, por voz, para preparar um e-mail.",
    "NSFocusStatusUsageDescription":
        "O Jarvis fica em silêncio enquanto um modo de Foco estiver ativo.",
}

# Sources/resources of the upstream target that are replaced by Jarvis's own.
REPLACED = {
    "Assets.xcassets": "JarvisResources/Assets.xcassets",
    "Resources/sounds": "JarvisResources/sounds",
}


def main(dump_path: str, out_path: str) -> None:
    spec = json.load(open(dump_path))
    spec.pop("include", None)
    target = spec["targets"][UPSTREAM_TARGET]

    # Sources: swap the protected assets and sounds for Jarvis's own.
    sources = []
    for source in target["sources"]:
        source = dict(source)
        if source.get("path") in REPLACED:
            source["path"] = REPLACED[source["path"]]
        sources.append(source)
    target["sources"] = sources

    info = target["info"]
    info["path"] = "JarvisResources/Info.plist"
    props = info["properties"]
    props.update(USAGE)
    props["CFBundleName"] = NAME
    props["CFBundleDisplayName"] = NAME
    props["CFBundleIdentifier"] = BUNDLE_ID
    props["CFBundleDevelopmentRegion"] = "pt-BR"
    props["CFBundleLocalizations"] = ["pt-BR"]
    props["CFBundleURLTypes"] = [{"CFBundleURLName": BUNDLE_ID, "CFBundleURLSchemes": ["jarvis"]}]
    props["JarvisUpstreamVersion"] = props.get("CFBundleShortVersionString", "")
    props["CFBundleShortVersionString"] = os.environ.get("JARVIS_VERSION", "0.1.0")
    props["CFBundleVersion"] = os.environ.get("JARVIS_BUILD", "1")
    props["LSApplicationCategoryType"] = "public.app-category.productivity"

    team = os.environ.get("JARVIS_TEAM_ID", "").strip()
    signing = {
        "CODE_SIGNING_ALLOWED": True,
        "CODE_SIGNING_REQUIRED": True,
        "CODE_SIGN_ENTITLEMENTS": "Resources/Coucou.entitlements",
        "PROVISIONING_PROFILE_SPECIFIER": "",
    }
    if team:
        # Your own Apple Development certificate (a free Apple Account is enough): macOS
        # keeps the permissions (Accessibility, microphone…) from one build to the next.
        signing.update({"CODE_SIGN_STYLE": "Automatic", "CODE_SIGN_IDENTITY": "Apple Development",
                        "DEVELOPMENT_TEAM": team})
    else:
        # Ad hoc: runs on this Mac, but macOS may ask again for permissions after each build.
        signing.update({"CODE_SIGN_STYLE": "Manual", "CODE_SIGN_IDENTITY": "-", "DEVELOPMENT_TEAM": ""})

    base = target["settings"]["base"]
    base.update(signing)
    base.update({
        "PRODUCT_BUNDLE_IDENTIFIER": BUNDLE_ID,
        "PRODUCT_NAME": NAME,
        "INFOPLIST_FILE": "JarvisResources/Info.plist",
        "DEVELOPMENT_LANGUAGE": "pt-BR",
        "ARCHS": "arm64",
        "ONLY_ACTIVE_ARCH": True,
    })
    target["settings"]["configs"] = {
        "Debug": {"SWIFT_ACTIVE_COMPILATION_CONDITIONS": "DEBUG JARVIS"},
        "Release": {"SWIFT_ACTIVE_COMPILATION_CONDITIONS": "JARVIS"},
    }
    # The git hash goes in a Jarvis key.
    for script in target.get("postBuildScripts", []):
        script["script"] = script["script"].replace("CoucouGitHash", "JarvisGitHash")
    # Jarvis speaks only Brazilian Portuguese: the other languages compiled from the shared
    # catalog are removed from the app (before Xcode signs it), so a Mac set to English or
    # French still shows Jarvis in pt-BR.
    target.setdefault("postBuildScripts", []).append({
        "name": "Jarvis: keep only pt-BR",
        "showEnvVars": False,
        "script": 'RES="${TARGET_BUILD_DIR}/${UNLOCALIZED_RESOURCES_FOLDER_PATH}"\n'
                  'find "$RES" -maxdepth 1 -name "*.lproj" ! -name "pt-BR.lproj" ! -name "Base.lproj" '
                  '-exec rm -rf {} + 2>/dev/null || true\n',
    })

    spec["name"] = NAME
    spec["targets"] = {NAME: target}
    spec["configs"] = {"Debug": "debug", "Release": "release"}
    spec["options"]["bundleIdPrefix"] = "io.github.paulosxrgio"
    # Project-level settings: drop the upstream author's team and profiles.
    project_configs = spec.get("settings", {}).get("configs", {})
    spec["settings"]["configs"] = {k: v for k, v in project_configs.items() if k in ("Debug", "Release")}
    for cfg in spec["settings"]["configs"].values():
        for key in ("DEVELOPMENT_TEAM", "CODE_SIGN_IDENTITY", "CODE_SIGN_ENTITLEMENTS", "OTHER_CODE_SIGN_FLAGS",
                    "CODE_SIGN_INJECT_BASE_ENTITLEMENTS", "CODE_SIGNING_REQUIRED", "CODE_SIGNING_ALLOWED"):
            cfg.pop(key, None)
    spec["schemes"] = {NAME: {
        "build": {"targets": {NAME: "all"}},
        "run": {"config": "Debug"},
        "archive": {"config": "Release"},
    }}
    json.dump(spec, open(out_path, "w"), indent=2, ensure_ascii=False)
    print(f"{out_path}: target {NAME} ({BUNDLE_ID}), {len(sources)} sources, team {'set' if team else 'ad hoc'}")


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    main(sys.argv[1], sys.argv[2])
