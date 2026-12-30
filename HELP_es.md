# GCM - Gamepad Config Manager

Marcelo Marino - 2026.12.31

Script para gestionar configuraciones de gamepads en 'MiSTer FPGA'.

Las configuraciones se guardan en SLOTS que pueden cargarse posteriormente, permitiendo múltiples configuraciones por gamepad y CORE.

El script se utiliza principalmente mediante gamepad.

El teclado solo es necesario para tareas de edición y configuración (explicadas en este HELP).

Gamepad se refiere a cualquier controlador (joystick, gamepad, teclado, etc.). Cualquier dispositivo usado como control puede ser gestionado.

En este tutorial, cada vez que nos refiramos a las carpetas '/media/fat/config/inputs' o 'smb://IP/sdcard/config/inputs', utilizaremos simplemente 'inputs'. Del mismo modo, para '/media/fat/Scripts' o 'smb://IP/sdcard/Scripts', utilizaremos simplemente 'Scripts'.

Ubicación del archivo HELP: 'Scripts/gcm/data/HELP_es.txt'

---

> Consejo: ¿Quieres empezar a usar GCM sin perder tiempo? Ve directamente a las secciones 6 y 8. ¡Pero no dejes de leer este HELP: contiene mucha información útil!

> Consejo: ¿Ya configuraste todo y solo quieres cargar tus SLOTS? Usa 'gamepad_config_loader.sh', la versión simplificada del GCM.

## ÍNDICE

