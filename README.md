# AarónOS 1.0 «Aurora»

Distribución basada en **Ubuntu 24.04 LTS** con escritorio **KDE Plasma**, en español,
con identidad visual Aurora (fondo, logo, GRUB e instalador).

## Estado real del proyecto
| Parte | Estado |
|---|---|
| Scripts de construcción, configuración, branding, documentación | Escritos y con sintaxis comprobada |
| Imágenes Aurora (fondo, logo, GRUB, bienvenida) | Generadas y revisadas |
| **ISO** | **No construida todavía.** Se construye en GitHub Actions (el entorno donde se desarrolló no tiene `xorriso`, `debootstrap` ni `mksquashfs`, ni permite instalarlos) |
| Instalador Calamares | Configurado, **sin probar** |
| Arranque en BIOS/UEFI | **Sin probar**; sin Secure Boot |

## Estructura
```
build/build.sh            Construcción completa (debootstrap → squashfs → grub-mkrescue)
build/chroot-setup.sh     Configuración dentro del sistema (paquetes, idioma, KDE, Calamares)
config/packages.list      Paquetes instalados
config/grub/grub.cfg      Menú de arranque
config/kde, sddm, skel    Tema oscuro, SDDM, fondo Aurora por usuario
config/calamares/         Instalador: secuencia, módulos, branding Aurora
branding/                 Generador de imágenes (Pillow)
scripts/validate-iso.sh   Comprueba que la ISO existe y tiene BIOS+UEFI, kernel, initrd y squashfs
.github/workflows/        Construcción automática gratuita
docs/                     Instrucciones en español (Windows)
```

## Construir
- **Sin instalar nada:** sigue `docs/INSTRUCCIONES_WINDOWS.md` (GitHub Actions).
- **En un Ubuntu 24.04 propio:** `sudo ./build/build.sh` (necesita ~15 GB libres y red).

Resultado: `out/AaronOS-1.0-Aurora-amd64.iso` y su `.sha256`.

## Licencia
Los scripts y el branding de este proyecto son libres de usar. Los paquetes de Ubuntu y KDE mantienen sus licencias.
