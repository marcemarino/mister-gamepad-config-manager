# GCM - Tutorial visual

Este tutorial mostra, tela por tela, como usar o Gamepad Config Manager no MiSTer FPGA. Ele complementa o `HELP_pt.md` e segue uma ordem de aprendizado: cada etapa parte do ponto em que a anterior terminou.

## ÍNDICE

- [Antes de começar](#antes-de-começar)
- [Etapa 1: Primeira execução, sem gamepads](#etapa-1-primeira-execução-sem-gamepads)
- [Etapa 2: Registrar o primeiro gamepad](#etapa-2-registrar-o-primeiro-gamepad)
- [Etapa 3: Adicionar o Intellivision e salvar o primeiro SLOT](#etapa-3-adicionar-o-intellivision-e-salvar-o-primeiro-slot)
- [Etapa 4: Criar mais SLOTS e consultar LAYOUTS e GAMES](#etapa-4-criar-mais-slots-e-consultar-layouts-e-games)
- [Etapa 5: Adicionar o CORE Apple-II](#etapa-5-adicionar-o-core-apple-ii)
- [Etapa 6: Carregar um SLOT](#etapa-6-carregar-um-slot)
- [Etapa 7: Adicionar e gerenciar um segundo gamepad](#etapa-7-adicionar-e-gerenciar-um-segundo-gamepad)
- [Etapa 8: Personalizar as cores: THEME e SELECTOR](#etapa-8-personalizar-as-cores-theme-e-selector)
- [Etapa 9: Trocar o idioma](#etapa-9-trocar-o-idioma)
- [Etapa 10: Ajustar os textos e as dicas](#etapa-10-ajustar-os-textos-e-as-dicas)
- [Etapa 11: Renomear um CORE](#etapa-11-renomear-um-core)
- [Etapa 12: Consultar o names.txt](#etapa-12-consultar-o-namestxt)
- [Etapa 13: Organizar os SLOTS](#etapa-13-organizar-os-slots)
- [Etapa 14: Fazer anotações](#etapa-14-fazer-anotações)
- [Etapa 15: Limpar a configuração de um CORE](#etapa-15-limpar-a-configuração-de-um-core)
- [Etapa 16: Modo EXPERT e exclusão de CORES e gamepads](#etapa-16-modo-expert-e-exclusão-de-cores-e-gamepads)
- [Etapa 17: Backup, RESET e restauração](#etapa-17-backup-reset-e-restauração)
- [Etapa 18: Usar o GCM Loader no dia a dia](#etapa-18-usar-o-gcm-loader-no-dia-a-dia)
- [Etapa 19: Desinstalar o GCM](#etapa-19-desinstalar-o-gcm)

## Antes de começar

- Nas pastas, `inputs` é `/media/fat/config/inputs`, e `Scripts` é `/media/fat/Scripts`.
- Nos menus, use as setas para escolher e Enter para confirmar. Nas telas de edição, Tab passa do texto para os botões.
- O teclado só é necessário para escrever. O resto funciona com o gamepad.
- A seta ⇒ indica os gamepads conectados agora e o SLOT atual.
- Os exemplos usam um 8BitDo M30 (`2dc8_0651`) e um segundo gamepad (`1532_0401`), com os CORES Intellivision e Apple-II. Só o gamepad em uso em cada etapa está conectado.
- As telas foram capturadas com o GCM 1.0 (2026-12-31) em um terminal Linux, com o `dialog` 1.3-20200327 e as fontes e os temas do próprio GCM. Os gamepads e os arquivos `.map` são simulados. As margens vazias foram cortadas, exceto nas telas de FONT SIZE.

## Etapa 1: Primeira execução, sem gamepads

**Objetivo:** Conhecer as perguntas da primeira abertura e ver o que o GCM mostra quando nenhum gamepad foi configurado no MiSTer.

**Caminho:** MiSTer: Scripts / gamepad_config_manager

1. Abra o script no menu Scripts do MiSTer. A tela de abertura aparece enquanto o GCM cria os seus arquivos.

   ![Etapa 1.1 - Abra o script no menu Scripts do MiSTer](images/pt/01-01-abertura.png)

2. Escolha o idioma. Esta tela aparece sempre em inglês.

   ![Etapa 1.2 - Escolha o idioma](images/pt/01-02-idioma.png)

3. Escolha como os textos serão exibidos: **Maiúsculas/Minúsculas** ou **Somente Maiúsculas**.

   ![Etapa 1.3 - Escolha como os textos serão exibidos](images/pt/01-03-text-case.png)

4. Responda se deseja acentos nos textos. A pergunta aparece em português e em espanhol.

   ![Etapa 1.4 - Responda se deseja acentos nos textos](images/pt/01-04-acentos.png)

5. Escolha o tamanho da fonte. Para manter o atual, use **Confirmar este tamanho de fonte**.

   ![Etapa 1.5 - Escolha o tamanho da fonte](images/pt/01-05-font-size.png)

6. Escolha a cor dos menus. Para manter a atual, use **Confirmar esta cor**. Se você escolher outra cor, o GCM também pergunta a cor do indicador (veja a etapa 8).

   ![Etapa 1.6 - Escolha a cor dos menus](images/pt/01-06-theme.png)

7. Deixe as dicas ativadas se você nunca usou o GCM. Elas indicam o próximo passo nos menus.

   ![Etapa 1.7 - Deixe as dicas ativadas se você nunca usou o GCM. Elas indicam o próximo passo nos menus](images/pt/01-07-tips.png)

8. O GCM oferece a leitura do HELP. Neste exemplo a resposta é **Não**; o HELP pode ser aberto depois pelo **MENU**.

   ![Etapa 1.8 - O GCM oferece a leitura do HELP. Neste exemplo a resposta é Não; o HELP pode ser aberto depois pelo MENU](images/pt/01-08-ler-help.png)

9. Sem gamepads registrados, este aviso explica o que fazer. Pressione **EXIT**.

   ![Etapa 1.9 - Sem gamepads registrados, este aviso explica o que fazer](images/pt/01-09-nenhum-gamepad.png)

10. O GCM procura arquivos `input*.map` na pasta `inputs` e avisa que não encontrou nenhum: **Nenhum gamepad configurado para o MiSTer ou CORE.**

    ![Etapa 1.10 - O GCM procura arquivos input.map na pasta inputs e avisa que não encontrou nenhum](images/pt/01-10-nao-configurado.png)

11. Escolha **Sim** para sair e configurar o gamepad no MiSTer.

    ![Etapa 1.11 - Escolha Sim para sair e configurar o gamepad no MiSTer](images/pt/01-11-sair.png)

12. O script termina e mostra a versão.

    ![Etapa 1.12 - O script termina e mostra a versão](images/pt/01-12-fim.png)

**Resultado:** O GCM está instalado e configurado, mas ainda não há gamepad para registrar.

[Voltar ao índice](#índice)

## Etapa 2: Registrar o primeiro gamepad

**Objetivo:** Registrar o gamepad `2dc8_0651`, escolher a sua TAG e ver por que um CORE precisa ser configurado antes de ser adicionado.

**Caminho:** **MENU** / GAMEPADS / REGISTER (abre sozinho quando não há gamepad registrado)

1. No MiSTer, configure o gamepad em **Define joystick buttons**. O MiSTer cria o arquivo `input_2dc8_0651_v3.map` na pasta `inputs`. Depois, abra o GCM.

   ![Etapa 2.1 - No MiSTer, configure o gamepad em Define joystick buttons](images/pt/02-01-abertura.png)

2. O aviso ainda aparece, porque o gamepad não foi registrado no GCM. Pressione **EXIT**.

   ![Etapa 2.2 - O aviso ainda aparece, porque o gamepad não foi registrado no GCM. Pressione EXIT](images/pt/02-02-aviso.png)

3. Agora o gamepad está na lista, com o ID e o modelo. A seta ⇒ indica que ele está conectado. Selecione-o.

   ![Etapa 2.3 - Agora o gamepad está na lista, com o ID e o modelo](images/pt/02-03-lista-registro.png)

4. Confirme com **Sim**.

   ![Etapa 2.4 - Confirme com Sim](images/pt/02-04-confirma.png)

5. Escolha a TAG, que é a régua de botões usada nos LAYOUTS. Para o 8BitDo M30, escolha **Mega/Saturn**.

   ![Etapa 2.5 - Escolha a TAG, que é a régua de botões usada nos LAYOUTS. Para o 8BitDo M30, escolha Mega/Saturn](images/pt/02-05-tag.png)

6. Confirme a TAG com **Sim**.

   ![Etapa 2.6 - Confirme a TAG com Sim](images/pt/02-06-tag-confirma.png)

7. O GCM confirma o registro e mostra a lista atualizada.

   ![Etapa 2.7 - O GCM confirma o registro e mostra a lista atualizada](images/pt/02-07-registrado.png)

   ![Etapa 2.7 - O GCM confirma o registro e mostra a lista atualizada](images/pt/02-08-lista.png)

8. O **MENU** abre com 1 gamepad e nenhum CORE. A dica no rodapé sugere ler o HELP primeiro. Entre em **HELP**. Use as setas e Page Up/Page Down para rolar e **Fechar** para voltar.

   ![Etapa 2.8 - O MENU abre com 1 gamepad e nenhum CORE. A dica no rodapé sugere ler o HELP primeiro](images/pt/02-09-menu-help.png)

   ![Etapa 2.8 - O MENU abre com 1 gamepad e nenhum CORE. A dica no rodapé sugere ler o HELP primeiro](images/pt/02-10-help.png)

9. A dica passa a indicar **ADD**. Entre em **ADD** e escolha **EASY**.

   ![Etapa 2.9 - A dica passa a indicar ADD. Entre em ADD e escolha EASY](images/pt/02-11-menu-add.png)

   ![Etapa 2.9 - A dica passa a indicar ADD. Entre em ADD e escolha EASY](images/pt/02-12-easy.png)

10. Nenhum CORE aparece, porque o gamepad ainda não foi configurado dentro de um CORE. É preciso abrir o CORE no MiSTer e usar **Define ... buttons** ou **Button/Key remap**.

    ![Etapa 2.10 - Nenhum CORE aparece, porque o gamepad ainda não foi configurado dentro de um CORE. É preciso abrir o CORE no MiSTer e usar Define ... buttons ou Button/Key remap](images/pt/02-13-sem-configuracao.png)

11. Volte ao **MENU** e saia do GCM para fazer essa configuração.

    ![Etapa 2.11 - Volte ao MENU e saia do GCM para fazer essa configuração](images/pt/02-14-menu-exit.png)

    ![Etapa 2.11 - Volte ao MENU e saia do GCM para fazer essa configuração](images/pt/02-15-sair.png)

**Resultado:** O gamepad está registrado com a TAG Mega/Saturn e é o gamepad padrão.

[Voltar ao índice](#índice)

## Etapa 3: Adicionar o Intellivision e salvar o primeiro SLOT

**Objetivo:** Adicionar um CORE, guardar a configuração atual em um SLOT e descrever os botões e os jogos dessa configuração.

**Caminho:** **MENU** / ADD / EASY, depois **MENU** / CORES / Intellivision

1. No CORE Intellivision, configure o gamepad em **Define Intellivision buttons**. O MiSTer cria `Intellivision_input_2dc8_0651_v3.map`. Abra o GCM e entre em **ADD**.

   ![Etapa 3.1 - No CORE Intellivision, configure o gamepad em Define Intellivision buttons](images/pt/03-01-menu-add.png)

2. Escolha **EASY**. O GCM reconhece o arquivo e mostra o Intellivision. Selecione-o.

   ![Etapa 3.2 - Escolha EASY. O GCM reconhece o arquivo e mostra o Intellivision](images/pt/03-02-easy.png)

   ![Etapa 3.2 - Escolha EASY. O GCM reconhece o arquivo e mostra o Intellivision](images/pt/03-03-lista.png)

3. Confirme com **Sim**. O CORE é adicionado.

   ![Etapa 3.3 - Confirme com Sim](images/pt/03-04-confirma.png)

   ![Etapa 3.3 - Confirme com Sim](images/pt/03-05-adicionado.png)

4. De volta ao **MENU**, o rodapé mostra 1 CORE. Entre em **CORES** e selecione **Intellivision**.

   ![Etapa 3.4 - De volta ao MENU, o rodapé mostra 1 CORE. Entre em CORES e selecione Intellivision](images/pt/03-06-menu-cores-1.png)

   ![Etapa 3.4 - De volta ao MENU, o rodapé mostra 1 CORE. Entre em CORES e selecione Intellivision](images/pt/03-07-cores.png)

5. O **CORE MENU** reúne as funções do CORE. O rodapé mostra quantos SLOTS existem e qual está carregado. **X** significa que a configuração atual não corresponde a nenhum SLOT. Escolha **SAVE CONFIG** e confirme com **Sim**.

   ![Etapa 3.5 - O CORE MENU reúne as funções do CORE. O rodapé mostra quantos SLOTS existem e qual está carregado](images/pt/03-08-save-config.png)

   ![Etapa 3.5 - O CORE MENU reúne as funções do CORE. O rodapé mostra quantos SLOTS existem e qual está carregado](images/pt/03-09-save-confirma.png)

6. O SLOT 1 é criado e aparece na lista. A letra **J** indica uma definição de botões do joystick. A seta ⇒ indica o SLOT atual.

   ![Etapa 3.6 - O SLOT 1 é criado e aparece na lista](images/pt/03-10-save-ok.png)

   ![Etapa 3.6 - O SLOT 1 é criado e aparece na lista](images/pt/03-11-slot-criado.png)

7. A dica sugere o próximo passo. Entre em **EDIT LAYOUT** e selecione o SLOT 1.

   ![Etapa 3.7 - A dica sugere o próximo passo](images/pt/03-12-edit-layout.png)

   ![Etapa 3.7 - A dica sugere o próximo passo](images/pt/03-13-edit-layout-slot.png)

8. **Antes:** a tela de edição abre com as setas na primeira linha. A segunda linha é a TAG e serve de guia.

   ![Etapa 3.8 - Antes](images/pt/03-14-edit-layout-antes.png)

9. **Depois:** com o teclado, escreva na primeira linha a função de cada botão, alinhada com a TAG. Neste exemplo, EN = ENTER e CL = CLEAR. Use Tab para ir até **Salvar** e Enter para confirmar. Só a primeira linha é guardada.

   ![Etapa 3.9 - Depois](images/pt/03-15-edit-layout-depois.png)

10. O GCM confirma a edição e mostra o LAYOUT salvo.

    ![Etapa 3.10 - O GCM confirma a edição e mostra o LAYOUT salvo](images/pt/03-16-edit-layout-ok.png)

    ![Etapa 3.10 - O GCM confirma a edição e mostra o LAYOUT salvo](images/pt/03-17-edit-layout-resultado.png)

11. A dica passa a indicar **EDIT GAMES**. Entre nessa opção e selecione o SLOT 1.

    ![Etapa 3.11 - A dica passa a indicar EDIT GAMES. Entre nessa opção e selecione o SLOT 1](images/pt/03-18-edit-games.png)

    ![Etapa 3.11 - A dica passa a indicar EDIT GAMES. Entre nessa opção e selecione o SLOT 1](images/pt/03-19-edit-games-slot.png)

12. **Antes:** a lista de jogos está vazia.

    ![Etapa 3.12 - Antes](images/pt/03-20-edit-games-antes.png)

13. **Depois:** escreva um jogo por linha. Use Tab para ir até **Salvar** e confirme.

    ![Etapa 3.13 - Depois](images/pt/03-21-edit-games-depois.png)

14. O GCM confirma e mostra a lista. O número no final de cada linha é o SLOT.

    ![Etapa 3.14 - O GCM confirma e mostra a lista](images/pt/03-22-edit-games-ok.png)

    ![Etapa 3.14 - O GCM confirma e mostra a lista](images/pt/03-23-edit-games-resultado.png)

15. O rodapé agora mostra 1 SLOT, com o SLOT 1 carregado.

    ![Etapa 3.15 - O rodapé agora mostra 1 SLOT, com o SLOT 1 carregado](images/pt/03-24-core-menu-final.png)

**Resultado:** O SLOT 1 guarda a configuração do Intellivision, com o mapa de botões e os jogos.

[Voltar ao índice](#índice)

## Etapa 4: Criar mais SLOTS e consultar LAYOUTS e GAMES

**Objetivo:** Guardar outras configurações do mesmo CORE e identificar cada SLOT pelos botões e pelos jogos.

**Caminho:** **MENU** / CORES / Intellivision

1. No MiSTer, reconfigure os botões do Intellivision para outro jogo e volte ao GCM. O rodapé mostra **LOADED SLOT:X**, porque a nova configuração ainda não está em nenhum SLOT. Escolha **SAVE CONFIG** de novo.

   ![Etapa 4.1 - No MiSTer, reconfigure os botões do Intellivision para outro jogo e volte ao GCM. O rodapé mostra LOADED SLOT:X, porque a nova configuração ainda não está em nenhum SLOT. Escolha SAVE CONFIG de novo](images/pt/04-01-loaded-x.png)

2. Confirme. O SLOT 2 é criado.

   ![Etapa 4.2 - Confirme](images/pt/04-02-slot2-criado.png)

3. Preencha o LAYOUT e a lista de jogos do SLOT 2, como na etapa 3.

   ![Etapa 4.3 - Preencha o LAYOUT e a lista de jogos do SLOT 2, como na etapa 3](images/pt/04-03-slot2-layout.png)

   ![Etapa 4.3 - Preencha o LAYOUT e a lista de jogos do SLOT 2, como na etapa 3](images/pt/04-04-slot2-games.png)

4. Repita para o SLOT 3: configure no MiSTer, salve com **SAVE CONFIG** e preencha as duas telas.

   ![Etapa 4.4 - Repita para o SLOT 3](images/pt/04-05-slot3-layout.png)

   ![Etapa 4.4 - Repita para o SLOT 3](images/pt/04-06-slot3-games.png)

5. Escolha **VIEW LAYOUTS**. Cada linha é um SLOT: a seta ⇒ marca o SLOT em uso, a letra mostra o tipo de configuração e o texto fica alinhado com a TAG.

   ![Etapa 4.5 - Escolha VIEW LAYOUTS. Cada linha é um SLOT: a seta ⇒ marca o SLOT em uso, a letra mostra o tipo de configuração e o texto fica alinhado com a TAG](images/pt/04-07-view-layouts.png)

   ![Etapa 4.5 - Escolha VIEW LAYOUTS. Cada linha é um SLOT: a seta ⇒ marca o SLOT em uso, a letra mostra o tipo de configuração e o texto fica alinhado com a TAG](images/pt/04-08-layouts.png)

6. Escolha **VIEW GAMES**. Os jogos de todos os SLOTS aparecem juntos, e o número no final mostra o SLOT de cada um.

   ![Etapa 4.6 - Escolha VIEW GAMES. Os jogos de todos os SLOTS aparecem juntos, e o número no final mostra o SLOT de cada um](images/pt/04-09-view-games.png)

   ![Etapa 4.6 - Escolha VIEW GAMES. Os jogos de todos os SLOTS aparecem juntos, e o número no final mostra o SLOT de cada um](images/pt/04-10-games.png)

**Resultado:** O CORE tem 3 SLOTS, e as duas telas mostram qual SLOT serve para cada jogo.

> Dica: **J** = joystick (v3/v4). **R** = remapeamento de botões/teclas (v1/jk). **A** = ambas.

[Voltar ao índice](#índice)

## Etapa 5: Adicionar o CORE Apple-II

**Objetivo:** Adicionar um segundo CORE e ver que o SLOT guarda os arquivos `.map` que existem no momento de salvar.

**Caminho:** **MENU** / ADD / EASY, depois **MENU** / CORES / Apple-II

1. No Apple-II, faça a configuração em **Button/Key remap**. O MiSTer cria `Apple-II_advanced_input_2dc8_0651_v1.map`. No GCM, use **ADD / EASY**: a lista mostra só os CORES ainda não adicionados.

   ![Etapa 5.1 - No Apple-II, faça a configuração em Button/Key remap](images/pt/05-01-lista.png)

   ![Etapa 5.1 - No Apple-II, faça a configuração em Button/Key remap](images/pt/05-02-confirma.png)

   ![Etapa 5.1 - No Apple-II, faça a configuração em Button/Key remap](images/pt/05-03-adicionado.png)

2. Entre em **CORES** e selecione **Apple-II**.

   ![Etapa 5.2 - Entre em CORES e selecione Apple-II](images/pt/05-04-menu-cores.png)

   ![Etapa 5.2 - Entre em CORES e selecione Apple-II](images/pt/05-05-cores.png)

3. **Primeiro SLOT.** Neste momento só existe o arquivo do remapeamento. Use **SAVE CONFIG**: o SLOT 1 guarda só esse arquivo e recebe a letra **R**.

   ![Etapa 5.3 - Primeiro SLOT. Neste momento só existe o arquivo do remapeamento](images/pt/05-06-save-config.png)

   ![Etapa 5.3 - Primeiro SLOT. Neste momento só existe o arquivo do remapeamento](images/pt/05-07-save-confirma.png)

   ![Etapa 5.3 - Primeiro SLOT. Neste momento só existe o arquivo do remapeamento](images/pt/05-08-save-ok.png)

   ![Etapa 5.3 - Primeiro SLOT. Neste momento só existe o arquivo do remapeamento](images/pt/05-09-slot-criado.png)

   Arquivos do Apple-II na pasta `inputs` ao salvar o SLOT 1:

   ```text
   Apple-II_advanced_input_2dc8_0651_v1.map
   ```

4. Em **EDIT LAYOUT**, escreva o mapa do SLOT 1. Aqui as setas foram trocadas pelas teclas J, K, I e L, e CT = CONTROL.

   ![Etapa 5.4 - Em EDIT LAYOUT, escreva o mapa do SLOT 1](images/pt/05-10-slot1-layout.png)

   ![Etapa 5.4 - Em EDIT LAYOUT, escreva o mapa do SLOT 1](images/pt/05-11-slot1-layout-resultado.png)

5. Em **EDIT GAMES**, escreva o jogo.

   ![Etapa 5.5 - Em EDIT GAMES, escreva o jogo](images/pt/05-12-slot1-games.png)

   ![Etapa 5.5 - Em EDIT GAMES, escreva o jogo](images/pt/05-13-slot1-games-resultado.png)

6. **Segundo SLOT.** No MiSTer, configure agora **Define Apple-II buttons**, sem mexer no remapeamento. O MiSTer cria `Apple-II_input_2dc8_0651_v3.map`, e passam a existir os dois arquivos. Use **SAVE CONFIG** de novo: o SLOT 2 guarda os dois e recebe a letra **A**. O SLOT 1 continua **R**, porque não é alterado.

   ![Etapa 5.6 - Segundo SLOT. No MiSTer, configure agora Define Apple-II buttons, sem mexer no remapeamento](images/pt/05-14-slot2-confirma.png)

   ![Etapa 5.6 - Segundo SLOT. No MiSTer, configure agora Define Apple-II buttons, sem mexer no remapeamento](images/pt/05-15-slot2-criado.png)

   Arquivos do Apple-II na pasta `inputs` ao salvar o SLOT 2:

   ```text
   Apple-II_advanced_input_2dc8_0651_v1.map
   Apple-II_input_2dc8_0651_v3.map
   ```

7. Preencha o LAYOUT e os jogos do SLOT 2. As teclas são as mesmas do SLOT 1, e 1 e 2 são os botões do joystick do Apple-II.

   ![Etapa 5.7 - Preencha o LAYOUT e os jogos do SLOT 2](images/pt/05-16-slot2-layout.png)

   ![Etapa 5.7 - Preencha o LAYOUT e os jogos do SLOT 2](images/pt/05-17-slot2-games.png)

8. Confira o resultado em **VIEW LAYOUTS** e em **VIEW GAMES**.

   ![Etapa 5.8 - Confira o resultado em VIEW LAYOUTS e em VIEW GAMES](images/pt/05-18-layouts.png)

   ![Etapa 5.8 - Confira o resultado em VIEW LAYOUTS e em VIEW GAMES](images/pt/05-19-games.png)

**Resultado:** O gamepad tem 2 CORES, e o Apple-II tem um SLOT do tipo R e outro do tipo A.

> Dica: A letra depende dos arquivos do CORE na pasta `inputs` quando você salva. Só v3 ou v4: **J**. Só v1 ou jk: **R**. Os dois tipos: **A**. Um SLOT salvo não muda quando você cria outros arquivos depois.

[Voltar ao índice](#índice)

## Etapa 6: Carregar um SLOT

**Objetivo:** Colocar em uso no MiSTer uma configuração salva. É a função usada no dia a dia e só precisa do gamepad.

**Caminho:** **MENU** / CORES / Apple-II / LOAD LAYOUT, LOAD GAME

1. O rodapé mostra que o SLOT 2 está carregado. Para escolher pelo mapa de botões, entre em **LOAD LAYOUT** e selecione o SLOT 1.

   ![Etapa 6.1 - O rodapé mostra que o SLOT 2 está carregado](images/pt/06-01-load-layout.png)

   ![Etapa 6.1 - O rodapé mostra que o SLOT 2 está carregado](images/pt/06-02-load-layout-slot.png)

2. Confirme com **Sim**.

   ![Etapa 6.2 - Confirme com Sim](images/pt/06-03-load-confirma.png)

3. O MiSTer ainda tem o v3 do SLOT 2, e o SLOT 1 só tem o v1. Por isso o GCM pergunta o que fazer com o arquivo que sobra. **Não** já vem selecionado e mantém o v3 em uso.

   ![Etapa 6.3 - O MiSTer ainda tem o v3 do SLOT 2, e o SLOT 1 só tem o v1](images/pt/06-04-load-pergunta.png)

4. Para deixar o MiSTer igual ao SLOT 1, escolha **Sim**. O v3 é apagado apenas de `inputs`. A cópia guardada no SLOT 2 continua lá.

   ![Etapa 6.4 - Para deixar o MiSTer igual ao SLOT 1, escolha Sim](images/pt/06-05-load-apagar.png)

   ![Etapa 6.4 - Para deixar o MiSTer igual ao SLOT 1, escolha Sim](images/pt/06-06-load-ok.png)

5. **LOADED SLOT** passa a 1, e a seta ⇒ acompanha o SLOT nas duas telas de consulta.

   ![Etapa 6.5 - LOADED SLOT passa a 1, e a seta ⇒ acompanha o SLOT nas duas telas de consulta](images/pt/06-07-depois.png)

   ![Etapa 6.5 - LOADED SLOT passa a 1, e a seta ⇒ acompanha o SLOT nas duas telas de consulta](images/pt/06-08-layouts-slot1.png)

   ![Etapa 6.5 - LOADED SLOT passa a 1, e a seta ⇒ acompanha o SLOT nas duas telas de consulta](images/pt/06-09-games-slot1.png)

6. Para escolher pelo jogo, entre em **LOAD GAME** e selecione, por exemplo, Championship Lode Runner. A lista mostra o SLOT de cada jogo.

   ![Etapa 6.6 - Para escolher pelo jogo, entre em LOAD GAME e selecione, por exemplo, Championship Lode Runner](images/pt/06-10-load-game.png)

   ![Etapa 6.6 - Para escolher pelo jogo, entre em LOAD GAME e selecione, por exemplo, Championship Lode Runner](images/pt/06-11-load-game-lista.png)

7. Confirme. O SLOT 2 volta a ser o carregado, com o v1 e o v3. Não há pergunta, porque nenhum arquivo sobra.

   ![Etapa 6.7 - Confirme](images/pt/06-12-load-game-confirma.png)

   ![Etapa 6.7 - Confirme](images/pt/06-13-load-game-ok.png)

   ![Etapa 6.7 - Confirme](images/pt/06-14-load-game-final.png)

**Resultado:** A configuração atual do CORE no MiSTer é substituída pela do SLOT escolhido.

> Dica: A pergunta só aparece quando o MiSTer tem um arquivo que o SLOT não tem. Se esse arquivo não estiver salvo em nenhum SLOT, a tela avisa que ele será perdido.

[Voltar ao índice](#índice)

## Etapa 7: Adicionar e gerenciar um segundo gamepad

**Objetivo:** Registrar o gamepad `1532:0401`, mudar o seu nome para Arcade USB e conhecer as demais opções do menu GAMEPADS.

**Caminho:** **MENU** / GAMEPADS

1. **REGISTER.** Você pode configurar outro gamepad no MiSTer e adicioná-lo ao GCM. Cada gamepad tem a sua TAG, os seus CORES e os seus SLOTS. Conecte só o novo gamepad e configure-o no MiSTer em **Define joystick buttons**. No GCM, entre em **GAMEPADS** e escolha **REGISTER**.

   ![Etapa 7.1 - REGISTER. Você pode configurar outro gamepad no MiSTer e adicioná-lo ao GCM. Cada gamepad tem a sua TAG, os seus CORES e os seus SLOTS. Conecte só o novo gamepad e configure-o no MiSTer em Define joystick buttons](images/pt/07-01-menu-gamepads.png)

   ![Etapa 7.1 - REGISTER. Você pode configurar outro gamepad no MiSTer e adicioná-lo ao GCM. Cada gamepad tem a sua TAG, os seus CORES e os seus SLOTS. Conecte só o novo gamepad e configure-o no MiSTer em Define joystick buttons](images/pt/07-02-register.png)

2. O ID `1532_0401` aparece com o nome da lista interna do GCM. Selecione-o e confirme.

   ![Etapa 7.2 - O ID 1532_0401 aparece com o nome da lista interna do GCM. Selecione-o e confirme](images/pt/07-03-lista-registro.png)

   ![Etapa 7.2 - O ID 1532_0401 aparece com o nome da lista interna do GCM. Selecione-o e confirme](images/pt/07-04-confirma.png)

3. Escolha a TAG **Arcade** e confirme.

   ![Etapa 7.3 - Escolha a TAG Arcade e confirme](images/pt/07-05-tag.png)

   ![Etapa 7.3 - Escolha a TAG Arcade e confirme](images/pt/07-06-tag-confirma.png)

4. O novo gamepad entra na lista e passa a ser o padrão.

   ![Etapa 7.4 - O novo gamepad entra na lista e passa a ser o padrão](images/pt/07-07-registrado.png)

   ![Etapa 7.4 - O novo gamepad entra na lista e passa a ser o padrão](images/pt/07-08-lista.png)

5. **RENAME.** O título do **MENU** já mostra o nome e o ID do novo gamepad. Entre em **GAMEPADS / RENAME**, selecione o gamepad e confirme.

   ![Etapa 7.5 - RENAME. O título do MENU já mostra o nome e o ID do novo gamepad](images/pt/07-09-menu-novo-padrao.png)

   ![Etapa 7.5 - RENAME. O título do MENU já mostra o nome e o ID do novo gamepad](images/pt/07-10-rename.png)

   ![Etapa 7.5 - RENAME. O título do MENU já mostra o nome e o ID do novo gamepad](images/pt/07-11-rename-lista.png)

   ![Etapa 7.5 - RENAME. O título do MENU já mostra o nome e o ID do novo gamepad](images/pt/07-12-rename-acao.png)

6. **Antes:** o campo do novo nome abre vazio.

   ![Etapa 7.6 - Antes](images/pt/07-13-rename-antes.png)

7. **Depois:** escreva `Arcade USB` e escolha **Renomear**.

   ![Etapa 7.7 - Depois](images/pt/07-14-rename-depois.png)

8. Confira os dois nomes, confirme e veja a lista atualizada.

   ![Etapa 7.8 - Confira os dois nomes, confirme e veja a lista atualizada](images/pt/07-15-rename-confirma.png)

   ![Etapa 7.8 - Confira os dois nomes, confirme e veja a lista atualizada](images/pt/07-16-rename-ok.png)

   ![Etapa 7.8 - Confira os dois nomes, confirme e veja a lista atualizada](images/pt/07-17-rename-lista-atualizada.png)

9. **LIST.** Mostra todos os gamepads registrados. O primeiro gamepad da lista é o selecionado. A seta ⇒ indica os que estão conectados agora. O 8BitDo M30 está desconectado, por isso aparece sem a seta.

   ![Etapa 7.9 - LIST. Mostra todos os gamepads registrados](images/pt/07-18-list.png)

   ![Etapa 7.9 - LIST. Mostra todos os gamepads registrados](images/pt/07-19-list-gamepads.png)

10. **CONNECTED.** Mostra só os gamepads conectados e já configurados no MiSTer. Aqui, é só o Arcade USB.

    ![Etapa 7.10 - CONNECTED. Mostra só os gamepads conectados e já configurados no MiSTer](images/pt/07-20-connected.png)

    ![Etapa 7.10 - CONNECTED. Mostra só os gamepads conectados e já configurados no MiSTer](images/pt/07-21-connected-lista.png)

11. **CLONE.** Copia tudo de um gamepad para outro. Escolha a origem e depois o destino.

    ![Etapa 7.11 - CLONE. Copia tudo de um gamepad para outro](images/pt/07-22-clone.png)

    ![Etapa 7.11 - CLONE. Copia tudo de um gamepad para outro](images/pt/07-23-clone-origem.png)

    ![Etapa 7.11 - CLONE. Copia tudo de um gamepad para outro](images/pt/07-24-clone-destino.png)

12. Leia os dois avisos com atenção: os CORES, os SLOTS e a TAG do destino são substituídos.

    ![Etapa 7.12 - Leia os dois avisos com atenção](images/pt/07-25-clone-confirma.png)

    ![Etapa 7.12 - Leia os dois avisos com atenção](images/pt/07-26-clone-substituir.png)

    ![Etapa 7.12 - Leia os dois avisos com atenção](images/pt/07-27-clone-ok.png)

13. **EDIT TAG.** O CLONE copiou a TAG Mega/Saturn para o Arcade USB. Para corrigir, entre em **EDIT TAG** e escolha a opção 11. Também é possível escolher uma TAG pronta ou criar uma nova na opção 10.

    ![Etapa 7.13 - EDIT TAG. O CLONE copiou a TAG Mega/Saturn para o Arcade USB. Para corrigir, entre em EDIT TAG e escolha a opção 11](images/pt/07-28-edit-tag.png)

    ![Etapa 7.13 - EDIT TAG. O CLONE copiou a TAG Mega/Saturn para o Arcade USB. Para corrigir, entre em EDIT TAG e escolha a opção 11](images/pt/07-29-edit-tag-atual.png)

14. **Antes:** a TAG atual aparece na primeira linha.

    ![Etapa 7.14 - Antes](images/pt/07-30-edit-tag-antes.png)

15. **Depois:** edite a primeira linha, com até 42 caracteres. Use Tab para ir até **Selecionar**.

    ![Etapa 7.15 - Depois](images/pt/07-31-edit-tag-depois.png)

16. Confirme a nova TAG.

    ![Etapa 7.16 - Confirme a nova TAG](images/pt/07-32-edit-tag-confirma.png)

    ![Etapa 7.16 - Confirme a nova TAG](images/pt/07-33-edit-tag-ok.png)

17. **SELECT.** Escolha o gamepad em uso. Conecte o 8BitDo M30 no lugar do Arcade USB e selecione-o para as próximas etapas.

    ![Etapa 7.17 - SELECT. Escolha o gamepad em uso](images/pt/07-34-select.png)

    ![Etapa 7.17 - SELECT. Escolha o gamepad em uso](images/pt/07-35-select-lista.png)

    ![Etapa 7.17 - SELECT. Escolha o gamepad em uso](images/pt/07-36-select-ok.png)

    ![Etapa 7.17 - SELECT. Escolha o gamepad em uso](images/pt/07-37-menu-final.png)

**Resultado:** Os dois gamepads estão registrados, e o 8BitDo M30 é o padrão.

> Dica: O CLONE substitui o que existir no gamepad de destino. Se tiver dúvida, faça um backup antes (etapa 17).

[Voltar ao índice](#índice)

## Etapa 8: Personalizar as cores: THEME e SELECTOR

**Objetivo:** Mudar a cor dos menus e a cor do indicador que marca a opção selecionada.

**Caminho:** **MENU** / SETTINGS / THEME, SELECTOR

1. Com dois ou mais gamepads registrados, o GCM pergunta na abertura qual será usado. O padrão é sempre o primeiro.

   ![Etapa 8.1 - Com dois ou mais gamepads registrados, o GCM pergunta na abertura qual será usado](images/pt/08-01-abertura-2-gamepads.png)

2. Entre em **SETTINGS** e escolha **THEME**.

   ![Etapa 8.2 - Entre em SETTINGS e escolha THEME](images/pt/08-02-menu-settings.png)

   ![Etapa 8.2 - Entre em SETTINGS e escolha THEME](images/pt/08-03-theme.png)

3. Selecione uma cor. Ela é aplicada na hora, e a lista continua aberta para outros testes. Exemplo: **Verde neon**. O GCM leva o seletor para o início da lista; aqui ele foi posto sobre a cor escolhida.

   ![Etapa 8.3 - Selecione uma cor](images/pt/08-04-theme-lista.png)

   ![Etapa 8.3 - Selecione uma cor](images/pt/08-05-theme-neon-green.png)

4. Outros exemplos: **Magenta** e **Azul**. O tutorial continua com **Azul**.

   ![Etapa 8.4 - Outros exemplos](images/pt/08-06-theme-magenta.png)

   ![Etapa 8.4 - Outros exemplos](images/pt/08-07-theme-blue.png)

5. Volte com **EXIT - Voltar** e escolha **SELECTOR**.

   ![Etapa 8.5 - Volte com EXIT - Voltar e escolha SELECTOR](images/pt/08-08-selector.png)

6. Teste os estilos. Exemplos: **Invertido**, **Retrô** e **Contraste**. As cores de cada estilo dependem do tema.

   ![Etapa 8.6 - Teste os estilos](images/pt/08-09-selector-lista.png)

   ![Etapa 8.6 - Teste os estilos](images/pt/08-10-selector-invertido.png)

   ![Etapa 8.6 - Teste os estilos](images/pt/08-11-selector-retro.png)

   ![Etapa 8.6 - Teste os estilos](images/pt/08-12-selector-contraste.png)

7. Volte ao **MENU** para ver o resultado.

   ![Etapa 8.7 - Volte ao MENU para ver o resultado](images/pt/08-13-menu-blue.png)

**Resultado:** O tema e o indicador ficam gravados e valem nas próximas aberturas.

> Dica: **SELECTOR** não está disponível no tema **Padrão**.

[Voltar ao índice](#índice)

## Etapa 9: Trocar o idioma

**Objetivo:** Mudar o idioma da interface e voltar ao original.

**Caminho:** **MENU** / SETTINGS / LANGUAGE

1. Entre em **SETTINGS / LANGUAGE** e selecione, por exemplo, **Inglês**.

   ![Etapa 9.1 - Entre em SETTINGS / LANGUAGE e selecione, por exemplo, Inglês](images/pt/09-01-language.png)

   ![Etapa 9.1 - Entre em SETTINGS / LANGUAGE e selecione, por exemplo, Inglês](images/pt/09-03-escolha.png)

2. O GCM prepara os textos e volta à lista, já no novo idioma.

   ![Etapa 9.2 - O GCM prepara os textos e volta à lista, já no novo idioma](images/pt/09-02-preparando.png)

   ![Etapa 9.2 - O GCM prepara os textos e volta à lista, já no novo idioma](images/pt/09-04-trocado.png)

3. Volte pelo **SETTINGS MENU** até o menu principal. Toda a interface está traduzida.

   ![Etapa 9.3 - Volte pelo SETTINGS MENU até o menu principal](images/pt/09-05-settings-trocado.png)

   ![Etapa 9.3 - Volte pelo SETTINGS MENU até o menu principal](images/pt/09-06-menu-trocado.png)

4. Para retornar ao português, entre de novo em **SETTINGS / LANGUAGE** e selecione **Portuguese**.

   ![Etapa 9.4 - Para retornar ao português, entre de novo em SETTINGS / LANGUAGE e selecione Portuguese](images/pt/09-07-retorno.png)

   ![Etapa 9.4 - Para retornar ao português, entre de novo em SETTINGS / LANGUAGE e selecione Portuguese](images/pt/09-08-retorno-ok.png)

   ![Etapa 9.4 - Para retornar ao português, entre de novo em SETTINGS / LANGUAGE e selecione Portuguese](images/pt/09-09-menu-retorno.png)

**Resultado:** Os menus, as mensagens e o HELP mudam de idioma. Os gamepads, CORES e SLOTS não são alterados.

[Voltar ao índice](#índice)

## Etapa 10: Ajustar os textos e as dicas

**Objetivo:** Escolher maiúsculas ou minúsculas, usar ou não acentos, ligar ou desligar as dicas e mudar o tamanho da fonte.

**Caminho:** **MENU** / SETTINGS / TEXT CASE, TEXT ACCENTS, TIPS, FONT SIZE

1. **TEXT CASE.** Escolha **Somente Maiúsculas**.

   ![Etapa 10.1 - TEXT CASE. Escolha Somente Maiúsculas](images/pt/10-01-text-case.png)

   ![Etapa 10.1 - TEXT CASE. Escolha Somente Maiúsculas](images/pt/10-02-case-escolha.png)

2. Os textos passam para maiúsculas. Para desfazer, entre de novo em **TEXT CASE** e escolha **Maiúsculas/Minúsculas**.

   ![Etapa 10.2 - Os textos passam para maiúsculas](images/pt/10-03-case-maiusculas.png)

   ![Etapa 10.2 - Os textos passam para maiúsculas](images/pt/10-04-case-settings.png)

   ![Etapa 10.2 - Os textos passam para maiúsculas](images/pt/10-05-case-desfazer.png)

3. **TEXT ACCENTS.** Responda **Não** para tirar os acentos dos textos.

   ![Etapa 10.3 - TEXT ACCENTS. Responda Não para tirar os acentos dos textos](images/pt/10-06-accents.png)

   ![Etapa 10.3 - TEXT ACCENTS. Responda Não para tirar os acentos dos textos](images/pt/10-07-accents-nao.png)

   ![Etapa 10.3 - TEXT ACCENTS. Responda Não para tirar os acentos dos textos](images/pt/10-08-accents-off.png)

4. Entre de novo em **TEXT ACCENTS** e responda **Sim** para usar os acentos.

   ![Etapa 10.4 - Entre de novo em TEXT ACCENTS e responda Sim para usar os acentos](images/pt/10-09-accents-sim.png)

   ![Etapa 10.4 - Entre de novo em TEXT ACCENTS e responda Sim para usar os acentos](images/pt/10-10-accents-on.png)

5. **TIPS.** Ativa ou desativa as dicas do rodapé e os avisos ao lado das opções. A linha Status mostra a situação atual.

   ![Etapa 10.5 - TIPS. Ativa ou desativa as dicas do rodapé e os avisos ao lado das opções](images/pt/10-11-tips.png)

   ![Etapa 10.5 - TIPS. Ativa ou desativa as dicas do rodapé e os avisos ao lado das opções](images/pt/10-12-tips-desativar.png)

   ![Etapa 10.5 - TIPS. Ativa ou desativa as dicas do rodapé e os avisos ao lado das opções](images/pt/10-13-tips-off.png)

6. **FONT SIZE.** As próximas imagens mostram a tela inteira em 1920x1080, para comparar os tamanhos. A lista está no tamanho **Pequena**. Escolha **Média**.

   ![Etapa 10.6 - FONT SIZE. As próximas imagens mostram a tela inteira em 1920x1080, para comparar os tamanhos](images/pt/10-14-font-size.png)

   ![Etapa 10.6 - FONT SIZE. As próximas imagens mostram a tela inteira em 1920x1080, para comparar os tamanhos](images/pt/10-15-font-pequena.png)

7. O GCM abre uma tela de teste com o MiSTer Kun e depois pergunta se a janela apareceu inteira. Responda **Sim** para manter o tamanho ou **Não** para voltar ao anterior.

   ![Etapa 10.7 - O GCM abre uma tela de teste com o MiSTer Kun e depois pergunta se a janela apareceu inteira](images/pt/10-16-font-teste-media.png)

   ![Etapa 10.7 - O GCM abre uma tela de teste com o MiSTer Kun e depois pergunta se a janela apareceu inteira](images/pt/10-17-font-confirma.png)

8. A lista no tamanho **Média**.

   ![Etapa 10.8 - A lista no tamanho Média](images/pt/10-18-font-media.png)

9. Teste e lista no tamanho **Grande**.

   ![Etapa 10.9 - Teste e lista no tamanho Grande](images/pt/10-19-font-teste-grande.png)

   ![Etapa 10.9 - Teste e lista no tamanho Grande](images/pt/10-20-font-grande.png)

10. Teste e lista no tamanho **Extra grande**.

    ![Etapa 10.10 - Teste e lista no tamanho Extra grande](images/pt/10-21-font-teste-extra-grande.png)

    ![Etapa 10.10 - Teste e lista no tamanho Extra grande](images/pt/10-22-font-extra-grande.png)

**Resultado:** As preferências de texto e de fonte ficam gravadas.

> Dica: Se a fonte ficar grande demais para a sua tela, desligue o MiSTer com o GCM aberto. Na próxima abertura, a fonte volta ao tamanho **Pequena**.

[Voltar ao índice](#índice)

## Etapa 11: Renomear um CORE

**Objetivo:** Mostrar o CORE Intellivision com o nome Mattel Intellivision nos menus do GCM.

**Caminho:** **MENU** / RENAME / RENAME

1. Entre em **RENAME**, escolha **RENAME** e selecione **Intellivision**.

   ![Etapa 11.1 - Entre em RENAME, escolha RENAME e selecione Intellivision](images/pt/11-01-menu-rename.png)

   ![Etapa 11.1 - Entre em RENAME, escolha RENAME e selecione Intellivision](images/pt/11-02-rename.png)

   ![Etapa 11.1 - Entre em RENAME, escolha RENAME e selecione Intellivision](images/pt/11-03-escolha.png)

2. **Antes:** o campo abre vazio. O nome pode ter até 25 caracteres.

   ![Etapa 11.2 - Antes](images/pt/11-04-antes.png)

3. **Depois:** escreva `Mattel Intellivision` e escolha **Renomear**.

   ![Etapa 11.3 - Depois](images/pt/11-05-depois.png)

4. Confira os nomes e confirme com **Sim**.

   ![Etapa 11.4 - Confira os nomes e confirme com Sim](images/pt/11-06-confirma.png)

   ![Etapa 11.4 - Confira os nomes e confirme com Sim](images/pt/11-07-ok.png)

5. **RENAME / LIST** mostra os nomes originais e os personalizados.

   ![Etapa 11.5 - RENAME / LIST mostra os nomes originais e os personalizados](images/pt/11-08-list.png)

   ![Etapa 11.5 - RENAME / LIST mostra os nomes originais e os personalizados](images/pt/11-09-list-renomeados.png)

6. O novo nome aparece na lista de **CORES** e no título do **CORE MENU**.

   ![Etapa 11.6 - O novo nome aparece na lista de CORES e no título do CORE MENU](images/pt/11-10-menu-cores.png)

   ![Etapa 11.6 - O novo nome aparece na lista de CORES e no título do CORE MENU](images/pt/11-11-cores.png)

   ![Etapa 11.6 - O novo nome aparece na lista de CORES e no título do CORE MENU](images/pt/11-12-core-menu.png)

**Resultado:** Só o nome exibido muda. Os arquivos continuam com o nome real do CORE.

> Dica: Para voltar ao nome original, repita o procedimento e digite `reset`.

[Voltar ao índice](#índice)

## Etapa 12: Consultar o names.txt

**Objetivo:** Descobrir o nome real de um CORE a partir do nome mostrado no menu do MiSTer.

**Caminho:** **MENU** / VIEW

1. Escolha **VIEW**. A coluna da esquerda mostra o nome real do CORE, usado nos arquivos `.map` e em **ADD / EXPERT**. A da direita mostra o nome exibido no menu do MiSTer. Exemplo: o nome real é **Apple-II**, e o menu mostra **Apple IIe**.

   ![Etapa 12.1 - Escolha VIEW. A coluna da esquerda mostra o nome real do CORE, usado nos arquivos .map e em ADD / EXPERT. A da direita mostra o nome exibido no menu do MiSTer](images/pt/12-01-menu-view.png)

   ![Etapa 12.1 - Escolha VIEW. A coluna da esquerda mostra o nome real do CORE, usado nos arquivos .map e em ADD / EXPERT. A da direita mostra o nome exibido no menu do MiSTer](images/pt/12-02-names-inicio.png)

2. Use Page Down para percorrer a lista e **Fechar** para voltar.

   ![Etapa 12.2 - Use Page Down para percorrer a lista e Fechar para voltar](images/pt/12-03-names-intellivision.png)

**Resultado:** Você sabe qual nome digitar no modo EXPERT.

> Dica: Esta opção precisa do arquivo `names.txt` na raiz do cartão SD. Os nomes personalizados em **RENAME** são só do GCM e não mudam esse arquivo.

[Voltar ao índice](#índice)

## Etapa 13: Organizar os SLOTS

**Objetivo:** Mover, trocar, copiar, sobrescrever e excluir SLOTS.

**Caminho:** **MENU** / CORES / Mattel Intellivision / SLOT TOOLS

1. **Posição anterior:** o SLOT com U 0 R está na posição 3.

   ![Etapa 13.1 - Posição anterior](images/pt/13-01-antes.png)

2. **MOVE.** Entre em **SLOT TOOLS** e escolha **MOVE**.

   ![Etapa 13.2 - MOVE. Entre em SLOT TOOLS e escolha MOVE](images/pt/13-02-slot-tools.png)

   ![Etapa 13.2 - MOVE. Entre em SLOT TOOLS e escolha MOVE](images/pt/13-03-move.png)

3. Selecione o SLOT 3 e depois a posição 1.

   ![Etapa 13.3 - Selecione o SLOT 3 e depois a posição 1](images/pt/13-04-move-origem.png)

   ![Etapa 13.3 - Selecione o SLOT 3 e depois a posição 1](images/pt/13-05-move-destino.png)

4. Confirme com **Sim**.

   ![Etapa 13.4 - Confirme com Sim](images/pt/13-06-move-confirma.png)

   ![Etapa 13.4 - Confirme com Sim](images/pt/13-07-move-ok.png)

5. **Nova posição:** o SLOT com U 0 R está na posição 1, e os outros foram renumerados. A seta ⇒ acompanhou o SLOT em uso.

   ![Etapa 13.5 - Nova posição](images/pt/13-08-move-resultado.png)

6. **SWITCH.** Troca dois SLOTS de lugar. Selecione o SLOT 1 e o SLOT 2.

   ![Etapa 13.6 - SWITCH. Troca dois SLOTS de lugar](images/pt/13-09-switch.png)

   ![Etapa 13.6 - SWITCH. Troca dois SLOTS de lugar](images/pt/13-10-switch-primeiro.png)

   ![Etapa 13.6 - SWITCH. Troca dois SLOTS de lugar](images/pt/13-11-switch-segundo.png)

7. Confirme e veja o resultado.

   ![Etapa 13.7 - Confirme e veja o resultado](images/pt/13-12-switch-confirma.png)

   ![Etapa 13.7 - Confirme e veja o resultado](images/pt/13-13-switch-ok.png)

   ![Etapa 13.7 - Confirme e veja o resultado](images/pt/13-14-switch-resultado.png)

8. **COPY.** Cria um novo SLOT igual a outro, útil como ponto de partida. Selecione o SLOT 1.

   ![Etapa 13.8 - COPY. Cria um novo SLOT igual a outro, útil como ponto de partida](images/pt/13-15-copy.png)

   ![Etapa 13.8 - COPY. Cria um novo SLOT igual a outro, útil como ponto de partida](images/pt/13-16-copy-slot.png)

9. Confirme. A cópia vira o SLOT 4.

   ![Etapa 13.9 - Confirme](images/pt/13-17-copy-confirma.png)

   ![Etapa 13.9 - Confirme](images/pt/13-18-copy-ok.png)

   ![Etapa 13.9 - Confirme](images/pt/13-19-copy-resultado.png)

10. **OVERWRITE.** Grava a configuração atual do CORE em um SLOT que já existe. Selecione o SLOT 4.

    ![Etapa 13.10 - OVERWRITE. Grava a configuração atual do CORE em um SLOT que já existe](images/pt/13-20-overwrite.png)

    ![Etapa 13.10 - OVERWRITE. Grava a configuração atual do CORE em um SLOT que já existe](images/pt/13-21-overwrite-slot.png)

11. Confirme. O LAYOUT e os jogos do SLOT não mudam, então atualize-os se for preciso.

    ![Etapa 13.11 - Confirme](images/pt/13-22-overwrite-confirma.png)

    ![Etapa 13.11 - Confirme](images/pt/13-23-overwrite-ok.png)

    ![Etapa 13.11 - Confirme](images/pt/13-24-overwrite-resultado.png)

12. **DELETE.** Remove um SLOT. Selecione o SLOT 4.

    ![Etapa 13.12 - DELETE. Remove um SLOT. Selecione o SLOT 4](images/pt/13-25-delete.png)

    ![Etapa 13.12 - DELETE. Remove um SLOT. Selecione o SLOT 4](images/pt/13-26-delete-slot.png)

13. Confirme. Como o SLOT 4 era o carregado, a seta desaparece e o rodapé volta a mostrar **LOADED SLOT:X**.

    ![Etapa 13.13 - Confirme](images/pt/13-27-delete-confirma.png)

    ![Etapa 13.13 - Confirme](images/pt/13-28-delete-ok.png)

    ![Etapa 13.13 - Confirme](images/pt/13-29-delete-resultado.png)

**Resultado:** Os SLOTS ficam na ordem desejada e sempre numerados em sequência.

> Dica: O conteúdo de um SLOT excluído não pode ser recuperado.

[Voltar ao índice](#índice)

## Etapa 14: Fazer anotações

**Objetivo:** Guardar um texto livre para o CORE e o gamepad selecionados.

**Caminho:** **MENU** / CORES / Mattel Intellivision / NOTES

1. Escolha **NOTES** e depois **EDIT**.

   ![Etapa 14.1 - Escolha NOTES e depois EDIT](images/pt/14-01-notes.png)

   ![Etapa 14.1 - Escolha NOTES e depois EDIT](images/pt/14-02-edit.png)

2. **Antes:** a página está vazia.

   ![Etapa 14.2 - Antes](images/pt/14-03-antes.png)

3. **Depois:** escreva o texto, use Tab para ir até **Salvar** e confirme.

   ![Etapa 14.3 - Depois](images/pt/14-04-depois.png)

4. O GCM confirma a gravação.

   ![Etapa 14.4 - O GCM confirma a gravação](images/pt/14-05-ok.png)

5. Para consultar, escolha **READ**.

   ![Etapa 14.5 - Para consultar, escolha READ](images/pt/14-06-read.png)

   ![Etapa 14.5 - Para consultar, escolha READ](images/pt/14-07-leitura.png)

**Resultado:** As anotações ficam guardadas junto com o CORE.

[Voltar ao índice](#índice)

## Etapa 15: Limpar a configuração de um CORE

**Objetivo:** Tirar do MiSTer a configuração específica de um CORE e conhecer o DELETE MAPS.

**Caminho:** **MENU** / CORES / Apple-II / CLEANUP

1. Entre em **CLEANUP** e escolha **CLEAR CORE**.

   ![Etapa 15.1 - Entre em CLEANUP e escolha CLEAR CORE](images/pt/15-01-cleanup.png)

   ![Etapa 15.1 - Entre em CLEANUP e escolha CLEAR CORE](images/pt/15-02-clear-core.png)

2. Confirme com **Sim**. Os arquivos `.map` do CORE são apagados da pasta `inputs`, só para o gamepad em uso. Os SLOTS não mudam.

   ![Etapa 15.2 - Confirme com Sim](images/pt/15-03-clear-confirma.png)

   ![Etapa 15.2 - Confirme com Sim](images/pt/15-04-clear-ok.png)

3. O rodapé mostra **LOADED SLOT:NC**: o CORE não tem configuração específica e usa a padrão do MiSTer. Para voltar a usar uma configuração salva, entre em **LOAD LAYOUT**.

   ![Etapa 15.3 - O rodapé mostra LOADED SLOT:NC: o CORE não tem configuração específica e usa a padrão do MiSTer](images/pt/15-05-nc.png)

4. Aqui, o SLOT 1 foi carregado. Para conhecer a outra opção, entre de novo em **CLEANUP**.

   ![Etapa 15.4 - Aqui, o SLOT 1 foi carregado](images/pt/15-06-recarregado.png)

5. **DELETE MAPS** é uma função avançada. Leia o aviso com atenção: ela apaga um tipo de configuração do MiSTer e dos SLOTS de **todos** os gamepads.

   ![Etapa 15.5 - DELETE MAPS é uma função avançada](images/pt/15-07-delete-maps.png)

   ![Etapa 15.5 - DELETE MAPS é uma função avançada](images/pt/15-08-delete-maps-aviso.png)

6. Se quiser continuar, abra o menu, escolha o CORE e depois **JOYSTICK** ou **REMAP**. Neste tutorial nada é apagado: escolha **RETURN**.

   ![Etapa 15.6 - Se quiser continuar, abra o menu, escolha o CORE e depois JOYSTICK ou REMAP. Neste tutorial nada é apagado](images/pt/15-09-delete-maps-abrir.png)

   ![Etapa 15.6 - Se quiser continuar, abra o menu, escolha o CORE e depois JOYSTICK ou REMAP. Neste tutorial nada é apagado](images/pt/15-10-delete-maps-cores.png)

   ![Etapa 15.6 - Se quiser continuar, abra o menu, escolha o CORE e depois JOYSTICK ou REMAP. Neste tutorial nada é apagado](images/pt/15-11-delete-maps-menu.png)

**Resultado:** O Apple-II foi limpo e depois voltou a usar o SLOT 1.

[Voltar ao índice](#índice)

## Etapa 16: Modo EXPERT e exclusão de CORES e gamepads

**Objetivo:** Adicionar um CORE pelo nome, excluir o que não é mais usado e recuperar um gamepad excluído.

**Caminho:** **MENU** / ADD; **MENU** / DELETE; **MENU** / GAMEPADS / DELETE

1. **ADD / FOLDERS** define em quais pastas o modo EXPERT procura CORES. Use a barra de espaço para marcar ou desmarcar. A pasta Arcade não pode ser usada.

   ![Etapa 16.1 - ADD / FOLDERS define em quais pastas o modo EXPERT procura CORES. Use a barra de espaço para marcar ou desmarcar](images/pt/16-01-folders.png)

   ![Etapa 16.1 - ADD / FOLDERS define em quais pastas o modo EXPERT procura CORES. Use a barra de espaço para marcar ou desmarcar](images/pt/16-02-folders-lista.png)

2. **ADD / LIST** mostra os CORES encontrados nessas pastas, com o nome real.

   ![Etapa 16.2 - ADD / LIST mostra os CORES encontrados nessas pastas, com o nome real](images/pt/16-03-list.png)

   ![Etapa 16.2 - ADD / LIST mostra os CORES encontrados nessas pastas, com o nome real](images/pt/16-04-list-cores.png)

3. Escolha **ADD / EXPERT**. **Antes:** o campo abre vazio.

   ![Etapa 16.3 - Escolha ADD / EXPERT. Antes](images/pt/16-05-expert.png)

   ![Etapa 16.3 - Escolha ADD / EXPERT. Antes](images/pt/16-06-expert-antes.png)

4. **Depois:** escreva o nome real do CORE, por exemplo `NES`.

   ![Etapa 16.4 - Depois](images/pt/16-07-expert-depois.png)

5. Confirme. O CORE entra na lista mesmo sem ter uma configuração prévia.

   ![Etapa 16.5 - Confirme](images/pt/16-08-expert-confirma.png)

   ![Etapa 16.5 - Confirme](images/pt/16-09-expert-ok.png)

   ![Etapa 16.5 - Confirme](images/pt/16-10-cores.png)

6. Para excluir um CORE, use **DELETE** no **MENU**, selecione-o e confirme.

   ![Etapa 16.6 - Para excluir um CORE, use DELETE no MENU, selecione-o e confirme](images/pt/16-11-delete-core.png)

   ![Etapa 16.6 - Para excluir um CORE, use DELETE no MENU, selecione-o e confirme](images/pt/16-12-delete-core-lista.png)

   ![Etapa 16.6 - Para excluir um CORE, use DELETE no MENU, selecione-o e confirme](images/pt/16-13-delete-core-confirma.png)

7. O GCM pergunta se deve manter os arquivos. Com **Não**, os SLOTS são apagados. Com **Sim**, eles voltam se o CORE for adicionado de novo.

   ![Etapa 16.7 - O GCM pergunta se deve manter os arquivos](images/pt/16-14-delete-core-arquivos.png)

   ![Etapa 16.7 - O GCM pergunta se deve manter os arquivos](images/pt/16-15-delete-core-ok.png)

8. Para excluir um gamepad, use **GAMEPADS / DELETE**.

   ![Etapa 16.8 - Para excluir um gamepad, use GAMEPADS / DELETE](images/pt/16-16-delete-gamepad.png)

   ![Etapa 16.8 - Para excluir um gamepad, use GAMEPADS / DELETE](images/pt/16-17-delete-gamepad-lista.png)

   ![Etapa 16.8 - Para excluir um gamepad, use GAMEPADS / DELETE](images/pt/16-18-delete-gamepad-confirma.png)

9. Neste exemplo os arquivos são mantidos com **Sim**.

   ![Etapa 16.9 - Neste exemplo os arquivos são mantidos com Sim](images/pt/16-19-delete-gamepad-arquivos.png)

   ![Etapa 16.9 - Neste exemplo os arquivos são mantidos com Sim](images/pt/16-20-delete-gamepad-ok.png)

   ![Etapa 16.9 - Neste exemplo os arquivos são mantidos com Sim](images/pt/16-21-delete-gamepad-info.png)

   ![Etapa 16.9 - Neste exemplo os arquivos são mantidos com Sim](images/pt/16-22-delete-gamepad-lista-final.png)

10. Ao conectar o Arcade USB e registrá-lo outra vez em **GAMEPADS / REGISTER**, a pasta guardada é restaurada, com os seus CORES e SLOTS.

    ![Etapa 16.10 - Ao conectar o Arcade USB e registrá-lo outra vez em GAMEPADS / REGISTER, a pasta guardada é restaurada, com os seus CORES e SLOTS](images/pt/16-23-registrar-restaurado.png)

    ![Etapa 16.10 - Ao conectar o Arcade USB e registrá-lo outra vez em GAMEPADS / REGISTER, a pasta guardada é restaurada, com os seus CORES e SLOTS](images/pt/16-24-registrar-lista.png)

**Resultado:** O NES foi adicionado e excluído, e o Arcade USB foi excluído e recuperado.

> Dica: Um gamepad recém-registrado passa a ser o padrão. Use **GAMEPADS / SELECT** para voltar ao 8BitDo M30, usado nas próximas etapas.

[Voltar ao índice](#índice)

## Etapa 17: Backup, RESET e restauração

**Objetivo:** Salvar tudo em um arquivo, voltar o GCM ao estado inicial e recuperar as configurações.

**Caminho:** **MENU** / SETTINGS / ADVANCED / BACKUP, RESET

1. **Estado inicial:** 2 gamepads e 2 CORES.

   ![Etapa 17.1 - Estado inicial](images/pt/17-01-estado-inicial.png)

   Arquivos na pasta `inputs`:

   ```text
   Apple-II_advanced_input_2dc8_0651_v1.map
   Intellivision_input_2dc8_0651_v3.map
   input_1532_0401_v3.map
   input_2dc8_0651_v3.map
   ```

2. **Backup.** Entre em **SETTINGS / ADVANCED / BACKUP** e escolha **SAVE**.

   ![Etapa 17.2 - Backup](images/pt/17-02-settings.png)

   ![Etapa 17.2 - Backup](images/pt/17-03-advanced.png)

   ![Etapa 17.2 - Backup](images/pt/17-04-save.png)

3. Confirme e responda **Não** para guardar só os arquivos do GCM. O backup é criado na raiz do cartão SD, com a data e a hora no nome e o final `gcm`.

   ![Etapa 17.3 - Confirme e responda Não para guardar só os arquivos do GCM. O backup é criado na raiz do cartão SD, com a data e a hora no nome e o final gcm](images/pt/17-05-save-confirma.png)

   ![Etapa 17.3 - Confirme e responda Não para guardar só os arquivos do GCM. O backup é criado na raiz do cartão SD, com a data e a hora no nome e o final gcm](images/pt/17-06-save-gcm.png)

   ![Etapa 17.3 - Confirme e responda Não para guardar só os arquivos do GCM. O backup é criado na raiz do cartão SD, com a data e a hora no nome e o final gcm](images/pt/17-07-save-gcm-ok.png)

4. Escolha **SAVE** outra vez e agora responda **Sim** para incluir também os arquivos `.map` do MiSTer. O nome termina em `gcm_full`.

   ![Etapa 17.4 - Escolha SAVE outra vez e agora responda Sim para incluir também os arquivos .map do MiSTer](images/pt/17-08-save-2.png)

   ![Etapa 17.4 - Escolha SAVE outra vez e agora responda Sim para incluir também os arquivos .map do MiSTer](images/pt/17-09-save-full.png)

   ![Etapa 17.4 - Escolha SAVE outra vez e agora responda Sim para incluir também os arquivos .map do MiSTer](images/pt/17-10-save-info.png)

   ![Etapa 17.4 - Escolha SAVE outra vez e agora responda Sim para incluir também os arquivos .map do MiSTer](images/pt/17-11-save-ok.png)

5. **RESET.** Em **ADVANCED**, escolha **RESET**. O GCM pede duas confirmações e avisa que as pastas dos gamepads são mantidas.

   ![Etapa 17.5 - RESET. Em ADVANCED, escolha RESET. O GCM pede duas confirmações e avisa que as pastas dos gamepads são mantidas](images/pt/17-12-reset.png)

   ![Etapa 17.5 - RESET. Em ADVANCED, escolha RESET. O GCM pede duas confirmações e avisa que as pastas dos gamepads são mantidas](images/pt/17-13-reset-confirma-1.png)

   ![Etapa 17.5 - RESET. Em ADVANCED, escolha RESET. O GCM pede duas confirmações e avisa que as pastas dos gamepads são mantidas](images/pt/17-14-reset-info.png)

   ![Etapa 17.5 - RESET. Em ADVANCED, escolha RESET. O GCM pede duas confirmações e avisa que as pastas dos gamepads são mantidas](images/pt/17-15-reset-confirma-2.png)

6. Pressione **Fechar** para reiniciar. O GCM abre em inglês, com o tema padrão e sem gamepads registrados.

   ![Etapa 17.6 - Pressione Fechar para reiniciar](images/pt/17-16-reset-ok.png)

   ![Etapa 17.6 - Pressione Fechar para reiniciar](images/pt/17-17-reset-sem-gamepads.png)

7. Os gamepads aparecem para registro, porque o RESET não apaga os arquivos do MiSTer. Escolha **EXIT - Back** e volte ao **MENU**, que mostra 0 gamepads e 0 CORES.

   ![Etapa 17.7 - Os gamepads aparecem para registro, porque o RESET não apaga os arquivos do MiSTer](images/pt/17-18-reset-registro.png)

   ![Etapa 17.7 - Os gamepads aparecem para registro, porque o RESET não apaga os arquivos do MiSTer](images/pt/17-19-reset-menu.png)

8. Se quiser fazer a restauração em português, troque o idioma em **SETTINGS / LANGUAGE**.

   ![Etapa 17.8 - Se quiser fazer a restauração em português, troque o idioma em SETTINGS / LANGUAGE](images/pt/17-20-reset-idioma.png)

   ![Etapa 17.8 - Se quiser fazer a restauração em português, troque o idioma em SETTINGS / LANGUAGE](images/pt/17-21-reset-menu-idioma.png)

9. **Restauração.** Para demonstrar a recuperação dos arquivos do MiSTer, todos os `.map` foram apagados da pasta `inputs` neste ponto, por fora do GCM. Entre em **BACKUP / RESTORE** e selecione o arquivo `gcm_full`, o único que contém os `.map`.

   ![Etapa 17.9 - Restauração](images/pt/17-22-restore.png)

   ![Etapa 17.9 - Restauração](images/pt/17-23-restore-arquivo.png)

10. Leia e confirme cada aviso. Um backup `full` sobrescreve os `.map` de mesmo nome no MiSTer.

    ![Etapa 17.10 - Leia e confirme cada aviso](images/pt/17-24-restore-confirma-1.png)

    ![Etapa 17.10 - Leia e confirme cada aviso](images/pt/17-25-restore-confirma-2.png)

    ![Etapa 17.10 - Leia e confirme cada aviso](images/pt/17-26-restore-confirma-3.png)

    ![Etapa 17.10 - Leia e confirme cada aviso](images/pt/17-27-restore-info.png)

    ![Etapa 17.10 - Leia e confirme cada aviso](images/pt/17-28-restore-confirma-4.png)

11. O GCM confirma a restauração. O idioma, o tema, os 2 gamepads e os 2 CORES estão de volta.

    ![Etapa 17.11 - O GCM confirma a restauração](images/pt/17-29-restore-ok-1.png)

    ![Etapa 17.11 - O GCM confirma a restauração](images/pt/17-30-restore-ok-2.png)

    ![Etapa 17.11 - O GCM confirma a restauração](images/pt/17-32-restaurado-menu.png)

    Arquivos na pasta `inputs` depois da restauração:

    ```text
    Apple-II_advanced_input_2dc8_0651_v1.map
    Intellivision_input_2dc8_0651_v3.map
    input_1532_0401_v3.map
    input_2dc8_0651_v3.map
    ```

12. Os gamepads voltam com os seus nomes, incluindo Arcade USB, e os CORES também, incluindo Mattel Intellivision.

    ![Etapa 17.12 - Os gamepads voltam com os seus nomes, incluindo Arcade USB, e os CORES também, incluindo Mattel Intellivision](images/pt/17-33-restaurado-gamepads.png)

    ![Etapa 17.12 - Os gamepads voltam com os seus nomes, incluindo Arcade USB, e os CORES também, incluindo Mattel Intellivision](images/pt/17-34-restaurado-cores.png)

13. No Apple-II, os 2 SLOTS, o SLOT carregado, os LAYOUTS e os jogos foram recuperados.

    ![Etapa 17.13 - No Apple-II, os 2 SLOTS, o SLOT carregado, os LAYOUTS e os jogos foram recuperados](images/pt/17-35-restaurado-core-menu.png)

    ![Etapa 17.13 - No Apple-II, os 2 SLOTS, o SLOT carregado, os LAYOUTS e os jogos foram recuperados](images/pt/17-36-restaurado-layouts.png)

    ![Etapa 17.13 - No Apple-II, os 2 SLOTS, o SLOT carregado, os LAYOUTS e os jogos foram recuperados](images/pt/17-37-restaurado-games.png)

14. **BACKUP / DELETE** apaga um arquivo de backup que não é mais necessário. Aqui, é o `gcm`, porque o `gcm_full` já contém tudo. Copie-o antes para o computador, se quiser guardá-lo.

    ![Etapa 17.14 - BACKUP / DELETE apaga um arquivo de backup que não é mais necessário](images/pt/17-38-delete-backup.png)

    ![Etapa 17.14 - BACKUP / DELETE apaga um arquivo de backup que não é mais necessário](images/pt/17-39-delete-backup-arquivo.png)

    ![Etapa 17.14 - BACKUP / DELETE apaga um arquivo de backup que não é mais necessário](images/pt/17-40-delete-backup-confirma.png)

    ![Etapa 17.14 - BACKUP / DELETE apaga um arquivo de backup que não é mais necessário](images/pt/17-41-delete-backup-ok.png)

**Resultado:** As configurações do GCM e os arquivos `.map` do MiSTer voltaram ao estado do backup.

[Voltar ao índice](#índice)

## Etapa 18: Usar o GCM Loader no dia a dia

**Objetivo:** Carregar um SLOT já salvo em uma versão simplificada, sem os menus de configuração.

**Caminho:** MiSTer / Scripts / `gamepad_config_loader.sh`

1. Copie `gamepad_config_loader.sh` para a pasta `Scripts`, junto com o `gamepad_config_manager.sh`, e abra-o. Selecione o gamepad. Ele passa a ser o padrão também na versão completa.

   ![Etapa 18.1 - Copie gamepad_config_loader.sh para a pasta Scripts, junto com o gamepad_config_manager.sh, e abra-o](images/pt/18-01-loader-gamepads.png)

2. Selecione o CORE.

   ![Etapa 18.2 - Selecione o CORE](images/pt/18-02-loader-cores.png)

3. A tela de opções só tem as funções para carregar e consultar os SLOTS e para ler as notas. Entre em **LOAD LAYOUT**. **LOAD GAME** faz a escolha pelo jogo.

   ![Etapa 18.3 - A tela de opções só tem as funções para carregar e consultar os SLOTS e para ler as notas](images/pt/18-03-loader-opcoes.png)

4. Selecione o SLOT 1 e confirme com **Sim**.

   ![Etapa 18.4 - Selecione o SLOT 1 e confirme com Sim](images/pt/18-04-loader-slot.png)

   ![Etapa 18.4 - Selecione o SLOT 1 e confirme com Sim](images/pt/18-05-loader-confirma.png)

   ![Etapa 18.4 - Selecione o SLOT 1 e confirme com Sim](images/pt/18-06-loader-ok.png)

5. O rodapé mostra **LOADED SLOT:1**. Para sair, use **BACK** até a lista de gamepads e escolha **EXIT**.

   ![Etapa 18.5 - O rodapé mostra LOADED SLOT:1](images/pt/18-07-loader-final.png)

**Resultado:** O SLOT está em uso no MiSTer. O Loader usa os gamepads, os CORES, os SLOTS, o idioma e o tema da versão completa.

> Dica: O Loader não funciona sozinho. Para registrar gamepads, adicionar CORES, salvar SLOTS e escrever notas, use a versão completa.

[Voltar ao índice](#índice)

## Etapa 19: Desinstalar o GCM

**Objetivo:** Remover o GCM, o Loader e a pasta deles do MiSTer.

**Caminho:** **MENU** / SETTINGS / ADVANCED / UNINSTALL

1. Escolha **UNINSTALL**.

   ![Etapa 19.1 - Escolha UNINSTALL](images/pt/19-01-uninstall.png)

2. O GCM pede três confirmações. Escolha **Não** em qualquer uma para desistir.

   ![Etapa 19.2 - O GCM pede três confirmações](images/pt/19-02-confirma-1.png)

   ![Etapa 19.2 - O GCM pede três confirmações](images/pt/19-03-confirma-2.png)

   ![Etapa 19.2 - O GCM pede três confirmações](images/pt/19-04-confirma-3.png)

3. A mensagem final aparece por 2 segundos e o script termina.

   ![Etapa 19.3 - A mensagem final aparece por 2 segundos e o script termina](images/pt/19-05-concluido.png)

**Resultado:** O script, o Loader e a pasta `Scripts/gcm` são removidos. Os arquivos `.map` do MiSTer continuam na pasta `inputs`.

> Dica: Faça um backup antes (etapa 17). Os arquivos removidos não podem ser recuperados.

[Voltar ao índice](#índice)
