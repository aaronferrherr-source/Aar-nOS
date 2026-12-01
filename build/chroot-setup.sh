#!/bin/bash
# AarónOS 1.0 Aurora - configuración DENTRO del chroot.
# Lo ejecuta build.sh; no está pensado para lanzarse a mano en tu máquina.
set -euo pipefail

export DEBIAN_FRONTEND=noninteractive
export LC_ALL=C
SRC=/aaronos-src              # COPIA del proyecto (no un montaje); la borra build.sh

echo ">> [chroot] Repositorios APT"
cat > /etc/apt/sources.list <<'EOF'
deb http://archive.ubuntu.com/ubuntu noble main restricted universe multiverse
deb http://archive.ubuntu.com/ubuntu noble-updates main restricted universe multiverse
deb http://archive.ubuntu.com/ubuntu noble-security main restricted universe multiverse
EOF
rm -f /etc/apt/sources.list.d/ubuntu.sources

# Evitar que los paquetes arranquen servicios dentro del chroot
cat > /usr/sbin/policy-rc.d <<'EOF'
#!/bin/sh
exit 101
EOF
chmod +x /usr/sbin/policy-rc.d

apt-get update
apt-get -y upgrade

echo ">> [chroot] Instalando paquetes"
mapfile -t PKGS < <(grep -vE '^\s*(#|$)' "$SRC/config/packages.list")
apt-get install -y --no-install-recommends "${PKGS[@]}"

echo ">> [chroot] Idioma y zona horaria"
locale-gen es_ES.UTF-8
update-locale LANG=es_ES.UTF-8 LANGUAGE=es_ES:es
echo "Europe/Madrid" > /etc/timezone
ln -sf /usr/share/zoneinfo/Europe/Madrid /etc/localtime
cat > /etc/default/keyboard <<'EOF'
XKBMODEL="pc105"
XKBLAYOUT="es"
XKBVARIANT=""
XKBOPTIONS=""
EOF

echo ">> [chroot] Identidad AarónOS"
cat > /etc/os-release <<'EOF'
PRETTY_NAME="AarónOS 1.0 Aurora"
NAME="AarónOS"
VERSION_ID="1.0"
VERSION="1.0 (Aurora)"
VERSION_CODENAME=aurora
ID=aaronos
ID_LIKE="ubuntu debian"
HOME_URL="https://github.com/"
UBUNTU_CODENAME=noble
EOF
echo "AarónOS 1.0 Aurora \\n \\l" > /etc/issue
echo "aaronos" > /etc/hostname
sed -i 's/^127\.0\.1\.1.*//' /etc/hosts
echo "127.0.1.1 aaronos" >> /etc/hosts

echo ">> [chroot] Branding, KDE, SDDM, skel, Calamares"
install -d /usr/share/aaronos /usr/share/wallpapers/Aurora/contents/images
install -m644 "$SRC/branding/wallpaper.png" /usr/share/wallpapers/Aurora/contents/images/1920x1080.png
install -m644 "$SRC/branding/wallpaper.png" /usr/share/aaronos/wallpaper.png
install -m644 "$SRC/branding/logo.png"      /usr/share/aaronos/logo.png
cat > /usr/share/wallpapers/Aurora/metadata.json <<'EOF'
{"KPlugin":{"Id":"Aurora","Name":"Aurora","Name[es]":"Aurora","License":"CC-BY-SA-4.0"}}
EOF

# Valores por defecto de KDE para todos los usuarios nuevos
install -d /etc/skel/.config
install -d /etc/skel/.config/autostart
install -m644 "$SRC/config/kde/kdeglobals" /etc/xdg/kdeglobals
install -m644 "$SRC/config/kde/kwinrc"     /etc/xdg/kwinrc

install -d /etc/sddm.conf.d
install -m644 "$SRC/config/sddm/aaronos.conf" /etc/sddm.conf.d/aaronos.conf

# Calamares
install -d /etc/calamares /etc/calamares/modules /etc/calamares/branding/aurora
cp -a "$SRC/config/calamares/settings.conf" /etc/calamares/settings.conf
cp -a "$SRC/config/calamares/modules/." /etc/calamares/modules/
cp -a "$SRC/config/calamares/branding/aurora/." /etc/calamares/branding/aurora/
install -m644 "$SRC/branding/logo.png"    /etc/calamares/branding/aurora/logo.png
install -m644 "$SRC/branding/welcome.png" /etc/calamares/branding/aurora/welcome.png
install -m644 "$SRC/config/calamares/aaronos-install.desktop" /usr/share/applications/aaronos-install.desktop
install -d /etc/skel/Desktop
install -m755 "$SRC/config/calamares/aaronos-install.desktop" /etc/skel/Desktop/Instalar-AaronOS.desktop

echo ">> [chroot] Usuario en vivo (casper)"
cat > /etc/casper.conf <<'EOF'
export USERNAME="aaron"
export USERFULLNAME="Aarón (sesión en vivo)"
export HOST="aaronos"
export BUILD_SYSTEM="Ubuntu"
export FLAVOUR="AaronOS"
EOF

echo ">> [chroot] Regenerando initramfs"
update-initramfs -c -k all

echo ">> [chroot] Limpieza"
apt-get -y autoremove --purge
apt-get clean
rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/* /root/.cache
rm -f /usr/sbin/policy-rc.d /etc/machine-id /var/lib/dbus/machine-id
: > /etc/machine-id
echo ">> [chroot] OK"
