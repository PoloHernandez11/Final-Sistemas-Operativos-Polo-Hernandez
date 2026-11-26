#!/bin/bash
# ==========================================================
#  Tarea 2: Informe del uso actual de CPU, memoria y disco.
#           Se muestra en pantalla y se guarda en un log.
# ==========================================================

cd "$(dirname "$0")/.." || exit 1
source config.conf

VERDE='\e[32m'
NC='\e[0m'

# Forzamos el idioma inglés para que la salida de los comandos
# siempre tenga el mismo formato (ej: "Mem:" y no "Memoria:")
export LC_ALL=C

LOG="$DIR_LOGS/informe_recursos.log"
mkdir -p "$DIR_LOGS"

# --- CPU ---
# top -bn1: ejecuta top una sola vez (-n1) en modo texto (-b).
# En la línea "Cpu(s)" la columna 8 es el % "id" (idle = ocioso).
# Uso de CPU = 100 - ocioso
CPU=$(top -bn1 | grep "Cpu(s)" | awk '{print 100 - $8}')

# --- MEMORIA ---
# free -m muestra la memoria en MB. En la línea "Mem:":
# $2 = total, $3 = usada
MEMORIA=$(free -m | awk '/^Mem:/ {printf "%d MB usados de %d MB (%.1f%%)", $3, $2, $3*100/$2}')

# --- DISCO ---
# df -h / : espacio de la partición raíz en formato legible (G, M)
# --output=used,size,pcent: solo las columnas usado, tamaño y porcentaje
# NR==2 = segunda línea (la primera es el encabezado)
DISCO=$(df -h --output=used,size,pcent / | awk 'NR==2 {print $1 " usados de " $2 " (" $3 ")"}')

# Mostramos el informe y a la vez lo agregamos al log con tee -a
{
    echo "========================================"
    echo "Informe del sistema - $(date '+%Y-%m-%d %H:%M:%S')"
    echo "========================================"
    echo "CPU     : ${CPU}% en uso"
    echo "Memoria : $MEMORIA"
    echo "Disco / : $DISCO"
    echo
} | tee -a "$LOG"

echo -e "${VERDE}Informe guardado en $LOG${NC}"