- [1) Archivos de MiSTer](#1-archivos-de-mister)
- [2) El script GCM](#2-el-script-gcm)
- [3) Guía de uso del script](#3-guía-de-uso-del-script)
- [4) Funciones del script](#4-funciones-del-script)
- [5) Información del pie de página](#5-información-del-pie-de-página)
- [6) Guía rápida](#6-guía-rápida)
- [7) Información importante](#7-información-importante)
- [8) Diagrama de uso - Guía superrápida](#8-diagrama-de-uso---guía-superrápida)

## 1) Archivos de MiSTer

En MiSTer, los archivos de configuración de gamepads se encuentran en la carpeta 'inputs'.

Los archivos se identifican por los siguientes sufijos:

- v3 o v4, donde v4 es la última versión del archivo.

- v1 o jk (heredado), donde v1 es la última versión del archivo.

Este tutorial utilizará los formatos v3 y v1 en sus ejemplos, pero tanto MiSTer como GCM admiten todos ellos.

- Cuando un gamepad se conecta mediante USB, Bluetooth o 2.4G y se configura en el menú de MiSTer, en 'Define joystick buttons', se genera un archivo en la carpeta 'inputs'. Este archivo utiliza el prefijo 'input' seguido de un identificador único del gamepad (ejemplo: 1234_abcd) y el sufijo 'v3'. ejemplo: input_1234_abcd_v3.map

- Para las configuraciones del gamepad realizadas en el menú del CORE, en 'Define NombreDelCore buttons', tenemos el nombre del CORE, seguido del prefijo 'input', el identificador del gamepad (ejemplo: 1234_abcd) y el sufijo 'v3'. La diferencia es el nombre del CORE al principio del nombre del archivo. ejemplo: MSX_input_1234_abcd_v3.map

- También podemos tener reasignaciones de botones/teclas hechas en el menú del CORE, en 'Button/Key remap', donde tendremos el nombre del CORE, seguido del prefijo 'advanced_input', el identificador del gamepad (ejemplo: 1234_abcd) y el sufijo 'v1'. ejemplo: MSX_advanced_input_1234_abcd_v1.map

Todos los formatos de archivos .map:

- v3: input_1234_abcd_v3.map o MSX_input_1234_abcd_v3.map
- v4: input_1234_abcd_v4.map o MSX_input_1234_abcd_v4.map
- v1: MSX_advanced_input_1234_abcd_v1.map
- jk: MSX_input_1234_abcd_jk.map

Ejemplos:

1. input_1234_abcd_v3.map
2. Intellivision_input_1234_abcd_v3.map
3. MSX_advanced_input_1234_abcd_v1.map

### Archivo 1

Configuración realizada en MiSTer en 'Define joystick buttons':

```text
  input     - prefijo del archivo
  1234_abcd - ID del gamepad (hexadecimal)
  v3        - definiciones de los botones del joystick
  .map      - extensión
```

### Archivo 2

Configuración realizada en el menú del CORE 'Intellivision', en 'Define Intellivision buttons':

La única diferencia es el nombre del CORE 'Intellivision', que aparece como prefijo, seguido de 'input_1234_abcd_v3.map'.

El sufijo 'v3' indica que esta es una 'definición de los botones del joystick' para el CORE 'Intellivision'.

### Archivo 3

Configuración realizada en el menú del CORE 'MSX', en 'Button/Key remap':

En este caso, el prefijo es 'MSX_advanced_input' y el sufijo es 'v1', lo que indica que este es un 'remapeo de botones/teclas' para el CORE 'MSX'.

## 2) El script GCM

MiSTer solo guarda una configuración de gamepad por CORE.

El script GCM permite guardar estas configuraciones en SLOTS numerados, que pueden cargarse posteriormente.

Cada gamepad registrado puede tener múltiples CORES asociados, con diferentes configuraciones.

Funciona como un 'SAVE STATE' del gamepad, pudiendo incluir la 'definición de botones del joystick (v3)' y/o el 'mapeo de botones/teclas (jk, advanced_input_\*\_v1, o ambos)' para el CORE seleccionado, todo realizado automáticamente por el script.

```text
                            Estructura en árbol:
                 GAMEPAD_1                           GAMEPAD_2
                    |                                   |
         ___________|_________                          |
         |                   |                          |
       CORE_1              CORE_2                     CORE_1
         |                   |                          |
     ____|____       ________|________        __________|___________
     |       |       |       |       |        |      |      |      |
   SLOT_1  SLOT_2  SLOT_1  SLOT_2  SLOT_3  SLOT_1 SLOT_2 SLOT_3 SLOT_4
```

## 3) Guía de uso del script

Antes de cualquier cosa, debe configurar al menos un gamepad en MiSTer.

Para poder agregar un gamepad al script, es necesario tener al menos una configuración realizada mediante 'Define joystick buttons' en el menú de MiSTer. Al guardar esta configuración, se creará un archivo que contiene el ID del gamepad en la carpeta 'inputs'. Este archivo permite identificar el gamepad y dejarlo disponible para registrarlo en el script.

Para agregar un CORE al script, es necesario tener al menos una configuración realizada mediante 'Define CoreName buttons' y/o 'Button/Key remap' en el menú del CORE. Después de guardar una de estas configuraciones, se generará un archivo con el nombre del CORE, que será identificado por el script y permitirá agregarlo mediante el menú ADD/EASY. Esta es la forma más fácil de agregar un CORE al gamepad.

Otra forma de agregar un CORE es mediante el menú ADD/EXPERT. En este caso, no es necesario tener una configuración previa realizada en el CORE, pero es necesario conocer el nombre real del CORE, que deberá escribirse cuando se solicite. El script buscará en las carpetas configuradas en el menú FOLDERS y, si encuentra y valida el CORE, lo agregará al gamepad.

Debido a su complejidad, la carpeta Arcade no puede utilizarse en este modo. Para agregar CORES de Arcade, utilice el menú EASY. Para ello, basta con tener una configuración de gamepad ya creada para el CORE deseado.

En el siguiente ejemplo, suponemos que el gamepad fue configurado en MiSTer y también en el CORE de Intellivision.

### PASOS

1. Configure el gamepad en MiSTer en 'Define joystick buttons'.

2. Aún en MiSTer, configure este mismo gamepad en el menú del CORE. Por ejemplo, para 'Intellivision', pulse en 'Define Intellivision buttons'.

3. Abra este script GCM.

4. En el script, pulse en 'MANAGE(GAMEPADS)' y 'REGISTER'. Registre el gamepad.

5. En el 'MENU' inicial, pulse en 'ADD - AGREGAR CORE / EASY'. Seleccione el nombre del CORE, en este caso, 'Intellivision'.

6. Con el CORE ya agregado, pulse en el menú 'CORES' y seleccione el CORE 'Intellivision'.

7. En el 'CORE MENU', pulse en 'SAVE CONFIG - CORE --> NUEVO SLOT'.

La configuración actual para el gamepad 1234_abcd en el 'CORE Intellivision' se guardará en el 'SLOT 1'. En nuestro caso, la configuración identificada por el script fue solo 'definición de botones del joystick' (v3) y será identificada con la letra J.

Esta configuración de SLOT incluye dos archivos adicionales que pueden editarse para facilitar la identificación. La edición es opcional.

a) El primero es 'LAYOUTS - MAPA DE BOTONES', donde puede especificar la relación entre los botones del gamepad y los controles del CORE.

