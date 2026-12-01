#!/bin/bash
# AarónOS 1.0 Aurora - construcción de la ISO.
# Requisitos: Ubuntu 24.04 (o superior), root, red, ~12 GB libres.
# Pensado para GitHub Actions (ver .github/workflows/build-iso.yml),
# pero también funciona en cualquier Ubuntu 24.04 con: sudo ./build/build.sh
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK="${WORK:-$ROOT/work}"
OUT="${OUT:-$ROOT/out}"
CHROOT="$WORK/chroot"
ISO_DIR="$WORK/iso"
VERSION="1.0"
CODENAME="Aurora"
ISO_NAME="AaronOS-${VERSION}-${CODENAME}-amd64.iso"
MIRROR="${MIRROR:-http://archive.ubuntu.com/ubuntu}"

[ "$(id -u)" -eq 0 ] || { echo "Ejecuta como root: sudo $0"; exit 1; }
. /etc/os-release
[ "${VERSION_ID%%.*}" -ge 24 ] || { echo "Se necesita Ubuntu 24.04 o superior en el host."; exit 1; }

log() { echo; echo "=================== $* ==================="; }

cleanup_mounts() {
  for m in run sys proc dev/pts dev; do
    mountpoint -q "$CHROOT/$m" 2>/dev/null && umount -lf "$CHROOT/$m" || true
  done
}
trap cleanup_mounts EXIT

log "1/7 Dependencias del host"
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y debootstrap squashfs-tools xorriso mtools dosfstools \
  grub-pc-bin grub-efi-amd64-bin grub-common ubuntu-keyring python3 python3-pil

log "2/7 Identidad visual (imágenes)"
python3 "$ROOT/branding/generate_branding.py" "$ROOT/branding"

log "3/7 debootstrap (Ubuntu noble)"
rm -rf "$WORK"; mkdir -p "$WORK" "$OUT"
debootstrap --arch=amd64 --variant=minbase noble "$CHROOT" "$MIRROR"

log "4/7 Configuración dentro del chroot"
mount --bind /dev     "$CHROOT/dev"
mount -t devpts devpts "$CHROOT/dev/pts"
mount -t proc  proc    "$CHROOT/proc"
mount -t sysfs sys     "$CHROOT/sys"
mount -t tmpfs tmpfs   "$CHROOT/run"
cp /etc/resolv.conf "$CHROOT/etc/resolv.conf"

mkdir -p "$CHROOT/aaronos-src"
cp -a "$ROOT/config" "$ROOT/branding" "$CHROOT/aaronos-src/"
cp "$ROOT/build/chroot-setup.sh" "$CHROOT/aaronos-src/chroot-setup.sh"
chroot "$CHROOT" /bin/bash /aaronos-src/chroot-setup.sh
rm -rf "$CHROOT/aaronos-src"
cleanup_mounts

log "5/7 Kernel, initrd y SquashFS"
mkdir -p "$ISO_DIR"/{casper,boot/grub}
KERNEL=$(ls "$CHROOT"/boot/vmlinuz-* | sort -V | tail -1)
INITRD=$(ls "$CHROOT"/boot/initrd.img-* | sort -V | tail -1)
cp "$KERNEL" "$ISO_DIR/casper/vmlinuz"
cp "$INITRD" "$ISO_DIR/casper/initrd"
chroot "$CHROOT" dpkg-query -W --showformat='${Package} ${Version}\n' > "$ISO_DIR/casper/filesystem.manifest"
du -sx --block-size=1 "$CHROOT" | cut -f1 > "$ISO_DIR/casper/filesystem.size"
mksquashfs "$CHROOT" "$ISO_DIR/casper/filesystem.squashfs" \
  -comp xz -Xbcj x86 -b 1M -noappend -e boot/vmlinuz* -e boot/initrd.img*

log "6/7 GRUB (BIOS + UEFI)"
cp "$ROOT/config/grub/grub.cfg" "$ISO_DIR/boot/grub/grub.cfg"
cp "$ROOT/branding/grub-background.png" "$ISO_DIR/boot/grub/background.png"
touch "$ISO_DIR/AARONOS"
( cd "$ISO_DIR" && find . -type f ! -name 'md5sum.txt' -print0 | xargs -0 md5sum > md5sum.txt )

log "7/7 Generando ISO híbrida con grub-mkrescue"
grub-mkrescue -o "$OUT/$ISO_NAME" "$ISO_DIR" \
  -volid "AARONOS_1_0" -- -joliet on 2>&1 | tail -20

log "Resultado"
ls -lh "$OUT/$ISO_NAME"
( cd "$OUT" && sha256sum "$ISO_NAME" | tee "$ISO_NAME.sha256" )
( cd "$OUT" && sha256sum "$ISO_NAME" | tee "$ISO_NAME.sha256" )
bash "$ROOT/scripts/validate-iso.sh" "$OUT/$ISO_NAME" || echo "AVISO: la validación estructural informó de fallos (revisa el registro de arriba)"
