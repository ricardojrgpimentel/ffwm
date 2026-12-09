# FFWM

*Focus the Fucking Window, Mac.*

A FFWM fica na barra de menus. Passa o rato para a parte visível de outra janela e deixa-o lá por um instante. A FFWM traz essa janela para a frente e dá-lhe o foco do teclado. Podes passar por cima de botões e ligações sem os acionar.

## Download

[Descarregar FFWM 0.1.0 para Apple Silicon](https://github.com/ricardojrgpimentel/ffwm/releases/download/v0.1.0/FFWM-0.1.0-macOS-arm64.zip) · macOS 13 ou posterior.

Extrai o ZIP e move **FFWM.app** para **Aplicações** antes de a abrir. Esta primeira versão tem uma assinatura local (ad hoc) e não foi notarizada pela Apple. Se o macOS bloquear a primeira abertura, consulta o [guia da Apple para abrir uma app de um programador não identificado](https://support.apple.com/guide/mac-help/mh40616/mac).

## Usar

1. Abre **FFWM** na pasta **Aplicações**.
2. No menu **FFWM**, clica em **Acessibilidade…** para abrir **Privacidade e Segurança → Acessibilidade** e ativa a **FFWM**. Se não aparecer na lista, usa o botão **+** para selecionar a app. O visto junto à opção do menu indica que a permissão está ativa.
3. Deixa duas janelas visíveis e passa o rato de uma para a outra. Também podes experimentar com duas janelas da mesma aplicação.

No menu **FFWM**, usa **Focar ao passar o rato** para pausar ou retomar o foco automático e **Sair da FFWM** para fechar a app. **About FFWM** mostra a versão e um link para [ricardopimen.tel](https://ricardopimen.tel).

O foco muda depois de cerca de 160 ms sobre a mesma janela. Fica suspenso enquanto arrastas com o rato. Com o ponteiro parado, podes mudar de app com ⌘Tab e continuar a escrever.

## Compilar

Num Mac com as Command Line Tools da Apple, executa `make` na pasta do projeto. O resultado é uma app para a arquitetura do Mac que a compilou. Executa `make test` para verificar o atraso, a passagem entre janelas e o cancelamento de um foco pendente.

A app identifica a janela através da API de Acessibilidade do macOS. O comportamento depende de a aplicação sob o ponteiro expor a janela através dessa API. [Documentação da Apple](https://developer.apple.com/documentation/applicationservices/1462077-axuielementcopyelementatposition)