La primera línea puede editarse usando la configuración de botones, mientras que la segunda línea sirve como referencia predeterminada.

INFO: 'El control de 'Intellivision' también incluye un teclado numérico, además del direccional y los botones de acción.'

Ejemplo: Pantalla de edición 'LAYOUTS - [EDITAR] MAPA DE BOTONES (SLOT 1)':

```text
┌────────────────────────────────────────────────────────────────┐
│                                                                │
│ ← ↓ ↑ →  L U R  3 4 5  1  2          EN CL    A B C = Accion   │
│ ← ↓ ↑ →  A B C  X Y Z  L1 R1  B1 B2  ST SL |------ OTROS -----|│
│                                                                │
└────────────────────────────────────────────────────────────────┘
```

Obs.: En los ejemplos, usaremos un control 8BitDo M30 y la TAG 'Mega/Saturn', que tiene un LAYOUT adecuado para este control.

TAG del control de Mega/Saturn:

```text
    ← ↓ ↑ →  A B C  X Y Z  L1 R1  B1 B2  ST SL
```

(Puedes elegir la TAG que mejor se adapte a tu gamepad.)

En las TAGs, ST = Start y SL = Select.

Puedes editar tu propia TAG y usar los símbolos que prefieras.

EN = ENTER en el control de Intellivision\
CL = CLEAR en el control de Intellivision

b) El segundo es 'GAMES - LISTA DE JUEGOS', donde puede editar los juegos asociados a la configuración del 'SLOT 1'.

Cada nombre de juego debe estar en una línea separada.

Ejemplo: Pantalla de edición 'GAMES - [EDITAR] LISTA DE JUEGOS (SLOT 1)':

```text
┌───────────────────────────────────────────────────────────────────────┐
│                                                                       │
│  Burgertime                                                           │
│  Bump'n'Jump                                                          │
│                                                                       │
└───────────────────────────────────────────────────────────────────────┘
```

8. A continuación, en MiSTer, puede reconfigurar el gamepad para otro juego que necesite una configuración de botones diferente.

Basta con repetir el PASO 7, y la nueva configuración se guardará en un nuevo SLOT.

Es posible visualizar el 'MAPA DE BOTONES' y la 'LISTA DE JUEGOS' en los menús 'VIEW LAYOUTS' y 'VIEW GAMES'.

Ejemplo con '3 SLOTS' de 'Intellivision':

a) 'MENU' / 'VIEW LAYOUTS'

Ejemplo: Pantalla de visualización 'LAYOUTS - [VER] MAPA DE BOTONES':

```text
┌────────────────────────────────────────────────────────────────────────┐
│                                                                        │
│   SLOT  ← ↓ ↑ →  A B C  X Y Z  L1 R1  B1 B2  ST SL         OTROS       │
│   ----  ------------------------------------------ --------------------│
│ J   1)  ← ↓ ↑ →  L U R  3 4 5  1  2          EN CL    A B C = Accion   │
│ J   2)  ← ↓ ↑ →  7 8 9  1 2 3  4  6          5  CL  Sin Botones Accion │
│ J   3)  ← ↓ ↑ →  U 0 R  4 5 6  7  9          1   3     A C = Accion    │
│                                                                        │
└────────────────────────────────────────────────────────────────────────┘
```

