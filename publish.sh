#!/usr/bin/env bash
# Publica este repositorio en GitHub.
# Uso: ./publish.sh TU_USUARIO_GITHUB
#
# - Reemplaza el marcador TU_USUARIO de README, landing e instalador.
# - Inicializa git, crea el commit y configura el remoto.
# - Si tienes `gh` autenticado, crea el repositorio y hace push automatico.
set -euo pipefail

USER="${1:-}"
if [ -z "$USER" ]; then
    echo "Uso: $0 TU_USUARIO_GITHUB" >&2
    exit 1
fi

REPO="rei-ice-dotfiles"
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$DIR"

echo "→ Ajustando URLs para $USER ..."
for f in README.md docs/index.html install.sh; do
    [ -f "$f" ] && sed -i "s/TU_USUARIO/$USER/g" "$f"
done

if [ ! -d .git ]; then
    git init -b main
fi

git add -A
if ! git diff --cached --quiet; then
    git -c user.name="${GIT_AUTHOR_NAME:-$USER}" \
        -c user.email="${GIT_AUTHOR_EMAIL:-$USER@users.noreply.github.com}" \
        commit -m "REI ICE // MAGI SYSTEM: dotfiles para CachyOS/Arch y Nobara/Fedora"
    echo "→ Commit creado."
else
    echo "→ No hay cambios que commitear."
fi

if git remote get-url origin >/dev/null 2>&1; then
    git remote set-url origin "https://github.com/$USER/$REPO.git"
else
    git remote add origin "https://github.com/$USER/$REPO.git"
fi

if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
    echo "→ Creando repositorio con gh ..."
    gh repo create "$USER/$REPO" --public --source=. --remote=origin --push \
        || git push -u origin main
    echo "✓ Listo: https://github.com/$USER/$REPO"
    echo "  GitHub Pages: Settings → Pages → Source: main /docs"
else
    cat <<EOF

✓ Repositorio preparado localmente.

  Crea el repositorio vacio en https://github.com/new
  (nombre: $REPO, sin README ni licencia) y luego:

    git push -u origin main

  Para publicar la landing:
    Settings → Pages → Source: Deploy from a branch → main /docs

  Tu comando de instalacion sera:
    bash -c "\$(curl -fsSL https://raw.githubusercontent.com/$USER/$REPO/main/install.sh)"
EOF
fi
