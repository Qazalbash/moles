#!/usr/bin/env python3
"""Convert a VS Code colour theme (JSON) into a TextMate ``.tmTheme``.

Typst highlights ``raw`` blocks with syntect, which reads TextMate themes
only, so VS Code's JSON themes have to be converted once and the result
committed. The two files beside this script were produced from the themes
that ship inside VS Code itself:

    THEMES=/usr/share/code/resources/app/extensions/theme-defaults/themes
    python3 themes/vscode-to-tmtheme.py $THEMES/light_modern.json \
        > themes/vscode-light-modern.tmTheme
    python3 themes/vscode-to-tmtheme.py $THEMES/dark_modern.json \
        > themes/vscode-dark-modern.tmTheme

A VS Code theme may ``include`` another; the chain is followed base-first so
that the including theme's rules come last and win, as they do in the editor.
Only ``tokenColors`` and the editor foreground/background survive the trip:
``semanticTokenColors`` have no TextMate equivalent and are dropped.

Standard library only, so it runs on any machine that has Python.
"""

import json
import plistlib
import sys
from pathlib import Path


def load_chain(path: Path) -> list[dict]:
    """Return the theme and every theme it includes, base first."""
    theme = json.loads(path.read_text(encoding="utf-8"))
    chain = []
    include = theme.get("include")
    if include:
        chain = load_chain(path.parent / include)
    return chain + [theme]


def convert(path: Path) -> dict:
    chain = load_chain(path)

    colors: dict[str, str] = {}
    rules: list[dict] = []
    for theme in chain:
        colors.update(theme.get("colors", {}))
        rules.extend(theme.get("tokenColors", []))

    global_settings: dict[str, str] = {}
    if "editor.foreground" in colors:
        global_settings["foreground"] = colors["editor.foreground"]
    if "editor.background" in colors:
        global_settings["background"] = colors["editor.background"]

    settings: list[dict] = []
    for rule in rules:
        scope = rule.get("scope")
        style = {
            key: rule["settings"][key]
            for key in ("foreground", "background", "fontStyle")
            if key in rule.get("settings", {})
        }
        if not scope:
            # A scope-less rule is a global default in VS Code too.
            global_settings.update(style)
            continue
        if isinstance(scope, list):
            scope = ", ".join(scope)
        entry: dict = {}
        if "name" in rule:
            entry["name"] = rule["name"]
        entry["scope"] = scope
        entry["settings"] = style
        settings.append(entry)

    return {
        "name": chain[-1].get("name", path.stem),
        "settings": [{"settings": global_settings}] + settings,
    }


def main(argv: list[str]) -> int:
    if len(argv) != 2:
        print(f"usage: {argv[0]} <vscode-theme.json> > out.tmTheme", file=sys.stderr)
        return 2
    sys.stdout.buffer.write(plistlib.dumps(convert(Path(argv[1])), sort_keys=False))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
