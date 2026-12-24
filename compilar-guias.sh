#!/usr/bin/env bash
# Genera los PDF de las guías con el formato oficial del INER.
# Entradas: las guías en markdown, iner-header.tex y la hoja membretada y
#           las fuentes del repositorio iner-admin (rutas en iner-header.tex).
# Salidas:  un PDF por cada guía, junto a su fuente.
# Requiere: pandoc y lualatex.
# Uso: ./compilar-guias.sh                 (las dos guías de este repositorio)
#      ./compilar-guias.sh /ruta/guia.md   (otra guía con el mismo formato)
set -euo pipefail
aqui="$(cd "$(dirname "$0")" && pwd)"

compilar() {
  pandoc "$1.md" -o "$1.pdf" --pdf-engine=lualatex -H "$aqui/iner-header.tex" \
    -V papersize=letter -V fontsize=10pt -V monofont=Menlo \
    -V geometry:top=4cm,bottom=3.8cm,footskip=0.9cm,left=2.3cm,right=2.3cm \
    -V colorlinks=true
}

if [ $# -eq 0 ]; then
  set -- "$aqui/CONVENCIONES.md" "$aqui/LABBIC-como-trabajamos.md"
fi
procesos=()
for guia in "$@"; do
  compilar "${guia%.md}" & procesos+=($!)
done
for p in "${procesos[@]}"; do wait "$p"; done
echo "PDF generados."
