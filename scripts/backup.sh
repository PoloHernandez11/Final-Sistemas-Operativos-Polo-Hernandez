#!/bin/bash
# ==========================================================
#  Tarea 1: Backup de un directorio en un archivo comprimido
#           y eliminación de backups antiguos.
# ==========================================================

# Nos paramos en la carpeta del proyecto (una carpeta arriba de scripts/)
cd "$(dirname "$0")/.." || exit 1

# Cargamos las variables del archivo de configuración
source config.conf

ROJO='\e[31m'
VERDE='\e[32m'
NC='\e[0m'

LOG="$DIR_LOGS/backup.log"
mkdir -p "$DIR_BACKUPS" "$DIR_LOGS"   # -p: crea la carpeta solo si no existe

# Función para escribir una línea en el log con fecha y hora
registrar() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" >> "$LOG"
}

echo "Respaldando el directorio: $DIR_ORIGEN"

# 1) Verificamos que el directorio a respaldar exista
if [ ! -d "$DIR_ORIGEN" ]; then
    echo -e "${ROJO}Error: el directorio '$DIR_ORIGEN' no existe.${NC}"
    registrar "ERROR - No existe el directorio $DIR_ORIGEN"
    exit 1
fi

# 2) Armamos el nombre del archivo con la fecha y hora actual
FECHA=$(date '+%Y-%m-%d_%H-%M-%S')
ARCHIVO="$DIR_BACKUPS/backup_$FECHA.tar.gz"

# 3) Comprimimos el directorio con tar
#    -c crear, -z comprimir con gzip, -f nombre del archivo
if tar -czf "$ARCHIVO" "$DIR_ORIGEN"; then
    echo -e "${VERDE}Backup creado correctamente: $ARCHIVO${NC}"
    registrar "OK - Backup creado: $ARCHIVO"
else
    echo -e "${ROJO}Error al crear el backup.${NC}"
    registrar "ERROR - Falló la creación del backup"
    exit 1
fi

# 4) Borramos los backups con más de DIAS_BACKUP días de antigüedad
#    -mtime +N = archivos modificados hace más de N días
#    -print los muestra, -delete los borra, wc -l cuenta cuántos fueron
CANTIDAD=$(find "$DIR_BACKUPS" -name "backup_*.tar.gz" -mtime +"$DIAS_BACKUP" -print -delete | wc -l)

echo "Backups antiguos eliminados (más de $DIAS_BACKUP días): $CANTIDAD"
registrar "INFO - Se eliminaron $CANTIDAD backups antiguos"