Observe la letra J, que indica que las configuraciones guardadas en los SLOTS corresponden a la 'definición de botones del joystick' para cada juego.

b) 'MENU' / 'VIEW GAMES'

Ejemplo: Pantalla de visualización 'GAMES - [VER] LISTA DE JUEGOS':

```text
┌────────────────────────────────────────────────────────────────────────┐
│                                                                        │
│  Atlantis - 3                                                          │
│  Bump'n'Jump - 1                                                       │
│  Burgertime - 1                                                        │
│  Tron - 2                                                              │
│                                                                        │
└────────────────────────────────────────────────────────────────────────┘
```

Esta lista, mostrada arriba, está organizada alfabéticamente por el nombre de los juegos.

Observe que el 'mapa de botones' y la 'lista de juegos' indican el SLOT, facilitando el siguiente PASO.

Nota: El ejemplo utilizó el CORE Intellivision, pero el mismo procedimiento puede seguirse para configurar cualquier otro CORE deseado. Basta con seguir los mismos pasos con el CORE que desea configurar.

Otro ejemplo:

CORE Apple-II - Juegos Lode Runner y Karateka

a) 'MENU' / 'VIEW LAYOUTS'

Ejemplo: Pantalla de visualización 'LAYOUTS - [VER] MAPA DE BOTONES':

```text
┌────────────────────────────────────────────────────────────────────────┐
│                                                                        │
│   SLOT  ← ↓ ↑ →  A B C  X Y Z  L1 R1  B1 B2  ST SL         OTROS       │
│   ----  ------------------------------------------ --------------------│
│⇒R   1)  J K I L  U O                         CT        CTL+k=teclado   │
│ A   2)  ← ↓ ↑ →  X S W  Z A S  B  SP         EN     DP=dirs SP=espacio │
│                                                                        │
└────────────────────────────────────────────────────────────────────────┘
```

Obs.:

- EN = ENTER en el teclado
- CT = CONTROL en el teclado
- SP = ESPACIO en el teclado
- DP = DPad en el gamepad / dirs = direcciones, flechas en el teclado

En los menús de selección y visualización de LAYOUTS y GAMES, el símbolo ⇒ indica el último SLOT seleccionado y actualmente activo.

En las listas de gamepads, el símbolo ⇒ indica los que están conectados.

Observe la letra R, que indica que la configuración guardada en el SLOT 1 corresponde al 'mapeo de botones/teclas' realizado para el juego Lode Runner.

El segundo SLOT está identificado con la letra A, indicando que en ese SLOT se guardaron ambas configuraciones, 'definición de botones del joystick' y 'mapeo de botones/teclas' para el juego Karateka.

Esta clasificación J, R o A corresponde a las configuraciones identificadas en el momento del SAVE.

Puede memorizarlas así:

- J = Joystick/Gamepad (v3)
- R = Remapeo de Botones/Teclas (jk / advanced_input_\*\_v1)
- A = Ambas (J + R)

b) 'MENU' / 'VIEW GAMES'

Ejemplo: Pantalla de visualización 'GAMES - [VER] LISTA DE JUEGOS':

```text
┌────────────────────────────────────────────────────────────────────────┐
│                                                                        │
│  Karateka - 2                                                          │
│ ⇒Lode Runner - 1                                                       │
│                                                                        │
└────────────────────────────────────────────────────────────────────────┘
```

9. 'MENU' / 'LOAD': pulse en 'LOAD - SLOT --> CORE' y elija un SLOT para cargar la configuración guardada y sobrescribir la configuración del CORE.

Los únicos archivos de MiSTer que se modifican son los 'v3 / v4' y/o 'jk / advanced_input_\*\_v1' del CORE, que se sustituirán al ejecutar el comando 'LOAD'.

- Si el SLOT está identificado como J: archivos sustituidos: 'CORE_input_ID_v3.map'.

Ejemplo:

Intellivision_input_1234_abcd_v3.map

- Si es R (Remap): archivos sustituidos: 'CORE_advanced_input_ID_v1.map'.

Ejemplos:

ZX81_advanced_input_1234_abcd_v1.map

