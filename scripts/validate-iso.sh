#!/bin/bash
# Valida que una ISO de AarónOS existe y es arrancable (BIOS y UEFI).
# Uso: scripts/validate-iso.sh ruta/a/AaronOS.iso
set -uo pipefail
ISO="${1:?Uso: $0 archivo.iso}"
fail=0
ok()  { echo "  [OK]   $*"; }
bad() { echo "  [FALLO] $*"; fail=1; }

[ -f "$ISO" ] && ok "existe: $ISO" || { bad "no existe $ISO"; exit 1; }
size=$(stat -c %s "$ISO"); [ "$size" -gt 500000000 ] && ok "tamaño: $((size/1024/1024)) MiB" || bad "tamaño sospechosamente pequeño ($size bytes)"

command -v xorriso >/dev/null || { bad "xorriso no está instalado, no puedo inspeccionar"; exit 1; }
LIST=$(xorriso -indev "$ISO" -find / -maxdepth 3 2>/dev/null)
echo "$LIST" | grep -q "/casper/vmlinuz"              && ok "kernel en /casper/vmlinuz"      || bad "falta /casper/vmlinuz"
echo "$LIST" | grep -q "/casper/initrd"               && ok "initrd en /casper/initrd"       || bad "falta /casper/initrd"
echo "$LIST" | grep -q "/casper/filesystem.squashfs"  && ok "filesystem.squashfs presente"  || bad "falta filesystem.squashfs"
echo "$LIST" | grep -q "/boot/grub/grub.cfg"          && ok "grub.cfg presente"              || bad "falta grub.cfg"

BOOT=$(xorriso -indev "$ISO" -report_el_torito plain 2>/dev/null)
echo "$BOOT" | grep -qi "BIOS" && ok "entrada El Torito BIOS" || bad "sin entrada de arranque BIOS"
echo "$BOOT" | grep -qi "UEFI" && ok "entrada El Torito UEFI" || bad "sin entrada de arranque UEFI"

[ "$fail" -eq 0 ] && echo "ISO VÁLIDA (comprobación estructural)." || echo "ISO NO VÁLIDA."
echo "Nota: esto no sustituye a arrancarla en una máquina virtual."
exit $fail
