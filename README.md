# MTA Stunt Suite — Stunt System · Stunt Tools · Map Tools Hub

**EN** · [Português](#português)

Three companion MTA:SA resources for stunt servers, stunt creators and mappers:

| Resource | Version | What it is |
|---|---|---|
| **`stunt_system`** | **v1.1.0** | Stunt arena engine: markers, completion/records/ranking, custom F2 map, Arena Manager (`Alt+F2` / `/stunts`), difficulty settings, stunt notes, CV zones. |
| **`stunt_tools`** | **v1.1.0** | **Warp & TAS Manager**: saves/warps (`/sw` `/lw` `/dw`), F7 Hub, Replay / TAS recorder, Replay Gallery, Ghost mode with 3D trail and A-B loop, cut editor, freecam, speedometer HUD. |
| **`mmth`** | **v1.0.0** *(new)* | **Map Tools Hub** + **Maxral Map Script Tool (MMST)**: visual 3D scripting of map mechanics inside the Map Editor, with integrated open-source mapping tools (MSTU, AutoShade, Gute AMT, MTP) and a clean single-file export (`mmst_script.lua`). |

Each resource works alone. When `stunt_system` and `stunt_tools` run together they share language, theme and font.

## Video demos & community

| Video | Chapters |
|---|---|
| [**Stunt System demo**](https://youtu.be/nrRESE0iQtA) | 00:00 Arena & Stunt Manager · 01:30 Creating & Editing Stunts · 01:50 Sync and Teleports |
| [**Stunt Tools demo**](https://youtu.be/5zMq1DwfPe4) | 00:00 Test with Ghost · 02:16 Configs, Binds, Save & Warp · 03:11 TAS Replays · 05:27 Multiplayer Utilities |
| [**Map Tools HUB demo**](https://youtu.be/vi0pyzqY-LI) | 00:00 Overview · 02:03 Modules |

**YouTube:** [@Maxral](https://www.youtube.com/@Maxral) · **Discord:** [discord.gg/psKHhSXbZq](https://discord.gg/psKHhSXbZq) · **GitHub:** [Maxral/mta-stunt-suite](https://github.com/Maxral/mta-stunt-suite)

The same videos play inside the game, in each resource's `?` help window.

## What's new

### `stunt_system` v1.1.0

- **5 languages:** `EN`, `PT`, `ES`, `RU`, `SA` (Arabic, with the Tajawal font). Selector in the menu header; the choice is saved and shared with `stunt_tools`.
- **New default theme `Carbon Orange`** + **APPEARANCE** window: 5 themes with live preview (*Carbon Orange*, *Classic Dark*, *Modern*, *Minimalist*, *Classic*), menu font (Bahnschrift, Studio Sans, Play, Russo One, Rajdhani, Unicode) and menu background (Solid, Gradient, Carbon, Grid, Custom image/URL + 0–90 % dimming).
- **Help window** (`?` button) with an **embedded video player** (`createBrowser`), clickable chapters and a command guide.
- **Smart audio:** interface sounds are muted while MTA is minimized or in the background.
- **Green area (CV Zone)** resized to about **4 Infernus** (minimum side 18.6 m).

### `stunt_tools` v1.1.0

- New title: **Warp & TAS Manager**.
- **5 languages** (`EN`, `PT`, `ES`, `RU`, `SA`), **Carbon Orange** theme + backgrounds and fonts (same APPEARANCE window).
- **Help window** with video + **command guide** (`>_` tab).
- **`/watch` fixed:** leaving spectator mode no longer drops you through the ground.
- **NoBlur + default HUD hidden** in test modes (**Play** / **Race**).

### `mmth` v1.0.0 — Map Tools Hub + MMST (first release)

- **Mapping hub + visual 3D scripting:** open with `Alt+F5`, `/mth` or `/mmst` inside the Map Editor. Create mechanics visually (moving/rotating objects, teleport, **Air Jump**, wallride, **Turbo Boost**, gravity, air control, 3D text, particles, slow motion, weather/sky/water, camera, moving vehicle), place them with real 3D anchors and tune them in a compact Inspector with live preview.
- **Modular Air Jump & Turbo Boost:** zone or whole-map scope, configurable key, **progressive charges** (uniform, progressive curve or per-charge force/condition/direction, up to 10 charges), recharge modes (landing, time, re-entering, group) and **combos** between scripts of the same group.
- **Integrated open-source modules**, each running in its own sandbox and toggled ON/OFF in CONFIG (credits kept):
  | Module | Tool | Author |
  |---|---|---|
  | **MSTU** — Groups & Mass Move | Multi Selection Tool Ultimate v1.2.1 | Krzysztof |
  | **AutoShade** — Shade Grid | Autoshade v0.0.1 | Gr0x |
  | **Gute AMT** — Ramps & Loops | Arezu's Mapping Toolbox | ~pS\|Arezu (images: ~pS\|Rextox) |
  | **MTP** — Track Aligner | Magic Tool+ v1.4.1 | chris1384 (original idea: Mirage / MMT) |
- **Clean export:** **EXPORT** writes a single `mmst_script.lua` into the map resource (and its `<script>` line in the map's `meta.xml`) containing only the code of the mechanics the map uses — no dependency on `mmth` on the live server.
- **Auto-update:** `/atualizarmmth` (with backup, `data/*.json` preserved).

## Installation

1. Download the zips from **[Releases](https://github.com/Maxral/mta-stunt-suite/releases)** (`stunt_system-v1.1.0.zip`, `stunt_tools-v1.1.0.zip`, `mmth-v1.0.0.zip`) and extract the folders into `server/mods/deathmatch/resources/`.
2. Edit `server/mods/deathmatch/acl.xml` (see below), then restart the server (or `aclreload`).
3. In the console: `refresh`, then `start stunt_system`, `start stunt_tools` and `start mmth`.
4. Add them to `mtaserver.conf` (`<resource src="stunt_system" startup="1" protected="0" />`) to start automatically.

> **Updating from v1.0.0:** the v1.0.0 updater looked for the manifest at a wrong URL, so it never detects v1.1.0. **Install v1.1.0 manually from the zip once** (keep your `*.db`, `config_warp.json` and `replays_publicos/`); from v1.1.0 on, `/atualizarstunt` and `/atualizartools` work normally.

> **Disable other scripts that bind `H` to Freecam / CamHack.** `stunt_tools` ships its own freecam + teleport on `H` (plus `R` repair, `N` nitro, `J` engine). Keys can be changed in **F7 → Settings**.

> **`F7` with `mmth`:** the integrated **Gute AMT** module also uses `F7` by default. If `stunt_tools` runs on the same server, change the module key in **MMST → CONFIG → modules (KEY)**.

## Required `acl.xml` setup

Admin features (update commands, `/configwarp`, difficulty editing, mode switch) require the account to be in the ACL group **Admin**:

```xml
<group name="Admin">
    <acl name="Admin"></acl>
    <object name="user.YourAccountName"></object>
</group>
```

Resource rights: `fetchRemote` for the update check, `restartResource` to restart after updating, and — for `mmth` — `general.ModifyOtherObjects` so EXPORT can write `mmst_script.lua` into the map resource (MSTU also installs its editor add-ons with it):

```xml
<group name="StuntResources">
    <acl name="StuntResources"></acl>
    <object name="resource.stunt_system"></object>
    <object name="resource.stunt_tools"></object>
    <object name="resource.mmth"></object>
</group>

<acl name="StuntResources">
    <right name="function.fetchRemote" access="true"></right>
    <right name="function.restartResource" access="true"></right>
    <right name="general.ModifyOtherObjects" access="true"></right>
</acl>
```

Without these rights the resources keep working; the updater stays disabled and MMST falls back to exporting into `mmth/export_<map>/`.

**Who can use the Map Tools Hub:** setting `allowed_groups` of `mmth` (default `Admin,Mapper,SMT`); who sees the update notice and can run `/atualizarmmth`: `update_groups` (default `Admin`). Both can be changed in `meta.xml` or in the admin panel.

## Auto-Update

| Resource | Command (Admin) | Manifest |
|---|---|---|
| `stunt_system` | `/atualizarstunt` | `version.json` (repository root), key `stunt_system` |
| `stunt_tools` | `/atualizartools` | `version.json` (repository root), key `stunt_tools` |
| `mmth` | `/atualizarmmth [force]` | `updates/mmth/version.json` (setting `update_url`) |

- Check 5 s after start and every 6 h. New version → server console, chat message to Admins (changelog in the admin's language) and an orange badge in the menus.
- Every file is downloaded first (nothing is written if a download fails), the current files are **backed up** (`_backup_update/<timestamp>_v<old>/` for the stunt resources, `backup_<date_time>/` for `mmth`), then the files are replaced and the resource restarts.
- **Never touched:** `*.db`, `config_warp.json`, `replays/`, `replays_publicos/`, `saves/` (stunt resources) and `data/*.json`, `export_*/`, `backup_*/` (`mmth`).
- The stunt updaters only update `.luac` / `.xml` files. `mmth` updates the whole package (scripts, modules and assets).

## Documentation

- [Complete Manual (EN)](docs/MANUAL_COMPLETO_EN.md)
- [Manual Completo (PT)](docs/MANUAL_COMPLETO_PT.md)

## Repository layout

```
version.json              manifest read by the stunt updaters (+ mmth entry)
README.md
docs/                     complete manuals (PT / EN)
updates/
    stunt_system/         .luac + meta.xml + lang/*.xml   (/atualizarstunt channel)
    stunt_tools/          .luac + meta.xml + lang/*.xml   (/atualizartools channel)
    mmth/                 full package + version.json     (/atualizarmmth channel)
dist/                     stunt_system-v1.1.0.zip · stunt_tools-v1.1.0.zip · mmth-v1.0.0.zip
tools/build_release.ps1   build script (compiles with luac.multitheftauto.com, obfuscate=3)
```

---

## Português

Três resources complementares para MTA:SA, voltados a servidores de stunt, criadores de stunts e mappers:

| Resource | Versão | O que é |
|---|---|---|
| **`stunt_system`** | **v1.1.0** | Motor das arenas de stunt: markers, conclusão/recordes/ranking, mapa F2 customizado, Gerenciador da Arena (`Alt+F2` / `/stunts`), dificuldades, observações nos stunts, CV Zones. |
| **`stunt_tools`** | **v1.1.0** | **Warp & TAS Manager**: saves/warps (`/sw` `/lw` `/dw`), Hub F7, gravador de Replay / TAS, Galeria de Replays, Modo Ghost com rastro 3D e loop A-B, editor de corte, freecam, HUD velocímetro. |
| **`mmth`** | **v1.0.0** *(novo)* | **Map Tools Hub** + **Maxral Map Script Tool (MMST)**: scripting visual 3D de mecânicas de mapa dentro do Map Editor, com ferramentas de mapeamento open-source integradas (MSTU, AutoShade, Gute AMT, MTP) e export limpo em arquivo único (`mmst_script.lua`). |

Cada resource funciona sozinho. Quando `stunt_system` e `stunt_tools` rodam juntos, compartilham idioma, tema e fonte.

### Vídeos de demonstração e comunidade

| Vídeo | Capítulos |
|---|---|
| [**Stunt System demo**](https://youtu.be/nrRESE0iQtA) | 00:00 Arena & Gerenciador de Stunts · 01:30 Criando & Editando Stunts · 01:50 Sync & Teleportes |
| [**Stunt Tools demo**](https://youtu.be/5zMq1DwfPe4) | 00:00 Teste com Ghost · 02:16 Configs, Binds, Save & Warp · 03:11 Replays TAS · 05:27 Utilitários Multiplayer |
| [**Map Tools HUB demo**](https://youtu.be/vi0pyzqY-LI) | 00:00 Visão Geral · 02:03 Módulos |

**YouTube:** [@Maxral](https://www.youtube.com/@Maxral) · **Discord:** [discord.gg/psKHhSXbZq](https://discord.gg/psKHhSXbZq) · **GitHub:** [Maxral/mta-stunt-suite](https://github.com/Maxral/mta-stunt-suite)

Os mesmos vídeos tocam dentro do jogo, na janela de ajuda `?` de cada resource.

### Novidades

#### `stunt_system` v1.1.0

- **5 idiomas:** `EN`, `PT`, `ES`, `RU`, `SA` (árabe, com a fonte Tajawal). Seletor no cabeçalho do menu; a escolha fica salva e vale também para o `stunt_tools`.
- **Novo tema padrão `Carbon Orange`** + janela **APARÊNCIA**: 5 temas com prévia ao vivo (*Carbon Orange*, *Classic Dark*, *Moderno*, *Minimalista*, *Clássico*), fonte do menu (Bahnschrift, Studio Sans, Play, Russo One, Rajdhani, Unicode) e fundo do menu (Sólido, Gradiente, Carbon, Grade, Personalizado por imagem/URL + escurecer 0–90 %).
- **Janela de Ajuda** (botão `?`) com **player de vídeo embutido** (`createBrowser`), capítulos clicáveis e guia de comandos.
- **Áudio inteligente:** os sons da interface ficam mudos enquanto o MTA está minimizado ou em segundo plano.
- **Área verde (CV Zone)** ajustada para cerca de **4 Infernus** (lado mínimo de 18,6 m).

#### `stunt_tools` v1.1.0

- Novo título: **Warp & TAS Manager**.
- **5 idiomas** (`EN`, `PT`, `ES`, `RU`, `SA`), tema **Carbon Orange** + fundos e fontes (mesma janela APARÊNCIA).
- **Janela de Ajuda** com vídeo + **guia de comandos** (aba `>_`).
- **`/watch` corrigido:** sair do modo espectador não faz mais você atravessar o chão.
- **NoBlur + HUD padrão oculta** nos modos de teste (**Play** / **Race**).

#### `mmth` v1.0.0 — Map Tools Hub + MMST (primeira versão)

- **Hub de mapeamento + scripting visual 3D:** abra com `Alt+F5`, `/mth` ou `/mmst` dentro do Map Editor. Crie mecânicas visualmente (objetos que se movem/giram, teleporte, **Air Jump**, wallride, **Turbo Boost**, gravidade, controle aéreo, texto 3D, partículas, câmera lenta, clima/céu/água, câmera, veículo em movimento), posicione com âncoras 3D reais e ajuste num Inspetor compacto com prévia ao vivo.
- **Air Jump & Turbo Boost modulares:** escopo por zona ou mapa inteiro, tecla configurável, **cargas progressivas** (uniforme, curva progressiva ou força/condição/direção por carga, até 10 cargas), modos de recarga (pouso, tempo, reentrar, grupo) e **combos** entre scripts do mesmo grupo.
- **Módulos open-source integrados**, cada um no seu sandbox e ligado/desligado no CONFIG (créditos preservados): **MSTU** (Krzysztof), **AutoShade** (Gr0x), **Gute AMT** (~pS|Arezu, imagens ~pS|Rextox) e **MTP** (chris1384, ideia original Mirage / MMT).
- **Export limpo:** **EXPORTAR** grava um único `mmst_script.lua` no resource do mapa (e a linha `<script>` no `meta.xml` dele) com apenas o código das mecânicas que o mapa usa — o servidor final não precisa do `mmth`.
- **Auto-update:** `/atualizarmmth` (com backup, preservando `data/*.json`).

### Instalação

1. Baixe os zips em **[Releases](https://github.com/Maxral/mta-stunt-suite/releases)** (`stunt_system-v1.1.0.zip`, `stunt_tools-v1.1.0.zip`, `mmth-v1.0.0.zip`) e extraia as pastas em `server/mods/deathmatch/resources/`.
2. Edite o `server/mods/deathmatch/acl.xml` (blocos da seção em inglês acima) e reinicie o servidor (ou `aclreload`).
3. No console: `refresh`, depois `start stunt_system`, `start stunt_tools` e `start mmth`.
4. Adicione-os ao `mtaserver.conf` para iniciarem sozinhos.

> **Atualizando da v1.0.0:** o updater da v1.0.0 procurava o manifesto numa URL errada e por isso nunca detecta a v1.1.0. **Instale a v1.1.0 manualmente pelo zip uma vez** (mantenha seus `*.db`, `config_warp.json` e `replays_publicos/`); da v1.1.0 em diante, `/atualizarstunt` e `/atualizartools` funcionam normalmente.

> **Desative outros scripts de Freecam / CamHack que usem a tecla `H`.** O `stunt_tools` já traz freecam + teleporte na `H` (e `R` reparar, `N` nitro, `J` motor). As teclas mudam em **F7 → Configurações**.

> **`F7` com o `mmth`:** o módulo integrado **Gute AMT** também usa `F7` por padrão. Se o `stunt_tools` roda no mesmo servidor, troque a tecla do módulo em **MMST → CONFIG → módulos (KEY)**.

### ACL

- Conta de Admin no grupo ACL **Admin**.
- Resources com `function.fetchRemote` (checagem de versão), `function.restartResource` (reiniciar após atualizar) e, no `mmth`, `general.ModifyOtherObjects` (EXPORTAR grava o `mmst_script.lua` no resource do mapa). Use o bloco `StuntResources` da seção em inglês.
- Sem essas permissões tudo continua funcionando: o updater fica desativado e o MMST exporta para `mmth/export_<mapa>/`.
- Quem usa o Map Tools Hub: setting `allowed_groups` do `mmth` (padrão `Admin,Mapper,SMT`); quem vê o aviso de update e usa `/atualizarmmth`: `update_groups` (padrão `Admin`).

### Auto-Update

| Resource | Comando (Admin) | Manifesto |
|---|---|---|
| `stunt_system` | `/atualizarstunt` | `version.json` (raiz do repositório), chave `stunt_system` |
| `stunt_tools` | `/atualizartools` | `version.json` (raiz do repositório), chave `stunt_tools` |
| `mmth` | `/atualizarmmth [force]` | `updates/mmth/version.json` (setting `update_url`) |

- Checagem 5 s após iniciar e a cada 6 h. Versão nova → console, chat dos Admins (changelog no idioma do admin) e selo laranja nos menus.
- Tudo é baixado antes (nada é gravado se um download falhar), os arquivos atuais vão para **backup** (`_backup_update/<timestamp>_v<antiga>/` nos stunt, `backup_<data_hora>/` no `mmth`), depois são substituídos e o resource reinicia.
- **Nunca alterados:** `*.db`, `config_warp.json`, `replays/`, `replays_publicos/`, `saves/` (stunt) e `data/*.json`, `export_*/`, `backup_*/` (`mmth`).

### Documentação

- [Manual Completo (PT)](docs/MANUAL_COMPLETO_PT.md)
- [Complete Manual (EN)](docs/MANUAL_COMPLETO_EN.md)
