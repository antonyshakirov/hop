<div align="center">

<img src="../../assets/icon/hop-icon-app.svg" width="96" alt="Ícone do app Hop – asterisco de quatro linhas">

# Hop

**2.6.3**

- Área de transferência: uma lista expandida sempre pode ser recolhida de novo.
- Monitor: no Apple Silicon a temperatura do processador vem dos sensores dos núcleos, como na janela de resfriamento, e os gráficos têm leitura própria.
- Monitor: a linha do disco pode mostrar o espaço livre em vez do usado.

**2.6.2**

- Assistente de primeira execução: «Pular» leva a uma tela de resumo com tudo que está ativado, e o novo passo de atalhos tem um interruptor geral, então a tecla do painel pode ser desligada.
- Ajustes → Automação conecta um agente de IA (Claude Code, Codex, Cursor, VS Code e outros programas): o Hop mostra o comando ou bloco de configuração pronto, e o agente pode então criar timers, adicionar tarefas e ligar o rastreador. Funciona com hopctl mcp, um servidor MCP.
- Rastreador: exporte seu histórico em CSV ou JSON.
- Os ajustes e o manual têm busca, e há uma paleta de comandos.
- Detalhes: os nomes na prateleira cabem sob os ícones e a ponte de agentes usa menos CPU.

**2.6.1**

- O modo tampa mantém o Mac acordado mesmo se outro app voltar a permitir o repouso.
- O monitor mostra quantos núcleos da CPU estão ocupados, por exemplo 8/10.
- Timer: ao terminar, adicione 5 minutos pela notificação. O rastreador mostra sua sequência de dias ativos.
- Shift-clique abre um item da área de transferência, a prateleira aceita arquivos e pastas, e um módulo oculto volta ao lugar de antes. Nas capturas de tela, a barra de ajustes do desfoque sempre fica na tela.

**2.6.0**

- Novo módulo teleprompter: mostra texto para ler sobre o ecrã durante uma transmissão ou apresentação.
- Erros corrigidos da tampa fechada e do arrefecimento.
- O desinstalador remove apps da App Store: pede a palavra-passe de administrador em vez do acesso total ao disco.
- Outros pequenos erros corrigidos.

**2.5.10**

- O modo tampa continua ligado quando você abre a tampa de novo, não importa quanto tempo ela ficou fechada.

**2.5.9**

- O modo tampa fica ligado até você desligá-lo, o tempo acabar ou o Mac entrar em repouso ou desligar.
- O menu para remover um torrent cabe numa linha. O aviso de refrigeração só aparece depois de um modo manual das ventoinhas.

**2.5.8**

- Os comandos dos agentes de IA chegam sempre ao Hop, mesmo com uma versão de teste do Hop instalada ao lado.

**2.5.7**

- Com a tampa fechada e o ecrã apagado, o Awake e o botão da tampa já não se desligam ao fim de um minuto e meio. Se uma proteção desligar o botão da tampa, o Awake continua a funcionar.

**2.5.6**

- Iniciar o misturador de áudio e parar o Hop Mix já não param o Hop. O misturador mostra o arranque desde o clique.

**2.5.5**

- Os controlos respondem ao clique: o botão de tampa fechada, os modos de arrefecimento, a VPN, o filtro de rede, o bloqueio do teclado, o arranque ao iniciar sessão e a paragem do teste de velocidade. Uma alteração recusada volta atrás com o motivo.
- Remover apps, esvaziar o lixo, instalar uma atualização e organizar janelas já não param o Hop.

**2.5.3**

- Plugins pessoais: importa os teus ficheiros nas definições. Cada plugin começa desligado e pede acesso antes de executar.
- Os modos de arrefecimento aplicam-se ao selecionar; o monitor mostra o modo confirmado. Os Mac sem ventoinhas indicam-no.
- O botão da tampa e o temporizador Awake funcionam de forma independente.
- Passa o cursor sobre uma entrada da área de transferência para ver o texto ou a imagem. O atalho vem desligado por predefinição.

[SDK](../plugins/sdk-v1.md) · [criar o teu plugin](../plugins/authoring.md)

**Um pequeno companheiro de barra de menus para macOS: timer, controle de
tempo, lista de tarefas, modo antissuspensão, monitor do sistema,
histórico da área de transferência, conversor de arquivos, gerenciador de
janelas, um cliente de torrents leve, capturas de tela, desenho sobre a
tela, reconhecimento de texto e mais. Você liga os que precisa e os
distribui em até quatro abas no ícone. Um clique – e tudo o que você
precisa está ali.**

