# GCM - Visual Tutorial

This tutorial shows, screen by screen, how to use Gamepad Config Manager on MiSTer FPGA. It complements the `HELP_en.md` and follows a learning order: each step starts where the previous one ended.

## INDEX

- [Before you start](#before-you-start)
- [Step 1: First run, with no gamepads](#step-1-first-run-with-no-gamepads)
- [Step 2: Register the first gamepad](#step-2-register-the-first-gamepad)
- [Step 3: Add Intellivision and save the first SLOT](#step-3-add-intellivision-and-save-the-first-slot)
- [Step 4: Create more SLOTS and view LAYOUTS and GAMES](#step-4-create-more-slots-and-view-layouts-and-games)
- [Step 5: Add the Apple-II CORE](#step-5-add-the-apple-ii-core)
- [Step 6: Load a SLOT](#step-6-load-a-slot)
- [Step 7: Add and manage a second gamepad](#step-7-add-and-manage-a-second-gamepad)
- [Step 8: Customize colors: THEME and SELECTOR](#step-8-customize-colors-theme-and-selector)
- [Step 9: Change the language](#step-9-change-the-language)
- [Step 10: Adjust text and tips](#step-10-adjust-text-and-tips)
- [Step 11: Rename a CORE](#step-11-rename-a-core)
- [Step 12: View names.txt](#step-12-view-namestxt)
- [Step 13: Organize SLOTS](#step-13-organize-slots)
- [Step 14: Keep notes](#step-14-keep-notes)
- [Step 15: Clear a CORE configuration](#step-15-clear-a-core-configuration)
- [Step 16: EXPERT mode and deleting CORES and gamepads](#step-16-expert-mode-and-deleting-cores-and-gamepads)
- [Step 17: Backup, RESET and restore](#step-17-backup-reset-and-restore)
- [Step 18: Use GCM Loader every day](#step-18-use-gcm-loader-every-day)
- [Step 19: Uninstall GCM](#step-19-uninstall-gcm)

## Before you start

- For folders, `inputs` means `/media/fat/config/inputs`, and `Scripts` means `/media/fat/Scripts`.
- In menus, use the arrows to choose and Enter to confirm. In edit screens, Tab moves from the text to the buttons.
- The keyboard is needed only for typing. Everything else works with the gamepad.
- The ⇒ arrow marks the gamepads connected now and the current SLOT.
- The examples use an 8BitDo M30 (`2dc8_0651`) and a second gamepad (`1532_0401`), with the Intellivision and Apple-II CORES. Only the gamepad in use in each step is connected.
- The screens were captured with GCM 1.0 (2026-12-31) on a Linux terminal, with `dialog` 1.3-20200327 and GCM's own fonts and themes. The gamepads and `.map` files are simulated. Empty margins were cropped, except in the FONT SIZE screens.

## Step 1: First run, with no gamepads

**Purpose:** See the questions asked on the first launch and what GCM shows when no gamepad has been configured in MiSTer.

**Path:** MiSTer: Scripts / gamepad_config_manager

1. Open the script from the MiSTer Scripts menu. The opening screen stays on while GCM creates its files.

   ![Step 1.1 - Open the script from the MiSTer Scripts menu](images/en/01-01-abertura.png)

2. Choose the language. This screen is always in English.

   ![Step 1.2 - Choose the language](images/en/01-02-idioma.png)

3. Choose how text is displayed: **Uppercase/Lowercase** or **Only Uppercase**.

   ![Step 1.3 - Choose how text is displayed](images/en/01-03-text-case.png)

4. Choose the font size. To keep the current one, use **Confirm this font size**.

   ![Step 1.4 - Choose the font size](images/en/01-04-font-size.png)

5. Choose the menu color. To keep the current one, use **Confirm this color**. If you pick another color, GCM also asks for the indicator color (see step 8).

   ![Step 1.5 - Choose the menu color](images/en/01-05-theme.png)

6. Leave tips enabled if you have never used GCM. They point to the next step in the menus.

   ![Step 1.6 - Leave tips enabled if you have never used GCM. They point to the next step in the menus](images/en/01-06-tips.png)

7. GCM offers to open the HELP. In this example the answer is **No**; HELP can be opened later from the **MENU**.

   ![Step 1.7 - GCM offers to open the HELP. In this example the answer is No; HELP can be opened later from the MENU](images/en/01-07-ler-help.png)

8. With no registered gamepads, this notice explains what to do. Press **EXIT**.

   ![Step 1.8 - With no registered gamepads, this notice explains what to do](images/en/01-08-nenhum-gamepad.png)

9. GCM looks for `input*.map` files in the `inputs` folder and reports that there are none: **No gamepad configured for MiSTer or CORE.**

   ![Step 1.9 - GCM looks for input.map files in the inputs folder and reports that there are none](images/en/01-09-nao-configurado.png)

10. Choose **Yes** to exit and configure the gamepad in MiSTer.

    ![Step 1.10 - Choose Yes to exit and configure the gamepad in MiSTer](images/en/01-10-sair.png)

11. The script ends and shows its version.

    ![Step 1.11 - The script ends and shows its version](images/en/01-11-fim.png)

**Result:** GCM is installed and set up, but there is no gamepad to register yet.

[Back to index](#index)

## Step 2: Register the first gamepad

**Purpose:** Register gamepad `2dc8_0651`, choose its TAG and see why a CORE must be configured before it can be added.

**Path:** **MENU** / GAMEPADS / REGISTER (opens by itself when no gamepad is registered)

1. In MiSTer, configure the gamepad in **Define joystick buttons**. MiSTer creates `input_2dc8_0651_v3.map` in the `inputs` folder. Then open GCM.

   ![Step 2.1 - In MiSTer, configure the gamepad in Define joystick buttons](images/en/02-01-abertura.png)

2. The notice still appears because the gamepad is not registered in GCM yet. Press **EXIT**.

   ![Step 2.2 - The notice still appears because the gamepad is not registered in GCM yet](images/en/02-02-aviso.png)

3. The gamepad is now listed with its ID and model. The ⇒ arrow means it is connected. Select it.

   ![Step 2.3 - The gamepad is now listed with its ID and model](images/en/02-03-lista-registro.png)

4. Confirm with **Yes**.

   ![Step 2.4 - Confirm with Yes](images/en/02-04-confirma.png)

5. Choose the TAG, the button ruler used in LAYOUTS. For the 8BitDo M30, choose **Mega/Saturn**.

   ![Step 2.5 - Choose the TAG, the button ruler used in LAYOUTS. For the 8BitDo M30, choose Mega/Saturn](images/en/02-05-tag.png)

6. Confirm the TAG with **Yes**.

   ![Step 2.6 - Confirm the TAG with Yes](images/en/02-06-tag-confirma.png)

7. GCM confirms the registration and shows the updated list.

   ![Step 2.7 - GCM confirms the registration and shows the updated list](images/en/02-07-registrado.png)

   ![Step 2.7 - GCM confirms the registration and shows the updated list](images/en/02-08-lista.png)

8. The **MENU** opens with 1 gamepad and no CORES. The footer tip suggests reading HELP first. Enter **HELP**. Use the arrows and Page Up/Page Down to scroll, and **Close** to go back.

   ![Step 2.8 - The MENU opens with 1 gamepad and no CORES. The footer tip suggests reading HELP first](images/en/02-09-menu-help.png)

   ![Step 2.8 - The MENU opens with 1 gamepad and no CORES. The footer tip suggests reading HELP first](images/en/02-10-help.png)

9. The tip now points to **ADD**. Enter **ADD** and choose **EASY**.

   ![Step 2.9 - The tip now points to ADD. Enter ADD and choose EASY](images/en/02-11-menu-add.png)

   ![Step 2.9 - The tip now points to ADD. Enter ADD and choose EASY](images/en/02-12-easy.png)

10. No CORE is listed because the gamepad has not been configured inside a CORE yet. Open the CORE in MiSTer and use **Define ... buttons** or **Button/Key remap**.

    ![Step 2.10 - No CORE is listed because the gamepad has not been configured inside a CORE yet](images/en/02-13-sem-configuracao.png)

11. Go back to the **MENU** and exit GCM to do that configuration.

    ![Step 2.11 - Go back to the MENU and exit GCM to do that configuration](images/en/02-14-menu-exit.png)

    ![Step 2.11 - Go back to the MENU and exit GCM to do that configuration](images/en/02-15-sair.png)

**Result:** The gamepad is registered with the Mega/Saturn TAG and is the default gamepad.

[Back to index](#index)

## Step 3: Add Intellivision and save the first SLOT

**Purpose:** Add a CORE, store its current configuration in a SLOT and describe the buttons and games of that configuration.

**Path:** **MENU** / ADD / EASY, then **MENU** / CORES / Intellivision

1. In the Intellivision CORE, configure the gamepad in **Define Intellivision buttons**. MiSTer creates `Intellivision_input_2dc8_0651_v3.map`. Open GCM and enter **ADD**.

   ![Step 3.1 - In the Intellivision CORE, configure the gamepad in Define Intellivision buttons](images/en/03-01-menu-add.png)

2. Choose **EASY**. GCM recognizes the file and lists Intellivision. Select it.

   ![Step 3.2 - Choose EASY. GCM recognizes the file and lists Intellivision](images/en/03-02-easy.png)

   ![Step 3.2 - Choose EASY. GCM recognizes the file and lists Intellivision](images/en/03-03-lista.png)

3. Confirm with **Yes**. The CORE is added.

   ![Step 3.3 - Confirm with Yes](images/en/03-04-confirma.png)

   ![Step 3.3 - Confirm with Yes](images/en/03-05-adicionado.png)

4. Back in the **MENU**, the footer shows 1 CORE. Enter **CORES** and select **Intellivision**.

   ![Step 3.4 - Back in the MENU, the footer shows 1 CORE. Enter CORES and select Intellivision](images/en/03-06-menu-cores-1.png)

   ![Step 3.4 - Back in the MENU, the footer shows 1 CORE. Enter CORES and select Intellivision](images/en/03-07-cores.png)

5. The **CORE MENU** holds all the functions for the CORE. The footer shows how many SLOTS exist and which one is loaded. **X** means the current configuration does not match any SLOT. Choose **SAVE CONFIG** and confirm with **Yes**.

   ![Step 3.5 - The CORE MENU holds all the functions for the CORE. The footer shows how many SLOTS exist and which one is loaded](images/en/03-08-save-config.png)

   ![Step 3.5 - The CORE MENU holds all the functions for the CORE. The footer shows how many SLOTS exist and which one is loaded](images/en/03-09-save-confirma.png)

6. SLOT 1 is created and listed. The letter **J** stands for a joystick button definition. The ⇒ arrow marks the current SLOT.

   ![Step 3.6 - SLOT 1 is created and listed](images/en/03-10-save-ok.png)

   ![Step 3.6 - SLOT 1 is created and listed](images/en/03-11-slot-criado.png)

7. The tip suggests the next step. Enter **EDIT LAYOUT** and select SLOT 1.

   ![Step 3.7 - The tip suggests the next step](images/en/03-12-edit-layout.png)

   ![Step 3.7 - The tip suggests the next step](images/en/03-13-edit-layout-slot.png)

8. **Before:** the edit screen opens with the arrows on the first line. The second line is the TAG and works as a guide.

   ![Step 3.8 - Before](images/en/03-14-edit-layout-antes.png)

9. **After:** using the keyboard, type the function of each button on the first line, lined up with the TAG. Here, EN = ENTER and CL = CLEAR. Press Tab to reach **Save** and Enter to confirm. Only the first line is kept.

   ![Step 3.9 - After](images/en/03-15-edit-layout-depois.png)

10. GCM confirms the edit and shows the saved LAYOUT.

    ![Step 3.10 - GCM confirms the edit and shows the saved LAYOUT](images/en/03-16-edit-layout-ok.png)

    ![Step 3.10 - GCM confirms the edit and shows the saved LAYOUT](images/en/03-17-edit-layout-resultado.png)

11. The tip now points to **EDIT GAMES**. Enter it and select SLOT 1.

    ![Step 3.11 - The tip now points to EDIT GAMES. Enter it and select SLOT 1](images/en/03-18-edit-games.png)

    ![Step 3.11 - The tip now points to EDIT GAMES. Enter it and select SLOT 1](images/en/03-19-edit-games-slot.png)

12. **Before:** the game list is empty.

    ![Step 3.12 - Before](images/en/03-20-edit-games-antes.png)

13. **After:** type one game per line. Press Tab to reach **Save** and confirm.

    ![Step 3.13 - After](images/en/03-21-edit-games-depois.png)

14. GCM confirms and shows the list. The number at the end of each line is the SLOT.

    ![Step 3.14 - GCM confirms and shows the list](images/en/03-22-edit-games-ok.png)

    ![Step 3.14 - GCM confirms and shows the list](images/en/03-23-edit-games-resultado.png)

15. The footer now shows 1 SLOT, with SLOT 1 loaded.

    ![Step 3.15 - The footer now shows 1 SLOT, with SLOT 1 loaded](images/en/03-24-core-menu-final.png)

**Result:** SLOT 1 holds the Intellivision configuration, with its button map and games.

[Back to index](#index)

## Step 4: Create more SLOTS and view LAYOUTS and GAMES

**Purpose:** Store other configurations of the same CORE and identify each SLOT by its buttons and games.

**Path:** **MENU** / CORES / Intellivision

1. In MiSTer, reconfigure the Intellivision buttons for another game and return to GCM. The footer shows **LOADED SLOT:X** because the new configuration is not in any SLOT yet. Choose **SAVE CONFIG** again.

   ![Step 4.1 - In MiSTer, reconfigure the Intellivision buttons for another game and return to GCM. The footer shows LOADED SLOT:X because the new configuration is not in any SLOT yet](images/en/04-01-loaded-x.png)

2. Confirm. SLOT 2 is created.

   ![Step 4.2 - Confirm](images/en/04-02-slot2-criado.png)

3. Fill in the LAYOUT and the game list of SLOT 2, as in step 3.

   ![Step 4.3 - Fill in the LAYOUT and the game list of SLOT 2, as in step 3](images/en/04-03-slot2-layout.png)

   ![Step 4.3 - Fill in the LAYOUT and the game list of SLOT 2, as in step 3](images/en/04-04-slot2-games.png)

4. Repeat for SLOT 3: configure in MiSTer, save with **SAVE CONFIG** and fill in both screens.

   ![Step 4.4 - Repeat for SLOT 3](images/en/04-05-slot3-layout.png)

   ![Step 4.4 - Repeat for SLOT 3](images/en/04-06-slot3-games.png)

5. Choose **VIEW LAYOUTS**. Each line is a SLOT: the ⇒ arrow marks the SLOT in use, the letter shows the configuration type and the text lines up with the TAG.

   ![Step 4.5 - Choose VIEW LAYOUTS. Each line is a SLOT: the ⇒ arrow marks the SLOT in use, the letter shows the configuration type and the text lines up with the TAG](images/en/04-07-view-layouts.png)

   ![Step 4.5 - Choose VIEW LAYOUTS. Each line is a SLOT: the ⇒ arrow marks the SLOT in use, the letter shows the configuration type and the text lines up with the TAG](images/en/04-08-layouts.png)

6. Choose **VIEW GAMES**. The games of all SLOTS appear together, and the number at the end shows the SLOT of each one.

   ![Step 4.6 - Choose VIEW GAMES. The games of all SLOTS appear together, and the number at the end shows the SLOT of each one](images/en/04-09-view-games.png)

   ![Step 4.6 - Choose VIEW GAMES. The games of all SLOTS appear together, and the number at the end shows the SLOT of each one](images/en/04-10-games.png)

**Result:** The CORE has 3 SLOTS, and the two screens show which SLOT suits each game.

> Tip: **J** = joystick (v3/v4). **R** = button/key remap (v1/jk). **A** = both.

[Back to index](#index)

## Step 5: Add the Apple-II CORE

**Purpose:** Add a second CORE and see that a SLOT holds the `.map` files that exist at the moment of saving.

**Path:** **MENU** / ADD / EASY, then **MENU** / CORES / Apple-II

1. In Apple-II, configure **Button/Key remap**. MiSTer creates `Apple-II_advanced_input_2dc8_0651_v1.map`. In GCM, use **ADD / EASY**: the list shows only CORES not added yet.

   ![Step 5.1 - In Apple-II, configure Button/Key remap](images/en/05-01-lista.png)

   ![Step 5.1 - In Apple-II, configure Button/Key remap](images/en/05-02-confirma.png)

   ![Step 5.1 - In Apple-II, configure Button/Key remap](images/en/05-03-adicionado.png)

2. Enter **CORES** and select **Apple-II**.

   ![Step 5.2 - Enter CORES and select Apple-II](images/en/05-04-menu-cores.png)

   ![Step 5.2 - Enter CORES and select Apple-II](images/en/05-05-cores.png)

3. **First SLOT.** At this moment only the remap file exists. Use **SAVE CONFIG**: SLOT 1 holds only that file and gets the letter **R**.

   ![Step 5.3 - First SLOT. At this moment only the remap file exists](images/en/05-06-save-config.png)

   ![Step 5.3 - First SLOT. At this moment only the remap file exists](images/en/05-07-save-confirma.png)

   ![Step 5.3 - First SLOT. At this moment only the remap file exists](images/en/05-08-save-ok.png)

   ![Step 5.3 - First SLOT. At this moment only the remap file exists](images/en/05-09-slot-criado.png)

   Apple-II files in the `inputs` folder when saving SLOT 1:

   ```text
   Apple-II_advanced_input_2dc8_0651_v1.map
   ```

4. In **EDIT LAYOUT**, type the map for SLOT 1. Here the arrows were replaced by the keys J, K, I and L, and CT = CONTROL.

   ![Step 5.4 - In EDIT LAYOUT, type the map for SLOT 1](images/en/05-10-slot1-layout.png)

   ![Step 5.4 - In EDIT LAYOUT, type the map for SLOT 1](images/en/05-11-slot1-layout-resultado.png)

5. In **EDIT GAMES**, type the game.

   ![Step 5.5 - In EDIT GAMES, type the game](images/en/05-12-slot1-games.png)

   ![Step 5.5 - In EDIT GAMES, type the game](images/en/05-13-slot1-games-resultado.png)

6. **Second SLOT.** In MiSTer, now configure **Define Apple-II buttons**, without touching the remap. MiSTer creates `Apple-II_input_2dc8_0651_v3.map`, so both files now exist. Use **SAVE CONFIG** again: SLOT 2 holds both and gets the letter **A**. SLOT 1 stays **R** because it is not changed.

   ![Step 5.6 - Second SLOT. In MiSTer, now configure Define Apple-II buttons, without touching the remap](images/en/05-14-slot2-confirma.png)

   ![Step 5.6 - Second SLOT. In MiSTer, now configure Define Apple-II buttons, without touching the remap](images/en/05-15-slot2-criado.png)

   Apple-II files in the `inputs` folder when saving SLOT 2:

   ```text
   Apple-II_advanced_input_2dc8_0651_v1.map
   Apple-II_input_2dc8_0651_v3.map
   ```

7. Fill in the LAYOUT and games of SLOT 2. The keys are the same as in SLOT 1, and 1 and 2 are the Apple-II joystick buttons.

   ![Step 5.7 - Fill in the LAYOUT and games of SLOT 2](images/en/05-16-slot2-layout.png)

   ![Step 5.7 - Fill in the LAYOUT and games of SLOT 2](images/en/05-17-slot2-games.png)

8. Check the result in **VIEW LAYOUTS** and **VIEW GAMES**.

   ![Step 5.8 - Check the result in VIEW LAYOUTS and VIEW GAMES](images/en/05-18-layouts.png)

   ![Step 5.8 - Check the result in VIEW LAYOUTS and VIEW GAMES](images/en/05-19-games.png)

**Result:** The gamepad has 2 CORES, and Apple-II has one type R SLOT and one type A SLOT.

> Tip: The letter depends on the CORE files in the `inputs` folder when you save. Only v3 or v4: **J**. Only v1 or jk: **R**. Both types: **A**. A saved SLOT does not change when you create other files later.

[Back to index](#index)

## Step 6: Load a SLOT

**Purpose:** Put a saved configuration to use in MiSTer. This is the everyday function and needs only the gamepad.

**Path:** **MENU** / CORES / Apple-II / LOAD LAYOUT, LOAD GAME

1. The footer shows that SLOT 2 is loaded. To choose by button map, enter **LOAD LAYOUT** and select SLOT 1.

   ![Step 6.1 - The footer shows that SLOT 2 is loaded](images/en/06-01-load-layout.png)

   ![Step 6.1 - The footer shows that SLOT 2 is loaded](images/en/06-02-load-layout-slot.png)

2. Confirm with **Yes**.

   ![Step 6.2 - Confirm with Yes](images/en/06-03-load-confirma.png)

3. MiSTer still has the v3 from SLOT 2, and SLOT 1 has only the v1. So GCM asks what to do with the leftover file. **No** is already selected and keeps the v3 in use.

   ![Step 6.3 - MiSTer still has the v3 from SLOT 2, and SLOT 1 has only the v1](images/en/06-04-load-pergunta.png)

4. To make MiSTer match SLOT 1, choose **Yes**. The v3 is deleted only from `inputs`. The copy stored in SLOT 2 stays there.

   ![Step 6.4 - To make MiSTer match SLOT 1, choose Yes](images/en/06-05-load-apagar.png)

   ![Step 6.4 - To make MiSTer match SLOT 1, choose Yes](images/en/06-06-load-ok.png)

5. **LOADED SLOT** changes to 1, and the ⇒ arrow follows the SLOT in both view screens.

   ![Step 6.5 - LOADED SLOT changes to 1, and the ⇒ arrow follows the SLOT in both view screens](images/en/06-07-depois.png)

   ![Step 6.5 - LOADED SLOT changes to 1, and the ⇒ arrow follows the SLOT in both view screens](images/en/06-08-layouts-slot1.png)

   ![Step 6.5 - LOADED SLOT changes to 1, and the ⇒ arrow follows the SLOT in both view screens](images/en/06-09-games-slot1.png)

6. To choose by game, enter **LOAD GAME** and select, for example, Championship Lode Runner. The list shows the SLOT of each game.

   ![Step 6.6 - To choose by game, enter LOAD GAME and select, for example, Championship Lode Runner](images/en/06-10-load-game.png)

   ![Step 6.6 - To choose by game, enter LOAD GAME and select, for example, Championship Lode Runner](images/en/06-11-load-game-lista.png)

7. Confirm. SLOT 2 is loaded again, with the v1 and the v3. There is no question, because no file is left over.

   ![Step 6.7 - Confirm](images/en/06-12-load-game-confirma.png)

   ![Step 6.7 - Confirm](images/en/06-13-load-game-ok.png)

   ![Step 6.7 - Confirm](images/en/06-14-load-game-final.png)

**Result:** The current CORE configuration in MiSTer is replaced by the one in the chosen SLOT.

> Tip: The question appears only when MiSTer has a file that the SLOT does not have. If that file is not saved in any SLOT, the screen warns that it will be lost.

[Back to index](#index)

## Step 7: Add and manage a second gamepad

**Purpose:** Register gamepad `1532:0401`, rename it to Arcade USB and learn the other options of the GAMEPADS menu.

**Path:** **MENU** / GAMEPADS

1. **REGISTER.** You can configure another gamepad in MiSTer and add it to GCM. Each gamepad has its own TAG, CORES and SLOTS. Connect only the new gamepad and configure it in MiSTer in **Define joystick buttons**. In GCM, enter **GAMEPADS** and choose **REGISTER**.

   ![Step 7.1 - REGISTER. You can configure another gamepad in MiSTer and add it to GCM. Each gamepad has its own TAG, CORES and SLOTS. Connect only the new gamepad and configure it in MiSTer in Define joystick buttons](images/en/07-01-menu-gamepads.png)

   ![Step 7.1 - REGISTER. You can configure another gamepad in MiSTer and add it to GCM. Each gamepad has its own TAG, CORES and SLOTS. Connect only the new gamepad and configure it in MiSTer in Define joystick buttons](images/en/07-02-register.png)

2. ID `1532_0401` appears with the name from GCM's built-in list. Select it and confirm.

   ![Step 7.2 - ID 1532_0401 appears with the name from GCM's built-in list](images/en/07-03-lista-registro.png)

   ![Step 7.2 - ID 1532_0401 appears with the name from GCM's built-in list](images/en/07-04-confirma.png)

3. Choose the **Arcade** TAG and confirm.

   ![Step 7.3 - Choose the Arcade TAG and confirm](images/en/07-05-tag.png)

   ![Step 7.3 - Choose the Arcade TAG and confirm](images/en/07-06-tag-confirma.png)

4. The new gamepad joins the list and becomes the default.

   ![Step 7.4 - The new gamepad joins the list and becomes the default](images/en/07-07-registrado.png)

   ![Step 7.4 - The new gamepad joins the list and becomes the default](images/en/07-08-lista.png)

5. **RENAME.** The **MENU** title already shows the name and ID of the new gamepad. Enter **GAMEPADS / RENAME**, select the gamepad and confirm.

   ![Step 7.5 - RENAME. The MENU title already shows the name and ID of the new gamepad](images/en/07-09-menu-novo-padrao.png)

   ![Step 7.5 - RENAME. The MENU title already shows the name and ID of the new gamepad](images/en/07-10-rename.png)

   ![Step 7.5 - RENAME. The MENU title already shows the name and ID of the new gamepad](images/en/07-11-rename-lista.png)

   ![Step 7.5 - RENAME. The MENU title already shows the name and ID of the new gamepad](images/en/07-12-rename-acao.png)

6. **Before:** the new name field opens empty.

   ![Step 7.6 - Before](images/en/07-13-rename-antes.png)

7. **After:** type `Arcade USB` and choose **Rename**.

   ![Step 7.7 - After](images/en/07-14-rename-depois.png)

8. Check both names, confirm and see the updated list.

   ![Step 7.8 - Check both names, confirm and see the updated list](images/en/07-15-rename-confirma.png)

   ![Step 7.8 - Check both names, confirm and see the updated list](images/en/07-16-rename-ok.png)

   ![Step 7.8 - Check both names, confirm and see the updated list](images/en/07-17-rename-lista-atualizada.png)

9. **LIST.** Shows all registered gamepads. The first gamepad in the list is the selected one. The ⇒ arrow marks the ones connected now. The 8BitDo M30 is unplugged, so it has no arrow.

   ![Step 7.9 - LIST. Shows all registered gamepads](images/en/07-18-list.png)

   ![Step 7.9 - LIST. Shows all registered gamepads](images/en/07-19-list-gamepads.png)

10. **CONNECTED.** Shows only gamepads that are connected and already configured in MiSTer. Here, it is only Arcade USB.

    ![Step 7.10 - CONNECTED. Shows only gamepads that are connected and already configured in MiSTer](images/en/07-20-connected.png)

    ![Step 7.10 - CONNECTED. Shows only gamepads that are connected and already configured in MiSTer](images/en/07-21-connected-lista.png)

11. **CLONE.** Copies everything from one gamepad to another. Choose the source and then the destination.

    ![Step 7.11 - CLONE. Copies everything from one gamepad to another](images/en/07-22-clone.png)

    ![Step 7.11 - CLONE. Copies everything from one gamepad to another](images/en/07-23-clone-origem.png)

    ![Step 7.11 - CLONE. Copies everything from one gamepad to another](images/en/07-24-clone-destino.png)

12. Read both warnings carefully: the CORES, SLOTS and TAG of the destination are replaced.

    ![Step 7.12 - Read both warnings carefully](images/en/07-25-clone-confirma.png)

    ![Step 7.12 - Read both warnings carefully](images/en/07-26-clone-substituir.png)

    ![Step 7.12 - Read both warnings carefully](images/en/07-27-clone-ok.png)

13. **EDIT TAG.** CLONE copied the Mega/Saturn TAG to Arcade USB. To fix it, enter **EDIT TAG** and choose option 11. You can also pick a ready-made TAG or create a new one with option 10.

    ![Step 7.13 - EDIT TAG. CLONE copied the Mega/Saturn TAG to Arcade USB. To fix it, enter EDIT TAG and choose option 11](images/en/07-28-edit-tag.png)

    ![Step 7.13 - EDIT TAG. CLONE copied the Mega/Saturn TAG to Arcade USB. To fix it, enter EDIT TAG and choose option 11](images/en/07-29-edit-tag-atual.png)

14. **Before:** the current TAG is on the first line.

    ![Step 7.14 - Before](images/en/07-30-edit-tag-antes.png)

15. **After:** edit the first line, up to 42 characters. Press Tab to reach **Select**.

    ![Step 7.15 - After](images/en/07-31-edit-tag-depois.png)

16. Confirm the new TAG.

    ![Step 7.16 - Confirm the new TAG](images/en/07-32-edit-tag-confirma.png)

    ![Step 7.16 - Confirm the new TAG](images/en/07-33-edit-tag-ok.png)

17. **SELECT.** Choose the gamepad in use. Connect the 8BitDo M30 instead of Arcade USB and select it for the next steps.

    ![Step 7.17 - SELECT. Choose the gamepad in use](images/en/07-34-select.png)

    ![Step 7.17 - SELECT. Choose the gamepad in use](images/en/07-35-select-lista.png)

    ![Step 7.17 - SELECT. Choose the gamepad in use](images/en/07-36-select-ok.png)

    ![Step 7.17 - SELECT. Choose the gamepad in use](images/en/07-37-menu-final.png)

**Result:** Both gamepads are registered, and the 8BitDo M30 is the default.

> Tip: CLONE replaces whatever exists on the destination gamepad. If in doubt, make a backup first (step 17).

[Back to index](#index)

## Step 8: Customize colors: THEME and SELECTOR

**Purpose:** Change the color of the menus and of the indicator that marks the selected option.

**Path:** **MENU** / SETTINGS / THEME, SELECTOR

1. With two or more registered gamepads, GCM asks at startup which one to use. The default is always the first.

   ![Step 8.1 - With two or more registered gamepads, GCM asks at startup which one to use](images/en/08-01-abertura-2-gamepads.png)

2. Enter **SETTINGS** and choose **THEME**.

   ![Step 8.2 - Enter SETTINGS and choose THEME](images/en/08-02-menu-settings.png)

   ![Step 8.2 - Enter SETTINGS and choose THEME](images/en/08-03-theme.png)

3. Select a color. It is applied at once, and the list stays open so you can try others. Example: **Neon green**. GCM moves the selector to the top of the list; here it was placed on the chosen color.

   ![Step 8.3 - Select a color](images/en/08-04-theme-lista.png)

   ![Step 8.3 - Select a color](images/en/08-05-theme-neon-green.png)

4. Other examples: **Magenta** and **Blue**. The tutorial continues with **Blue**.

   ![Step 8.4 - Other examples](images/en/08-06-theme-magenta.png)

   ![Step 8.4 - Other examples](images/en/08-07-theme-blue.png)

5. Go back with **EXIT - Back** and choose **SELECTOR**.

   ![Step 8.5 - Go back with EXIT - Back and choose SELECTOR](images/en/08-08-selector.png)

6. Try the styles. Examples: **Inverted**, **Retro** and **Contrast**. The colors of each style depend on the theme.

   ![Step 8.6 - Try the styles](images/en/08-09-selector-lista.png)

   ![Step 8.6 - Try the styles](images/en/08-10-selector-invertido.png)

   ![Step 8.6 - Try the styles](images/en/08-11-selector-retro.png)

   ![Step 8.6 - Try the styles](images/en/08-12-selector-contraste.png)

7. Return to the **MENU** to see the result.

   ![Step 8.7 - Return to the MENU to see the result](images/en/08-13-menu-blue.png)

**Result:** The theme and the indicator are saved and used on the next launches.

> Tip: **SELECTOR** is not available in the **Default** theme.

[Back to index](#index)

## Step 9: Change the language

**Purpose:** Change the interface language and go back to the original.

**Path:** **MENU** / SETTINGS / LANGUAGE

1. Enter **SETTINGS / LANGUAGE** and select, for example, **Portuguese**.

   ![Step 9.1 - Enter SETTINGS / LANGUAGE and select, for example, Portuguese](images/en/09-01-language.png)

   ![Step 9.1 - Enter SETTINGS / LANGUAGE and select, for example, Portuguese](images/en/09-03-escolha.png)

2. GCM prepares the text and returns to the list, now in the new language.

   ![Step 9.2 - GCM prepares the text and returns to the list, now in the new language](images/en/09-02-preparando.png)

   ![Step 9.2 - GCM prepares the text and returns to the list, now in the new language](images/en/09-04-trocado.png)

3. Go back through the **SETTINGS MENU** to the main menu. The whole interface is translated.

   ![Step 9.3 - Go back through the SETTINGS MENU to the main menu](images/en/09-05-settings-trocado.png)

   ![Step 9.3 - Go back through the SETTINGS MENU to the main menu](images/en/09-06-menu-trocado.png)

4. To return to English, enter **SETTINGS / LANGUAGE** again and select **Inglês**.

   ![Step 9.4 - To return to English, enter SETTINGS / LANGUAGE again and select Inglês](images/en/09-07-retorno.png)

   ![Step 9.4 - To return to English, enter SETTINGS / LANGUAGE again and select Inglês](images/en/09-08-retorno-ok.png)

   ![Step 9.4 - To return to English, enter SETTINGS / LANGUAGE again and select Inglês](images/en/09-09-menu-retorno.png)

**Result:** Menus, messages and HELP change language. Gamepads, CORES and SLOTS are not changed.

[Back to index](#index)

## Step 10: Adjust text and tips

**Purpose:** Choose upper or lower case, use accents or not, turn tips on or off and change the font size.

**Path:** **MENU** / SETTINGS / TEXT CASE, TEXT ACCENTS, TIPS, FONT SIZE

1. **TEXT CASE.** Choose **Only Uppercase**.

   ![Step 10.1 - TEXT CASE. Choose Only Uppercase](images/en/10-01-text-case.png)

   ![Step 10.1 - TEXT CASE. Choose Only Uppercase](images/en/10-02-case-escolha.png)

2. Text changes to uppercase. To undo it, enter **TEXT CASE** again and choose **Uppercase/Lowercase**.

   ![Step 10.2 - Text changes to uppercase](images/en/10-03-case-maiusculas.png)

   ![Step 10.2 - Text changes to uppercase](images/en/10-04-case-settings.png)

   ![Step 10.2 - Text changes to uppercase](images/en/10-05-case-desfazer.png)

3. **TEXT ACCENTS.** This option applies only to Portuguese and Spanish. In English, GCM only shows this notice.

   ![Step 10.3 - TEXT ACCENTS. This option applies only to Portuguese and Spanish](images/en/10-06-accents.png)

   ![Step 10.3 - TEXT ACCENTS. This option applies only to Portuguese and Spanish](images/en/10-07-accents-indisponivel.png)

4. **TIPS.** Turns the footer tips and the hints next to the options on or off. The Status line shows the current setting.

   ![Step 10.4 - TIPS. Turns the footer tips and the hints next to the options on or off](images/en/10-08-tips.png)

   ![Step 10.4 - TIPS. Turns the footer tips and the hints next to the options on or off](images/en/10-09-tips-desativar.png)

   ![Step 10.4 - TIPS. Turns the footer tips and the hints next to the options on or off](images/en/10-10-tips-off.png)

5. **FONT SIZE.** The next images show the full 1920x1080 screen so you can compare sizes. The list is in the **Small** size. Choose **Medium**.

   ![Step 10.5 - FONT SIZE. The next images show the full 1920x1080 screen so you can compare sizes](images/en/10-11-font-size.png)

   ![Step 10.5 - FONT SIZE. The next images show the full 1920x1080 screen so you can compare sizes](images/en/10-12-font-pequena.png)

6. GCM opens a test screen with MiSTer Kun and then asks whether the whole window was visible. Answer **Yes** to keep the size or **No** to go back to the previous one.

   ![Step 10.6 - GCM opens a test screen with MiSTer Kun and then asks whether the whole window was visible](images/en/10-13-font-teste-media.png)

   ![Step 10.6 - GCM opens a test screen with MiSTer Kun and then asks whether the whole window was visible](images/en/10-14-font-confirma.png)

7. The list in the **Medium** size.

   ![Step 10.7 - The list in the Medium size](images/en/10-15-font-media.png)

8. Test and list in the **Large** size.

   ![Step 10.8 - Test and list in the Large size](images/en/10-16-font-teste-grande.png)

   ![Step 10.8 - Test and list in the Large size](images/en/10-17-font-grande.png)

9. Test and list in the **Extra large** size.

   ![Step 10.9 - Test and list in the Extra large size](images/en/10-18-font-teste-extra-grande.png)

   ![Step 10.9 - Test and list in the Extra large size](images/en/10-19-font-extra-grande.png)

**Result:** Text and font preferences are saved.

> Tip: If the font is too large for your screen, turn MiSTer off while GCM is open. On the next launch the font returns to **Small**.

[Back to index](#index)

## Step 11: Rename a CORE

**Purpose:** Show the Intellivision CORE as Mattel Intellivision in the GCM menus.

**Path:** **MENU** / RENAME / RENAME

1. Enter **RENAME**, choose **RENAME** and select **Intellivision**.

   ![Step 11.1 - Enter RENAME, choose RENAME and select Intellivision](images/en/11-01-menu-rename.png)

   ![Step 11.1 - Enter RENAME, choose RENAME and select Intellivision](images/en/11-02-rename.png)

   ![Step 11.1 - Enter RENAME, choose RENAME and select Intellivision](images/en/11-03-escolha.png)

2. **Before:** the field opens empty. The name can have up to 25 characters.

   ![Step 11.2 - Before](images/en/11-04-antes.png)

3. **After:** type `Mattel Intellivision` and choose **Rename**.

   ![Step 11.3 - After](images/en/11-05-depois.png)

4. Check the names and confirm with **Yes**.

   ![Step 11.4 - Check the names and confirm with Yes](images/en/11-06-confirma.png)

   ![Step 11.4 - Check the names and confirm with Yes](images/en/11-07-ok.png)

5. **RENAME / LIST** shows the original and custom names.

   ![Step 11.5 - RENAME / LIST shows the original and custom names](images/en/11-08-list.png)

   ![Step 11.5 - RENAME / LIST shows the original and custom names](images/en/11-09-list-renomeados.png)

6. The new name appears in the **CORES** list and in the **CORE MENU** title.

   ![Step 11.6 - The new name appears in the CORES list and in the CORE MENU title](images/en/11-10-menu-cores.png)

   ![Step 11.6 - The new name appears in the CORES list and in the CORE MENU title](images/en/11-11-cores.png)

   ![Step 11.6 - The new name appears in the CORES list and in the CORE MENU title](images/en/11-12-core-menu.png)

**Result:** Only the displayed name changes. Files keep the real CORE name.

> Tip: To restore the original name, repeat the procedure and type `reset`.

[Back to index](#index)

## Step 12: View names.txt

**Purpose:** Find the real name of a CORE from the name shown in the MiSTer menu.

**Path:** **MENU** / VIEW

1. Choose **VIEW**. The left column shows the real CORE name, used in `.map` files and in **ADD / EXPERT**. The right column shows the name displayed in the MiSTer menu. Example: the real name is **Apple-II**, and the menu shows **Apple IIe**.

   ![Step 12.1 - Choose VIEW. The left column shows the real CORE name, used in .map files and in ADD / EXPERT. The right column shows the name displayed in the MiSTer menu](images/en/12-01-menu-view.png)

   ![Step 12.1 - Choose VIEW. The left column shows the real CORE name, used in .map files and in ADD / EXPERT. The right column shows the name displayed in the MiSTer menu](images/en/12-02-names-inicio.png)

2. Use Page Down to browse the list and **Close** to go back.

   ![Step 12.2 - Use Page Down to browse the list and Close to go back](images/en/12-03-names-intellivision.png)

**Result:** You know which name to type in EXPERT mode.

> Tip: This option needs the `names.txt` file in the root of the SD card. Custom names set with **RENAME** belong to GCM only and do not change that file.

[Back to index](#index)

## Step 13: Organize SLOTS

**Purpose:** Move, switch, copy, overwrite and delete SLOTS.

**Path:** **MENU** / CORES / Mattel Intellivision / SLOT TOOLS

1. **Previous position:** the SLOT with U 0 R is in position 3.

   ![Step 13.1 - Previous position](images/en/13-01-antes.png)

2. **MOVE.** Enter **SLOT TOOLS** and choose **MOVE**.

   ![Step 13.2 - MOVE. Enter SLOT TOOLS and choose MOVE](images/en/13-02-slot-tools.png)

   ![Step 13.2 - MOVE. Enter SLOT TOOLS and choose MOVE](images/en/13-03-move.png)

3. Select SLOT 3 and then position 1.

   ![Step 13.3 - Select SLOT 3 and then position 1](images/en/13-04-move-origem.png)

   ![Step 13.3 - Select SLOT 3 and then position 1](images/en/13-05-move-destino.png)

4. Confirm with **Yes**.

   ![Step 13.4 - Confirm with Yes](images/en/13-06-move-confirma.png)

   ![Step 13.4 - Confirm with Yes](images/en/13-07-move-ok.png)

5. **New position:** the SLOT with U 0 R is in position 1, and the others were renumbered. The ⇒ arrow followed the SLOT in use.

   ![Step 13.5 - New position](images/en/13-08-move-resultado.png)

6. **SWITCH.** Swaps two SLOTS. Select SLOT 1 and SLOT 2.

   ![Step 13.6 - SWITCH. Swaps two SLOTS. Select SLOT 1 and SLOT 2](images/en/13-09-switch.png)

   ![Step 13.6 - SWITCH. Swaps two SLOTS. Select SLOT 1 and SLOT 2](images/en/13-10-switch-primeiro.png)

   ![Step 13.6 - SWITCH. Swaps two SLOTS. Select SLOT 1 and SLOT 2](images/en/13-11-switch-segundo.png)

7. Confirm and see the result.

   ![Step 13.7 - Confirm and see the result](images/en/13-12-switch-confirma.png)

   ![Step 13.7 - Confirm and see the result](images/en/13-13-switch-ok.png)

   ![Step 13.7 - Confirm and see the result](images/en/13-14-switch-resultado.png)

8. **COPY.** Creates a new SLOT identical to another, useful as a starting point. Select SLOT 1.

   ![Step 13.8 - COPY. Creates a new SLOT identical to another, useful as a starting point](images/en/13-15-copy.png)

   ![Step 13.8 - COPY. Creates a new SLOT identical to another, useful as a starting point](images/en/13-16-copy-slot.png)

9. Confirm. The copy becomes SLOT 4.

   ![Step 13.9 - Confirm](images/en/13-17-copy-confirma.png)

   ![Step 13.9 - Confirm](images/en/13-18-copy-ok.png)

   ![Step 13.9 - Confirm](images/en/13-19-copy-resultado.png)

10. **OVERWRITE.** Writes the current CORE configuration to an existing SLOT. Select SLOT 4.

    ![Step 13.10 - OVERWRITE. Writes the current CORE configuration to an existing SLOT. Select SLOT 4](images/en/13-20-overwrite.png)

    ![Step 13.10 - OVERWRITE. Writes the current CORE configuration to an existing SLOT. Select SLOT 4](images/en/13-21-overwrite-slot.png)

11. Confirm. The LAYOUT and games of the SLOT do not change, so update them if needed.

    ![Step 13.11 - Confirm](images/en/13-22-overwrite-confirma.png)

    ![Step 13.11 - Confirm](images/en/13-23-overwrite-ok.png)

    ![Step 13.11 - Confirm](images/en/13-24-overwrite-resultado.png)

12. **DELETE.** Removes a SLOT. Select SLOT 4.

    ![Step 13.12 - DELETE. Removes a SLOT. Select SLOT 4](images/en/13-25-delete.png)

    ![Step 13.12 - DELETE. Removes a SLOT. Select SLOT 4](images/en/13-26-delete-slot.png)

13. Confirm. Since SLOT 4 was the loaded one, the arrow disappears and the footer shows **LOADED SLOT:X** again.

    ![Step 13.13 - Confirm](images/en/13-27-delete-confirma.png)

    ![Step 13.13 - Confirm](images/en/13-28-delete-ok.png)

    ![Step 13.13 - Confirm](images/en/13-29-delete-resultado.png)

**Result:** The SLOTS are in the order you want and always numbered in sequence.

> Tip: The contents of a deleted SLOT cannot be recovered.

[Back to index](#index)

## Step 14: Keep notes

**Purpose:** Store free text for the selected CORE and gamepad.

**Path:** **MENU** / CORES / Mattel Intellivision / NOTES

1. Choose **NOTES** and then **EDIT**.

   ![Step 14.1 - Choose NOTES and then EDIT](images/en/14-01-notes.png)

   ![Step 14.1 - Choose NOTES and then EDIT](images/en/14-02-edit.png)

2. **Before:** the page is empty.

   ![Step 14.2 - Before](images/en/14-03-antes.png)

3. **After:** type the text, press Tab to reach **Save** and confirm.

   ![Step 14.3 - After](images/en/14-04-depois.png)

4. GCM confirms that the notes were saved.

   ![Step 14.4 - GCM confirms that the notes were saved](images/en/14-05-ok.png)

5. To view the notes, choose **READ**.

   ![Step 14.5 - To view the notes, choose READ](images/en/14-06-read.png)

   ![Step 14.5 - To view the notes, choose READ](images/en/14-07-leitura.png)

**Result:** The notes are stored with the CORE.

[Back to index](#index)

## Step 15: Clear a CORE configuration

**Purpose:** Remove the CORE-specific configuration from MiSTer and learn about DELETE MAPS.

**Path:** **MENU** / CORES / Apple-II / CLEANUP

1. Enter **CLEANUP** and choose **CLEAR CORE**.

   ![Step 15.1 - Enter CLEANUP and choose CLEAR CORE](images/en/15-01-cleanup.png)

   ![Step 15.1 - Enter CLEANUP and choose CLEAR CORE](images/en/15-02-clear-core.png)

2. Confirm with **Yes**. The CORE `.map` files are deleted from the `inputs` folder, only for the gamepad in use. The SLOTS do not change.

   ![Step 15.2 - Confirm with Yes](images/en/15-03-clear-confirma.png)

   ![Step 15.2 - Confirm with Yes](images/en/15-04-clear-ok.png)

3. The footer shows **LOADED SLOT:NC**: the CORE has no specific configuration and uses the MiSTer default. To use a saved configuration again, enter **LOAD LAYOUT**.

   ![Step 15.3 - The footer shows LOADED SLOT:NC: the CORE has no specific configuration and uses the MiSTer default](images/en/15-05-nc.png)

4. Here, SLOT 1 was loaded. To see the other option, enter **CLEANUP** again.

   ![Step 15.4 - Here, SLOT 1 was loaded](images/en/15-06-recarregado.png)

5. **DELETE MAPS** is an advanced function. Read the warning carefully: it deletes one configuration type from MiSTer and from the SLOTS of **all** gamepads.

   ![Step 15.5 - DELETE MAPS is an advanced function](images/en/15-07-delete-maps.png)

   ![Step 15.5 - DELETE MAPS is an advanced function](images/en/15-08-delete-maps-aviso.png)

6. To go on, open the menu, choose the CORE and then **JOYSTICK** or **REMAP**. Nothing is deleted in this tutorial: choose **RETURN**.

   ![Step 15.6 - To go on, open the menu, choose the CORE and then JOYSTICK or REMAP. Nothing is deleted in this tutorial](images/en/15-09-delete-maps-abrir.png)

   ![Step 15.6 - To go on, open the menu, choose the CORE and then JOYSTICK or REMAP. Nothing is deleted in this tutorial](images/en/15-10-delete-maps-cores.png)

   ![Step 15.6 - To go on, open the menu, choose the CORE and then JOYSTICK or REMAP. Nothing is deleted in this tutorial](images/en/15-11-delete-maps-menu.png)

**Result:** Apple-II was cleared and then went back to using SLOT 1.

[Back to index](#index)

## Step 16: EXPERT mode and deleting CORES and gamepads

**Purpose:** Add a CORE by name, delete what is no longer used and recover a deleted gamepad.

**Path:** **MENU** / ADD; **MENU** / DELETE; **MENU** / GAMEPADS / DELETE

1. **ADD / FOLDERS** sets the folders where EXPERT mode looks for CORES. Use the space bar to check or uncheck. The Arcade folder cannot be used.

   ![Step 16.1 - ADD / FOLDERS sets the folders where EXPERT mode looks for CORES. Use the space bar to check or uncheck](images/en/16-01-folders.png)

   ![Step 16.1 - ADD / FOLDERS sets the folders where EXPERT mode looks for CORES. Use the space bar to check or uncheck](images/en/16-02-folders-lista.png)

2. **ADD / LIST** shows the CORES found in those folders, with their real names.

   ![Step 16.2 - ADD / LIST shows the CORES found in those folders, with their real names](images/en/16-03-list.png)

   ![Step 16.2 - ADD / LIST shows the CORES found in those folders, with their real names](images/en/16-04-list-cores.png)

3. Choose **ADD / EXPERT**. **Before:** the field opens empty.

   ![Step 16.3 - Choose ADD / EXPERT. Before](images/en/16-05-expert.png)

   ![Step 16.3 - Choose ADD / EXPERT. Before](images/en/16-06-expert-antes.png)

4. **After:** type the real name of the CORE, for example `NES`.

   ![Step 16.4 - After](images/en/16-07-expert-depois.png)

5. Confirm. The CORE joins the list even without a previous configuration.

   ![Step 16.5 - Confirm](images/en/16-08-expert-confirma.png)

   ![Step 16.5 - Confirm](images/en/16-09-expert-ok.png)

   ![Step 16.5 - Confirm](images/en/16-10-cores.png)

6. To delete a CORE, use **DELETE** in the **MENU**, select it and confirm.

   ![Step 16.6 - To delete a CORE, use DELETE in the MENU, select it and confirm](images/en/16-11-delete-core.png)

   ![Step 16.6 - To delete a CORE, use DELETE in the MENU, select it and confirm](images/en/16-12-delete-core-lista.png)

   ![Step 16.6 - To delete a CORE, use DELETE in the MENU, select it and confirm](images/en/16-13-delete-core-confirma.png)

7. GCM asks whether to keep the files. With **No**, the SLOTS are deleted. With **Yes**, they come back if the CORE is added again.

   ![Step 16.7 - GCM asks whether to keep the files](images/en/16-14-delete-core-arquivos.png)

   ![Step 16.7 - GCM asks whether to keep the files](images/en/16-15-delete-core-ok.png)

8. To delete a gamepad, use **GAMEPADS / DELETE**.

   ![Step 16.8 - To delete a gamepad, use GAMEPADS / DELETE](images/en/16-16-delete-gamepad.png)

   ![Step 16.8 - To delete a gamepad, use GAMEPADS / DELETE](images/en/16-17-delete-gamepad-lista.png)

   ![Step 16.8 - To delete a gamepad, use GAMEPADS / DELETE](images/en/16-18-delete-gamepad-confirma.png)

9. In this example the files are kept with **Yes**.

   ![Step 16.9 - In this example the files are kept with Yes](images/en/16-19-delete-gamepad-arquivos.png)

   ![Step 16.9 - In this example the files are kept with Yes](images/en/16-20-delete-gamepad-ok.png)

   ![Step 16.9 - In this example the files are kept with Yes](images/en/16-21-delete-gamepad-info.png)

   ![Step 16.9 - In this example the files are kept with Yes](images/en/16-22-delete-gamepad-lista-final.png)

10. When Arcade USB is connected and registered again in **GAMEPADS / REGISTER**, the kept folder is restored with its CORES and SLOTS.

    ![Step 16.10 - When Arcade USB is connected and registered again in GAMEPADS / REGISTER, the kept folder is restored with its CORES and SLOTS](images/en/16-23-registrar-restaurado.png)

    ![Step 16.10 - When Arcade USB is connected and registered again in GAMEPADS / REGISTER, the kept folder is restored with its CORES and SLOTS](images/en/16-24-registrar-lista.png)

**Result:** NES was added and deleted, and Arcade USB was deleted and recovered.

> Tip: A newly registered gamepad becomes the default. Use **GAMEPADS / SELECT** to go back to the 8BitDo M30, used in the next steps.

[Back to index](#index)

## Step 17: Backup, RESET and restore

**Purpose:** Save everything to a file, return GCM to its initial state and recover the settings.

**Path:** **MENU** / SETTINGS / ADVANCED / BACKUP, RESET

1. **Initial state:** 2 gamepads and 2 CORES.

   ![Step 17.1 - Initial state](images/en/17-01-estado-inicial.png)

   Files in the `inputs` folder:

   ```text
   Apple-II_advanced_input_2dc8_0651_v1.map
   Intellivision_input_2dc8_0651_v3.map
   input_1532_0401_v3.map
   input_2dc8_0651_v3.map
   ```

2. **Backup.** Enter **SETTINGS / ADVANCED / BACKUP** and choose **SAVE**.

   ![Step 17.2 - Backup](images/en/17-02-settings.png)

   ![Step 17.2 - Backup](images/en/17-03-advanced.png)

   ![Step 17.2 - Backup](images/en/17-04-save.png)

3. Confirm and answer **No** to store only the GCM files. The backup is created in the root of the SD card, with the date and time in its name and the ending `gcm`.

   ![Step 17.3 - Confirm and answer No to store only the GCM files](images/en/17-05-save-confirma.png)

   ![Step 17.3 - Confirm and answer No to store only the GCM files](images/en/17-06-save-gcm.png)

   ![Step 17.3 - Confirm and answer No to store only the GCM files](images/en/17-07-save-gcm-ok.png)

4. Choose **SAVE** again and now answer **Yes** to also include the MiSTer `.map` files. The name ends in `gcm_full`.

   ![Step 17.4 - Choose SAVE again and now answer Yes to also include the MiSTer .map files](images/en/17-08-save-2.png)

   ![Step 17.4 - Choose SAVE again and now answer Yes to also include the MiSTer .map files](images/en/17-09-save-full.png)

   ![Step 17.4 - Choose SAVE again and now answer Yes to also include the MiSTer .map files](images/en/17-10-save-info.png)

   ![Step 17.4 - Choose SAVE again and now answer Yes to also include the MiSTer .map files](images/en/17-11-save-ok.png)

5. **RESET.** In **ADVANCED**, choose **RESET**. GCM asks for confirmation twice and explains that the gamepad folders are kept.

   ![Step 17.5 - RESET. In ADVANCED, choose RESET. GCM asks for confirmation twice and explains that the gamepad folders are kept](images/en/17-12-reset.png)

   ![Step 17.5 - RESET. In ADVANCED, choose RESET. GCM asks for confirmation twice and explains that the gamepad folders are kept](images/en/17-13-reset-confirma-1.png)

   ![Step 17.5 - RESET. In ADVANCED, choose RESET. GCM asks for confirmation twice and explains that the gamepad folders are kept](images/en/17-14-reset-info.png)

   ![Step 17.5 - RESET. In ADVANCED, choose RESET. GCM asks for confirmation twice and explains that the gamepad folders are kept](images/en/17-15-reset-confirma-2.png)

6. Press **Close** to restart. GCM opens in English, with the default theme and no registered gamepads.

   ![Step 17.6 - Press Close to restart](images/en/17-16-reset-ok.png)

   ![Step 17.6 - Press Close to restart](images/en/17-17-reset-sem-gamepads.png)

7. The gamepads are offered for registration because RESET does not delete MiSTer files. Choose **EXIT - Back** and return to the **MENU**, which shows 0 gamepads and 0 CORES.

   ![Step 17.7 - The gamepads are offered for registration because RESET does not delete MiSTer files](images/en/17-18-reset-registro.png)

   ![Step 17.7 - The gamepads are offered for registration because RESET does not delete MiSTer files](images/en/17-19-reset-menu.png)

8. **Restore.** To demonstrate the recovery of the MiSTer files, all `.map` files were deleted from the `inputs` folder at this point, outside GCM. Enter **BACKUP / RESTORE** and select the `gcm_full` file, the only one that contains the `.map` files.

   ![Step 17.8 - Restore](images/en/17-20-restore.png)

   ![Step 17.8 - Restore](images/en/17-21-restore-arquivo.png)

9. Read and confirm each notice. A `full` backup overwrites the `.map` files with the same name in MiSTer.

   ![Step 17.9 - Read and confirm each notice](images/en/17-22-restore-confirma-1.png)

   ![Step 17.9 - Read and confirm each notice](images/en/17-23-restore-confirma-2.png)

   ![Step 17.9 - Read and confirm each notice](images/en/17-24-restore-confirma-3.png)

   ![Step 17.9 - Read and confirm each notice](images/en/17-25-restore-info.png)

   ![Step 17.9 - Read and confirm each notice](images/en/17-26-restore-confirma-4.png)

10. GCM confirms the restore. The language, the theme, the 2 gamepads and the 2 CORES are back.

    ![Step 17.10 - GCM confirms the restore](images/en/17-27-restore-ok-1.png)

    ![Step 17.10 - GCM confirms the restore](images/en/17-28-restore-ok-2.png)

    ![Step 17.10 - GCM confirms the restore](images/en/17-30-restaurado-menu.png)

    Files in the `inputs` folder after the restore:

    ```text
    Apple-II_advanced_input_2dc8_0651_v1.map
    Intellivision_input_2dc8_0651_v3.map
    input_1532_0401_v3.map
    input_2dc8_0651_v3.map
    ```

11. The gamepads are back with their names, including Arcade USB, and so are the CORES, including Mattel Intellivision.

    ![Step 17.11 - The gamepads are back with their names, including Arcade USB, and so are the CORES, including Mattel Intellivision](images/en/17-31-restaurado-gamepads.png)

    ![Step 17.11 - The gamepads are back with their names, including Arcade USB, and so are the CORES, including Mattel Intellivision](images/en/17-32-restaurado-cores.png)

12. In Apple-II, the 2 SLOTS, the loaded SLOT, the LAYOUTS and the games were recovered.

    ![Step 17.12 - In Apple-II, the 2 SLOTS, the loaded SLOT, the LAYOUTS and the games were recovered](images/en/17-33-restaurado-core-menu.png)

    ![Step 17.12 - In Apple-II, the 2 SLOTS, the loaded SLOT, the LAYOUTS and the games were recovered](images/en/17-34-restaurado-layouts.png)

    ![Step 17.12 - In Apple-II, the 2 SLOTS, the loaded SLOT, the LAYOUTS and the games were recovered](images/en/17-35-restaurado-games.png)

13. **BACKUP / DELETE** deletes a backup file you no longer need. Here it is the `gcm` one, because `gcm_full` already contains everything. Copy it to your computer first if you want to keep it.

    ![Step 17.13 - BACKUP / DELETE deletes a backup file you no longer need](images/en/17-36-delete-backup.png)

    ![Step 17.13 - BACKUP / DELETE deletes a backup file you no longer need](images/en/17-37-delete-backup-arquivo.png)

    ![Step 17.13 - BACKUP / DELETE deletes a backup file you no longer need](images/en/17-38-delete-backup-confirma.png)

    ![Step 17.13 - BACKUP / DELETE deletes a backup file you no longer need](images/en/17-39-delete-backup-ok.png)

**Result:** The GCM settings and the MiSTer `.map` files are back to the state of the backup.

[Back to index](#index)

## Step 18: Use GCM Loader every day

**Purpose:** Load a saved SLOT in a simplified version, without the configuration menus.

**Path:** MiSTer / Scripts / `gamepad_config_loader.sh`

1. Copy `gamepad_config_loader.sh` to the `Scripts` folder, next to `gamepad_config_manager.sh`, and open it. Select the gamepad. It also becomes the default one in the full version.

   ![Step 18.1 - Copy gamepad_config_loader.sh to the Scripts folder, next to gamepad_config_manager.sh, and open it](images/en/18-01-loader-gamepads.png)

2. Select the CORE.

   ![Step 18.2 - Select the CORE](images/en/18-02-loader-cores.png)

3. The options screen has only the functions to load and view the SLOTS and to read the notes. Enter **LOAD LAYOUT**. **LOAD GAME** lets you choose by game.

   ![Step 18.3 - The options screen has only the functions to load and view the SLOTS and to read the notes](images/en/18-03-loader-opcoes.png)

4. Select SLOT 1 and confirm with **Yes**.

   ![Step 18.4 - Select SLOT 1 and confirm with Yes](images/en/18-04-loader-slot.png)

   ![Step 18.4 - Select SLOT 1 and confirm with Yes](images/en/18-05-loader-confirma.png)

   ![Step 18.4 - Select SLOT 1 and confirm with Yes](images/en/18-06-loader-ok.png)

5. The footer shows **LOADED SLOT:1**. To leave, use **BACK** up to the gamepad list and choose **EXIT**.

   ![Step 18.5 - The footer shows LOADED SLOT:1](images/en/18-07-loader-final.png)

**Result:** The SLOT is in use on MiSTer. The Loader uses the gamepads, CORES, SLOTS, language and theme of the full version.

> Tip: The Loader does not work on its own. To register gamepads, add CORES, save SLOTS and write notes, use the full version.

[Back to index](#index)

## Step 19: Uninstall GCM

**Purpose:** Remove GCM, the Loader and their folder from MiSTer.

**Path:** **MENU** / SETTINGS / ADVANCED / UNINSTALL

1. Choose **UNINSTALL**.

   ![Step 19.1 - Choose UNINSTALL](images/en/19-01-uninstall.png)

2. GCM asks for confirmation three times. Choose **No** at any of them to give up.

   ![Step 19.2 - GCM asks for confirmation three times](images/en/19-02-confirma-1.png)

   ![Step 19.2 - GCM asks for confirmation three times](images/en/19-03-confirma-2.png)

   ![Step 19.2 - GCM asks for confirmation three times](images/en/19-04-confirma-3.png)

3. The final message stays for 2 seconds and the script ends.

   ![Step 19.3 - The final message stays for 2 seconds and the script ends](images/en/19-05-concluido.png)

**Result:** The script, the Loader and the `Scripts/gcm` folder are removed. The MiSTer `.map` files stay in the `inputs` folder.

> Tip: Make a backup first (step 17). Removed files cannot be recovered.

[Back to index](#index)
