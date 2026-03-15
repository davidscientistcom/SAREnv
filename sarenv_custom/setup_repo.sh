#!/usr/bin/env bash

# Script de ayuda para configurar remotos y mantener el repositorio sincronizado.
# Úsalo desde la raíz del repositorio (donde está .git).

set -euo pipefail

# Configuración por defecto.
FORK_URL="https://github.com/davidscientistcom/SAREnv.git"
UPSTREAM_URL="https://github.com/namurproject/SAREnv.git"

# Permite anular con variables de entorno.
FORK_URL=${FORK_URL:-$FORK_URL}
UPSTREAM_URL=${UPSTREAM_URL:-$UPSTREAM_URL}

# Parámetros opcionales
BRANCH=""

# Parsear parámetros (opcional)
while [[ $# -gt 0 ]]; do
  case "$1" in
    -b|--branch)
      BRANCH="$2"
      shift 2
      ;;
    -h|--help)
      cat <<'HELP'
Uso: ./sarenv_custom/setup_repo.sh [opciones]

Opciones:
  -b, --branch <nombre>   Crear/usar una rama basada en upstream/main y pushearla a origin.
  -h, --help              Muestra este mensaje de ayuda.
HELP
      exit 0
      ;;
    *)
      echo "Opción desconocida: $1" >&2
      exit 1
      ;;
  esac
done

# Determinar la raíz del repositorio (puede ejecutarse desde cualquier carpeta).
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd)"
REPO_ROOT="$(git -C "$SCRIPT_DIR" rev-parse --show-toplevel 2>/dev/null || true)"

if [[ -z "$REPO_ROOT" ]]; then
  echo "ERROR: No se encontró un repositorio git. Ejecuta este script desde dentro de un repositorio." >&2
  exit 1
fi

cd "$REPO_ROOT"

# Configurar remotos
if git remote get-url origin >/dev/null 2>&1; then
  echo "Configurando origin → $FORK_URL"
  git remote set-url origin "$FORK_URL"
else
  echo "Creando origin → $FORK_URL"
  git remote add origin "$FORK_URL"
fi

if git remote get-url upstream >/dev/null 2>&1; then
  echo "Configurando upstream → $UPSTREAM_URL"
  git remote set-url upstream "$UPSTREAM_URL"
else
  echo "Creando upstream → $UPSTREAM_URL"
  git remote add upstream "$UPSTREAM_URL"
fi

# Evitar que Git LFS intente descargar archivos grandes automáticamente (smudge).
export GIT_LFS_SKIP_SMUDGE=1
if command -v git-lfs >/dev/null 2>&1; then
  git lfs install --skip-smudge >/dev/null 2>&1 || true
fi

# Evitar que el checkout reemplace los datos locales en sarenv_dataset/ y results/.
# Esto mantiene esos directorios fuera del flujo de checkout, para que no se sobreescriban.
git config core.sparseCheckout true
cat > .git/info/sparse-checkout <<'EOF'
/*
!/sarenv_dataset/
!/results/
EOF

# Sincronizar información de remotos
git fetch origin --prune
git fetch upstream --prune

# Si se solicita, crea/establece una rama y la pushea a origin
if [[ -n "${BRANCH-}" ]]; then
  echo
  echo "=== Creando/actualizando rama '$BRANCH' basada en upstream/main ==="

  # Evitar que el checkout falle si hay cambios locales en archivos rastreados.
  # Solo hacemos stash de cambios rastreados; no tocamos archivos no rastreados (p.ej. datasets locales).
  stash_id=""
  if ! git diff --quiet --ignore-submodules || ! git diff --cached --quiet; then
    echo "Guardando cambios locales rastreados en stash temporal..."
    stash_id=$(git stash push -m "setup_repo auto-stash" || true)
  fi

  # Asegurarse de tener la última versión de upstream/main
  git fetch upstream --prune

  if git show-ref --verify --quiet "refs/heads/$BRANCH"; then
    echo "Cambiando a la rama existente: $BRANCH"
    git checkout "$BRANCH"
  else
    echo "Creando rama nueva $BRANCH desde upstream/main"
    git checkout -b "$BRANCH" upstream/main
  fi

  echo "Pusheando $BRANCH a origin..."
  git push -u origin "$BRANCH" || true

  if [[ -n "$stash_id" ]]; then
    echo "Restaurando cambios locales desde el stash..."
    git stash pop || true
  fi
fi

cat <<'EOF'

✅ Remotos configurados.

Para sincronizar tu branch main con upstream (se perderán cambios locales no comprometidos):
  git checkout main
  git fetch upstream
  git reset --hard upstream/main

Para trabajar en tu rama personal:
  git checkout -b mi-personalizacion
  git push -u origin mi-personalizacion

Para automatizar la creación de tu rama y subirla al fork, ejecuta:
  ./sarenv_custom/setup_repo.sh --branch mi-personalizacion

EOF