[![Latest release](https://img.shields.io/github/v/release/antonyshakirov/hop)](https://github.com/antonyshakirov/hop/releases/latest)
[![Downloads](https://img.shields.io/endpoint?url=https%3A%2F%2Fhop.tools%2Fapi%2Fhop%2Fdownloads&color=ffd60a)](https://hop.tools/api/hop/downloads)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue)](../../LICENSE)
![Platform](https://img.shields.io/badge/macOS-14%2B-black)
[![Stars](https://img.shields.io/github/stars/antonyshakirov/hop?style=social)](https://github.com/antonyshakirov/hop/stargazers)

[Local verification](../local-verification/README.md)

<a href="https://trendshift.io/repositories/213776"><img src="https://trendshift.io/api/badge/trendshift/repositories/213776/daily?language=Swift" alt="Trendshift: Swift repository of the day" width="250" height="55"></a>

⭐ O Hop precisa de 225 estrelas para entrar no catálogo oficial do Homebrew, e cada estrela o deixa mais perto disso.

📣 Siga o Hop no [Instagram](https://www.instagram.com/hop.tools/) e no [X](https://x.com/hoptools).

[![Support the project](https://img.shields.io/badge/support%20the%20project-555?logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0iI0ZGNDUzQSI%2BPHBhdGggZD0iTTEyIDIxLjM1bC0xLjQ1LTEuMzJDNS40IDE1LjM2IDIgMTIuMjggMiA4LjUgMiA1LjQyIDQuNDIgMyA3LjUgM2MxLjc0IDAgMy40MS44MSA0LjUgMi4wOUMxMy4wOSAzLjgxIDE0Ljc2IDMgMTYuNSAzIDE5LjU4IDMgMjIgNS40MiAyMiA4LjVjMCAzLjc4LTMuNCA2Ljg2LTguNTUgMTEuNTRMMTIgMjEuMzV6Ii8%2BPC9zdmc%2B)](https://web.tribute.tg/d/Nvk)

[Bahasa Indonesia](README.id.md) · [Deutsch](README.de.md) · [English](../../README.md) · [Español](README.es.md) · [Français](README.fr.md) · [Italiano](README.it.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · **Português** · [Türkçe](README.tr.md) · [Tiếng Việt](README.vi.md) · [Русский](README.ru.md) · [Српски](README.sr.md) · [עברית](README.he.md) · [العربية](README.ar.md) · [فارسی](README.fa.md) · [اردو](README.ur.md) · [हिन्दी](README.hi.md) · [ไทย](README.th.md) · [한국어](README.ko.md) · [中文](README.zh.md) · [日本語](README.ja.md)

<img src="https://hop.tools/screens/pt/overview.webp" width="360" alt="Painel do Hop – timer na barra de menus com display de matriz de pontos, predefinições e ciclos de trabalho e descanso">

</div>

O Hop mora na barra de menus do seu Mac e substitui um punhado de pequenos
utilitários: um timer estilo Pomodoro, um controle de tempo com lista de
tarefas, um bloqueador de suspensão à la caffeinate, um monitor do sistema,
um gerenciador da área de transferência, um conversor de arquivos por
arrastar e soltar, um organizador de janelas, um firewall de apps e um cliente de torrents leve –
um único app nativo e leve, com os módulos que você usa distribuídos em até
quatro abas no ícone.


## Download

- **[Hop.dmg](https://github.com/antonyshakirov/hop/releases/latest/download/Hop.dmg)** – abra e arraste o `Hop.app` para Aplicativos (recomendado)
- Homebrew: `brew install --cask antonyshakirov/tap/hop`
- `Hop-x.y.z.zip` – o mesmo app como um arquivo simples (usado pelo atualizador integrado); veja a [versão mais recente](https://github.com/antonyshakirov/hop/releases/latest)
- Espelho rápido: [hop-dl.b-cdn.net/products/hop/Hop.dmg](https://hop-dl.b-cdn.net/products/hop/Hop.dmg)

O Hop é assinado com um Apple Developer ID e notarizado pela Apple, então o
macOS abre como qualquer outro app. O código-fonte é público e as
atualizações integradas são verificadas com Ed25519. Requer macOS 14 ou mais
recente.

### 2.4.6

### 2.4.5

- barra de menus: escolha espaço em disco, memória, bateria e outros dados
- ajustes: módulos agrupados por função
- painel: altura ajustada a cada aba

### 2.4.4

- Controle de tempo: corrigida a edição de durações salvas pelo teclado.
- Os campos de tempo aceitam apenas dígitos e dois-pontos. O texto e a indicação têm o mesmo alinhamento.

### 2.4.3

- Torrents: arquivos não selecionados não são mais criados ou alterados.
- Controle de tempo: alterar a duração preserva o horário exato de início.

### 2.4.1

- Outro clique no ícone da barra de menus oculta o painel.
- Os campos numéricos mantêm as alterações ao mudar de ajuste.
- Com uma só aba, a linha de ajustes e saída fica oculta. As duas ações continuam no menu do ícone ao clicar com o botão direito.

### 2.3.2

- Monitor do sistema: a memória e a carga gráfica acendem o aviso de problemas na barra, e a carga gráfica tem limites próprios.
- Acordado: a sessão e o modo com a tampa fechada voltam depois de uma atualização.

### 2.3.1

- Com dois monitores, o painel fica junto à barra de menus quando o conteúdo é mais alto que a tela.

### 2.3.0

- Hop encontra e remove os restos de apps que não foram apagados por completo.
- macOS 27: compatibilidade melhorada.
- Área de transferência: com o clique direito dá para salvar um item como arquivo.
- Torrents: dá para remover um único arquivo de um torrent, e o clique direito numa linha abre um menu.
- Bloqueio de tráfego: um interruptor do filtro na janela.
- Outras correções de erros e melhorias.

### 2.2.1

- O módulo “bloqueio de tráfego” não mostra mais um aviso quando o filtro reinicia.

### 2.2.0

- Novo módulo “bloqueio de tráfego”: veja quais programas vão à internet e para onde, e bloqueie com um clique um programa inteiro ou só um dos seus endereços.
- O Hop está adaptado ao macOS 27.
- Reconhecimento de texto: a primeira leitura depois de uma atualização é imediata, e um ajuste decide se a janela abre.
- O teste de velocidade pode ser parado antes.

### 2.1.8

- correção de erros

## Recursos

### Espaços

O ícone comporta até quatro abas, e você arrasta cada módulo para a aba que
quiser: o timer em uma, o monitor em outra, o que abre raramente para o lado.
O botão de energia ao lado de um módulo o desativa: ele mantém seu lugar e
para de funcionar – sem atalho, sem marca e sem nada coletado em segundo plano.

### Timer e ciclos

Uma contagem regressiva em matriz de pontos que você ajusta com um único
gesto: arraste os dígitos, digite o tempo como em um micro-ondas ou escolha
uma predefinição. Ciclos de trabalho e descanso (25/5 Pomodoro, 52/17,
90/15 – ou os seus próprios), um cronômetro, um cofre que guarda um timer
em andamento enquanto você experimenta outro, e um alerta de término que
também pode pausar suas mídias. Quando a contagem termina, toca um som único
e os dígitos piscam até você zerar.

<div align="center">
<img src="https://hop.tools/screens/pt/timer.webp" width="420" alt="Hop – Timer e ciclos">
</div>

→ [Pomodoro timer for Mac](https://hop.tools/features/pomodoro-timer/)

### Controle de tempo e tarefas

As tarefas podem ser agrupadas em projetos, cada um com sua soma, e um
interruptor acima da lista mostra hoje, a semana ou tudo. Uma tarefa em
andamento conta o trecho atual, do zero; o ✓ ao lado o fecha e a linha volta à
soma do período. Abra uma tarefa e todos os seus trechos estão ali: mudar a
duração ou o momento, acrescentar uma sessão que ninguém cronometrou ou apagar
uma; as correções manuais ficam na mesma lista, então as linhas somam o total
acima. Se uma correr demais, um aviso lembra você após oito horas. Ao lado há
uma lista de tarefas separada, em que o que foi concluído desce para o fim.

Várias tarefas podem correr ao mesmo tempo, e a barra de menus mostra o relógio
iniciado por último.

Clique numa tarefa e a linha abre: o texto completo na primeira linha, uma
descrição abaixo e uma estrela para favoritos. Um afazer pode ter um lembrete –
dia, hora e os dias da semana que quiser – e o Hop avisa: um alerta com «adiar» e
«concluído», um som, uma marca na barra de menus; cada um se liga à parte.

**O seu agente de IA também pode adicionar tarefas.** A lista é um arquivo JSON
comum e o Hop percebe as mudanças nele enquanto está rodando, então um agente – ou
um script, ou você num editor de texto – pode acrescentar uma tarefa e vê-la
aparecer. O Hop também executa comandos a partir de um arquivo e responde a links
`hop://`, então o mesmo agente – ou um atalho criado em torno de um deles – pode
iniciar um timer, adicionar uma tarefa com lembrete ou ler o que está rodando.
Veja [docs/automation.md](../automation.md).

<div align="center">
<img src="https://hop.tools/screens/pt/tracker.webp" width="420" alt="Hop – Controle de tempo e tarefas">
</div>

→ [Time tracker for Mac](https://hop.tools/features/time-tracker/)

### Sem suspensão

Mantém o Mac acordado de 15 minutos a ∞. «o ecrã fica ligado» mantém também o ecrã aceso.

O botão da tampa liga ou desliga o modo de tampa fechada independentemente de Awake. não seleciona ∞ nem altera o temporizador. âmbar significa ativo.

Com a tampa fechada, o modo termina após o tempo de repouso do sistema se nenhuma app mantiver o Mac acordado. o macOS decide quando dormir; o modo das ventoinhas mantém-se.

O modo funciona através de um serviço em segundo plano autorizado uma vez nas Definições do Sistema. o serviço repõe sozinho o repouso e o controlo das ventoinhas: com 10% de bateria sem corrente, perante um aviso de calor do macOS, logo após o Hop fechar ou falhar, e após 90 segundos se o Hop deixar de responder.

As atualizações aguardam que ambos os controlos sejam desligados. usa o Mac numa superfície firme e ventilada.

<div align="center">
<img src="https://hop.tools/screens/pt/awake.webp" width="420" alt="Hop – Sem suspensão">
</div>

→ [Keep your Mac awake](https://hop.tools/features/keep-mac-awake/)

### Monitor do sistema

Carga e temperatura de CPU e GPU, memória e swap, rede, disco, saúde da
bateria e consumo de energia – valores ao vivo com gráficos sparkline, limites
de cor definidos por você, °C/°F e uma linha de uptime. As leituras vêm direto
do macOS e só são atualizadas enquanto a aba está aberta. A linha de memória
também avisa quando muita memória foi para o disco, e não só quando o próprio
macOS diz que está apertado.

<div align="center">
<img src="https://hop.tools/screens/pt/system.webp" width="420" alt="Hop – Monitor do sistema">
</div>

→ [System monitor for Mac](https://hop.tools/features/system-monitor/)

refrigeração: automático / máximo / velocidade fixa / por temperatura. O controlo manual está disponível nos Macs compatíveis com ventoinhas.

Um serviço autorizado pelo administrador controla as ventoinhas e protege as sessões com a tampa fechada.

as atualizações aguardam que ambos os controlos sejam desligados. usa o Mac numa superfície firme e ventilada.

### Histórico da área de transferência

As últimas 100 coisas que você copiou (até 300) – texto, imagens e arquivos –
com um clique para copiar de novo ou colar direto no app anterior. Arquivos
copiados são guardados pelo nome (vários de uma vez aparecem como
«nome +N»), e ao colar o arquivo em si volta. Senhas e outras entradas
ocultas nunca são armazenadas.

O atalho para abrir o histórico está desativado por padrão. Define-o em definições → atalhos. ⌘1–⌘9 copia um resultado; as setas e enter selecionam e copiam. Escape fecha a janela.

<div align="center">
<img src="https://hop.tools/screens/pt/clipboard.webp" width="420" alt="Hop – Histórico da área de transferência">
</div>

→ [Clipboard history for Mac](https://hop.tools/features/clipboard-history/)

### Conversor de arquivos

Solte um lote de imagens, PDFs, vídeos ou áudios no painel: JPEG, PNG, HEIC,
AVIF e WebP na saída; compressão de PDF; redução de vídeo HEVC com uma
estimativa de tamanho honesta e ao vivo antes de converter. Tudo é processado
localmente. O vídeo também pode ser reenquadrado ao converter – 9:16, 4:5,
quadrado ou 16:9, cortado, com barras ou sobre uma cópia desfocada – e a
compressão tem um nível próprio, por isso o tamanho prometido antes é o que
sai.

Um botão prepara o clipe para onde ele vai – reels, feed, tiktok, shorts ou
youtube – definindo enquadramento, resolução e compressão conforme a própria
plataforma recomenda, com o bitrate resultante ao lado do controle. MKV e WebM
são reempacotados em MP4 primeiro (o macOS não abre nenhum) por um pequeno
ajudante que baixa uma vez. Documentos do Pages, Numbers e Keynote são
exportados em lote pelos próprios apps: em PDF, ou em docx, xlsx e pptx.

As páginas web também se convertem: cole um endereço ou solte uma página
salva, e sai em PDF, docx, Markdown, RTF ou texto simples.

<div align="center">
<img src="https://hop.tools/screens/pt/converter.webp" width="480" alt="Hop – Conversor de arquivos">
</div>

→ [File converter for Mac](https://hop.tools/features/file-converter/)

### Gerenciador de janelas

Encaixe janelas em metades, quartos, terços e no centro com um clique em um
glifo de zona ou um atalho ⌃⌥ – sem precisar de outro app.

<div align="center">
<img src="https://hop.tools/screens/pt/windows.webp" width="420" alt="Hop – Gerenciador de janelas">
</div>

→ [Window manager for Mac](https://hop.tools/features/window-manager/)

### Torrents

Um cliente BitTorrent leve no mesmo painel: solte um arquivo .torrent ou
cole um link magnet, escolha exatamente quais arquivos baixar – antes ou até
durante o download –, pause, retome e faça seed, com uma parada opcional ao
atingir o ratio 1.0. O módulo vem desativado por padrão; ao ativá-lo, o
motor de código aberto é baixado como um pequeno pacote separado (~26 MB,
com assinatura verificada) que só conversa com o Hop por uma porta local. O
Hop também pode virar o app padrão para arquivos .torrent e links magnet.

<div align="center">
<img src="https://hop.tools/screens/pt/torrents.webp" width="420" alt="Torrents do Hop – cliente BitTorrent leve no painel da barra de menus">
</div>

→ [Lightweight torrent client for Mac](https://hop.tools/features/torrent-client/)

### Arquivos compactados

A linha do módulo abre uma janela, e é nela que você solta as coisas – ⌘V também
funciona, com vários arquivos de uma vez. O que você adiciona espera numa lista
até você apertar o botão: os compactados são extraídos e todo o resto vira um
compactado só. O resultado vai para a mesa por padrão, ou ao lado do original,
ou para a pasta que você escolher. Valem zip, rar, 7z, tar, tar.gz, tar.bz2,
tar.xz e gz; para rar e 7z, na primeira vez, baixa um ajudante pequeno (~6 MB)
com assinatura verificada. O Hop extrai rar mas nunca cria: o formato é
proprietário. «Hop como padrão para compactados» nos ajustes oferece apenas rar
quando nenhum app da Apple cuida dele, e pode retomá-lo de apps de terceiros;
zip, 7z e os formatos nativos ficam com o Utilitário de Arquivos. Funciona com
o módulo oculto, e o cartão mostra o estado real, então nunca afirma um padrão que o Finder já entregou a outro app. Um duplo clique num compactado no Finder abre-o bem ao lado do arquivo, numa pequena janela de progresso própria, e uma falha não deixa nada escondido para trás. Os arquivos que o Hop abre têm um ícone próprio com o formato escrito nele, então uma pasta se lê num relance.

<div align="center">
<img src="https://hop.tools/screens/pt/archives.webp" width="480" alt="Hop – Arquivos compactados">
</div>

→ [Unzip rar, 7z and zip on your Mac](https://hop.tools/features/archive-manager/)

### Documentos

O conversor aprendeu documentos: markdown → PDF diagramado pelo próprio Hop,
arquivos do Word (.docx, .doc, .rtf) → PDF ou markdown, e o texto de um PDF
como markdown – uma página digitalizada é lida pelo Vision da Apple. Nativo e
offline, sem pacote de escritório embutido e sem downloads.

→ [Document conversion on Mac](https://hop.tools/features/file-converter/)

### Seletor de cor

Pegue qualquer cor da tela com a lupa do sistema e ela fica numa lista: cada
linha traz hex, rgb e hsl na própria coluna, e clicar em uma copia aquela
notação. A ordem nunca muda sob o cursor, quantas cores guardar e quantas
linhas mostrar são ajustes, e não é preciso permissão de gravação de tela: a
lupa devolve uma cor e nada além.

<div align="center">
<img src="https://hop.tools/screens/pt/colors.webp" width="420" alt="Hop – Seletor de cor">
</div>

→ [Color picker for Mac](https://hop.tools/features/color-picker/)

### Reconhecimento de texto

Enquadre uma área da tela, ou solte uma imagem na janela e cole outra com ⌘V:
o texto e os códigos QR saem numa janela que dá para ler, editar e copiar, e
entram ao mesmo tempo no histórico da área de transferência. As quebras de
linha ficam, então uma tabela ou um trecho de código continua legível. O reconhecimento é o Vision da
Apple, inteiramente neste Mac.

Se o resultado tiver um endereço web aparece o botão «abrir link»: o link de
um código QR numa fatura abre direto no navegador, sem precisar do telefone.
Apenas endereços web: um código lido é entrada alheia, por isso um telefone,
uma senha de Wi-Fi ou um cartão de contato continuam texto simples.

<div align="center">
<img src="https://hop.tools/screens/pt/recognition.webp" width="480" alt="Hop – Reconhecimento de texto">
</div>

→ [Text recognition for Mac](https://hop.tools/features/text-recognition/)

→ [Scan a QR code on your Mac](https://hop.tools/features/scan-qr-code-on-mac/)

### Capturas de tela

Enquadre uma área, capture a janela sob o cursor ou a tela inteira — o editor abre com a imagem pronta. Marque com lápis, marcador, setas, formas, passos numerados e texto, esconda o que é privado atrás de desfoque ou mosaico, ou desfoque tudo EXCETO aquilo que você aponta. Depois salve o arquivo ou copie para a área de transferência.

A mesma área é capturada de novo com uma tecla — é o que costuma pedir uma série de capturas da mesma tela. A imagem pode ser vestida para uma página: fundo, ar em volta, cantos arredondados, sombra, moldura de navegador e sua marca d'água, em texto ou imagem.

<div align="center">
<img src="https://hop.tools/screens/pt/shot.webp" width="480" alt="Hop – Editor de capturas de tela">
</div>

→ [Screenshots on Mac](https://hop.tools/features/screenshots/)

### Desenhar sobre a tela

Desenhe direto na tela durante uma chamada, uma gravação ou uma revisão: lápis, marcador largo que deixa o texto embaixo legível, setas, formas e passos numerados. A tinta que desaparece some sozinha alguns segundos depois que você levanta o cursor, então nada precisa ser apagado no meio da frase. A lupa e o desfoque também funcionam sobre a tela ao vivo: amplie um detalhe para todos na chamada verem, ou cubra um nome que não deveria estar ali.

Um interruptor devolve os cliques aos apps de baixo enquanto as marcas continuam na tela, então dá para seguir trabalhando com as anotações à sua frente. «Salvar» e «copiar» capturam a tela junto com o desenho. Os outros veem as marcas quando você compartilha a tela inteira; uma janela compartilhada sozinha é composta só pelo macOS, e nenhuma camada consegue entrar nela.

<div align="center">
<img src="https://hop.tools/screens/pt/annotate.webp" width="480" alt="Hop – Desenho sobre a tela">
</div>

→ [Draw on your screen](https://hop.tools/features/draw-on-screen/)

### Bloqueio do teclado

Toque 1, 5 ou 15 minutos – ou ∞ – e o teclado inteiro para de responder, para
limpá-lo sem desligar o Mac nem fechar a tampa. Uma cobertura explica o que
está acontecendo e o ícone da barra de menus vira um teclado. Quatro saídas: o
botão da cobertura, o botão do painel, abrir o painel ou segurar esc + shift por cinco
segundos. Um toque curto no botão de força também é engolido; segurá-lo ainda
desliga o Mac à força, porque isso é feito no hardware.

<div align="center">
<img src="https://hop.tools/screens/pt/keyboard.webp" width="480" alt="Hop – Bloqueio do teclado">
</div>

→ [Lock your Mac keyboard](https://hop.tools/features/keyboard-lock/)

### Teste de velocidade

Um toque mede a conexão pelo próprio networkQuality do macOS, contra os servidores da Apple – descida, subida e resposta, com o último resultado guardado na linha.

<div align="center">
<img src="https://hop.tools/screens/pt/speed.webp" width="420" alt="Hop – Teste de velocidade">
</div>

→ [Internet speed test for Mac](https://hop.tools/features/internet-speed-test/)

### O ícone na barra de menus

O ícone carrega marcas pequenas: o tempo correndo, o modo sem repouso, um lembrete que
tocou, um ponto enquanto uma VPN está de pé (laranja se deixar de passar seja o que
for) e setas enquanto os torrents andam – coloridas ou monocromáticas, cada uma
desligável. As janelas do próprio Hop aparecem no Dock enquanto estão abertas, então
um clique traz uma de volta em vez de abrir o painel, e o ícone sai com a última
janela.

### Temas, atalhos e modo seguro

Temas escuro e claro com textura de grão de filme, atalhos globais, abertura ao iniciar sessão e um modo seguro que tira o app de um ciclo de falhas – tudo em uma janela de ajustes.

<div align="center">
<img src="https://hop.tools/screens/pt/settings.webp" width="480" alt="Hop – Ajustes">
</div>

### VPN

Todas as VPNs que o seu Mac conhece, cada uma com seu interruptor, seja de que
marca for. O Hop lê a lista direto dos ajustes do sistema: um cliente instalado
ontem aparece sozinho e um removido some. Não há nada a adicionar nem a configurar
aqui, nem suporte a um fornecedor específico para esperar.

Ligue e desligue um túnel sem abrir nada. Enquanto um está ativo, um pequeno ponto
fica no canto do ícone da barra de menus, ao lado dos outros indicadores do app,
para você ver mesmo com o painel fechado. Ele fica verde enquanto o tráfego passa
pelo túnel e laranja quando o túnel está ligado mas nada volta por ele, então uma
conexão que morreu em silêncio deixa de parecer uma que funciona – e o painel marca
a linha em questão. Clique num nome e a janela dessa VPN abre para as vezes em que
você precisa dela – escolher um país ou mudar um ajuste – e o Hop fecha o app de
novo quando você fecha a janela, então ele não fica no Dock e na barra de menus por
causa de um interruptor que você toca duas vezes por semana. A conexão continua: quem
mantém o túnel é o sistema, não o app.

A linha mostra o que o próprio cliente informa: o nome e, entre parênteses, o que
a configuração acrescenta, normalmente o país. O Hop nunca adivinha o país pelo
endereço do servidor: o registro de endereços diz onde a faixa está registrada, não
onde a máquina está, e um país errado dito com confiança é pior do que nenhum.

O ponto pode ser desligado nos ajustes: o módulo e seus interruptores continuam funcionando sem ele.

<div align="center">
<img src="https://hop.tools/screens/pt/vpn.webp" width="420" alt="Hop – Interruptores de VPN">
</div>

→ [VPN switcher for Mac](https://hop.tools/features/vpn-switcher/)

### Bloqueio de tráfego

Veja quais programas do seu Mac saem à internet, e para onde – e bloqueie qualquer um deles. Todo programa que se conecta aparece com os endereços que acessou. Um clique no nome dele corta a rede do programa inteiro; abra-o, e um único endereço pode ser bloqueado sozinho – uma verificação de licença, por exemplo, enquanto o resto do tráfego passa. Uma regra pode ser definida antes mesmo de o programa se conectar: todo app instalado aparece na lista, e uma lista de endereços carregada de um arquivo (um por linha, ou um arquivo hosts) é bloqueada para todos os programas de uma vez. A linha no painel conta os bloqueios; a janela por trás guarda o resto, e uma linha fica onde está quando você a muda.

O Hop faz isso com o filtro de rede que o macOS oferece exatamente para esse trabalho, do tipo que o LuLu e o Little Snitch usam. Na primeira vez, o macOS pede para você permitir isso nos ajustes do sistema. O filtro decide no primeiro pacote de uma conexão e nunca olha dentro: ele bloqueia um servidor inteiro, nunca uma página dele, e o Hop não descriptografa nada. Se o filtro parar algum dia, a internet continua funcionando – nada é bloqueado até ele voltar –, e desligar o módulo interrompe seus bloqueios, não a internet.

O módulo vem ativado por padrão e fica discreto: sem regras, tudo passa. Perguntar sobre conexões novas é um ajuste – ativado, um cartão no canto superior direito pergunta sobre uma conexão que nenhuma regra cobre, para aquele endereço ou o programa inteiro.

<div align="center">
<img src="https://hop.tools/screens/pt/network.webp" width="560" alt="Hop – bloqueio de tráfego: programas, seus endereços, permitido e bloqueado">
</div>

→ [App firewall for Mac](https://hop.tools/features/app-firewall/)

### Apps

Uma grade com os programas que você abre o dia todo, a um clique e sem passar pela
pasta Aplicativos. Aperte + e escolha, ou arraste do Finder; cabem nove por linha,
até oito linhas.

Arraste um ícone para movê-lo: uma linha amarela mostra entre quais dois ícones ele
vai ficar e os outros abrem espaço, como numa tela de início. O botão de edição
começa o tremor, cada ícone ganha um ✕ e a grade pode ter um nome próprio; ali
também dá para desligar os nomes sob os ícones, se você reconhece seus apps de
vista. Tenha quantas grades quiser – o trabalho num espaço, o resto em outro – cada
uma com seus apps.

As grades são criadas e apagadas onde você organiza os módulos: nos ajustes ou na
própria tabela de módulos, onde o ✕ no chip de uma grade a exclui de vez. Uma grade
nova começa vazia e avisa isso até você preenchê-la.

<div align="center">
<img src="https://hop.tools/screens/pt/apps.webp" width="420" alt="Hop – Grade de apps">
</div>

→ [App launcher for Mac](https://hop.tools/features/app-launcher/)

### Remover apps

Solte um app na linha, ou escolha na lista de tudo que está instalado, e ele vai junto com o que deixou em umas trinta lugares: application support, caches, preferências, contêineres, launch agents, plug-ins, recibos e o resto. Cada app da lista mostra quanto pesa, o pacote e os dados separados. Um app que já está no lixo também é reconhecido: o identificador vem do pacote que está lá, ou é deduzido dos restos que o nomeiam.

Nada é apagado. Tudo vai para o lixo, então um erro custa uma restauração e não um arquivo, e o que o macOS não entrega é dito com o motivo, não pulado em silêncio.

<div align="center">
<img src="https://hop.tools/screens/pt/uninstall.webp" width="480" alt="Hop – Remover um app com tudo o que ele deixou">
</div>

O mesmo módulo arruma sem remover nada: todo app que guarda cache, os maiores primeiro; instaladores em Downloads, na Mesa e em Documentos; dados de apps removidos há anos; e o lixo com seu tamanho. Uma marca leva a seção inteira. O que ele deixa quieto de propósito também aparece – um contêiner onde cache e dados dividem a pasta, os vinte gigas de um mensageiro entre eles: só a limpeza do próprio app sabe qual metade pode ir embora.

<div align="center">
<img src="https://hop.tools/screens/pt/clean.webp" width="480" alt="Hop – Limpar caches, instaladores, restos e o lixo">
</div>

→ [Uninstall apps on your Mac](https://hop.tools/features/app-uninstaller/)

### Som

Escolhe dispositivos de som e controla seu volume. Apenas este microfone é silenciado; apps com outro microfone não são afetados

Grava até 10 segundos. Pare e ouça. A amostra fica na memória até fechar esta janela. O padrão segue os dispositivos escolhidos no macOS.

Inicie o mixer para controlar cada app separadamente. cada entrada tem ganho até 200%, redução de ruído e graves. escolha Hop Input no app para usar a mistura processada. o mixer continua após fechar a janela; pare para liberar as entradas.

## Idiomas

Bahasa Indonesia, Deutsch, English, Español, Français, Italiano, Nederlands, Polski, Português, Türkçe, Tiếng Việt, Русский, Српски, עברית, العربية, فارسی, اردو, हिन्दी, ไทย, 한국어, 中文, 日本語 – o app segue o idioma do seu sistema desde o
primeiro momento.

## Apoie o projeto

O Hop é grátis e vai continuar assim. Se ele ganhar um lugar na sua barra de
menus, uma contribuição voluntária ajuda a lançar funções novas e a lapidar as
que já existem – paga o tempo, e nada além disso.

**[→ Apoiar o Hop](https://web.tribute.tg/d/Nvk)**

## Privacidade – e por que dá para conceder as permissões sem medo

**O Hop não coleta nada. Nem agora, nem depois.** Sem servidor próprio, sem
analytics, sem telemetria, sem contas, sem relatórios de erro. Cada permissão
abaixo é pedida pelo macOS só quando você usa a função que precisa dela, e ela
existe exatamente para isso – nada é coletado de passagem. Não precisa acreditar
na palavra: o app é open source, e o código que faria essa coleta simplesmente
não existe. Procure neste repositório um SDK de tracking ou uma chamada de
analytics e você não vai achar.

Tudo roda localmente: sem servidor, sem analytics, sem contas. O app só
acessa a rede para verificar atualizações, quando você executa o teste de
velocidade integrado e – se você ativar o módulo de torrents – para baixar o
motor uma única vez e transportar o próprio tráfego de torrents. Essa
verificação de atualizações envia a versão que você usa, e nada que
identifique você ou o seu Mac. As atualizações e o motor de torrents chegam
como arquivos assinados e são verificados com uma assinatura Ed25519 antes
da instalação.

O selo `downloads` no topo soma todos os downloads de todos os arquivos de cada
versão — as imagens de disco para Apple Silicon e Intel junto com as builds em
zip. Cada download conta, então um Mac em que alguém baixou cinco versões à mão
vale cinco: o app chegou lá cinco vezes. As atualizações automáticas não entram
no número, porque o atualizador as busca em hop.tools e nunca toca nos arquivos
da versão; os arquivos de assinatura que acompanham um zip também não. A
contagem é do próprio GitHub, feita arquivo por arquivo, de modo que nada sobre
você é medido para produzi-la: o app não envia identificador algum e nenhum log
deste site entra na conta.

## Permissões

O Hop pede uma permissão só quando você usa o recurso que precisa dela, e a
janela de ajustes lista todas com o estado atual:

- **microfone** – permita acesso ao microfone nos ajustes do macOS para medir seu nível

- **rede – hop.tools** – procurar e baixar atualizações, mais os dois
  ajudantes opcionais (motor de torrent e arquivador 7-Zip)
- **rede – torrents, teste de velocidade** – tráfego com outros pares com o
  módulo de torrent ligado; o teste usa o networkQuality do macOS contra os
  servidores da Apple
- **acessibilidade** – colar no app de baixo, o gerenciador de janelas e o
  bloqueio do teclado
- **gravação de tela** – o reconhecimento de texto ao enquadrar uma área, as
  capturas, a lupa e o desfoque da camada de desenho; o seletor de cor não
  precisa
- **notificações** – o aviso do timer e um torrent concluído
- **filtro de rede** – uma vez, para o bloqueio de tráfego: o macOS pede para você permitir o filtro do Hop nos ajustes do sistema; o que ele vê fica neste Mac
- **senha de administrador** – uma vez, para o modo de tampa fechada (o pmset só
  roda como root)
- **abrir ao iniciar sessão** – desligado até você ligar

Nada é pedido por um módulo que você não ligou. O único pedido que pode aparecer ao abrir é o filtro de rede, uma vez, depois da atualização que traz o bloqueio de tráfego: esse módulo vem ativado por padrão.
Não há analytics, telemetria, contas nem relatórios de erro: o hop.tools
é contatado apenas para perguntar se existe uma versão mais nova – e para
baixá-la, ou um dos dois ajudantes opcionais, se você concordar. Todo o resto
fica neste Mac: o histórico da área de transferência, o tempo registrado, a
lista de tarefas, o texto reconhecido e as cores capturadas.

Cada permissão acima existe para que uma função funcione – e para mais nada.
Não precisa acreditar na palavra: o Hop é open source, e o código que faria essa
coleta simplesmente não existe – leia neste repositório. A janela de ajustes
do app tem uma seção «permissões do app» com a mesma lista e o estado atual de
cada uma.

Atualizar para 1.10.0 limpa todas as permissões uma vez e pede de novo. Uma
permissão pertence a uma assinatura, e a do Hop mudou quando a Apple a
assinou: as concedidas à assinatura antiga continuavam na lista mas já não
funcionavam. A partir de 1.10.0 elas sobrevivem a uma atualização.

Site: [hop.tools](https://hop.tools)

## Grátis, e por quê

O Hop é totalmente grátis: sem teste, sem versão pro, sem compras no app. Sem
anúncios, sem coleta de dados, sem contas – não há nada para monetizar nem nada
para vender. É um projeto pessoal: criei o Hop para mim, uso todos os dias e
simplesmente compartilho. Se for útil, passe adiante. E se quiser contribuir,
agora há uma forma de apoiar o Hop – puramente um presente, sem nada em troca.

## Compilando a partir do código-fonte

Swift Package Manager, macOS 14+, sem dependências externas:

```bash
git clone https://github.com/antonyshakirov/hop.git
cd hop
swift build
./scripts/build-app.sh
```

O fluxo de desenvolvimento, o pipeline de releases e a especificação de
comportamento estão em [docs/development.md](../development.md) e
[docs/spec.md](../spec.md).

## Apoie o projeto

Três formas, todas bem-vindas:

- **[Apoiar o Hop com uma contribuição](https://web.tribute.tg/d/Nvk)** – vai
  direto para funções novas e correções. Voluntária, sem recompensas, sem nada
  atrás de paywall: todo módulo é igual para todos.
- **[Dar uma estrela ao repo](https://github.com/antonyshakirov/hop/stargazers)** –
  é pelas estrelas que os outros encontram.
- **[Abrir uma issue](https://github.com/antonyshakirov/hop/issues)** – um relato
  de bug ou uma ideia valem o mesmo.

## Autor e licença

Feito por [Anton Shakirov](https://www.antonshakirov.com/en). Publicado sob
a [licença MIT](../../LICENSE): use e modifique livremente, mantenha o aviso
de copyright – apresentar o app como trabalho seu é uma violação da licença.
