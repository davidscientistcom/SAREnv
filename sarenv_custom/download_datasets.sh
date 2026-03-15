#!/usr/bin/env bash

# Script para generar/descargar los datos necesarios (sarenv_dataset/).
#
# Nota: Este repositorio evita subir datasets enormes a git, por lo que no se
# pueden recuperar automáticamente desde el remote cuando se clona.
# Este script genera los datos localmente usando el código del proyecto.
#
# Úsalo desde la raíz del repositorio:
#   ./sarenv_custom/download_datasets.sh

set -euo pipefail

if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "ERROR: Este script debe ejecutarse dentro de un repositorio git." >&2
  exit 1
fi

# Asegurarse de que estamos en la raíz del repo
REPO_ROOT=$(git rev-parse --show-toplevel)
cd "$REPO_ROOT"

# Instalar dependencias si no están instaladas
if [[ -f requirements.txt ]]; then
  echo "Instalando dependencias (si hace falta) ..."
  python -m pip install -r requirements.txt
fi

# Ejecutar la generación de datos
echo "Generando datasets en sarenv_dataset/..."
python data/export_all_data.py

echo "Datos generados en sarenv_dataset/."
