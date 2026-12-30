# GCM - Tutorial visual

Este tutorial muestra, pantalla por pantalla, cómo usar Gamepad Config Manager en MiSTer FPGA. Complementa el `HELP_es.md` y sigue un orden de aprendizaje: cada etapa parte del punto en que terminó la anterior.

## ÍNDICE

- [Antes de comenzar](#antes-de-comenzar)
- [Etapa 1: Primera ejecución, sin gamepads](#etapa-1-primera-ejecución-sin-gamepads)
- [Etapa 2: Registrar el primer gamepad](#etapa-2-registrar-el-primer-gamepad)
- [Etapa 3: Agregar Intellivision y guardar el primer SLOT](#etapa-3-agregar-intellivision-y-guardar-el-primer-slot)
- [Etapa 4: Crear más SLOTS y consultar LAYOUTS y GAMES](#etapa-4-crear-más-slots-y-consultar-layouts-y-games)
- [Etapa 5: Agregar el CORE Apple-II](#etapa-5-agregar-el-core-apple-ii)
- [Etapa 6: Cargar un SLOT](#etapa-6-cargar-un-slot)
- [Etapa 7: Agregar y gestionar un segundo gamepad](#etapa-7-agregar-y-gestionar-un-segundo-gamepad)
- [Etapa 8: Personalizar los colores: THEME y SELECTOR](#etapa-8-personalizar-los-colores-theme-y-selector)
- [Etapa 9: Cambiar el idioma](#etapa-9-cambiar-el-idioma)
- [Etapa 10: Ajustar los textos y los consejos](#etapa-10-ajustar-los-textos-y-los-consejos)
- [Etapa 11: Renombrar un CORE](#etapa-11-renombrar-un-core)
- [Etapa 12: Consultar el names.txt](#etapa-12-consultar-el-namestxt)
- [Etapa 13: Organizar los SLOTS](#etapa-13-organizar-los-slots)
- [Etapa 14: Hacer anotaciones](#etapa-14-hacer-anotaciones)
- [Etapa 15: Limpiar la configuración de un CORE](#etapa-15-limpiar-la-configuración-de-un-core)
- [Etapa 16: Modo EXPERT y eliminación de CORES y gamepads](#etapa-16-modo-expert-y-eliminación-de-cores-y-gamepads)
- [Etapa 17: Backup, RESET y restauración](#etapa-17-backup-reset-y-restauración)
- [Etapa 18: Usar GCM Loader en el día a día](#etapa-18-usar-gcm-loader-en-el-día-a-día)
- [Etapa 19: Desinstalar GCM](#etapa-19-desinstalar-gcm)

## Antes de comenzar

- En las carpetas, `inputs` es `/media/fat/config/inputs`, y `Scripts` es `/media/fat/Scripts`.
- En los menús, use las flechas para elegir y Enter para confirmar. En las pantallas de edición, Tab pasa del texto a los botones.
- El teclado solo es necesario para escribir. Lo demás funciona con el gamepad.
- La flecha ⇒ indica los gamepads conectados ahora y el SLOT actual.
- Los ejemplos usan un 8BitDo M30 (`2dc8_0651`) y un segundo gamepad (`1532_0401`), con los CORES Intellivision y Apple-II. Solo el gamepad en uso en cada etapa está conectado.
- Las pantallas fueron capturadas con GCM 1.0 (2026-12-31) en una terminal Linux, con `dialog` 1.3-20200327 y las fuentes y los temas del propio GCM. Los gamepads y los archivos `.map` son simulados. Los márgenes vacíos fueron recortados, excepto en las pantallas de FONT SIZE.

## Etapa 1: Primera ejecución, sin gamepads

**Objetivo:** Conocer las preguntas de la primera apertura y ver qué muestra GCM cuando no hay ningún gamepad configurado en MiSTer.

**Camino:** MiSTer: Scripts / gamepad_config_manager

1. Abra el script en el menú Scripts de MiSTer. La pantalla de apertura aparece mientras GCM crea sus archivos.

   ![Etapa 1.1 - Abra el script en el menú Scripts de MiSTer](images/es/01-01-abertura.png)

2. Elija el idioma. Esta pantalla aparece siempre en inglés.

   ![Etapa 1.2 - Elija el idioma](images/es/01-02-idioma.png)

3. Elija cómo se muestran los textos: **Mayúsculas/minúsculas** o **Solo MAYÚSCULAS**.

   ![Etapa 1.3 - Elija cómo se muestran los textos](images/es/01-03-text-case.png)

4. Responda si desea acentos en los textos. La pregunta aparece en portugués y en español.

   ![Etapa 1.4 - Responda si desea acentos en los textos](images/es/01-04-acentos.png)

5. Elija el tamaño de la fuente. Para mantener el actual, use **Confirmar este tamaño de fuente**.

   ![Etapa 1.5 - Elija el tamaño de la fuente](images/es/01-05-font-size.png)

6. Elija el color de los menús. Para mantener el actual, use **Confirmar este color**. Si elige otro color, GCM también pregunta el color del indicador (vea la etapa 8).

   ![Etapa 1.6 - Elija el color de los menús](images/es/01-06-theme.png)

7. Deje los consejos activados si nunca usó GCM. Ellos indican el próximo paso en los menús.

   ![Etapa 1.7 - Deje los consejos activados si nunca usó GCM. Ellos indican el próximo paso en los menús](images/es/01-07-tips.png)

8. GCM ofrece la lectura del HELP. En este ejemplo la respuesta es **No**; el HELP se puede abrir después desde el **MENU**.

   ![Etapa 1.8 - GCM ofrece la lectura del HELP. En este ejemplo la respuesta es No; el HELP se puede abrir después desde el MENU](images/es/01-08-ler-help.png)

9. Sin gamepads registrados, este aviso explica qué hacer. Presione **EXIT**.

   ![Etapa 1.9 - Sin gamepads registrados, este aviso explica qué hacer](images/es/01-09-nenhum-gamepad.png)

10. GCM busca archivos `input*.map` en la carpeta `inputs` y avisa que no encontró ninguno: **Ningún gamepad configurado para MiSTer o CORE.**

    ![Etapa 1.10 - GCM busca archivos input.map en la carpeta inputs y avisa que no encontró ninguno](images/es/01-10-nao-configurado.png)

11. Elija **Sí** para salir y configurar el gamepad en MiSTer.

    ![Etapa 1.11 - Elija Sí para salir y configurar el gamepad en MiSTer](images/es/01-11-sair.png)

12. El script termina y muestra la versión.

    ![Etapa 1.12 - El script termina y muestra la versión](images/es/01-12-fim.png)

**Resultado:** GCM está instalado y configurado, pero todavía no hay un gamepad para registrar.

[Volver al índice](#índice)

## Etapa 2: Registrar el primer gamepad

**Objetivo:** Registrar el gamepad `2dc8_0651`, elegir su TAG y ver por qué un CORE debe configurarse antes de agregarlo.

**Camino:** **MENU** / GAMEPADS / REGISTER (se abre solo cuando no hay gamepad registrado)

1. En MiSTer, configure el gamepad en **Define joystick buttons**. MiSTer crea el archivo `input_2dc8_0651_v3.map` en la carpeta `inputs`. Después, abra GCM.

   ![Etapa 2.1 - En MiSTer, configure el gamepad en Define joystick buttons](images/es/02-01-abertura.png)

2. El aviso todavía aparece, porque el gamepad no fue registrado en GCM. Presione **EXIT**.

   ![Etapa 2.2 - El aviso todavía aparece, porque el gamepad no fue registrado en GCM. Presione EXIT](images/es/02-02-aviso.png)

3. Ahora el gamepad está en la lista, con el ID y el modelo. La flecha ⇒ indica que está conectado. Selecciónelo.

   ![Etapa 2.3 - Ahora el gamepad está en la lista, con el ID y el modelo](images/es/02-03-lista-registro.png)

4. Confirme con **Sí**.

   ![Etapa 2.4 - Confirme con Sí](images/es/02-04-confirma.png)

5. Elija la TAG, que es la regla de botones usada en los LAYOUTS. Para el 8BitDo M30, elija **Mega/Saturn**.

   ![Etapa 2.5 - Elija la TAG, que es la regla de botones usada en los LAYOUTS. Para el 8BitDo M30, elija Mega/Saturn](images/es/02-05-tag.png)

6. Confirme la TAG con **Sí**.

   ![Etapa 2.6 - Confirme la TAG con Sí](images/es/02-06-tag-confirma.png)

7. GCM confirma el registro y muestra la lista actualizada.

   ![Etapa 2.7 - GCM confirma el registro y muestra la lista actualizada](images/es/02-07-registrado.png)

   ![Etapa 2.7 - GCM confirma el registro y muestra la lista actualizada](images/es/02-08-lista.png)

8. El **MENU** se abre con 1 gamepad y ningún CORE. El consejo del pie sugiere leer el HELP primero. Entre en **HELP**. Use las flechas y Page Up/Page Down para desplazarse y **Cerrar** para volver.

   ![Etapa 2.8 - El MENU se abre con 1 gamepad y ningún CORE. El consejo del pie sugiere leer el HELP primero](images/es/02-09-menu-help.png)

   ![Etapa 2.8 - El MENU se abre con 1 gamepad y ningún CORE. El consejo del pie sugiere leer el HELP primero](images/es/02-10-help.png)

9. El consejo ahora indica **ADD**. Entre en **ADD** y elija **EASY**.

   ![Etapa 2.9 - El consejo ahora indica ADD. Entre en ADD y elija EASY](images/es/02-11-menu-add.png)

   ![Etapa 2.9 - El consejo ahora indica ADD. Entre en ADD y elija EASY](images/es/02-12-easy.png)

10. No aparece ningún CORE, porque el gamepad todavía no fue configurado dentro de un CORE. Hay que abrir el CORE en MiSTer y usar **Define ... buttons** o **Button/Key remap**.

    ![Etapa 2.10 - No aparece ningún CORE, porque el gamepad todavía no fue configurado dentro de un CORE. Hay que abrir el CORE en MiSTer y usar Define ... buttons o Button/Key remap](images/es/02-13-sem-configuracao.png)

11. Vuelva al **MENU** y salga de GCM para hacer esa configuración.

    ![Etapa 2.11 - Vuelva al MENU y salga de GCM para hacer esa configuración](images/es/02-14-menu-exit.png)

    ![Etapa 2.11 - Vuelva al MENU y salga de GCM para hacer esa configuración](images/es/02-15-sair.png)

**Resultado:** El gamepad está registrado con la TAG Mega/Saturn y es el gamepad predeterminado.

[Volver al índice](#índice)

## Etapa 3: Agregar Intellivision y guardar el primer SLOT

**Objetivo:** Agregar un CORE, guardar la configuración actual en un SLOT y describir los botones y los juegos de esa configuración.

**Camino:** **MENU** / ADD / EASY, después **MENU** / CORES / Intellivision

1. En el CORE Intellivision, configure el gamepad en **Define Intellivision buttons**. MiSTer crea `Intellivision_input_2dc8_0651_v3.map`. Abra GCM y entre en **ADD**.

   ![Etapa 3.1 - En el CORE Intellivision, configure el gamepad en Define Intellivision buttons](images/es/03-01-menu-add.png)

2. Elija **EASY**. GCM reconoce el archivo y muestra Intellivision. Selecciónelo.

   ![Etapa 3.2 - Elija EASY. GCM reconoce el archivo y muestra Intellivision](images/es/03-02-easy.png)

   ![Etapa 3.2 - Elija EASY. GCM reconoce el archivo y muestra Intellivision](images/es/03-03-lista.png)

3. Confirme con **Sí**. El CORE es agregado.

   ![Etapa 3.3 - Confirme con Sí](images/es/03-04-confirma.png)

   ![Etapa 3.3 - Confirme con Sí](images/es/03-05-adicionado.png)

4. De vuelta en el **MENU**, el pie muestra 1 CORE. Entre en **CORES** y seleccione **Intellivision**.

   ![Etapa 3.4 - De vuelta en el MENU, el pie muestra 1 CORE. Entre en CORES y seleccione Intellivision](images/es/03-06-menu-cores-1.png)

   ![Etapa 3.4 - De vuelta en el MENU, el pie muestra 1 CORE. Entre en CORES y seleccione Intellivision](images/es/03-07-cores.png)

5. El **CORE MENU** reúne las funciones del CORE. El pie muestra cuántos SLOTS existen y cuál está cargado. **X** significa que la configuración actual no corresponde a ningún SLOT. Elija **SAVE CONFIG** y confirme con **Sí**.

   ![Etapa 3.5 - El CORE MENU reúne las funciones del CORE. El pie muestra cuántos SLOTS existen y cuál está cargado](images/es/03-08-save-config.png)

   ![Etapa 3.5 - El CORE MENU reúne las funciones del CORE. El pie muestra cuántos SLOTS existen y cuál está cargado](images/es/03-09-save-confirma.png)

6. El SLOT 1 es creado y aparece en la lista. La letra **J** indica una definición de botones del joystick. La flecha ⇒ indica el SLOT actual.

   ![Etapa 3.6 - El SLOT 1 es creado y aparece en la lista](images/es/03-10-save-ok.png)

   ![Etapa 3.6 - El SLOT 1 es creado y aparece en la lista](images/es/03-11-slot-criado.png)

7. El consejo sugiere el próximo paso. Entre en **EDIT LAYOUT** y seleccione el SLOT 1.

   ![Etapa 3.7 - El consejo sugiere el próximo paso](images/es/03-12-edit-layout.png)

   ![Etapa 3.7 - El consejo sugiere el próximo paso](images/es/03-13-edit-layout-slot.png)

8. **Antes:** la pantalla de edición se abre con las flechas en la primera línea. La segunda línea es la TAG y sirve de guía.

   ![Etapa 3.8 - Antes](images/es/03-14-edit-layout-antes.png)

9. **Después:** con el teclado, escriba en la primera línea la función de cada botón, alineada con la TAG. En este ejemplo, EN = ENTER y CL = CLEAR. Use Tab para llegar a **Guardar** y Enter para confirmar. Solo se guarda la primera línea.

   ![Etapa 3.9 - Después](images/es/03-15-edit-layout-depois.png)

10. GCM confirma la edición y muestra el LAYOUT guardado.

    ![Etapa 3.10 - GCM confirma la edición y muestra el LAYOUT guardado](images/es/03-16-edit-layout-ok.png)

    ![Etapa 3.10 - GCM confirma la edición y muestra el LAYOUT guardado](images/es/03-17-edit-layout-resultado.png)

11. El consejo ahora indica **EDIT GAMES**. Entre en esa opción y seleccione el SLOT 1.

    ![Etapa 3.11 - El consejo ahora indica EDIT GAMES. Entre en esa opción y seleccione el SLOT 1](images/es/03-18-edit-games.png)

    ![Etapa 3.11 - El consejo ahora indica EDIT GAMES. Entre en esa opción y seleccione el SLOT 1](images/es/03-19-edit-games-slot.png)

12. **Antes:** la lista de juegos está vacía.

    ![Etapa 3.12 - Antes](images/es/03-20-edit-games-antes.png)

13. **Después:** escriba un juego por línea. Use Tab para llegar a **Guardar** y confirme.

    ![Etapa 3.13 - Después](images/es/03-21-edit-games-depois.png)

14. GCM confirma y muestra la lista. El número al final de cada línea es el SLOT.

    ![Etapa 3.14 - GCM confirma y muestra la lista](images/es/03-22-edit-games-ok.png)

    ![Etapa 3.14 - GCM confirma y muestra la lista](images/es/03-23-edit-games-resultado.png)

15. El pie ahora muestra 1 SLOT, con el SLOT 1 cargado.

    ![Etapa 3.15 - El pie ahora muestra 1 SLOT, con el SLOT 1 cargado](images/es/03-24-core-menu-final.png)

**Resultado:** El SLOT 1 guarda la configuración de Intellivision, con el mapa de botones y los juegos.

[Volver al índice](#índice)

## Etapa 4: Crear más SLOTS y consultar LAYOUTS y GAMES

**Objetivo:** Guardar otras configuraciones del mismo CORE e identificar cada SLOT por los botones y los juegos.

**Camino:** **MENU** / CORES / Intellivision

1. En MiSTer, reconfigure los botones de Intellivision para otro juego y vuelva a GCM. El pie muestra **LOADED SLOT:X**, porque la nueva configuración todavía no está en ningún SLOT. Elija **SAVE CONFIG** de nuevo.

   ![Etapa 4.1 - En MiSTer, reconfigure los botones de Intellivision para otro juego y vuelva a GCM. El pie muestra LOADED SLOT:X, porque la nueva configuración todavía no está en ningún SLOT. Elija SAVE CONFIG de nuevo](images/es/04-01-loaded-x.png)

2. Confirme. El SLOT 2 es creado.

   ![Etapa 4.2 - Confirme](images/es/04-02-slot2-criado.png)

3. Complete el LAYOUT y la lista de juegos del SLOT 2, como en la etapa 3.

   ![Etapa 4.3 - Complete el LAYOUT y la lista de juegos del SLOT 2, como en la etapa 3](images/es/04-03-slot2-layout.png)

   ![Etapa 4.3 - Complete el LAYOUT y la lista de juegos del SLOT 2, como en la etapa 3](images/es/04-04-slot2-games.png)

4. Repita para el SLOT 3: configure en MiSTer, guarde con **SAVE CONFIG** y complete las dos pantallas.

   ![Etapa 4.4 - Repita para el SLOT 3](images/es/04-05-slot3-layout.png)

   ![Etapa 4.4 - Repita para el SLOT 3](images/es/04-06-slot3-games.png)

5. Elija **VIEW LAYOUTS**. Cada línea es un SLOT: la flecha ⇒ marca el SLOT en uso, la letra muestra el tipo de configuración y el texto queda alineado con la TAG.

   ![Etapa 4.5 - Elija VIEW LAYOUTS. Cada línea es un SLOT: la flecha ⇒ marca el SLOT en uso, la letra muestra el tipo de configuración y el texto queda alineado con la TAG](images/es/04-07-view-layouts.png)

   ![Etapa 4.5 - Elija VIEW LAYOUTS. Cada línea es un SLOT: la flecha ⇒ marca el SLOT en uso, la letra muestra el tipo de configuración y el texto queda alineado con la TAG](images/es/04-08-layouts.png)

6. Elija **VIEW GAMES**. Los juegos de todos los SLOTS aparecen juntos, y el número al final muestra el SLOT de cada uno.

   ![Etapa 4.6 - Elija VIEW GAMES. Los juegos de todos los SLOTS aparecen juntos, y el número al final muestra el SLOT de cada uno](images/es/04-09-view-games.png)

   ![Etapa 4.6 - Elija VIEW GAMES. Los juegos de todos los SLOTS aparecen juntos, y el número al final muestra el SLOT de cada uno](images/es/04-10-games.png)

**Resultado:** El CORE tiene 3 SLOTS, y las dos pantallas muestran qué SLOT sirve para cada juego.

> Consejo: **J** = joystick (v3/v4). **R** = remapeo de botones/teclas (v1/jk). **A** = ambas.

[Volver al índice](#índice)

## Etapa 5: Agregar el CORE Apple-II

**Objetivo:** Agregar un segundo CORE y ver que el SLOT guarda los archivos `.map` que existen en el momento de guardar.

**Camino:** **MENU** / ADD / EASY, después **MENU** / CORES / Apple-II

1. En Apple-II, haga la configuración en **Button/Key remap**. MiSTer crea `Apple-II_advanced_input_2dc8_0651_v1.map`. En GCM, use **ADD / EASY**: la lista muestra solo los CORES aún no agregados.

   ![Etapa 5.1 - En Apple-II, haga la configuración en Button/Key remap](images/es/05-01-lista.png)

   ![Etapa 5.1 - En Apple-II, haga la configuración en Button/Key remap](images/es/05-02-confirma.png)

   ![Etapa 5.1 - En Apple-II, haga la configuración en Button/Key remap](images/es/05-03-adicionado.png)

2. Entre en **CORES** y seleccione **Apple-II**.

   ![Etapa 5.2 - Entre en CORES y seleccione Apple-II](images/es/05-04-menu-cores.png)

   ![Etapa 5.2 - Entre en CORES y seleccione Apple-II](images/es/05-05-cores.png)

3. **Primer SLOT.** En este momento solo existe el archivo del remapeo. Use **SAVE CONFIG**: el SLOT 1 guarda solo ese archivo y recibe la letra **R**.

   ![Etapa 5.3 - Primer SLOT. En este momento solo existe el archivo del remapeo](images/es/05-06-save-config.png)

   ![Etapa 5.3 - Primer SLOT. En este momento solo existe el archivo del remapeo](images/es/05-07-save-confirma.png)

   ![Etapa 5.3 - Primer SLOT. En este momento solo existe el archivo del remapeo](images/es/05-08-save-ok.png)

   ![Etapa 5.3 - Primer SLOT. En este momento solo existe el archivo del remapeo](images/es/05-09-slot-criado.png)

   Archivos de Apple-II en la carpeta `inputs` al guardar el SLOT 1:

   ```text
   Apple-II_advanced_input_2dc8_0651_v1.map
   ```

4. En **EDIT LAYOUT**, escriba el mapa del SLOT 1. Aquí las flechas fueron cambiadas por las teclas J, K, I y L, y CT = CONTROL.

   ![Etapa 5.4 - En EDIT LAYOUT, escriba el mapa del SLOT 1](images/es/05-10-slot1-layout.png)

   ![Etapa 5.4 - En EDIT LAYOUT, escriba el mapa del SLOT 1](images/es/05-11-slot1-layout-resultado.png)

5. En **EDIT GAMES**, escriba el juego.

   ![Etapa 5.5 - En EDIT GAMES, escriba el juego](images/es/05-12-slot1-games.png)

   ![Etapa 5.5 - En EDIT GAMES, escriba el juego](images/es/05-13-slot1-games-resultado.png)

6. **Segundo SLOT.** En MiSTer, configure ahora **Define Apple-II buttons**, sin tocar el remapeo. MiSTer crea `Apple-II_input_2dc8_0651_v3.map`, y pasan a existir los dos archivos. Use **SAVE CONFIG** de nuevo: el SLOT 2 guarda los dos y recibe la letra **A**. El SLOT 1 sigue siendo **R**, porque no se modifica.

   ![Etapa 5.6 - Segundo SLOT. En MiSTer, configure ahora Define Apple-II buttons, sin tocar el remapeo](images/es/05-14-slot2-confirma.png)

   ![Etapa 5.6 - Segundo SLOT. En MiSTer, configure ahora Define Apple-II buttons, sin tocar el remapeo](images/es/05-15-slot2-criado.png)

   Archivos de Apple-II en la carpeta `inputs` al guardar el SLOT 2:

   ```text
   Apple-II_advanced_input_2dc8_0651_v1.map
   Apple-II_input_2dc8_0651_v3.map
   ```

7. Complete el LAYOUT y los juegos del SLOT 2. Las teclas son las mismas del SLOT 1, y 1 y 2 son los botones del joystick de Apple-II.

   ![Etapa 5.7 - Complete el LAYOUT y los juegos del SLOT 2](images/es/05-16-slot2-layout.png)

   ![Etapa 5.7 - Complete el LAYOUT y los juegos del SLOT 2](images/es/05-17-slot2-games.png)

8. Verifique el resultado en **VIEW LAYOUTS** y en **VIEW GAMES**.

   ![Etapa 5.8 - Verifique el resultado en VIEW LAYOUTS y en VIEW GAMES](images/es/05-18-layouts.png)

   ![Etapa 5.8 - Verifique el resultado en VIEW LAYOUTS y en VIEW GAMES](images/es/05-19-games.png)

**Resultado:** El gamepad tiene 2 CORES, y Apple-II tiene un SLOT de tipo R y otro de tipo A.

> Consejo: La letra depende de los archivos del CORE en la carpeta `inputs` cuando usted guarda. Solo v3 o v4: **J**. Solo v1 o jk: **R**. Los dos tipos: **A**. Un SLOT guardado no cambia cuando usted crea otros archivos después.

[Volver al índice](#índice)

## Etapa 6: Cargar un SLOT

**Objetivo:** Poner en uso en MiSTer una configuración guardada. Es la función del día a día y solo necesita el gamepad.

**Camino:** **MENU** / CORES / Apple-II / LOAD LAYOUT, LOAD GAME

1. El pie muestra que el SLOT 2 está cargado. Para elegir por el mapa de botones, entre en **LOAD LAYOUT** y seleccione el SLOT 1.

   ![Etapa 6.1 - El pie muestra que el SLOT 2 está cargado](images/es/06-01-load-layout.png)

   ![Etapa 6.1 - El pie muestra que el SLOT 2 está cargado](images/es/06-02-load-layout-slot.png)

2. Confirme con **Sí**.

   ![Etapa 6.2 - Confirme con Sí](images/es/06-03-load-confirma.png)

3. MiSTer todavía tiene el v3 del SLOT 2, y el SLOT 1 solo tiene el v1. Por eso GCM pregunta qué hacer con el archivo que sobra. **No** ya viene seleccionado y mantiene el v3 en uso.

   ![Etapa 6.3 - MiSTer todavía tiene el v3 del SLOT 2, y el SLOT 1 solo tiene el v1](images/es/06-04-load-pergunta.png)

4. Para dejar MiSTer igual al SLOT 1, elija **Sí**. El v3 se borra solo de `inputs`. La copia guardada en el SLOT 2 permanece allí.

   ![Etapa 6.4 - Para dejar MiSTer igual al SLOT 1, elija Sí](images/es/06-05-load-apagar.png)

   ![Etapa 6.4 - Para dejar MiSTer igual al SLOT 1, elija Sí](images/es/06-06-load-ok.png)

5. **LOADED SLOT** pasa a 1, y la flecha ⇒ acompaña al SLOT en las dos pantallas de consulta.

   ![Etapa 6.5 - LOADED SLOT pasa a 1, y la flecha ⇒ acompaña al SLOT en las dos pantallas de consulta](images/es/06-07-depois.png)

   ![Etapa 6.5 - LOADED SLOT pasa a 1, y la flecha ⇒ acompaña al SLOT en las dos pantallas de consulta](images/es/06-08-layouts-slot1.png)

   ![Etapa 6.5 - LOADED SLOT pasa a 1, y la flecha ⇒ acompaña al SLOT en las dos pantallas de consulta](images/es/06-09-games-slot1.png)

6. Para elegir por el juego, entre en **LOAD GAME** y seleccione, por ejemplo, Championship Lode Runner. La lista muestra el SLOT de cada juego.

   ![Etapa 6.6 - Para elegir por el juego, entre en LOAD GAME y seleccione, por ejemplo, Championship Lode Runner](images/es/06-10-load-game.png)

   ![Etapa 6.6 - Para elegir por el juego, entre en LOAD GAME y seleccione, por ejemplo, Championship Lode Runner](images/es/06-11-load-game-lista.png)

7. Confirme. El SLOT 2 vuelve a ser el cargado, con el v1 y el v3. No hay pregunta, porque no sobra ningún archivo.

   ![Etapa 6.7 - Confirme](images/es/06-12-load-game-confirma.png)

   ![Etapa 6.7 - Confirme](images/es/06-13-load-game-ok.png)

   ![Etapa 6.7 - Confirme](images/es/06-14-load-game-final.png)

**Resultado:** La configuración actual del CORE en MiSTer es reemplazada por la del SLOT elegido.

> Consejo: La pregunta solo aparece cuando MiSTer tiene un archivo que el SLOT no tiene. Si ese archivo no está guardado en ningún SLOT, la pantalla avisa que se perderá.

[Volver al índice](#índice)

## Etapa 7: Agregar y gestionar un segundo gamepad

**Objetivo:** Registrar el gamepad `1532:0401`, cambiar su nombre a Arcade USB y conocer las demás opciones del menú GAMEPADS.

**Camino:** **MENU** / GAMEPADS

1. **REGISTER.** Usted puede configurar otro gamepad en MiSTer y agregarlo a GCM. Cada gamepad tiene su TAG, sus CORES y sus SLOTS. Conecte solo el nuevo gamepad y configúrelo en MiSTer en **Define joystick buttons**. En GCM, entre en **GAMEPADS** y elija **REGISTER**.

   ![Etapa 7.1 - REGISTER. Usted puede configurar otro gamepad en MiSTer y agregarlo a GCM. Cada gamepad tiene su TAG, sus CORES y sus SLOTS. Conecte solo el nuevo gamepad y configúrelo en MiSTer en Define joystick buttons](images/es/07-01-menu-gamepads.png)

   ![Etapa 7.1 - REGISTER. Usted puede configurar otro gamepad en MiSTer y agregarlo a GCM. Cada gamepad tiene su TAG, sus CORES y sus SLOTS. Conecte solo el nuevo gamepad y configúrelo en MiSTer en Define joystick buttons](images/es/07-02-register.png)

2. El ID `1532_0401` aparece con el nombre de la lista interna de GCM. Selecciónelo y confirme.

   ![Etapa 7.2 - El ID 1532_0401 aparece con el nombre de la lista interna de GCM. Selecciónelo y confirme](images/es/07-03-lista-registro.png)

   ![Etapa 7.2 - El ID 1532_0401 aparece con el nombre de la lista interna de GCM. Selecciónelo y confirme](images/es/07-04-confirma.png)

3. Elija la TAG **Arcade** y confirme.

   ![Etapa 7.3 - Elija la TAG Arcade y confirme](images/es/07-05-tag.png)

   ![Etapa 7.3 - Elija la TAG Arcade y confirme](images/es/07-06-tag-confirma.png)

4. El nuevo gamepad entra en la lista y pasa a ser el predeterminado.

   ![Etapa 7.4 - El nuevo gamepad entra en la lista y pasa a ser el predeterminado](images/es/07-07-registrado.png)

   ![Etapa 7.4 - El nuevo gamepad entra en la lista y pasa a ser el predeterminado](images/es/07-08-lista.png)

5. **RENAME.** El título del **MENU** ya muestra el nombre y el ID del nuevo gamepad. Entre en **GAMEPADS / RENAME**, seleccione el gamepad y confirme.

   ![Etapa 7.5 - RENAME. El título del MENU ya muestra el nombre y el ID del nuevo gamepad](images/es/07-09-menu-novo-padrao.png)

   ![Etapa 7.5 - RENAME. El título del MENU ya muestra el nombre y el ID del nuevo gamepad](images/es/07-10-rename.png)

   ![Etapa 7.5 - RENAME. El título del MENU ya muestra el nombre y el ID del nuevo gamepad](images/es/07-11-rename-lista.png)

   ![Etapa 7.5 - RENAME. El título del MENU ya muestra el nombre y el ID del nuevo gamepad](images/es/07-12-rename-acao.png)

6. **Antes:** el campo del nuevo nombre se abre vacío.

   ![Etapa 7.6 - Antes](images/es/07-13-rename-antes.png)

7. **Después:** escriba `Arcade USB` y elija **Renombrar**.

   ![Etapa 7.7 - Después](images/es/07-14-rename-depois.png)

8. Verifique los dos nombres, confirme y vea la lista actualizada.

   ![Etapa 7.8 - Verifique los dos nombres, confirme y vea la lista actualizada](images/es/07-15-rename-confirma.png)

   ![Etapa 7.8 - Verifique los dos nombres, confirme y vea la lista actualizada](images/es/07-16-rename-ok.png)

   ![Etapa 7.8 - Verifique los dos nombres, confirme y vea la lista actualizada](images/es/07-17-rename-lista-atualizada.png)

9. **LIST.** Muestra todos los gamepads registrados. El primer gamepad de la lista es el seleccionado. La flecha ⇒ indica los que están conectados ahora. El 8BitDo M30 está desconectado, por eso aparece sin la flecha.

   ![Etapa 7.9 - LIST. Muestra todos los gamepads registrados](images/es/07-18-list.png)

   ![Etapa 7.9 - LIST. Muestra todos los gamepads registrados](images/es/07-19-list-gamepads.png)

10. **CONNECTED.** Muestra solo los gamepads conectados y ya configurados en MiSTer. Aquí, es solo Arcade USB.

    ![Etapa 7.10 - CONNECTED. Muestra solo los gamepads conectados y ya configurados en MiSTer](images/es/07-20-connected.png)

    ![Etapa 7.10 - CONNECTED. Muestra solo los gamepads conectados y ya configurados en MiSTer](images/es/07-21-connected-lista.png)

11. **CLONE.** Copia todo de un gamepad a otro. Elija el origen y después el destino.

    ![Etapa 7.11 - CLONE. Copia todo de un gamepad a otro](images/es/07-22-clone.png)

    ![Etapa 7.11 - CLONE. Copia todo de un gamepad a otro](images/es/07-23-clone-origem.png)

    ![Etapa 7.11 - CLONE. Copia todo de un gamepad a otro](images/es/07-24-clone-destino.png)

12. Lea los dos avisos con atención: los CORES, los SLOTS y la TAG del destino son reemplazados.

    ![Etapa 7.12 - Lea los dos avisos con atención](images/es/07-25-clone-confirma.png)

    ![Etapa 7.12 - Lea los dos avisos con atención](images/es/07-26-clone-substituir.png)

    ![Etapa 7.12 - Lea los dos avisos con atención](images/es/07-27-clone-ok.png)

13. **EDIT TAG.** El CLONE copió la TAG Mega/Saturn al Arcade USB. Para corregirla, entre en **EDIT TAG** y elija la opción 11. También es posible elegir una TAG lista o crear una nueva en la opción 10.

    ![Etapa 7.13 - EDIT TAG. El CLONE copió la TAG Mega/Saturn al Arcade USB. Para corregirla, entre en EDIT TAG y elija la opción 11](images/es/07-28-edit-tag.png)

    ![Etapa 7.13 - EDIT TAG. El CLONE copió la TAG Mega/Saturn al Arcade USB. Para corregirla, entre en EDIT TAG y elija la opción 11](images/es/07-29-edit-tag-atual.png)

14. **Antes:** la TAG actual aparece en la primera línea.

    ![Etapa 7.14 - Antes](images/es/07-30-edit-tag-antes.png)

15. **Después:** edite la primera línea, con hasta 42 caracteres. Use Tab para llegar a **Seleccionar**.

    ![Etapa 7.15 - Después](images/es/07-31-edit-tag-depois.png)

16. Confirme la nueva TAG.

    ![Etapa 7.16 - Confirme la nueva TAG](images/es/07-32-edit-tag-confirma.png)

    ![Etapa 7.16 - Confirme la nueva TAG](images/es/07-33-edit-tag-ok.png)

17. **SELECT.** Elija el gamepad en uso. Conecte el 8BitDo M30 en lugar de Arcade USB y selecciónelo para las próximas etapas.

    ![Etapa 7.17 - SELECT. Elija el gamepad en uso](images/es/07-34-select.png)

    ![Etapa 7.17 - SELECT. Elija el gamepad en uso](images/es/07-35-select-lista.png)

    ![Etapa 7.17 - SELECT. Elija el gamepad en uso](images/es/07-36-select-ok.png)

    ![Etapa 7.17 - SELECT. Elija el gamepad en uso](images/es/07-37-menu-final.png)

**Resultado:** Los dos gamepads están registrados, y el 8BitDo M30 es el predeterminado.

> Consejo: El CLONE reemplaza lo que exista en el gamepad de destino. Si tiene dudas, haga un backup antes (etapa 17).

[Volver al índice](#índice)

## Etapa 8: Personalizar los colores: THEME y SELECTOR

**Objetivo:** Cambiar el color de los menús y el color del indicador que marca la opción seleccionada.

**Camino:** **MENU** / SETTINGS / THEME, SELECTOR

1. Con dos o más gamepads registrados, GCM pregunta al abrir cuál se usará. El predeterminado es siempre el primero.

   ![Etapa 8.1 - Con dos o más gamepads registrados, GCM pregunta al abrir cuál se usará](images/es/08-01-abertura-2-gamepads.png)

2. Entre en **SETTINGS** y elija **THEME**.

   ![Etapa 8.2 - Entre en SETTINGS y elija THEME](images/es/08-02-menu-settings.png)

   ![Etapa 8.2 - Entre en SETTINGS y elija THEME](images/es/08-03-theme.png)

3. Seleccione un color. Se aplica en el momento, y la lista sigue abierta para otras pruebas. Ejemplo: **Verde neón**. GCM lleva el selector al inicio de la lista; aquí fue puesto sobre el color elegido.

   ![Etapa 8.3 - Seleccione un color](images/es/08-04-theme-lista.png)

   ![Etapa 8.3 - Seleccione un color](images/es/08-05-theme-neon-green.png)

4. Otros ejemplos: **Magenta** y **Azul**. El tutorial continúa con **Azul**.

   ![Etapa 8.4 - Otros ejemplos](images/es/08-06-theme-magenta.png)

   ![Etapa 8.4 - Otros ejemplos](images/es/08-07-theme-blue.png)

5. Vuelva con **EXIT - Volver** y elija **SELECTOR**.

   ![Etapa 8.5 - Vuelva con EXIT - Volver y elija SELECTOR](images/es/08-08-selector.png)

6. Pruebe los estilos. Ejemplos: **Invertido**, **Retro** y **Contraste**. Los colores de cada estilo dependen del tema.

   ![Etapa 8.6 - Pruebe los estilos](images/es/08-09-selector-lista.png)

   ![Etapa 8.6 - Pruebe los estilos](images/es/08-10-selector-invertido.png)

   ![Etapa 8.6 - Pruebe los estilos](images/es/08-11-selector-retro.png)

   ![Etapa 8.6 - Pruebe los estilos](images/es/08-12-selector-contraste.png)

7. Vuelva al **MENU** para ver el resultado.

   ![Etapa 8.7 - Vuelva al MENU para ver el resultado](images/es/08-13-menu-blue.png)

**Resultado:** El tema y el indicador quedan guardados y valen en las próximas aperturas.

> Consejo: **SELECTOR** no está disponible en el tema **Predeterminado**.

[Volver al índice](#índice)

## Etapa 9: Cambiar el idioma

**Objetivo:** Cambiar el idioma de la interfaz y volver al original.

**Camino:** **MENU** / SETTINGS / LANGUAGE

1. Entre en **SETTINGS / LANGUAGE** y seleccione, por ejemplo, **Inglés**.

   ![Etapa 9.1 - Entre en SETTINGS / LANGUAGE y seleccione, por ejemplo, Inglés](images/es/09-01-language.png)

   ![Etapa 9.1 - Entre en SETTINGS / LANGUAGE y seleccione, por ejemplo, Inglés](images/es/09-03-escolha.png)

2. GCM prepara los textos y vuelve a la lista, ya en el nuevo idioma.

   ![Etapa 9.2 - GCM prepara los textos y vuelve a la lista, ya en el nuevo idioma](images/es/09-02-preparando.png)

   ![Etapa 9.2 - GCM prepara los textos y vuelve a la lista, ya en el nuevo idioma](images/es/09-04-trocado.png)

3. Vuelva por el **SETTINGS MENU** hasta el menú principal. Toda la interfaz está traducida.

   ![Etapa 9.3 - Vuelva por el SETTINGS MENU hasta el menú principal](images/es/09-05-settings-trocado.png)

   ![Etapa 9.3 - Vuelva por el SETTINGS MENU hasta el menú principal](images/es/09-06-menu-trocado.png)

4. Para volver al español, entre de nuevo en **SETTINGS / LANGUAGE** y seleccione **Spanish**.

   ![Etapa 9.4 - Para volver al español, entre de nuevo en SETTINGS / LANGUAGE y seleccione Spanish](images/es/09-07-retorno.png)

   ![Etapa 9.4 - Para volver al español, entre de nuevo en SETTINGS / LANGUAGE y seleccione Spanish](images/es/09-08-retorno-ok.png)

   ![Etapa 9.4 - Para volver al español, entre de nuevo en SETTINGS / LANGUAGE y seleccione Spanish](images/es/09-09-menu-retorno.png)

**Resultado:** Los menús, los mensajes y el HELP cambian de idioma. Los gamepads, CORES y SLOTS no se modifican.

[Volver al índice](#índice)

## Etapa 10: Ajustar los textos y los consejos

**Objetivo:** Elegir mayúsculas o minúsculas, usar o no acentos, activar o desactivar los consejos y cambiar el tamaño de la fuente.

**Camino:** **MENU** / SETTINGS / TEXT CASE, TEXT ACCENTS, TIPS, FONT SIZE

1. **TEXT CASE.** Elija **Solo MAYÚSCULAS**.

   ![Etapa 10.1 - TEXT CASE. Elija Solo MAYÚSCULAS](images/es/10-01-text-case.png)

   ![Etapa 10.1 - TEXT CASE. Elija Solo MAYÚSCULAS](images/es/10-02-case-escolha.png)

2. Los textos pasan a mayúsculas. Para deshacerlo, entre de nuevo en **TEXT CASE** y elija **Mayúsculas/minúsculas**.

   ![Etapa 10.2 - Los textos pasan a mayúsculas](images/es/10-03-case-maiusculas.png)

   ![Etapa 10.2 - Los textos pasan a mayúsculas](images/es/10-04-case-settings.png)

   ![Etapa 10.2 - Los textos pasan a mayúsculas](images/es/10-05-case-desfazer.png)

3. **TEXT ACCENTS.** Responda **No** para quitar los acentos de los textos.

   ![Etapa 10.3 - TEXT ACCENTS. Responda No para quitar los acentos de los textos](images/es/10-06-accents.png)

   ![Etapa 10.3 - TEXT ACCENTS. Responda No para quitar los acentos de los textos](images/es/10-07-accents-nao.png)

   ![Etapa 10.3 - TEXT ACCENTS. Responda No para quitar los acentos de los textos](images/es/10-08-accents-off.png)

4. Entre de nuevo en **TEXT ACCENTS** y responda **Sí** para usar los acentos.

   ![Etapa 10.4 - Entre de nuevo en TEXT ACCENTS y responda Sí para usar los acentos](images/es/10-09-accents-sim.png)

   ![Etapa 10.4 - Entre de nuevo en TEXT ACCENTS y responda Sí para usar los acentos](images/es/10-10-accents-on.png)

5. **TIPS.** Activa o desactiva los consejos del pie y los avisos al lado de las opciones. La línea Status muestra la situación actual.

   ![Etapa 10.5 - TIPS. Activa o desactiva los consejos del pie y los avisos al lado de las opciones](images/es/10-11-tips.png)

   ![Etapa 10.5 - TIPS. Activa o desactiva los consejos del pie y los avisos al lado de las opciones](images/es/10-12-tips-desativar.png)

   ![Etapa 10.5 - TIPS. Activa o desactiva los consejos del pie y los avisos al lado de las opciones](images/es/10-13-tips-off.png)

6. **FONT SIZE.** Las próximas imágenes muestran la pantalla completa en 1920x1080, para comparar los tamaños. La lista está en el tamaño **Pequeña**. Elija **Mediana**.

   ![Etapa 10.6 - FONT SIZE. Las próximas imágenes muestran la pantalla completa en 1920x1080, para comparar los tamaños](images/es/10-14-font-size.png)

   ![Etapa 10.6 - FONT SIZE. Las próximas imágenes muestran la pantalla completa en 1920x1080, para comparar los tamaños](images/es/10-15-font-pequena.png)

7. GCM abre una pantalla de prueba con MiSTer Kun y después pregunta si la ventana apareció completa. Responda **Sí** para mantener el tamaño o **No** para volver al anterior.

   ![Etapa 10.7 - GCM abre una pantalla de prueba con MiSTer Kun y después pregunta si la ventana apareció completa](images/es/10-16-font-teste-media.png)

   ![Etapa 10.7 - GCM abre una pantalla de prueba con MiSTer Kun y después pregunta si la ventana apareció completa](images/es/10-17-font-confirma.png)

8. La lista en el tamaño **Mediana**.

   ![Etapa 10.8 - La lista en el tamaño Mediana](images/es/10-18-font-media.png)

9. Prueba y lista en el tamaño **Grande**.

   ![Etapa 10.9 - Prueba y lista en el tamaño Grande](images/es/10-19-font-teste-grande.png)

   ![Etapa 10.9 - Prueba y lista en el tamaño Grande](images/es/10-20-font-grande.png)

10. Prueba y lista en el tamaño **Extra grande**.

    ![Etapa 10.10 - Prueba y lista en el tamaño Extra grande](images/es/10-21-font-teste-extra-grande.png)

    ![Etapa 10.10 - Prueba y lista en el tamaño Extra grande](images/es/10-22-font-extra-grande.png)

**Resultado:** Las preferencias de texto y de fuente quedan guardadas.

> Consejo: Si la fuente queda demasiado grande para su pantalla, apague MiSTer con GCM abierto. En la próxima apertura, la fuente vuelve al tamaño **Pequeña**.

[Volver al índice](#índice)

## Etapa 11: Renombrar un CORE

**Objetivo:** Mostrar el CORE Intellivision con el nombre Mattel Intellivision en los menús de GCM.

**Camino:** **MENU** / RENAME / RENAME

1. Entre en **RENAME**, elija **RENAME** y seleccione **Intellivision**.

   ![Etapa 11.1 - Entre en RENAME, elija RENAME y seleccione Intellivision](images/es/11-01-menu-rename.png)

   ![Etapa 11.1 - Entre en RENAME, elija RENAME y seleccione Intellivision](images/es/11-02-rename.png)

   ![Etapa 11.1 - Entre en RENAME, elija RENAME y seleccione Intellivision](images/es/11-03-escolha.png)

2. **Antes:** el campo se abre vacío. El nombre puede tener hasta 25 caracteres.

   ![Etapa 11.2 - Antes](images/es/11-04-antes.png)

3. **Después:** escriba `Mattel Intellivision` y elija **Renombrar**.

   ![Etapa 11.3 - Después](images/es/11-05-depois.png)

4. Verifique los nombres y confirme con **Sí**.

   ![Etapa 11.4 - Verifique los nombres y confirme con Sí](images/es/11-06-confirma.png)

   ![Etapa 11.4 - Verifique los nombres y confirme con Sí](images/es/11-07-ok.png)

5. **RENAME / LIST** muestra los nombres originales y los personalizados.

   ![Etapa 11.5 - RENAME / LIST muestra los nombres originales y los personalizados](images/es/11-08-list.png)

   ![Etapa 11.5 - RENAME / LIST muestra los nombres originales y los personalizados](images/es/11-09-list-renomeados.png)

6. El nuevo nombre aparece en la lista de **CORES** y en el título del **CORE MENU**.

   ![Etapa 11.6 - El nuevo nombre aparece en la lista de CORES y en el título del CORE MENU](images/es/11-10-menu-cores.png)

   ![Etapa 11.6 - El nuevo nombre aparece en la lista de CORES y en el título del CORE MENU](images/es/11-11-cores.png)

   ![Etapa 11.6 - El nuevo nombre aparece en la lista de CORES y en el título del CORE MENU](images/es/11-12-core-menu.png)

**Resultado:** Solo cambia el nombre mostrado. Los archivos siguen con el nombre real del CORE.

> Consejo: Para volver al nombre original, repita el procedimiento y escriba `reset`.

[Volver al índice](#índice)

## Etapa 12: Consultar el names.txt

**Objetivo:** Descubrir el nombre real de un CORE a partir del nombre mostrado en el menú de MiSTer.

**Camino:** **MENU** / VIEW

1. Elija **VIEW**. La columna izquierda muestra el nombre real del CORE, usado en los archivos `.map` y en **ADD / EXPERT**. La derecha muestra el nombre visible en el menú de MiSTer. Ejemplo: el nombre real es **Apple-II**, y el menú muestra **Apple IIe**.

   ![Etapa 12.1 - Elija VIEW. La columna izquierda muestra el nombre real del CORE, usado en los archivos .map y en ADD / EXPERT. La derecha muestra el nombre visible en el menú de MiSTer](images/es/12-01-menu-view.png)

   ![Etapa 12.1 - Elija VIEW. La columna izquierda muestra el nombre real del CORE, usado en los archivos .map y en ADD / EXPERT. La derecha muestra el nombre visible en el menú de MiSTer](images/es/12-02-names-inicio.png)

2. Use Page Down para recorrer la lista y **Cerrar** para volver.

   ![Etapa 12.2 - Use Page Down para recorrer la lista y Cerrar para volver](images/es/12-03-names-intellivision.png)

**Resultado:** Usted sabe qué nombre escribir en el modo EXPERT.

> Consejo: Esta opción necesita el archivo `names.txt` en la raíz de la tarjeta SD. Los nombres personalizados en **RENAME** son solo de GCM y no cambian ese archivo.

[Volver al índice](#índice)

## Etapa 13: Organizar los SLOTS

**Objetivo:** Mover, intercambiar, copiar, sobrescribir y eliminar SLOTS.

**Camino:** **MENU** / CORES / Mattel Intellivision / SLOT TOOLS

1. **Posición anterior:** el SLOT con U 0 R está en la posición 3.

   ![Etapa 13.1 - Posición anterior](images/es/13-01-antes.png)

2. **MOVE.** Entre en **SLOT TOOLS** y elija **MOVE**.

   ![Etapa 13.2 - MOVE. Entre en SLOT TOOLS y elija MOVE](images/es/13-02-slot-tools.png)

   ![Etapa 13.2 - MOVE. Entre en SLOT TOOLS y elija MOVE](images/es/13-03-move.png)

3. Seleccione el SLOT 3 y después la posición 1.

   ![Etapa 13.3 - Seleccione el SLOT 3 y después la posición 1](images/es/13-04-move-origem.png)

   ![Etapa 13.3 - Seleccione el SLOT 3 y después la posición 1](images/es/13-05-move-destino.png)

4. Confirme con **Sí**.

   ![Etapa 13.4 - Confirme con Sí](images/es/13-06-move-confirma.png)

   ![Etapa 13.4 - Confirme con Sí](images/es/13-07-move-ok.png)

5. **Nueva posición:** el SLOT con U 0 R está en la posición 1, y los otros fueron renumerados. La flecha ⇒ acompañó al SLOT en uso.

   ![Etapa 13.5 - Nueva posición](images/es/13-08-move-resultado.png)

6. **SWITCH.** Intercambia dos SLOTS. Seleccione el SLOT 1 y el SLOT 2.

   ![Etapa 13.6 - SWITCH. Intercambia dos SLOTS. Seleccione el SLOT 1 y el SLOT 2](images/es/13-09-switch.png)

   ![Etapa 13.6 - SWITCH. Intercambia dos SLOTS. Seleccione el SLOT 1 y el SLOT 2](images/es/13-10-switch-primeiro.png)

   ![Etapa 13.6 - SWITCH. Intercambia dos SLOTS. Seleccione el SLOT 1 y el SLOT 2](images/es/13-11-switch-segundo.png)

7. Confirme y vea el resultado.

   ![Etapa 13.7 - Confirme y vea el resultado](images/es/13-12-switch-confirma.png)

   ![Etapa 13.7 - Confirme y vea el resultado](images/es/13-13-switch-ok.png)

   ![Etapa 13.7 - Confirme y vea el resultado](images/es/13-14-switch-resultado.png)

8. **COPY.** Crea un nuevo SLOT igual a otro, útil como punto de partida. Seleccione el SLOT 1.

   ![Etapa 13.8 - COPY. Crea un nuevo SLOT igual a otro, útil como punto de partida](images/es/13-15-copy.png)

   ![Etapa 13.8 - COPY. Crea un nuevo SLOT igual a otro, útil como punto de partida](images/es/13-16-copy-slot.png)

9. Confirme. La copia pasa a ser el SLOT 4.

   ![Etapa 13.9 - Confirme](images/es/13-17-copy-confirma.png)

   ![Etapa 13.9 - Confirme](images/es/13-18-copy-ok.png)

   ![Etapa 13.9 - Confirme](images/es/13-19-copy-resultado.png)

10. **OVERWRITE.** Graba la configuración actual del CORE en un SLOT que ya existe. Seleccione el SLOT 4.

    ![Etapa 13.10 - OVERWRITE. Graba la configuración actual del CORE en un SLOT que ya existe](images/es/13-20-overwrite.png)

    ![Etapa 13.10 - OVERWRITE. Graba la configuración actual del CORE en un SLOT que ya existe](images/es/13-21-overwrite-slot.png)

11. Confirme. El LAYOUT y los juegos del SLOT no cambian, así que actualícelos si hace falta.

    ![Etapa 13.11 - Confirme](images/es/13-22-overwrite-confirma.png)

    ![Etapa 13.11 - Confirme](images/es/13-23-overwrite-ok.png)

    ![Etapa 13.11 - Confirme](images/es/13-24-overwrite-resultado.png)

12. **DELETE.** Elimina un SLOT. Seleccione el SLOT 4.

    ![Etapa 13.12 - DELETE. Elimina un SLOT. Seleccione el SLOT 4](images/es/13-25-delete.png)

    ![Etapa 13.12 - DELETE. Elimina un SLOT. Seleccione el SLOT 4](images/es/13-26-delete-slot.png)

13. Confirme. Como el SLOT 4 era el cargado, la flecha desaparece y el pie vuelve a mostrar **LOADED SLOT:X**.

    ![Etapa 13.13 - Confirme](images/es/13-27-delete-confirma.png)

    ![Etapa 13.13 - Confirme](images/es/13-28-delete-ok.png)

    ![Etapa 13.13 - Confirme](images/es/13-29-delete-resultado.png)

**Resultado:** Los SLOTS quedan en el orden deseado y siempre numerados en secuencia.

> Consejo: El contenido de un SLOT eliminado no se puede recuperar.

[Volver al índice](#índice)

## Etapa 14: Hacer anotaciones

**Objetivo:** Guardar un texto libre para el CORE y el gamepad seleccionados.

**Camino:** **MENU** / CORES / Mattel Intellivision / NOTES

1. Elija **NOTES** y después **EDIT**.

   ![Etapa 14.1 - Elija NOTES y después EDIT](images/es/14-01-notes.png)

   ![Etapa 14.1 - Elija NOTES y después EDIT](images/es/14-02-edit.png)

2. **Antes:** la página está vacía.

   ![Etapa 14.2 - Antes](images/es/14-03-antes.png)

3. **Después:** escriba el texto, use Tab para llegar a **Guardar** y confirme.

   ![Etapa 14.3 - Después](images/es/14-04-depois.png)

4. GCM confirma que se guardó.

   ![Etapa 14.4 - GCM confirma que se guardó](images/es/14-05-ok.png)

5. Para consultar, elija **READ**.

   ![Etapa 14.5 - Para consultar, elija READ](images/es/14-06-read.png)

   ![Etapa 14.5 - Para consultar, elija READ](images/es/14-07-leitura.png)

**Resultado:** Las anotaciones quedan guardadas junto con el CORE.

[Volver al índice](#índice)

## Etapa 15: Limpiar la configuración de un CORE

**Objetivo:** Quitar de MiSTer la configuración específica de un CORE y conocer DELETE MAPS.

**Camino:** **MENU** / CORES / Apple-II / CLEANUP

1. Entre en **CLEANUP** y elija **CLEAR CORE**.

   ![Etapa 15.1 - Entre en CLEANUP y elija CLEAR CORE](images/es/15-01-cleanup.png)

   ![Etapa 15.1 - Entre en CLEANUP y elija CLEAR CORE](images/es/15-02-clear-core.png)

2. Confirme con **Sí**. Los archivos `.map` del CORE se borran de la carpeta `inputs`, solo para el gamepad en uso. Los SLOTS no cambian.

   ![Etapa 15.2 - Confirme con Sí](images/es/15-03-clear-confirma.png)

   ![Etapa 15.2 - Confirme con Sí](images/es/15-04-clear-ok.png)

3. El pie muestra **LOADED SLOT:NC**: el CORE no tiene configuración específica y usa la predeterminada de MiSTer. Para volver a usar una configuración guardada, entre en **LOAD LAYOUT**.

   ![Etapa 15.3 - El pie muestra LOADED SLOT:NC: el CORE no tiene configuración específica y usa la predeterminada de MiSTer](images/es/15-05-nc.png)

4. Aquí, se cargó el SLOT 1. Para conocer la otra opción, entre de nuevo en **CLEANUP**.

   ![Etapa 15.4 - Aquí, se cargó el SLOT 1](images/es/15-06-recarregado.png)

5. **DELETE MAPS** es una función avanzada. Lea el aviso con atención: borra un tipo de configuración de MiSTer y de los SLOTS de **todos** los gamepads.

   ![Etapa 15.5 - DELETE MAPS es una función avanzada](images/es/15-07-delete-maps.png)

   ![Etapa 15.5 - DELETE MAPS es una función avanzada](images/es/15-08-delete-maps-aviso.png)

6. Si quiere continuar, abra el menú, elija el CORE y después **JOYSTICK** o **REMAP**. En este tutorial no se borra nada: elija **RETURN**.

   ![Etapa 15.6 - Si quiere continuar, abra el menú, elija el CORE y después JOYSTICK o REMAP. En este tutorial no se borra nada](images/es/15-09-delete-maps-abrir.png)

   ![Etapa 15.6 - Si quiere continuar, abra el menú, elija el CORE y después JOYSTICK o REMAP. En este tutorial no se borra nada](images/es/15-10-delete-maps-cores.png)

   ![Etapa 15.6 - Si quiere continuar, abra el menú, elija el CORE y después JOYSTICK o REMAP. En este tutorial no se borra nada](images/es/15-11-delete-maps-menu.png)

**Resultado:** Apple-II fue limpiado y después volvió a usar el SLOT 1.

[Volver al índice](#índice)

## Etapa 16: Modo EXPERT y eliminación de CORES y gamepads

**Objetivo:** Agregar un CORE por el nombre, eliminar lo que ya no se usa y recuperar un gamepad eliminado.

**Camino:** **MENU** / ADD; **MENU** / DELETE; **MENU** / GAMEPADS / DELETE

1. **ADD / FOLDERS** define en qué carpetas el modo EXPERT busca CORES. Use la barra espaciadora para marcar o desmarcar. La carpeta Arcade no se puede usar.

   ![Etapa 16.1 - ADD / FOLDERS define en qué carpetas el modo EXPERT busca CORES. Use la barra espaciadora para marcar o desmarcar](images/es/16-01-folders.png)

   ![Etapa 16.1 - ADD / FOLDERS define en qué carpetas el modo EXPERT busca CORES. Use la barra espaciadora para marcar o desmarcar](images/es/16-02-folders-lista.png)

2. **ADD / LIST** muestra los CORES encontrados en esas carpetas, con el nombre real.

   ![Etapa 16.2 - ADD / LIST muestra los CORES encontrados en esas carpetas, con el nombre real](images/es/16-03-list.png)

   ![Etapa 16.2 - ADD / LIST muestra los CORES encontrados en esas carpetas, con el nombre real](images/es/16-04-list-cores.png)

3. Elija **ADD / EXPERT**. **Antes:** el campo se abre vacío.

   ![Etapa 16.3 - Elija ADD / EXPERT. Antes](images/es/16-05-expert.png)

   ![Etapa 16.3 - Elija ADD / EXPERT. Antes](images/es/16-06-expert-antes.png)

4. **Después:** escriba el nombre real del CORE, por ejemplo `NES`.

   ![Etapa 16.4 - Después](images/es/16-07-expert-depois.png)

5. Confirme. El CORE entra en la lista aunque no tenga una configuración previa.

   ![Etapa 16.5 - Confirme](images/es/16-08-expert-confirma.png)

   ![Etapa 16.5 - Confirme](images/es/16-09-expert-ok.png)

   ![Etapa 16.5 - Confirme](images/es/16-10-cores.png)

6. Para eliminar un CORE, use **DELETE** en el **MENU**, selecciónelo y confirme.

   ![Etapa 16.6 - Para eliminar un CORE, use DELETE en el MENU, selecciónelo y confirme](images/es/16-11-delete-core.png)

   ![Etapa 16.6 - Para eliminar un CORE, use DELETE en el MENU, selecciónelo y confirme](images/es/16-12-delete-core-lista.png)

   ![Etapa 16.6 - Para eliminar un CORE, use DELETE en el MENU, selecciónelo y confirme](images/es/16-13-delete-core-confirma.png)

7. GCM pregunta si debe mantener los archivos. Con **No**, los SLOTS se borran. Con **Sí**, vuelven si el CORE se agrega de nuevo.

   ![Etapa 16.7 - GCM pregunta si debe mantener los archivos](images/es/16-14-delete-core-arquivos.png)

   ![Etapa 16.7 - GCM pregunta si debe mantener los archivos](images/es/16-15-delete-core-ok.png)

8. Para eliminar un gamepad, use **GAMEPADS / DELETE**.

   ![Etapa 16.8 - Para eliminar un gamepad, use GAMEPADS / DELETE](images/es/16-16-delete-gamepad.png)

   ![Etapa 16.8 - Para eliminar un gamepad, use GAMEPADS / DELETE](images/es/16-17-delete-gamepad-lista.png)

   ![Etapa 16.8 - Para eliminar un gamepad, use GAMEPADS / DELETE](images/es/16-18-delete-gamepad-confirma.png)

9. En este ejemplo los archivos se mantienen con **Sí**.

   ![Etapa 16.9 - En este ejemplo los archivos se mantienen con Sí](images/es/16-19-delete-gamepad-arquivos.png)

   ![Etapa 16.9 - En este ejemplo los archivos se mantienen con Sí](images/es/16-20-delete-gamepad-ok.png)

   ![Etapa 16.9 - En este ejemplo los archivos se mantienen con Sí](images/es/16-21-delete-gamepad-info.png)

   ![Etapa 16.9 - En este ejemplo los archivos se mantienen con Sí](images/es/16-22-delete-gamepad-lista-final.png)

10. Al conectar Arcade USB y registrarlo otra vez en **GAMEPADS / REGISTER**, la carpeta guardada se restaura, con sus CORES y SLOTS.

    ![Etapa 16.10 - Al conectar Arcade USB y registrarlo otra vez en GAMEPADS / REGISTER, la carpeta guardada se restaura, con sus CORES y SLOTS](images/es/16-23-registrar-restaurado.png)

    ![Etapa 16.10 - Al conectar Arcade USB y registrarlo otra vez en GAMEPADS / REGISTER, la carpeta guardada se restaura, con sus CORES y SLOTS](images/es/16-24-registrar-lista.png)

**Resultado:** NES fue agregado y eliminado, y Arcade USB fue eliminado y recuperado.

> Consejo: Un gamepad recién registrado pasa a ser el predeterminado. Use **GAMEPADS / SELECT** para volver al 8BitDo M30, usado en las próximas etapas.

[Volver al índice](#índice)

## Etapa 17: Backup, RESET y restauración

**Objetivo:** Guardar todo en un archivo, devolver GCM al estado inicial y recuperar las configuraciones.

**Camino:** **MENU** / SETTINGS / ADVANCED / BACKUP, RESET

1. **Estado inicial:** 2 gamepads y 2 CORES.

   ![Etapa 17.1 - Estado inicial](images/es/17-01-estado-inicial.png)

   Archivos en la carpeta `inputs`:

   ```text
   Apple-II_advanced_input_2dc8_0651_v1.map
   Intellivision_input_2dc8_0651_v3.map
   input_1532_0401_v3.map
   input_2dc8_0651_v3.map
   ```

2. **Backup.** Entre en **SETTINGS / ADVANCED / BACKUP** y elija **SAVE**.

   ![Etapa 17.2 - Backup](images/es/17-02-settings.png)

   ![Etapa 17.2 - Backup](images/es/17-03-advanced.png)

   ![Etapa 17.2 - Backup](images/es/17-04-save.png)

3. Confirme y responda **No** para guardar solo los archivos de GCM. El backup se crea en la raíz de la tarjeta SD, con la fecha y la hora en el nombre y el final `gcm`.

   ![Etapa 17.3 - Confirme y responda No para guardar solo los archivos de GCM. El backup se crea en la raíz de la tarjeta SD, con la fecha y la hora en el nombre y el final gcm](images/es/17-05-save-confirma.png)

   ![Etapa 17.3 - Confirme y responda No para guardar solo los archivos de GCM. El backup se crea en la raíz de la tarjeta SD, con la fecha y la hora en el nombre y el final gcm](images/es/17-06-save-gcm.png)

   ![Etapa 17.3 - Confirme y responda No para guardar solo los archivos de GCM. El backup se crea en la raíz de la tarjeta SD, con la fecha y la hora en el nombre y el final gcm](images/es/17-07-save-gcm-ok.png)

4. Elija **SAVE** otra vez y ahora responda **Sí** para incluir también los archivos `.map` de MiSTer. El nombre termina en `gcm_full`.

   ![Etapa 17.4 - Elija SAVE otra vez y ahora responda Sí para incluir también los archivos .map de MiSTer](images/es/17-08-save-2.png)

   ![Etapa 17.4 - Elija SAVE otra vez y ahora responda Sí para incluir también los archivos .map de MiSTer](images/es/17-09-save-full.png)

   ![Etapa 17.4 - Elija SAVE otra vez y ahora responda Sí para incluir también los archivos .map de MiSTer](images/es/17-10-save-info.png)

   ![Etapa 17.4 - Elija SAVE otra vez y ahora responda Sí para incluir también los archivos .map de MiSTer](images/es/17-11-save-ok.png)

5. **RESET.** En **ADVANCED**, elija **RESET**. GCM pide dos confirmaciones y avisa que las carpetas de los gamepads se mantienen.

   ![Etapa 17.5 - RESET. En ADVANCED, elija RESET. GCM pide dos confirmaciones y avisa que las carpetas de los gamepads se mantienen](images/es/17-12-reset.png)

   ![Etapa 17.5 - RESET. En ADVANCED, elija RESET. GCM pide dos confirmaciones y avisa que las carpetas de los gamepads se mantienen](images/es/17-13-reset-confirma-1.png)

   ![Etapa 17.5 - RESET. En ADVANCED, elija RESET. GCM pide dos confirmaciones y avisa que las carpetas de los gamepads se mantienen](images/es/17-14-reset-info.png)

   ![Etapa 17.5 - RESET. En ADVANCED, elija RESET. GCM pide dos confirmaciones y avisa que las carpetas de los gamepads se mantienen](images/es/17-15-reset-confirma-2.png)

6. Presione **Cerrar** para reiniciar. GCM se abre en inglés, con el tema predeterminado y sin gamepads registrados.

   ![Etapa 17.6 - Presione Cerrar para reiniciar](images/es/17-16-reset-ok.png)

   ![Etapa 17.6 - Presione Cerrar para reiniciar](images/es/17-17-reset-sem-gamepads.png)

7. Los gamepads aparecen para registro, porque el RESET no borra los archivos de MiSTer. Elija **EXIT - Back** y vuelva al **MENU**, que muestra 0 gamepads y 0 CORES.

   ![Etapa 17.7 - Los gamepads aparecen para registro, porque el RESET no borra los archivos de MiSTer](images/es/17-18-reset-registro.png)

   ![Etapa 17.7 - Los gamepads aparecen para registro, porque el RESET no borra los archivos de MiSTer](images/es/17-19-reset-menu.png)

8. Si quiere hacer la restauración en español, cambie el idioma en **SETTINGS / LANGUAGE**.

   ![Etapa 17.8 - Si quiere hacer la restauración en español, cambie el idioma en SETTINGS / LANGUAGE](images/es/17-20-reset-idioma.png)

   ![Etapa 17.8 - Si quiere hacer la restauración en español, cambie el idioma en SETTINGS / LANGUAGE](images/es/17-21-reset-menu-idioma.png)

9. **Restauración.** Para demostrar la recuperación de los archivos de MiSTer, todos los `.map` fueron borrados de la carpeta `inputs` en este punto, fuera de GCM. Entre en **BACKUP / RESTORE** y seleccione el archivo `gcm_full`, el único que contiene los `.map`.

   ![Etapa 17.9 - Restauración](images/es/17-22-restore.png)

   ![Etapa 17.9 - Restauración](images/es/17-23-restore-arquivo.png)

10. Lea y confirme cada aviso. Un backup `full` sobrescribe los `.map` del mismo nombre en MiSTer.

    ![Etapa 17.10 - Lea y confirme cada aviso](images/es/17-24-restore-confirma-1.png)

    ![Etapa 17.10 - Lea y confirme cada aviso](images/es/17-25-restore-confirma-2.png)

    ![Etapa 17.10 - Lea y confirme cada aviso](images/es/17-26-restore-confirma-3.png)

    ![Etapa 17.10 - Lea y confirme cada aviso](images/es/17-27-restore-info.png)

    ![Etapa 17.10 - Lea y confirme cada aviso](images/es/17-28-restore-confirma-4.png)

11. GCM confirma la restauración. El idioma, el tema, los 2 gamepads y los 2 CORES están de vuelta.

    ![Etapa 17.11 - GCM confirma la restauración](images/es/17-29-restore-ok-1.png)

    ![Etapa 17.11 - GCM confirma la restauración](images/es/17-30-restore-ok-2.png)

    ![Etapa 17.11 - GCM confirma la restauración](images/es/17-32-restaurado-menu.png)

    Archivos en la carpeta `inputs` después de la restauración:

    ```text
    Apple-II_advanced_input_2dc8_0651_v1.map
    Intellivision_input_2dc8_0651_v3.map
    input_1532_0401_v3.map
    input_2dc8_0651_v3.map
    ```

12. Los gamepads vuelven con sus nombres, incluido Arcade USB, y los CORES también, incluido Mattel Intellivision.

    ![Etapa 17.12 - Los gamepads vuelven con sus nombres, incluido Arcade USB, y los CORES también, incluido Mattel Intellivision](images/es/17-33-restaurado-gamepads.png)

    ![Etapa 17.12 - Los gamepads vuelven con sus nombres, incluido Arcade USB, y los CORES también, incluido Mattel Intellivision](images/es/17-34-restaurado-cores.png)

13. En Apple-II, los 2 SLOTS, el SLOT cargado, los LAYOUTS y los juegos fueron recuperados.

    ![Etapa 17.13 - En Apple-II, los 2 SLOTS, el SLOT cargado, los LAYOUTS y los juegos fueron recuperados](images/es/17-35-restaurado-core-menu.png)

    ![Etapa 17.13 - En Apple-II, los 2 SLOTS, el SLOT cargado, los LAYOUTS y los juegos fueron recuperados](images/es/17-36-restaurado-layouts.png)

    ![Etapa 17.13 - En Apple-II, los 2 SLOTS, el SLOT cargado, los LAYOUTS y los juegos fueron recuperados](images/es/17-37-restaurado-games.png)

14. **BACKUP / DELETE** borra un archivo de backup que ya no es necesario. Aquí es el `gcm`, porque el `gcm_full` ya contiene todo. Cópielo antes a la computadora, si quiere guardarlo.

    ![Etapa 17.14 - BACKUP / DELETE borra un archivo de backup que ya no es necesario](images/es/17-38-delete-backup.png)

    ![Etapa 17.14 - BACKUP / DELETE borra un archivo de backup que ya no es necesario](images/es/17-39-delete-backup-arquivo.png)

    ![Etapa 17.14 - BACKUP / DELETE borra un archivo de backup que ya no es necesario](images/es/17-40-delete-backup-confirma.png)

    ![Etapa 17.14 - BACKUP / DELETE borra un archivo de backup que ya no es necesario](images/es/17-41-delete-backup-ok.png)

**Resultado:** Las configuraciones de GCM y los archivos `.map` de MiSTer volvieron al estado del backup.

[Volver al índice](#índice)

## Etapa 18: Usar GCM Loader en el día a día

**Objetivo:** Cargar un SLOT ya guardado en una versión simplificada, sin los menús de configuración.

**Camino:** MiSTer / Scripts / `gamepad_config_loader.sh`

1. Copie `gamepad_config_loader.sh` a la carpeta `Scripts`, junto con `gamepad_config_manager.sh`, y ábralo. Seleccione el gamepad. También pasa a ser el predeterminado en la versión completa.

   ![Etapa 18.1 - Copie gamepad_config_loader.sh a la carpeta Scripts, junto con gamepad_config_manager.sh, y ábralo](images/es/18-01-loader-gamepads.png)

2. Seleccione el CORE.

   ![Etapa 18.2 - Seleccione el CORE](images/es/18-02-loader-cores.png)

3. La pantalla de opciones solo tiene las funciones para cargar y consultar los SLOTS y para leer las notas. Entre en **LOAD LAYOUT**. **LOAD GAME** permite elegir por el juego.

   ![Etapa 18.3 - La pantalla de opciones solo tiene las funciones para cargar y consultar los SLOTS y para leer las notas](images/es/18-03-loader-opcoes.png)

4. Seleccione el SLOT 1 y confirme con **Sí**.

   ![Etapa 18.4 - Seleccione el SLOT 1 y confirme con Sí](images/es/18-04-loader-slot.png)

   ![Etapa 18.4 - Seleccione el SLOT 1 y confirme con Sí](images/es/18-05-loader-confirma.png)

   ![Etapa 18.4 - Seleccione el SLOT 1 y confirme con Sí](images/es/18-06-loader-ok.png)

5. El pie muestra **LOADED SLOT:1**. Para salir, use **BACK** hasta la lista de gamepads y elija **EXIT**.

   ![Etapa 18.5 - El pie muestra LOADED SLOT:1](images/es/18-07-loader-final.png)

**Resultado:** El SLOT está en uso en MiSTer. El Loader usa los gamepads, los CORES, los SLOTS, el idioma y el tema de la versión completa.

> Consejo: El Loader no funciona solo. Para registrar gamepads, agregar CORES, guardar SLOTS y escribir notas, use la versión completa.

[Volver al índice](#índice)

## Etapa 19: Desinstalar GCM

**Objetivo:** Eliminar GCM, el Loader y su carpeta de MiSTer.

**Camino:** **MENU** / SETTINGS / ADVANCED / UNINSTALL

1. Elija **UNINSTALL**.

   ![Etapa 19.1 - Elija UNINSTALL](images/es/19-01-uninstall.png)

2. GCM pide tres confirmaciones. Elija **No** en cualquiera para desistir.

   ![Etapa 19.2 - GCM pide tres confirmaciones](images/es/19-02-confirma-1.png)

   ![Etapa 19.2 - GCM pide tres confirmaciones](images/es/19-03-confirma-2.png)

   ![Etapa 19.2 - GCM pide tres confirmaciones](images/es/19-04-confirma-3.png)

3. El mensaje final aparece durante 2 segundos y el script termina.

   ![Etapa 19.3 - El mensaje final aparece durante 2 segundos y el script termina](images/es/19-05-concluido.png)

**Resultado:** El script, el Loader y la carpeta `Scripts/gcm` son eliminados. Los archivos `.map` de MiSTer siguen en la carpeta `inputs`.

> Consejo: Haga un backup antes (etapa 17). Los archivos eliminados no se pueden recuperar.

[Volver al índice](#índice)
