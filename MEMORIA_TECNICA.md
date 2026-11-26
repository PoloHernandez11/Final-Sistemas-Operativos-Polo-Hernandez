# Memoria Técnica – Trabajo Final de Sistemas Operativos

## 1. Introducción

El proyecto consiste en un conjunto de scripts en **Bash** que automatizan tareas comunes de administración de un sistema GNU/Linux. Un script principal (`menu.sh`) muestra un menú interactivo con colores, y cada opción ejecuta el script de la tarea elegida.

### Tareas automatizadas

| Opción | Script | Qué hace |
|---|---|---|
| 1 | `scripts/backup.sh` | Comprime un directorio en un `.tar.gz` con fecha y hora en el nombre, y borra los backups con más de N días. |
| 2 | `scripts/informe_recursos.sh` | Muestra el uso actual de CPU, memoria RAM y disco, y lo agrega a un archivo log. |
| 3 | `scripts/control_disco.sh` | Revisa el porcentaje de ocupación de cada partición y registra una ALERTA si supera un umbral configurable. |
| 4 | — | Sale del programa. |

Además se implementaron dos **tareas extra**:
- **Validación de entrada** en el menú (si se ingresa algo que no es 1-4 se muestra un mensaje de error).
- **Archivo de configuración** (`config.conf`) para cambiar parámetros sin editar el código.

## 2. Requisitos técnicos

- Sistema operativo GNU/Linux (Ubuntu, Debian o similar).
- Intérprete **Bash**.
- Comandos utilizados (todos vienen instalados en una distribución estándar):
  - `tar` – crear archivos comprimidos.
  - `find` – buscar archivos por nombre y antigüedad.
  - `top` – uso de CPU.
  - `free` – uso de memoria.
  - `df` – uso de disco.
  - `awk`, `grep`, `tail`, `tee`, `wc` – procesar texto.
  - `date` – fecha y hora para los nombres de archivo y los logs.
- Permisos de escritura en la carpeta del proyecto (para `backups/` y `logs/`).
- No se necesitan permisos de administrador (root).

## 3. Desarrollo

### 3.1 Estructura

```
menu.sh  ──► scripts/backup.sh
         ──► scripts/informe_recursos.sh
         ──► scripts/control_disco.sh
                    │
                    └── todos leen config.conf y escriben en logs/
```

### 3.2 Archivo de configuración (`config.conf`)

Es un archivo con variables de Bash (`NOMBRE=valor`). Cada script lo carga con:

```bash
source config.conf
```

`source` ejecuta el archivo dentro del script actual, entonces las variables quedan disponibles. Así, para cambiar por ejemplo el umbral de disco, solo se edita `UMBRAL_DISCO=80`.

### 3.3 Menú principal (`menu.sh`)

- `cd "$(dirname "$0")"`: `$0` es la ruta del script; `dirname` se queda con la carpeta. Así el script funciona aunque se lo ejecute desde otro directorio.
- **Colores**: se usan códigos de escape ANSI guardados en variables (`ROJO='\e[31m'`, `NC='\e[0m'`) y se imprimen con `echo -e` (la `-e` hace que se interpreten los `\e`).
- **Función** `mostrar_menu`: limpia la pantalla (`clear`) y dibuja las opciones.
- **Bucle** `while true`: repite el menú hasta que el usuario elija salir.
- `read -p "texto" opcion`: muestra un mensaje y guarda lo que escribe el usuario en la variable `opcion`.
- **`case`**: según el valor de `opcion` ejecuta el script correspondiente con `bash scripts/...`. La opción `4` hace `exit 0` (termina sin error) y `*)` atrapa cualquier otro valor → **validación de entrada**.

### 3.4 Tarea 1 – Backup (`backup.sh`)

1. Verifica que el directorio exista: `if [ ! -d "$DIR_ORIGEN" ]` (`-d` = es un directorio, `!` = negación).
2. Arma el nombre con la fecha: `date '+%Y-%m-%d_%H-%M-%S'` → `backup_2026-11-26_13-42-30.tar.gz`.
3. Comprime: `tar -czf archivo.tar.gz directorio` (`c` crear, `z` gzip, `f` archivo).
4. Borra los viejos: `find backups -name "backup_*.tar.gz" -mtime +7 -print -delete`
   - `-mtime +7`: modificados hace más de 7 días.
   - `-delete`: los elimina. `-print | wc -l`: cuenta cuántos se borraron.
5. Registra todo en `logs/backup.log` con la función `registrar`, que agrega (`>>`) una línea con fecha y hora.

### 3.5 Tarea 2 – Informe de recursos (`informe_recursos.sh`)

