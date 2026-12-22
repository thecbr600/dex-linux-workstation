#!/data/data/com.termux/files/usr/bin/bash
set -e

echo "[*] DeX Workstation — Konfiguriere Turnip-KGSL / Zink GPU-Exports in ~/desktop & ~/mobile..."

ICD_PATH="${TURNIP_ICD_PATH:-/opt/turnip-kgsl/share/vulkan/icd.d/freedreno_icd.aarch64.json}"
TURNIP_BLOCK="export VK_ICD_FILENAMES=${ICD_PATH}
export GALLIUM_DRIVER=zink
export MESA_LOADER_DRIVER_OVERRIDE=zink"

patch_starter() {
    local target="$1"
    if [ ! -f "$target" ]; then
        echo "[!] Überspringe $target (nicht gefunden)."
        return 0
    fi

    # Einmaliges Backup vor dem ersten Patch
    if [ ! -f "${target}.bak" ]; then
        cp "$target" "${target}.bak"
        echo "[+] Backup angelegt: ${target}.bak"
    fi

    # 1. Alte VirGL / virpipe-Zeilen entfernen
    sed -i         -e '/virgl_test_server_android/d'         -e '/GALLIUM_DRIVER=virpipe/d'         -e '/MESA_GL_VERSION_OVERRIDE=4\.0/d'         "$target"

    # 2. Turnip/Zink-Exports nur einfügen, falls noch nicht vorhanden
    if grep -q "MESA_LOADER_DRIVER_OVERRIDE=zink" "$target"; then
        echo "[=] $target enthält bereits Turnip/Zink-Exports."
    else
        python3 - "$target" "$ICD_PATH" << 'INNER_PY'
import sys
from pathlib import Path

p = Path(sys.argv[1])
icd = sys.argv[2]
text = p.read_text(encoding="utf-8")

anchor = "export PULSE_SERVER=tcp:127.0.0.1:4713"
inject = (
    f"{anchor}
"
    f"export VK_ICD_FILENAMES={icd}
"
    f"export GALLIUM_DRIVER=zink
"
    f"export MESA_LOADER_DRIVER_OVERRIDE=zink"
)

if anchor not in text:
    raise SystemExit(f"Fehler: Anker '{anchor}' in {p} nicht gefunden.")

p.write_text(text.replace(anchor, inject, 1), encoding="utf-8")
INNER_PY
        echo "[+] Turnip/Zink-Exports in $target eingetragen."
    fi

    chmod +x "$target"
}

patch_starter "$HOME/desktop"
patch_starter "$HOME/mobile"

echo "======================================================="
echo "[✓] Turnip-Starter-Patch abgeschlossen!"
echo "    ICD: $ICD_PATH"
echo "    Starte deine Session neu mit ./desktop oder ./mobile"
echo "======================================================="