- Si es A (Ambas): archivos sustituidos: 'CORE_input_ID_v3.map' y el archivo de remapeo 'CORE_advanced_input_ID_v1.map'.

Ejemplos:

MSX_input_1234_abcd_v3.map y\
MSX_advanced_input_1234_abcd_v1.map

Si MiSTer tiene un archivo del CORE que el SLOT no tiene (por ejemplo, un 'v3' cuando el SLOT contiene solo el 'v1'), GCM pregunta antes de borrarlo de MiSTer:

Sí = borra el archivo de MiSTer.\
No = mantiene el archivo en MiSTer.

En ambos casos, el SLOT se carga. Si el archivo no está guardado en ningún SLOT del CORE, GCM avisa que se perderá si se borra.

## 4) Funciones del script

El script GCM incluye las siguientes funciones:

- Gestionar CORES:
    - CORES - seleccionar uno de los CORES previamente agregados al GCM
    - ADD - Agregar un CORE:
        - EASY - seleccionar de una lista un CORE ya configurado en MiSTer
        - EXPERT - escribir el nombre real del CORE
        - FOLDERS - configurar las carpetas donde buscar CORES en EXPERT
        - LIST - listar los CORES instalados en las carpetas configuradas
    - VIEW - visualizar names.txt - nombres reales de los CORES y del menú
    - RENAME - renombrar un CORE ya agregado al GCM:
        - RENAME - escribir el nuevo nombre para el CORE
        - LIST - mostrar la lista de CORES renombrados
    - DELETE - eliminar un CORE del GCM

- Gestionar SLOTS en el CORE seleccionado (CORE MENU):
    - LOAD LAYOUT - sobrescribir la configuración actual del CORE en MiSTer con una guardada en el SLOT seleccionado
    - LOAD GAME - sobrescribe la configuración actual del CORE en MiSTer con una guardada en el SLOT del juego seleccionado
    - VIEW LAYOUTS - visualizar el 'mapa de botones'
    - VIEW GAMES - visualizar la 'lista de juegos'
    - SAVE CONFIG - guardar la configuración actual del CORE en MiSTer en un nuevo SLOT
    - EDIT LAYOUT - editar el 'mapa de botones'
    - EDIT GAMES - editar la 'lista de juegos'
    - SLOT TOOLS - organizar SLOTS
        - MOVE - mover la posición de un SLOT
        - SWITCH - intercambiar las posiciones de dos SLOTS
        - DELETE - eliminar un SLOT
        - OVERWRITE - sobrescribir la config. de un SLOT con la del CORE
        - COPY - copiar SLOT a un nuevo SLOT
    - CLEANUP - opciones avanzadas
        - CLEAR CORE - limpia las configuraciones actuales del CORE (v3,v4,jk,v1) dejando solo la configuración predeterminada de MiSTer.
        - DELETE MAPS - definiciones de joystick y remapeo de botones/teclas:
            - JOYSTICK - eliminar las definiciones de joystick (v3,v4)
            - REMAP - eliminar el remapeo de botones/teclas (v1,jk)
    - NOTES - escribir notas para un gamepad/CORE determinado

- Gestionar GAMEPADS:
    - SELECT - seleccionar uno de los gamepads registrados
    - LIST - mostrar una lista con todos los gamepads registrados
    - RENAME - renombrar un gamepad registrado en GCM
    - DELETE - eliminar un gamepad registrado en GCM
    - EDIT TAG - editar la etiqueta de los menús 'VIEW LAYOUTS' y 'EDIT LAYOUT'
    - REGISTER - registrar un nuevo gamepad en GCM
    - CLONE - clonar las configuraciones de un gamepad a otro en GCM
    - CONNECTED - muestra los gamepads que están conectados a MiSTer y tienen una configuración de control válida.

