# Subir el proyecto con Git (alternativa a arrastrar archivos)

Con GitHub CLI o Git instalado en Windows, desde la carpeta `AaronOS` descomprimida:

```
git init
git add -A
git commit -m "AarónOS 1.0 Aurora"
git branch -M main
git remote add origin https://github.com/TU_USUARIO/AaronOS.git
git push -u origin main
```

Esto sí sube la carpeta `.github/workflows`, necesaria para la construcción automática.
