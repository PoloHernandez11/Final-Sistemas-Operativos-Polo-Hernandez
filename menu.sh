#!/bin/bash
# ==========================================================
#  menu.sh - Script principal con menú interactivo
#  Cada opción ejecuta el script de la tarea correspondiente.
# ==========================================================

# Nos paramos en la carpeta donde está este script,
# así las rutas relativas (scripts/, logs/) siempre funcionan.
cd "$(dirname "$0")" || exit 1

# Colores (códigos de escape ANSI)
ROJO='\e[31m'
VERDE='\e[32m'
AMARILLO='\e[33m'
AZUL='\e[34m'
NC='\e[0m'   # NC = No Color (vuelve al color normal)

# Función que dibuja el menú en pantalla
mostrar_menu() {
    clear
    echo -e "${AZUL}=========================================${NC}"
    echo -e "${AZUL}    TRABAJO FINAL - SISTEMAS OPERATIVOS  ${NC}"
    echo -e "${AZUL}=========================================${NC}"
    echo -e "${AMARILLO}1)${NC} Hacer backup de un directorio"
    echo -e "${AMARILLO}2)${NC} Informe de uso de CPU, memoria y disco"
    echo -e "${AMARILLO}3)${NC} Controlar espacio en disco (alertas)"
    echo -e "${AMARILLO}4)${NC} Salir"
    echo -e "${AZUL}=========================================${NC}"
}

# Bucle infinito: el menú se repite hasta que el usuario elige "Salir"
while true; do
    mostrar_menu
    read -p "Elija una opción [1-4]: " opcion

    case $opcion in
        1) bash scripts/backup.sh ;;
        2) bash scripts/informe_recursos.sh ;;
        3) bash scripts/control_disco.sh ;;
        4) echo -e "${VERDE}Saliendo del programa. ¡Hasta luego!${NC}"
           exit 0 ;;
        *) echo -e "${ROJO}Opción inválida. Debe ingresar un número del 1 al 4.${NC}" ;;
    esac

    echo
    read -p "Presione Enter para volver al menú..."
done