- Personalización, configuración y backup:
    - SETTINGS:
        - THEME - seleccionar los colores de los menús
        - SELECTOR - seleccionar el color del indicador
        - LANGUAGE - seleccionar el idioma: Inglés, Portugués o Español
        - TEXT CASE - definir mayúsculas/minúsculas en los menús
        - TEXT ACCENTS - activar/desactivar acentos en los textos
        - FONT SIZE - definir el tamaño de fuente de los menús
        - TIPS - activar o desactivar indicaciones visuales en los menús

    - ADVANCED - SETTINGS:
        - RESET - restablecer la configuración, manteniendo las carpetas
        - BACKUP:
            - SAVE - guardar las configuraciones de GCM y/o MiSTer en un backup
            - RESTORE - restaurar las configuraciones desde un backup
            - DELETE - eliminar un backup de la carpeta 'Scripts/gcm'
        - UNINSTALL - eliminar los scripts y la carpeta del programa

Las únicas funciones que modifican archivos de MiSTer son:

1. LOAD LAYOUT / LOAD GAME - Reescribe la configuración actual del gamepad/CORE con una versión guardada previamente. Pregunta antes de borrar de MiSTer un archivo que el SLOT no tiene.

2. RESTORE - Restaura un backup y sobrescribe las configuraciones, si es un backup del tipo 'full'. Consulte el tema 7, sección III.

3. CLEAR CORE - Limpia la configuración actual del CORE para el gamepad seleccionado de la carpeta 'inputs'.

4. DELETE MAPS - Elimina los archivos de definición del joystick y de reasignación (v3/v4/v1/jk) almacenados en la carpeta 'inputs' de MiSTer y en los SLOTS de GCM. Los SLOTS que queden sin al menos un archivo de configuración serán eliminados y no podrán recuperarse.

Todas las demás funciones crean y manipulan archivos únicamente dentro de la carpeta 'Scripts/gcm'. Los archivos de backup se almacenan en el directorio raíz de la tarjeta SD.

## 5) Información del pie de página

En la parte inferior de la página MENU se muestran dos datos: GAMEPADS, que indica cuántos gamepads están registrados en GCM, y CORES, que indica cuántos CORES se han agregado al gamepad actualmente seleccionado.

La página CORE MENU también muestra dos datos: SLOTS, que indica cuántos SLOTS se han guardado para el CORE actualmente seleccionado, y LOADED SLOT, que indica el número del SLOT cuya configuración está actualmente cargada en MiSTer para ese mismo CORE.

Un número en LOADED SLOT indica cuál de los SLOTS guardados coincide con la configuración actual del CORE en MiSTer. Una X indica que ninguno de los SLOTS guardados coincide con la configuración actual del CORE en MiSTer. NC (NO CONFIGURATION) indica que no existe ninguna configuración específica de ese CORE en MiSTer.

Dependiendo del estado de las configuraciones y de si los consejos están activados, el pie de página también podrá mostrar consejos para el usuario.

## 6) Guía rápida

Aquí tiene una guía rápida de las funciones principales.

Primero, configure el gamepad en MiSTer y en el CORE deseado.

Estas son las cinco funciones esenciales del 'MENU', ejecutadas en orden:

1. 'GAMEPADS / REGISTER': Registrar un nuevo gamepad.
2. 'ADD': Agregar un CORE a un gamepad ya registrado.
3. 'CORES': Seleccione el CORE elegido.
4. 'SAVE CONFIG': Guardar la configuración del gamepad/CORE en un SLOT. (ejemplo: SLOT 1)

Puede crear otra configuración para el mismo gamepad en el menú del CORE en 'Define CoreName buttons' y/o 'Button/Key remap', y repetir el paso 4, guardando la configuración en otro SLOT. (ejemplo: SLOT 2)

5. 'LOAD': Cargar un SLOT y sobrescribir la configuración del CORE.

Funciones útiles, pero opcionales:

6. 'EDIT LAYOUT' y 'EDIT GAMES': Editar las representaciones visuales de las configuraciones guardadas en los SLOTS (se requiere teclado).
7. 'VIEW LAYOUTS' y 'VIEW GAMES': Visualizar los indicadores visuales.

Con estas siete funciones ya tiene todo lo necesario para utilizar el script. Las demás funciones sirven principalmente para organizar SLOTS, CORES, GAMEPADS y para personalizaciones o backups.

