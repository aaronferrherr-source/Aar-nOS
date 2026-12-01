# Cómo obtener y probar AarónOS desde Windows

No necesitas instalar Ubuntu ni ninguna máquina virtual Linux para **construir** la ISO:
la construye GitHub gratis en sus servidores. Solo necesitas una cuenta de GitHub.

## Parte 1 · Construir la ISO (una sola vez, ~10 minutos de clics)

1. Entra en <https://github.com> e inicia sesión (o crea una cuenta gratuita).
2. Pulsa **New repository**. Nombre: `AaronOS`. Márcalo como **Public**
   (los servidores de construcción son gratuitos e ilimitados solo en repos públicos).
3. En el repositorio vacío pulsa **uploading an existing file** y arrastra el
   **contenido** de la carpeta `AaronOS` (descomprime el ZIP antes).
   Importante: debe subirse también la carpeta oculta `.github`. Si el navegador no
   la sube, usa GitHub Desktop o `git push` (ver `docs/SUBIR_CON_GIT.md`).
4. Ve a la pestaña **Actions** → **Construir AarónOS ISO** → **Run workflow**.
5. Espera (entre 30 y 60 minutos). Si algo falla, abre la ejecución en rojo y copia
   el final del registro: con eso se puede corregir.
6. Al terminar, entra en la ejecución y descarga **AaronOS-ISO** (sección *Artifacts*).
   Obtendrás un ZIP con la ISO y su suma SHA-256.

### Opción para publicar una Release (descarga directa)
Crea una etiqueta `v1.0` (Releases → Draft a new release → Tag `v1.0`). Se vuelve a construir
y aparece en Releases. Si la ISO supera 2 GiB se divide en trozos `.part00`, `.part01`…;
únelos en Windows con **cmd** (en la carpeta de descarga):

```
copy /b AaronOS-1.0-Aurora-amd64.iso.part00 + AaronOS-1.0-Aurora-amd64.iso.part01 AaronOS-1.0-Aurora-amd64.iso
```
(añade `+ ...part02` si hay más trozos.)

## Parte 2 · Comprobar la ISO

En PowerShell, en la carpeta de la ISO:
```
Get-FileHash .\AaronOS-1.0-Aurora-amd64.iso -Algorithm SHA256
```
Compara con el contenido del archivo `.sha256`.

## Parte 3 · Probarla en Windows (sin tocar tu disco)

**Opción A: VirtualBox (gratis, la más sencilla)**
1. Instala VirtualBox desde virtualbox.org.
2. *Nueva*: Tipo Linux, versión *Ubuntu (64-bit)*, 4 GB de RAM, 2+ CPU, disco de 25 GB.
3. En *Configuración → Sistema* marca **Habilitar EFI** (la ISO arranca en BIOS y UEFI; con EFI es más realista).
4. En *Almacenamiento* inserta la ISO en la unidad óptica y arranca.
5. Elige «AarónOS Aurora (sesión en vivo)». Si la pantalla queda en negro, usa «gráficos seguros».

**Opción B: llevarla a un pendrive**
1. Descarga **Rufus** (rufus.ie), elige la ISO y modo **DD** o **Imagen ISO**.
2. Arranca el PC desde el USB. La opción de Secure Boot debe estar **desactivada** (la ISO no usa shim firmado).

## Limitaciones que debes conocer
- Sin Secure Boot (necesita desactivarlo en el firmware).
- El instalador Calamares está configurado pero **no ha sido probado** en una instalación completa.
- El navegador incluido es Falkon (Firefox en Ubuntu es un paquete snap y no funciona en la imagen).