- `export LC_ALL=C`: fuerza el idioma inglés en la salida de los comandos para que el formato sea siempre el mismo (por ejemplo `Mem:` y no `Memoria:`, y decimales con punto).
- **CPU**: `top -bn1 | grep "Cpu(s)" | awk '{print 100 - $8}'`. La columna 8 es el porcentaje *idle* (ocioso); el uso es 100 menos eso.
- **Memoria**: `free -m` muestra MB; en la línea `Mem:` la columna 2 es el total y la 3 lo usado. `awk` calcula el porcentaje.
- **Disco**: `df -h --output=used,size,pcent /` muestra usado, tamaño y porcentaje de la partición raíz.
- El informe se arma entre llaves `{ ... }` y se envía con un *pipe* a `tee -a`, que lo **muestra en pantalla y lo agrega al log** al mismo tiempo.

### 3.6 Tarea 3 – Control de disco (`control_disco.sh`)

- `df --output=pcent,target -x tmpfs -x devtmpfs -x squashfs`: lista porcentaje de uso y punto de montaje de cada partición, excluyendo sistemas de archivos virtuales (que no son discos reales).
- `tail -n +2`: saltea el encabezado.
- `while read -r porcentaje montaje`: recorre cada línea y guarda cada columna en una variable.
- `${porcentaje%\%}`: quita el símbolo `%` del final (por ejemplo `55%` → `55`) para poder comparar números.
- `[ "$uso" -ge "$UMBRAL_DISCO" ]`: `-ge` = mayor o igual. Si se cumple, se muestra en rojo y se escribe **ALERTA** en `logs/control_disco.log`; si no, **OK** en verde.

### 3.7 Logs

Cada tarea escribe en su propio archivo dentro de `logs/`, siempre con fecha y hora, usando `>>` (agregar al final sin borrar lo anterior).

## 4. Pruebas y validación

| Prueba | Cómo hacerla | Resultado esperado |
|---|---|---|
| Opción inválida | En el menú escribir `9` o `hola` | Mensaje rojo "Opción inválida" y vuelve al menú. |
| Salir | Opción `4` | Mensaje de despedida y termina. |
| Backup | Opción `1` | Se crea `backups/backup_FECHA.tar.gz` y una línea OK en `logs/backup.log`. |
| Contenido del backup | `tar -tzf backups/backup_*.tar.gz` | Lista los archivos de `datos_prueba/`. |
| Borrado de backups viejos | `touch -d "10 days ago" backups/backup_viejo.tar.gz` y luego opción `1` | Informa "Backups antiguos eliminados: 1" y el archivo ya no está. |
| Directorio inexistente | Poner `DIR_ORIGEN="no_existe"` en `config.conf` y opción `1` | Mensaje de error rojo y línea ERROR en el log. |
| Informe | Opción `2` | Muestra CPU, memoria y disco, y lo agrega a `logs/informe_recursos.log`. |
| Disco sin alerta | Opción `3` con `UMBRAL_DISCO=80` (disco al 55 %) | "OK: / está al 55%". |
| Disco con alerta | Cambiar a `UMBRAL_DISCO=50` y opción `3` | "ALERTA: / está al 55%" en rojo y en el log. |

Resultados obtenidos en las pruebas:

```
$ ./scripts/backup.sh
Respaldando el directorio: datos_prueba
Backup creado correctamente: backups/backup_2026-11-26_13-42-32.tar.gz
Backups antiguos eliminados (más de 7 días): 1

$ ./scripts/control_disco.sh        (UMBRAL_DISCO=50)
Umbral configurado: 50%
ALERTA: / está al 55%
Resultado guardado en logs/control_disco.log

$ cat logs/control_disco.log
2026-11-26 13:42:54 - Control de disco (umbral 80%)
   OK     - / al 55%
2026-11-26 13:42:54 - Control de disco (umbral 50%)
   ALERTA - / al 55%
```

## 5. Reflexiones finales

**Dificultades encontradas**
- La salida de comandos como `free` y `top` cambia según el idioma del sistema (por ejemplo `Mem:` vs `Memoria:`, o decimales con coma). Se resolvió con `export LC_ALL=C`.
- Leer las columnas de `df` falla si el nombre del dispositivo tiene espacios. Se resolvió pidiéndole a `df` solo las columnas necesarias con `--output`.
- Las rutas relativas fallaban si el script se ejecutaba desde otra carpeta. Se resolvió con `cd "$(dirname "$0")"`.

**Posibles mejoras**
- Programar las tareas con `cron` para que se ejecuten solas (por ejemplo, un backup diario).
- Enviar las alertas de disco por correo.
- Agregar más tareas del listado (monitoreo de servicios, búsqueda de archivos grandes).
- Permitir elegir el directorio a respaldar desde el menú.