CONSEJO: Después de configurar todo, el script puede utilizarse completamente con el gamepad, utilizando los botones 'Seleccionar' y 'Retornar' de MiSTer para acceder a los menús LOAD, VIEW LAYOUTS y VIEW GAMES, las principales funciones del menú del GCM. Para finalizar, pulse en EXIT para volver al menú de MiSTer.

## 7) Información importante

### I. Carpeta GCM

- El script almacena todas las configuraciones en la carpeta 'Scripts/gcm'.

- Dentro de esta carpeta encontrará:

```text
 * Carpeta 'configs'      - archivos de configuración del script
 * Carpeta 'data'         - archivos de idioma
 * Carpeta 'fonts'        - archivos de fuentes '.psf.gz'
 * Carpeta 'tmp'          - archivos temporales del script
 * Carpeta 'gamepads'     - contiene las carpetas de los gamepads
                            registrados:
    ejemplo: '1234_abcd' - el nombre es el ID del gamepad
```

- Dentro de cada carpeta de gamepad registrado están las carpetas de los 'CORES':

MSX, Intellivision, Apple-II, etc.

Ejemplos de rutas completas:

Scripts/gcm/gamepads/1234_abcd/MSX\
Scripts/gcm/gamepads/1234_abcd/Intellivision\
Scripts/gcm/gamepads/1234_abcd/Apple-II

### II. Menú ADD - Agregar CORES

- El script GCM busca CORES que hayan sido configurados previamente. Cualquier CORE con una configuración válida puede agregarse y estará disponible accediendo al menú ADD.

### III. Backup

#### Tipos de archivos de backup

- Los archivos de backup .zip tienen los siguientes nombres:\
  Backup-MiSTer-26_12_31-12_30-gcm.zip\
  Backup-MiSTer-26_12_31-12_35-gcm_full.zip

- El sufijo 'gcm' o 'gcm_full' identifica un archivo de backup de GCM.

- Los backups con 'full' en el nombre incluyen también los archivos .map de la carpeta 'inputs' de MiSTer.

- Los backups se crean en la raíz de la tarjeta SD (/media/fat). Pueden moverse a un ordenador o copiarse de nuevo a la misma carpeta.

- Los backups se pueden renombrar, siempre que mantengan el sufijo 'gcm.zip' o 'gcm_full.zip'. No use espacios en los nombres. Ejemplo:\
  Roms_and_ISOS-gcm_full.zip\
  Solo_roms_gcm.zip

- Todos los archivos de backup en '/media/fat' pueden restaurarse.

- La restauración de la carpeta 'Scripts/gcm' no es incremental. Contiene una copia completa de todos los archivos del script.

- Restaurar archivos .map de 'inputs' (en un backup 'full') sobrescribirá únicamente los archivos presentes en la carpeta y en el backup. Otros archivos no se eliminan ni modifican.

#### Backup de los archivos del script GCM

Ejemplo: Backup-MiSTer-26_12_31-12_30-gcm.zip\
Solo_roms_gcm.zip

- Las opciones 'SAVE' y 'RESTORE' del menú 'BACKUP' permiten guardar y restaurar 'Scripts/gcm', que contiene configuraciones de GAMEPADS, CORES y SLOTS utilizados por el script.

- Obs.: los archivos .map de 'inputs' no están incluidos.

- Después de restaurar un backup, asegúrese de que los archivos de joystick (.v3 / .v4) y/o remap (.jk / advanced_input_\*\_v1) estén configurados en MiSTer si todavía no existen:

1. Vaya a 'Define joystick buttons' en MiSTer y configure el gamepad.

2. En el menú del CORE, configure los botones del joystick (Define CoreName buttons) y el remapeo del teclado (Button/Key remap) si es necesario.

- Para copiar los backups de GCM, use FTP o Samba para acceder a la carpeta '/media/fat'. Puede transferirlos entre MiSTer y su PC.

#### Backup con 'full' en el nombre

Ejemplo: Backup-MiSTer-26_12_31-12_35-gcm_full.zip\
Roms_and_ISOS-gcm_full.zip

