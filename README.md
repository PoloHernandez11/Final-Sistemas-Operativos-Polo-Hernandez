# Automatización de tareas con Bash

Trabajo Final de **Sistemas Operativos** – Tecnicatura Superior en Desarrollo de Software (Instituto IDRA).

## Descripción

Script en Bash con un **menú interactivo** que automatiza tres tareas de administración de un sistema GNU/Linux:

1. **Backup**: comprime un directorio en un archivo `.tar.gz` y borra los backups antiguos.
2. **Informe de recursos**: muestra el uso actual de CPU, memoria y disco y lo guarda en un log.
3. **Control de disco**: revisa el porcentaje de ocupación de las particiones y genera una alerta en el log si se supera un umbral.

Los parámetros (directorios, días, umbral) se cambian desde el archivo `config.conf`, sin tocar el código.

## Estructura del proyecto

```
proyecto-final/
├── menu.sh                    # Script principal (menú)
├── config.conf                # Archivo de configuración
├── scripts/
│   ├── backup.sh              # Tarea 1
│   ├── informe_recursos.sh    # Tarea 2
│   └── control_disco.sh       # Tarea 3
├── datos_prueba/              # Carpeta de ejemplo para probar el backup
├── logs/                      # Acá se guardan los logs
├── MEMORIA_TECNICA.md         # Documentación técnica
├── README.md
└── LICENSE
```

## Requisitos

- Sistema GNU/Linux (probado para Ubuntu/Debian)
- Bash
- Comandos: `tar`, `find`, `top`, `free`, `df`, `awk` (vienen instalados por defecto)

## Uso

1. Clonar el repositorio:
   ```bash
   git clone https://github.com/PoloHernandez11/Final-Sistemas-Operativos-Polo-Hernandez.git
   cd Final-Sistemas-Operativos-Polo-Hernandez
   ```
2. Dar permisos de ejecución:
   ```bash
   chmod +x menu.sh scripts/*.sh
   ```
3. Ejecutar el menú:
   ```bash
   ./menu.sh
   ```
4. Elegir una opción escribiendo el número y presionando Enter.

### Ejemplos

```
=========================================
    TRABAJO FINAL - SISTEMAS OPERATIVOS
=========================================
1) Hacer backup de un directorio
2) Informe de uso de CPU, memoria y disco
3) Controlar espacio en disco (alertas)
4) Salir
=========================================
Elija una opción [1-4]: 2
========================================
Informe del sistema - 2026-11-26 13:43:12
========================================
CPU     : 4.6% en uso
Memoria : 2450 MB usados de 7820 MB (31.3%)
Disco / : 122G usados de 223G (55%)
```

También se puede ejecutar cada tarea por separado:

```bash
./scripts/backup.sh
./scripts/informe_recursos.sh
./scripts/control_disco.sh
```

### Configuración

Editar `config.conf`. Por ejemplo, para respaldar otra carpeta y alertar desde el 90 %:

```bash
DIR_ORIGEN="/home/usuario/Documentos"
UMBRAL_DISCO=90
```

## Cómo colaborar

1. Hacer un *fork* del repositorio.
2. Crear una rama para el cambio: `git checkout -b mejora/nombre-mejora`
3. Hacer commit de los cambios: `git commit -m "Descripción del cambio"`
4. Subir la rama: `git push origin mejora/nombre-mejora`
5. Abrir un *Pull Request*.

También se pueden reportar errores o sugerencias abriendo un *issue*.

## Licencia

Distribuido bajo la Licencia MIT. Ver el archivo [LICENSE](LICENSE).
