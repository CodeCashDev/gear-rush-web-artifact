#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
version=$(godot --version)
if [[ ! $version =~ ^4\.8(\.[0-9]+)?\.stable(\.|$) ]]; then
    echo "Web export requires Godot 4.8 stable. Found $version on PATH." >&2
    exit 1
fi
src=${1:-../gear-rush}
revision=$(git -C "$src" rev-parse --verify "${2:-HEAD}^{commit}")
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir -p "$work/site" "$work/game" build
git -C "$src" archive "$revision" project.godot main.tscn code art i18n | tar -x -C "$work/game"
# The embedded Japanese font lacks en and em dashes, and Web has no system fallback.
sed -i 's/ – / - /g; s/ — / - /g' "$work/game/code/stage_picker.gd" "$work/game/code/interface.gd"
cp -r web "$work/game/"
cp web/export_presets.cfg "$work/game/"
godot --headless --path "$work/game" --import
godot --headless --path "$work/game" --export-release Web "$work/site/index.html"
digest=$(sha256sum "$work/site/index.pck" | cut -c1-16)
sed -i "s/__PACK_DIGEST__/$digest/g" "$work/site/index.html"
cp "$work/game/art/fonts/NotoSansJP-OFL.txt" "$work/site/"
cat >"$work/notices.gd" <<'GDSCRIPT'
extends SceneTree
func _initialize():
    var file := FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.WRITE)
    file.store_line(Engine.get_license_text())
    for item in Engine.get_copyright_info():
        file.store_line(item.name)
        for part in item.parts:
            file.store_line("\n".join(part.copyright))
            file.store_line(part.license)
    var licenses := Engine.get_license_info()
    for key in licenses:
        file.store_line(key)
        file.store_line(licenses[key])
    file.close()
    quit()
GDSCRIPT
godot --headless --path "$work/game" --script "$work/notices.gd" -- "$work/site/Godot-notices.txt"
test -s "$work/site/Godot-notices.txt"
for file in index.html index.js index.wasm index.pck index.audio.worklet.js index.audio.position.worklet.js; do
    test -s "$work/site/$file"
done
python3 - "$work/site" <<'PY'
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
import sys
with ZipFile("build/gear-rush-web.zip", "w", compression=ZIP_DEFLATED, compresslevel=9) as z:
    for f in sorted(Path(sys.argv[1]).iterdir()):
        if f.is_file() and f.suffix in {".html", ".js", ".wasm", ".pck", ".png", ".txt"}:
            z.write(f, f.name)
PY
echo "$revision" > build/source.txt
sha256sum build/gear-rush-web.zip
