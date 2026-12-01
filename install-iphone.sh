#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "Este instalador precisa rodar em um Mac com Xcode." >&2
  exit 1
fi
for command_name in git xcodebuild xcrun python3; do
  if ! command -v "$command_name" >/dev/null 2>&1; then
    echo "Comando ausente: $command_name. Instale o Xcode completo e selecione-o em Xcode > Settings > Locations." >&2
    exit 1
  fi
done
if ! git -C "$repo_dir" rev-parse --show-toplevel >/dev/null 2>&1; then
  echo "Execute o script dentro de uma cópia Git do Ritmo." >&2
  exit 1
fi
if ! xcrun --find devicectl >/dev/null 2>&1; then
  echo "Selecione uma versão completa e recente do Xcode com xcode-select." >&2
  exit 1
fi

temp_dir="$(mktemp -d "${TMPDIR:-/tmp}/ritmo-install.XXXXXX")"
trap 'rm -rf "$temp_dir"' EXIT

xcrun devicectl list devices --json-output "$temp_dir/devices.json" >/dev/null
selection="$(python3 - "$temp_dir/devices.json" "${RITMO_DEVICE_ID:-}" <<'PY'
import json
import sys

with open(sys.argv[1], encoding="utf-8") as file:
    devices = json.load(file).get("result", {}).get("devices", [])
wanted = sys.argv[2]
matches = []
for device in devices:
    properties = device.get("properties") or {}
    hardware = device.get("hardwareProperties") or properties.get("hardware") or {}
    details = device.get("deviceProperties") or properties.get("state") or {}
    connection = device.get("connectionProperties") or properties.get("connection") or {}
    name = str(details.get("name") or "")
    platform = str(hardware.get("platform") or "").lower()
    kind = str(hardware.get("deviceType") or "").lower()
    reality = str(hardware.get("reality") or "").lower()
    if "virtual" in reality or "simulat" in reality:
        continue
    if not ("ios" in platform or "iphone" in kind or name.lower().startswith("iphone")):
        continue
    if str(connection.get("pairingState") or "paired").lower() not in ("paired", ""):
        continue
    identifier = str(device.get("identifier") or "")
    udid = str(hardware.get("udid") or "")
    if wanted and wanted not in (identifier, udid):
        continue
    matches.append((identifier, udid, name))

if len(matches) != 1:
    print(f"Encontrei {len(matches)} iPhones compatíveis. Conecte e desbloqueie um iPhone; se houver mais de um, use RITMO_DEVICE_ID=<identificador> ./install-iphone.sh.", file=sys.stderr)
    for identifier, _, name in matches:
        print(f"  {name}: {identifier}", file=sys.stderr)
    sys.exit(1)
identifier, udid, name = matches[0]
if not identifier or not udid:
    print("O iPhone ainda não forneceu um UDID. Confirme a confiança no aparelho e verifique-o no Xcode.", file=sys.stderr)
    sys.exit(1)
print(f"{identifier}|{udid}")
print(f"iPhone selecionado: {name}", file=sys.stderr)
PY
)"
device_id="${selection%%|*}"
device_udid="${selection#*|}"

echo "Buscando a versão mais recente da main..."
git -C "$repo_dir" fetch origin main
mkdir -p "$temp_dir/source"
git -C "$repo_dir" archive --format=tar FETCH_HEAD | tar -xf - -C "$temp_dir/source"

echo "Compilando e assinando o Ritmo para o iPhone..."
build_args=(
  -project "$temp_dir/source/Ritmo.xcodeproj"
  -scheme Ritmo
  -configuration Debug
  -destination "platform=iOS,id=$device_udid"
  -derivedDataPath "$temp_dir/DerivedData"
  -allowProvisioningUpdates
)
if [[ -n "${RITMO_TEAM_ID:-}" ]]; then
  build_args+=("DEVELOPMENT_TEAM=$RITMO_TEAM_ID")
fi
xcodebuild "${build_args[@]}" build

app_path="$temp_dir/DerivedData/Build/Products/Debug-iphoneos/Ritmo.app"
if [[ ! -d "$app_path" ]]; then
  echo "O build terminou sem gerar $app_path." >&2
  exit 1
fi
echo "Instalando no iPhone..."
xcrun devicectl device install app --device "$device_id" "$app_path"
echo "Ritmo instalado. Abra o app no iPhone."
