#!/usr/bin/env bash
# Assemble the Microsoft 365 Copilot plugin package (Partner Center upload).
#
#   OAUTH_REFERENCE_ID=<id from the Teams Developer Portal> microsoft/build.sh
#
# The skills are copied from plugins/layerz/skills (one home for them), the
# tool list is the snapshot in microsoft/tools/ (the server's tools/list,
# regenerate it at each MCP bump). Output: dist/layerz-m365-<version>.zip
set -euo pipefail
cd "$(dirname "$0")/.."
: "${OAUTH_REFERENCE_ID:?set OAUTH_REFERENCE_ID (Teams Developer Portal > OAuth client registration)}"

version=$(python3 -c 'import json;print(json.load(open("microsoft/manifest.json"))["version"])')
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT

cp microsoft/color.png microsoft/outline.png "$stage/"
mkdir -p "$stage/tools" "$stage/skills"
cp microsoft/tools/layerz-tools.json "$stage/tools/"
cp -R plugins/layerz/skills/. "$stage/skills/"
python3 - "$stage" "$OAUTH_REFERENCE_ID" <<'PY'
import json, sys
stage, ref = sys.argv[1], sys.argv[2]
m = json.load(open("microsoft/manifest.json"))
m["agentConnectors"][0]["toolSource"]["remoteMcpServer"]["authorization"]["referenceId"] = ref
json.dump(m, open(f"{stage}/manifest.json", "w"), indent=2, ensure_ascii=False)
PY

mkdir -p dist
out="dist/layerz-m365-${version}.zip"
rm -f "$out"
(cd "$stage" && zip -qr "$OLDPWD/$out" .)
echo "$out"
