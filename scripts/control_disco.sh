#!/bin/bash
# ==========================================================
#  Tarea 3: Control del espacio en disco.
#           Revisa el % de ocupación de cada partición y
#           genera una ALERTA en el log si supera el umbral.
# ==========================================================

cd "$(dirname "$0")/.." || exit 1
source config.conf

ROJO='\e[31m'
VERDE='\e[32m'
NC='\e[0m'

export LC_ALL=C
LOG="$DIR_LOGS/control_disco.log"
mkdir -p "$DIR_LOGS"

echo "Umbral configurado: ${UMBRAL_DISCO}%"
echo "$(date '+%Y-%m-%d %H:%M:%S') - Control de disco (umbral ${UMBRAL_DISCO}%)" >> "$LOG"

# df --output=pcent,target: muestra solo 2 columnas,
#    el porcentaje de uso y dónde está montada la partición
# -x: excluye sistemas de archivos virtuales (no son discos reales)
# tail -n +2: saltea la primera línea (el encabezado)
# while read: lee cada línea y guarda cada columna en una variable
df --output=pcent,target -x tmpfs -x devtmpfs -x squashfs | tail -n +2 | while read -r porcentaje montaje; do

    # porcentaje viene como "45%": le sacamos el símbolo % para poder comparar
    uso=${porcentaje%\%}

    # -ge = mayor o igual (greater or equal)
    if [ "$uso" -ge "$UMBRAL_DISCO" ]; then
        echo -e "${ROJO}ALERTA: $montaje está al ${uso}%${NC}"
        echo "   ALERTA - $montaje al ${uso}%" >> "$LOG"
    else
        echo -e "${VERDE}OK: $montaje está al ${uso}%${NC}"
        echo "   OK     - $montaje al ${uso}%" >> "$LOG"
    fi
done

echo "Resultado guardado en $LOG"