- Incluye archivos del script + archivos .map con configuraciones de control.

- Restaurar un backup 'full' sobrescribirá las configuraciones actuales de MiSTer si están presentes.

#### Restaurar backup en una instalación nueva de MiSTer

- En la primera ejecución, si se encuentra un backup en la raíz de la tarjeta SD (/media/fat), podrá restaurarse automáticamente mediante confirmación.

- ¡Atención! Coloque solo un archivo de backup en la raíz de la tarjeta SD (/media/fat) si desea restaurar los archivos en la primera ejecución.

- Si el archivo es un backup 'full', también se restaurarán los archivos de MiSTer.

### IV. Desinstalación

- Para desinstalar, use el menú UNINSTALL o elimine 'Scripts/gcm' y los scripts 'gamepad_config_manager.sh' y 'gamepad_config_loader.sh' de la carpeta 'Scripts'.

### V. Tamaño de la fuente

- Puede elegir entre 4 tamaños de fuente: pequeño, mediano, grande y enorme. Si selecciona un tamaño de fuente que supere el tamaño de la pantalla y algún botón queda inaccesible, no se preocupe. Basta con apagar MiSTer mientras GCM aún esté abierto. La próxima vez que ejecute GCM, el tamaño de fuente se restablecerá a pequeño. Siempre que el script no se cierre usando el botón EXIT del menú, el tamaño de fuente se restablecerá a pequeño.

## 8) Diagrama de uso - Guía superrápida

```text
          ¿Ya tiene un gamepad configurado en MiSTer?
                             |
          No                 |                     Sí
            _________________|______________________
           |                                       |
           |                              ¿Ya tiene una configuración
   Cierre GCM y configure              de gamepad en el CORE de MiSTer
   el gamepad en MiSTer antes             que pretende utilizar?
   de volver a abrir GCM.                          |
                              Sí                   |              No
                              _____________________|_______________
                             |                                    |
                             |<--------------    Abra el CORE en MiSTer
                             |               |  y configure el gamepad.
                     ¿Ya tiene un gamepad    |
                      registrado en GCM?     |__________
                             |                          |
                             |  No                      |
                             |-----> Registre un gamepad|
                             |
                         Sí  |
                             |
                             |
                    Seleccione un gamepad
                             |
                             |<-------------------------------
                             |                                |
                       ¿Ya agregó un CORE                     |
                     al gamepad seleccionado?                 |
                             |                                |
                             | No                             |
                             |-------------> Agregue un CORE  |
                             |                al gamepad______|
                         Sí  |
                             |
                      Seleccione un CORE
                             |
                             |
                      ¿Qué desea hacer?
            _________________|_______________________
            |                                        |
   1- Cargar una configuración         2- Guardar una configuración de
      guardada en un SLOT de GCM          MiSTer en un SLOT de GCM.
      para el CORE de MiSTer.                        |
            |                                        |
            |<------------------------       ¿Desea crear un nuevo SLOT
            |                         |    con las configuraciones del
    ¿Desea visualizar el LAYOUT       |     CORE guardadas en MiSTer o
    y la LISTA DE JUEGOS antes de     |____     solo actualizar las
     cargar el SLOT?                       |   configuraciones de un
            |                              |     SLOT ya existente?
            | Sí                           |         |
            |------- Seleccione VIEW       |         |
            |         LAYOUTS o GAMES______|         |
        No  |                                        |
            |                                        |
      Seleccione un SLOT               ______________|________
       con el menú LOAD.               |                      |
            |                    Crear Nuevo SLOT      Actualizar SLOT
            |                          |                      |
      ¡Configuración cargada!          |                      |
      Salga de GCM y disfrute.    Use la función SAVE    Use la función
                                    para crear un        OVERWRITE para
                                     nuevo SLOT.        sobrescribir la
                                       |               configuración de
                    Use EDIT LAYOUT y EDIT GAMES     un SLOT existente.
                  para crear información visual     Las configuraciones
                  que facilite la identificación     LAYOUT y GAMES se
                  del SLOT creado.                    conservan.
```

--- FIN ---
