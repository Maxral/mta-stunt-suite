# Manual Completo — Stunt System · Stunt Tools (v1.1.0) · Map Tools Hub (v1.0.0)

[English version](MANUAL_COMPLETO_EN.md) · [README](../README.md)

## Índice

1. [Visão geral](#1-visão-geral)
2. [Instalação e ACL](#2-instalação-e-acl)
3. [Idiomas, temas, fontes e fundos](#3-idiomas-temas-fontes-e-fundos)
4. [Janela de Ajuda (vídeo + guia de comandos)](#4-janela-de-ajuda-vídeo--guia-de-comandos)
5. [stunt_tools — Warp & TAS Manager (Hub F7)](#5-stunt_tools--warp--tas-manager-hub-f7)
6. [Saves e Warps](#6-saves-e-warps)
7. [Atalhos e ferramentas de treino](#7-atalhos-e-ferramentas-de-treino)
8. [Modo Espectador](#8-modo-espectador)
9. [Replay segmentado / TAS](#9-replay-segmentado--tas)
10. [Galeria de Replays e Player](#10-galeria-de-replays-e-player)
11. [Modo Ghost, rastro 3D e loop A-B](#11-modo-ghost-rastro-3d-e-loop-a-b)
12. [Editor de corte](#12-editor-de-corte)
13. [Painel Admin: /configwarp](#13-painel-admin-configwarp)
14. [stunt_system — Gerenciador da Arena](#14-stunt_system--gerenciador-da-arena)
15. [Configurações & Dificuldades](#15-configurações--dificuldades)
16. [Observações nos stunts](#16-observações-nos-stunts)
17. [Mapa F2, radar, CV Zones e áudio](#17-mapa-f2-radar-cv-zones-e-áudio)
18. [Map Tools Hub (mmth) — visão geral e arquitetura](#18-map-tools-hub-mmth--visão-geral-e-arquitetura)
19. [MMST — criando mecânicas](#19-mmst--criando-mecânicas)
20. [Air Jump & Turbo Boost](#20-air-jump--turbo-boost)
21. [Módulos integrados e créditos](#21-módulos-integrados-e-créditos)
22. [Exportar: mmst_script.lua](#22-exportar-mmst_scriptlua)
23. [Comandos — referência](#23-comandos--referência)
24. [Auto-Update](#24-auto-update)
25. [Arquivos de dados e backups](#25-arquivos-de-dados-e-backups)
26. [Solução de problemas](#26-solução-de-problemas)

---

## 1. Visão geral

- **`stunt_system`** (v1.1.0) cuida da *arena*: carrega os stunts do mapa, registra conclusões, recordes e ranking, desenha o mapa F2 e oferece o Gerenciador da Arena.
- **`stunt_tools`** (v1.1.0) — **Warp & TAS Manager** — cuida do *treino e da criação*: saves/warps, gravação e reprodução de replays, Modo Ghost, freecam e utilidades.
- **`mmth`** (v1.0.0) — **Map Tools Hub** + **Maxral Map Script Tool (MMST)** — cuida do *mapeamento*: scripting visual 3D de mecânicas dentro do Map Editor, ferramentas de mapeamento integradas e export do script final do mapa.

Cada resource funciona sozinho. Quando `stunt_system` e `stunt_tools` rodam juntos, **idioma, tema e fonte são sincronizados** nos dois sentidos.

### Novidades da v1.1.0

| Resource | Novidade |
|---|---|
| ambos | 5 idiomas (`EN`, `PT`, `ES`, `RU`, `SA`) · tema padrão **Carbon Orange** · janela **APARÊNCIA** (tema, fonte, fundo) · janela de **Ajuda** com vídeo embutido |
| `stunt_system` | Áudio inteligente (mudo com o MTA minimizado) · CV Zone ajustada para ~4 Infernus |
| `stunt_tools` | Título **Warp & TAS Manager** · guia de comandos (`>_`) na Ajuda · `/watch` sem atravessar o chão · NoBlur + HUD padrão oculta nos testes Play / Race |

## 2. Instalação e ACL

Veja o [README](../README.md#installation). Resumo:

- Pastas em `resources/`, `refresh`, `start stunt_system`, `start stunt_tools`, `start mmth`.
- Conta de Admin no grupo ACL **Admin**.
- Resources com `function.fetchRemote` e `function.restartResource` (auto-update); `mmth` também com `general.ModifyOtherObjects` (EXPORTAR no resource do mapa).
- **Desative outros scripts de Freecam/CamHack que usem `H`.**
- **Vindo da v1.0.0:** instale a v1.1.0 pelo zip uma vez (o updater da v1.0.0 consultava uma URL errada e não detecta a versão nova). Mantenha `*.db`, `config_warp.json` e `replays_publicos/`.

## 3. Idiomas, temas, fontes e fundos

- **Idiomas:** seletor no canto esquerdo do cabeçalho dos menus com **EN, PT, ES, RU e SA** (árabe; usa a fonte Tajawal automaticamente). O padrão na primeira entrada é **Inglês**; a escolha fica salva e vale para os dois resources. Novos idiomas: copie `lang/en.xml` para `lang/xx.xml` (não precisa mexer no `meta.xml`).
- **Janela APARÊNCIA** (F7 → Configurações → APARÊNCIA, ou Configurações & Dificuldades → APARÊNCIA). Tudo se aplica **na hora**, com prévia ao vivo, e é salvo só no seu PC:

  | Opção | Valores |
  |---|---|
  | **Tema** | **Carbon Orange** (padrão) · Classic Dark (o padrão anterior) · Moderno · Minimalista · Clássico |
  | **Fonte do menu** | Bahnschrift · Studio Sans · Play · Russo One · Rajdhani · Unicode (sistema) |
  | **Fundo do menu** | Sólido · Gradiente · **Carbon** (padrão) · Grade · Personalizado (URL de imagem ou `custom_bg.png` no resource) + slider **Escurecer 0–90 %** |

  As fontes Play, Russo One, Rajdhani e Tajawal só são baixadas quando escolhidas. Para um fundo próprio do servidor, coloque `custom_bg.png` na pasta do resource e descomente a linha `<file src="custom_bg.png" />` no `meta.xml`.
- **Selo de versão:** no rodapé dos menus aparece `v1.1.0` em cinza discreto, lido do `meta.xml`. Para Admins, com versão nova no GitHub, vira `v1.1.0 • Nova versão disponível` em laranja.

## 4. Janela de Ajuda (vídeo + guia de comandos)

Botão **`?`** no cabeçalho do Gerenciador (`stunt_system`), do F7 e da Galeria F4 (`stunt_tools`).

- **Direita:** player do YouTube embutido (`createBrowser`, desenhado em DX). Se o MTA bloquear o domínio, aparece o botão **AUTORIZAR PLAYER**.
- **Esquerda:** capítulos clicáveis (pulam o vídeo para o trecho), **Copiar link do vídeo**, som do player e links sociais (YouTube / Discord / GitHub — o botão copia o link).
- **`>_` COMANDOS** (`stunt_tools`): botão da janela de vídeo que abre o guia **HELP · COMMANDS**, com os comandos e teclas do resource no idioma escolhido.
- O browser só existe com a janela aberta: fechar destrói o player na hora (libera memória e corta o áudio).
- **Para o dono do servidor:** o vídeo, os capítulos e os links ficam no topo de `ajuda_video_c.lua` (`HELP_VIDEO_URL`, `HELP_VIDEO_EMBED`, `HELP_CAPITULOS`, `HELP_LINKS`). Se o embed mostrar "Erro 153", use `HELP_VIDEO_EMBED = false`.

## 5. stunt_tools — Warp & TAS Manager (Hub F7)

Abra com **F7** (fecha todas as janelas do hub se já houver alguma aberta). O cabeçalho agora mostra **STUNT TOOLS · WARP & TAS** (o Warp & TAS Manager).

- **Lista de jogadores** com ID, nome, veículo e **Status** (AFK, em replay, etc.).
- Botões: **TELEPORTAR** (warp para o save do jogador selecionado), **COPIAR SAVE**, **ASSISTIR (WATCH)**, **AJUDA**, **CONFIGURAR TECLAS** (Configurações), **REPLAYS** (Galeria), **MEU WARP: PRIVADO**, **COMANDO /CV**.
- **Engrenagem ADM** (só Admin): abre o painel `/configwarp`.
- Rodapé: descrição do botão sob o mouse, versão e créditos.

### Configurações (CONFIGURAR TECLAS)

Teclas padrão (todas reatribuíveis; `Backspace` remove a tecla; APLICAR E SALVAR grava):

| Ação | Tecla | Ação | Tecla |
|---|---|---|---|
| Salvar (`/sw`) | `1` | Gravar Replay | `F10` |
| Voltar (`/lw`) | `2` | Parar Ghost | `L` |
| Deletar (`/dw`) | `3` | Abrir Galeria | `F4` |
| Privado | `4` | Freecam + Teleporte | `H` |
| Auto-Tap Moto | `Shift esq.` | Reparar / Desvirar | `R` |
| Objetos Invisíveis | `I` | Instalar / Recarregar Nitro | `N` |
| Ocultar Jogadores | `O` | Ligar / Desligar Motor | `J` |
| Jogadores Transparentes | `K` | | |

Opções que valem na hora (salvas automaticamente): **Modo do Auto-Tap** (segurar/alternar), **HUD Velocímetro**, **Reajuste de câmera no /lw**, **RASTRO 3D DO GHOST** (ON/OFF, padrão ON), **APARÊNCIA** (tema, fonte, fundo), **RESTAURAR PADRÕES**.

## 6. Saves e Warps

| Comando | Tecla | Função |
|---|---|---|
| `/save` ou `/sw` | `1` | Salva posição, rotação, velocidade e veículo |
| `/warp` ou `/lw` | `2` | Volta ao último save |
| `/delwarp` ou `/dw` | `3` | Apaga o último save |
| `/sw 1` … `/sw 5` / `/lw 1` … `/lw 5` | — | **Slots fixos de treino** (precisa de login; persistem na conta) |
| `/privado` | `4` | Alterna MEU WARP privado (outros não podem copiar/teleportar) |
| `/copiarsave` / `/cwarp` | — | Copia o save de quem você assiste (ou `[id/nome]`) |

No **Modo Play** (dimensão 0) o `/sw` só salva com o veículo parado (até 5 km/h) e no chão; a equipe (Admin / SuperModerator / Moderator) salva livremente. O histórico guarda até 20 saves por jogador (configurável).

## 7. Atalhos e ferramentas de treino

- `/cv [nome ou ID]`, `/v` — spawn de veículo (respeita a CV Zone no modo Gamemode); `/del` — remove o seu veículo; `/gm` ou `/ghostmode` — liga/desliga a **colisão com outros jogadores e veículos** (padrão: ligado = sem colisão).
- `/timeset [hora]` (ex.: `17:30`) e `/w [id]` — hora e clima **só no seu jogo**; o relógio fica congelado em 12:00 por padrão.
- `/stanthud` ou `/stunthud` — HUD velocímetro (KM/H, MPH, marcha/RPM, nitro). Padrão desligado.
- **`I`** Objetos Invisíveis · **`O`** Ocultar Jogadores · **`K`** Jogadores Transparentes (`O` e `K` se substituem).
- **`H`** Freecam + Teleporte · **`R`** reparar/desvirar · **`N`** nitro · **`J`** motor.
- **Modos de teste (Play / Race):** ao testar um mapa (teste do Map Editor ou gamemode race), o `stunt_tools` aplica **NoBlur** (`setBlurLevel(0)`) e **oculta a HUD padrão** do GTA, mantendo a tela limpa; ao sair, tudo volta ao padrão do hub.
- `/objdebug` — diagnóstico de como o mapa esconde os objetos (alpha, escala, dimensão); `/fixdim [id ou nome]` — **só equipe**: encerra watch/replay do jogador e leva ele e o veículo para a dimensão 200 (editor) ou 0 (Play).

## 8. Modo Espectador

`/watch [id ou nome]` ou o botão **ASSISTIR** do F7. A câmera segue o jogador; você fica guardado (congelado, invisível, sem colisão). `Backspace` ou `/watch` sai e devolve você ao mesmo ponto e veículo. Respeita o MEU WARP PRIVADO. No Modo Play é preciso estar parado e no chão para começar.

**v1.1.0:** a saída do `/watch` foi corrigida — você não atravessa mais o chão ao voltar ao seu ponto.

## 9. Replay segmentado / TAS

- **`F10`** começa a gravar seus inputs. Cada **save (`/sw`)** vira um checkpoint e cada **warp (`/lw`)** apaga a tentativa errada e rebobina a gravação até o save, então **sobra só a run limpa**.
- `F10` de novo finaliza: nomeie e escolha **SALVAR LOCAL (.CSV)**, **SALVAR E PUBLICAR NA GALERIA** ou **DESCARTAR**.
- Dá para **continuar uma gravação** de um replay (CONTINUAR DAQUI / CONTINUAR GRAVAÇÃO), **clonar para rascunho** e **juntar replays**.
- `/gravarstunt <id>` ou `/gravarstunt l<índice>` — abre um replay (publicado pelo id, ou da lista local pelo índice) no player em modo de gravação/fila (Modo Cinema).

## 10. Galeria de Replays e Player

Abra com **F4**, `/replays` ou o botão REPLAYS do F7.

- Abas: **Todos**, **Meus Replays (local)**, **Galeria Geral**, **Rascunhos**, **Publicados**; filtros por criador e ordenação (recentes, antigos, maior/menor duração, nome); busca por nome/criador/veículo.
- Ações: **ASSISTIR** (duplo clique), **CONTINUAR**, **CLONAR**, **JUNTAR**, **PUBLICAR**, **RENOMEAR**, **EXPORTAR .CSV**, **DELETAR** (com confirmação), copiar pasta.
- **Player:** `Espaço` play/pause · `←/→` −3 s/+3 s · clique na barra para pular · velocidades 0.1x–4x · **LOOP** · `K` câmera **FOLLOW/FLYCAM** · `H` oculta a interface · `Esc`/`Backspace` sai.
  - **FOLLOW:** câmera do GTA seguindo o carro (`V` muda a distância).
  - **FLYCAM:** `WASD` move, `Q/E` desce/sobe, `Shift` rápido, `Ctrl` lento, scroll muda a velocidade.
  - Aplica hora e clima da gravação e devolve os seus ao sair. Losangos na linha do tempo marcam os saves.
- **Loop A-B:** tecla **L** (ou botão **A-B**): 1º clique marca **A**, 2º marca **B** e liga o loop, 3º limpa.
- **Playlist:** `|<` anterior / próximo `>|` conforme a lista de onde você clicou ASSISTIR; **Modo Cinema** (fila) para gravar sequências.

## 11. Modo Ghost, rastro 3D e loop A-B

Na Galeria, escolha o modo e clique em **CORRER CONTRA (GHOST)**. Você continua dirigindo e um carro translúcido, sem colisão e mudo, refaz a run.

| Modo | Comportamento |
|---|---|
| **Sync com Warp + Loop** | Ao ativar, o servidor te coloca na largada com auto-save; o ghost espera você acelerar e **larga junto com você a cada `/lw`**. |
| **Apenas Loop Contínuo** | O ghost roda sem parar, ignorando warps. |
| **Gravar Fila (Modo Cinema)** | Playlist contínua para gravar. |

**Rastro 3D (`RASTRO 3D DO GHOST`):** uma linha 3D contínua mostra a trajetória exata do ghost, no chão e no ar, com degradê da cauda (ciano, transparente) à cabeça (laranja, opaca). É limpo a cada reinício do loop. **ON/OFF**, padrão **ON**, na linha do Ghost da Galeria e em **F7 → Configurações**.

**Trecho A-B:** marque **A** e **B** no player, saia dele e ative o Ghost **do mesmo replay**. O ghost roda em loop **apenas dentro de A–B**; o modo Sync também larga do A. Sem A-B, ele usa a largada automática e vai até o fim. O card inferior mostra `A-B 00:05 → 00:09` e o progresso do trecho.

Para parar: **`L`**, `/stopghost` ou **PARAR GHOST**.

## 12. Editor de corte

No player, o botão de **tesoura** abre o editor sobre a linha do tempo: arraste **[ INÍCIO** e **FIM ]** para aparar as pontas e use **+ TRECHO** para criar trechos a remover (alças arrastáveis; clique direito remove). **APLICAR CORTE** salva uma **cópia `_cut`**; o original permanece intacto.

## 13. Painel Admin: /configwarp

Só Admin (engrenagem **ADM** no F7 ou `/configwarp`). Alterações valem ao vivo para todos e são gravadas em `config_warp.json`:

| Opção | Padrão | Efeito |
|---|---|---|
| Assentamento (ms) | 400 | Tempo congelado no ponto antes de soltar o `/lw` (0–1500) |
| Salvar velocidade | ON | `/lw` restaura velocidades linear/angular |
| Cooldown do `/lw` (s) | 0 | Intervalo entre dois `/lw` (0–10) |
| Permitir copiar | ON | Botão COPIAR SAVE, `/copiarsave`, `/cwarp` |
| Máx. de saves | 20 | Histórico por jogador (1–50) |
| Permitir salvar no ar | ON | `/sw` em queda |
| Reparar no `/lw` | ON | Conserta o veículo ao voltar |
| Editor volta ao ponto | ON | F6 do Map Editor: ON = ao sair da edição você volta ao ponto de antes de editar; OFF = vai para onde a câmera do editor estava |

**SALVAR CONFIGURAÇÕES** grava; **RESTAURAR PADRÕES** volta tudo.

## 14. stunt_system — Gerenciador da Arena

Abra com **`Alt+F2`** ou `/stunts` (fechar: mesma tecla).

- Lista de stunts da **arena ativa** (marcada com `[STUNTAGE]` no mapa) com nome, veículo, valor, dificuldade (cor do nome) e tipo (touch, 3s, challenge). Barra de filtros: **Pesquisar**, **Tipo**, **Status** (Em Teste / Testados), **Dificuldade**, **Progresso** (Pendentes / Completos), **Ordenar por** e **Limpar**.
- **Duplo clique** (ou `Enter`) teleporta ao stunt selecionado — só para a **equipe** (grupos ACL Admin / SuperModerator / Moderator, o direito `resource.stunt_system.manage` ou a permissão `command.kick`). Rodapé: `Exibindo N de M stunts`.
- Botões: **SINCRONIZAR MAPA**, **TESTADO / EM TESTE** (equipe), **MARKERS TESTADOS** (mostra/oculta em roxo), **MARCAR PENDENTE**, **CONFIGURAÇÕES**.
- Cabeçalho: seletor de idioma, **`?` Ajuda** (vídeo), som e selo de versão.

## 15. Configurações & Dificuldades

Painel lateral do Gerenciador:

- **Faixas de dificuldade:** tetos em `$` (crescentes; *Demonic* = acima do teto de *Very Hard*). Só a **equipe** altera; ao salvar, todos os jogadores online são atualizados.
- **Modo do resource (só Admin):** **GAMEMODE COMPLETO** (dinheiro real, saldo na conta, RANKING no F2, spawn nos peds e CV Zone no `/cv`) ou **CRIADOR (PLUGIN)** (só ferramentas de criação).
- **APARÊNCIA** (tema, fonte, fundo — valem também para o stunt_tools).
- **RESETAR MEU PROGRESSO:** apaga só os seus stunts completos na arena atual.

## 16. Observações nos stunts

Clique com o **botão direito** num stunt da lista para **Adicionar / Editar / Remover Observação**. Só a **equipe** edita; o texto é limpo (sem quebras de linha nem códigos `#RRGGBB`) e limitado a **100 caracteres**. A observação fica salva por arena e aparece logo abaixo do stunt selecionado, para todos os jogadores.

## 17. Mapa F2, radar, CV Zones e áudio

- **`F2`** abre/fecha o mapa customizado da arena (`F11` = mapa nativo). Scroll = zoom; arraste = mover. Gavetas **VEÍCULOS**, **STUNTS** (busca; duplo clique teleporta — equipe) e **RANKING** (Top Stunters e Top Recordistas; só no modo Gamemode).
- Ícone azul **CV**: teleporta ao Spawn Point da CV Zone. Seta do jogador no mapa e no radar.
- **CV Zones:** peds de spawn + área verde configurados nas arenas `[STUNTAGE]`. **v1.1.0:** a área verde mínima foi reduzida para **~4 Infernus** (lado de 18,6 m; antes ~6,5), deixando a zona proporcional ao spawn.
- **Áudio inteligente (v1.1.0):** os sons da interface (abrir/fechar janelas, hover, clique, sucesso/alerta) ficam **mudos enquanto o MTA está minimizado ou em segundo plano** e voltam ao restaurar a janela. O botão de som do cabeçalho liga/desliga esses sons (salvo em `somui_pref.xml`).

## 18. Map Tools Hub (mmth) — visão geral e arquitetura

O **Map Tools Hub** é um hub de mapeamento que roda **dentro do Map Editor** e reúne, num único painel DX, o **Maxral Map Script Tool (MMST)** — scripting visual 3D de mecânicas — e ferramentas de mapeamento open-source consagradas.

- **Abrir:** `Alt+F5` (tecla configurável no CONFIG; `F5` sozinho continua sendo o teste do Map Editor), `/mth` ou `/mmst` (`/smt` = alias de compatibilidade).
- **Permissão:** grupos ACL do setting `allowed_groups` (padrão `Admin,Mapper,SMT`).
- **Arquitetura:**
  | Camada | Arquivos | Papel |
  |---|---|---|
  | Servidor | `smt_server.lua`, `smt_export_s.lua`, `updater_s.lua`, `lang_s.lua` | Guarda as mecânicas por mapa em `data/<mapa>.json`, sincroniza com todos, gera o export e cuida do auto-update |
  | Runtime | `smt_runtime_c.lua` | Executa as mecânicas no jogo (o **mesmo arquivo** é a base do script exportado) |
  | Editor | `editor_c.lua`, `preview3d_c.lua`, `ui_c.lua`, `help_c.lua` | Menu principal, Inspetor, Modo Edição com prévia 3D, CONFIG (áudio, export, módulos, tema/fonte/fundo) e Ajuda com vídeo |
  | Módulos | `modules/manifest.lua`, `modules/sandbox.lua`, `modules/loader_*.lua` | Carregam as ferramentas integradas, cada uma num **sandbox** isolado |
- **Sandbox dos módulos:** as ferramentas integradas ficam **originais e sem edição** em `modules/<id>/`. Elas não são `<script>` do `meta.xml`: o sandbox lê os arquivos e roda cada uma num ambiente Lua próprio, rastreando binds, comandos, eventos, timers, elementos e render. Resultado: nenhum global colide com o MMST ou com outro módulo e **OFF no CONFIG desfaz tudo** (zero bind / render ativo). Se o resource standalone da mesma ferramenta estiver rodando (ex.: `mstu`), a versão integrada não liga, para não duplicar.
- **Visual:** os mesmos 5 idiomas e a mesma janela de aparência (tema, fonte, fundo) da suíte, em CONFIG → aba visual.

## 19. MMST — criando mecânicas

1. Abra o Map Editor, carregue o mapa e abra o hub (`Alt+F5` / `/mth`).
2. Escolha o modo **STUNTAGE** (mecânicas de stunt) ou **FULL** (todas) e clique na mecânica em **NOVA MECÂNICA**.
3. **Fluxo visual:** ao criar, o menu fecha sozinho.
   - *Moving / Rotating:* seletor de objeto com o cursor → Inspetor.
   - *Zonas e markers:* é criada uma **âncora** (objeto real do Map Editor, um cone laranja) já selecionada; setas / PgUp / PgDn / rotação / escala movem a zona. No jogo as âncoras ficam invisíveis e sem colisão.
4. **Inspetor compacto** (canto direito): duplo clique num objeto com script ou numa âncora para editar; cada campo tem ajuda contextual.
5. Toda alteração vai para o servidor (`data/<mapa>.json`) e volta para todos na hora.
6. A lista **ELEMENTOS DO MAPA** tem busca, filtros (padrão, recentes, antigos, grupos, tipo) e grupos com contorno laranja em árvore.

| Modo | Mecânicas |
|---|---|
| **STUNTAGE** | Moving Object, Rotating, Teleport, **Air Jump**, Wallride, **Turbo Boost**, Gravity, Air Control Assist |
| **FULL** | + Texto 3D, Partículas (efeitos), Slow Motion, Ambiente (clima/hora/céu/água/nuvens), Câmera, Moving Vehicle (veículo preso a um objeto que anima como o Moving Object) |

`/smtmap <nome>` força o nome do mapa quando a detecção automática não acerta.

## 20. Air Jump & Turbo Boost

As duas *skills* compartilham o mesmo sistema modular:

- **Origem:** **Zona 3D** (caixa com tamanho, rotação e escala; libera tecla, cargas e todas as opções) ou **Marker** (corona azul que dá o impulso na hora em que encosta, sem tecla).
- **Escopo:** **zona** ou **mapa inteiro** (sem âncora).
- **Tecla por elemento:** padrão `Shift esq.` = pulo, `Ctrl esq.` = boost (repetição do teclado é ignorada).
- **Cargas progressivas** (até 10, ou ilimitadas):
  | Escala | Comportamento |
  |---|---|
  | **Uniforme** | Toda carga com 1.0x de força |
  | **Progressiva** | Fator + curva: cada carga fica mais forte (ou mais fraca) que a anterior |
  | **Individual** | Por carga: força em %, condição (chão / ar / ambos — Jump) e direção (Boost) |
- **Modos de recarga:** **pouso** (rodas tocam o chão depois de gastar) · **tempo** (1 carga volta a cada N ms) · **reentrar** (ao entrar de novo na zona / respawn) · **grupo** (quando a condição de combo do outro script do grupo é cumprida). Atraso pós-recarga configurável.
- **Combos entre scripts do mesmo grupo:** **livre** · **usar** (começa bloqueado e libera após gastar N cargas do outro) · **esgotar** (libera quando o outro fica sem cargas) · **carga**; opção de **devolver** (gastar este repõe o outro). Ex.: um Air Jump que só libera depois de 2 boosts.
- **Modo carregável:** segure a tecla para chegar a 100 % da força (tempo de carga configurável).
- **HUD das skills** (cargas, recarga, duração), que pode ir ou não para o export (CONFIG → "HUD das skills no export").

## 21. Módulos integrados e créditos

Cada módulo liga/desliga em **CONFIG → aba Geral → módulos** (salvo no seu PC). **KEY:** clique e aperte a nova tecla ou combinação (Esc cancela, botão direito volta ao padrão).

| Módulo (no hub) | Ferramenta original | Autor | Tecla padrão |
|---|---|---|---|
| **MSTU** — Groups & Mass Move | Multi Selection Tool Ultimate v1.2.1 | Krzysztof | `Ctrl+B` (HUD) |
| **AutoShade** — Shade Grid | Autoshade v0.0.1 | Gr0x | `Shift+G` |
| **Gute AMT** — Ramps & Loops | Arezu's Mapping Toolbox (AMT) | ~pS\|Arezu (imagens: ~pS\|Rextox) | `F7` |
| **MTP** — Track Aligner | Magic Tool+ v1.4.1 | chris1384 (ideia original: Mirage / MMT) | `X` |

- Os créditos aparecem no CONFIG do hub. O código dos módulos é distribuído **em `.lua`, original**, em `modules/<id>/` (com o `_meta_original.xml` de cada ferramenta).
- **Conflito de `F7`:** se o `stunt_tools` roda no servidor, troque a tecla do Gute AMT (o aviso de chat da ferramenta passa a mostrar a tecla nova).
- O MSTU grava seus addons em `:editor_main/` e reinicia o editor ao instalar (por isso o `mmth` pede `general.ModifyOtherObjects` e `function.restartResource`).

## 22. Exportar: mmst_script.lua

Botão **EXPORTAR** no menu principal:

1. O servidor monta **um único script Lua limpo**, a partir do `smt_runtime_c.lua`, mantendo **só o código das mecânicas que o mapa usa** (blocos `--#if` / `--#end`), sem comentários e com os dados embutidos numa tabela Lua (sem JSON). O resultado é validado com `loadstring` antes de ser gravado.
2. Grava `mmst_script.lua` **dentro do resource do mapa** e adiciona `<script src="mmst_script.lua" type="client" />` no `meta.xml` dele (arquivos de exports antigos são removidos).
3. Também deixa uma cópia de segurança em `mmth/export_<mapa>/` (script, dados, linhas do meta e README).
4. Sem `general.ModifyOtherObjects`, mapa em `.zip` ou mapa ainda não salvo: o export fica só em `export_<mapa>/` e o hub avisa o que copiar.

O mapa exportado **não depende do `mmth`** no servidor final. Em CONFIG dá para exportar sem o código de HUD das skills.

## 23. Comandos — referência

**stunt_system:** `/stunts` (abre/fecha o Gerenciador), `/blips`, `/blipsize [1-25]`, `/mvs` ou `/markvehiclestunts`, `/mark`, `/resetstunts` (recria markers e blips — **não** apaga progresso), `/resetstunt [nome]` (com `all` no fim, **só Admin**, zera para todos), `/resetallstunts`, `/stuntarena` (equipe: `/stuntarena [nome]` / `/stuntarena off`), `/stuntdiag [nome]` (equipe), `/cvdiag`, **`/atualizarstunt`** (Admin).

**stunt_tools:** `/sw` `/save` · `/lw` `/warp` · `/dw` `/delwarp` · `/privado` · `/copiarsave` `/cwarp` · `/watch` · `/cv` `/v` · `/del` · `/gm` `/ghostmode` · `/timeset` · `/w` · `/stanthud` `/stunthud` · `/replays` · `/stopghost` · `/gravarstunt` · `/replaysync [arquivo.csv]` (equipe) · `/configwarp` (Admin) · `/objdebug` · `/fixdim` (equipe) · **`/atualizartools`** (Admin).

**mmth:** `/mth` · `/mmst` · `/smt` (alias) — abre/fecha o hub (`Alt+F5`) · `/smtmap <nome>` — força o nome do mapa · **`/atualizarmmth [force]`** (grupos de `update_groups` ou console; `force` reinstala a mesma versão).

## 24. Auto-Update

| Resource | Comando | Manifesto | Canal |
|---|---|---|---|
| `stunt_system` | `/atualizarstunt` | `version.json` (raiz do repositório), chave `stunt_system` | `updates/stunt_system/` |
| `stunt_tools` | `/atualizartools` | `version.json` (raiz), chave `stunt_tools` | `updates/stunt_tools/` |
| `mmth` | `/atualizarmmth [force]` | `updates/mmth/version.json` (setting `update_url`) | `updates/mmth/` |

- Verificação 5 s após iniciar e a cada 6 h (`fetchRemote`). Versão nova: aviso no console, no chat dos Admins (changelog no idioma do admin: EN, PT, ES, RU ou SA) e selo laranja nos menus.
- **stunt_system / stunt_tools:** baixam os `.luac` / `.xml` do manifesto (nada é gravado se algum download falhar), fazem **backup em `_backup_update/<timestamp>_v<antiga>/`**, substituem e reiniciam; se a gravação falhar, o backup é restaurado.
- **mmth:** baixa o pacote inteiro do canal (scripts, módulos e assets), faz **backup em `backup_<data_hora>/`**, grava preservando `data/`, `export_*/` e `backup_*/` e reinicia o resource.
- Erros de rede/ACL são silenciosos (uma linha no console).

## 25. Arquivos de dados e backups

| Resource | Dados do servidor (nunca sobrescritos) | Backups de update |
|---|---|---|
| `stunt_system` | `stunts.db` | `_backup_update/<timestamp>_v<versão>/` |
| `stunt_tools` | `saves_stunt.db`, `replays.db`, `config_warp.json`, `replays_publicos/`, `replays/`, `saves/` | `_backup_update/<timestamp>_v<versão>/` |
| `mmth` | `data/<mapa>.json`, `data/editor_session.json`, `export_<mapa>/` | `backup_<data_hora>/` |

Preferências do jogador ficam no **cliente** (`binds.xml`, `hub_lang.xml` / `stunt_lang.xml`, `tema_pref.xml`, `fonte_pref.xml`, `stunt_visual.xml`, `somui_pref.xml`, `smt_prefs.xml`). Para voltar um update, copie os arquivos do backup de volta e dê `/restart <resource>`.

## 26. Solução de problemas

| Sintoma | Causa provável / solução |
|---|---|
| Console: *Auto-update disabled* | Falta `function.fetchRemote` na ACL dos resources. |
| v1.0.0 não avisa da v1.1.0 | O updater da v1.0.0 usava uma URL errada; instale a v1.1.0 pelo zip uma vez. |
| `/atualizar…` não consegue consultar o GitHub | Sem internet ou GitHub fora; confira `manifesto` em `updater_s.lua` (stunt) ou `update_url` (mmth). |
| `H` não abre a freecam | Outro resource usa `H`; desative-o ou troque a tecla. |
| `F7` abre o AMT junto com o Hub | Troque a tecla do módulo Gute AMT no CONFIG do MMST. |
| Ajuda mostra "Erro 153" / tela preta | Use `HELP_VIDEO_EMBED = false` em `ajuda_video_c.lua` ou clique em **AUTORIZAR PLAYER**. |
| EXPORTAR só gerou `export_<mapa>/` | Falta `general.ModifyOtherObjects` para o `mmth`, ou o mapa está em `.zip` / não foi salvo. |
| Módulo integrado não liga | O resource standalone da mesma ferramenta está rodando (ex.: `mstu`); pare-o ou use o standalone. |
| Hub do MMST não abre | A conta não está em `allowed_groups` (padrão `Admin,Mapper,SMT`). |
| Ghost não usa o A-B | O A-B precisa ser marcado no player **do mesmo replay** e o player fechado antes de ativar o Ghost. |
| Selo "Nova versão" não aparece | Só Admins (ACL) recebem o aviso; confira o grupo e a checagem de 6 h. |
