#!/usr/bin/env bash
# Genera los PDF de las guías con el formato oficial del INER.
# Entradas: CONVENCIONES.md, LABBIC-*.md, iner-header.tex y la hoja membretada y
#           las fuentes del repositorio iner-admin (rutas en iner-header.tex).
# Salidas:  un PDF por cada guía, junto a su fuente.
# Requiere: pandoc y lualatex.   Uso: ./compilar-guias.sh
set -euo pipefail
cd "$(dirname "$0")"

compilar() {
  pandoc "$1.md" -o "$1.pdf" --pdf-engine=lualatex -H iner-header.tex \
    -V papersize=letter -V fontsize=10pt -V monofont=Menlo \
    -V geometry:top=4cm,bottom=3.8cm,footskip=0.9cm,left=2.3cm,right=2.3cm \
    -V colorlinks=true
}

procesos=()
for guia in CONVENCIONES LABBIC-como-trabajamos LABBIC-guia-interna; do
  compilar "$guia" & procesos+=($!)
done
for p in "${procesos[@]}"; do wait "$p"; done
echo "PDF generados."
