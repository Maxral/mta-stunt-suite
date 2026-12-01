# Complete Manual — Stunt System · Stunt Tools (v1.1.0) · Map Tools Hub (v1.0.0)

[Versão em português](MANUAL_COMPLETO_PT.md) · [README](../README.md)

## Contents

1. [Overview](#1-overview)
2. [Installation and ACL](#2-installation-and-acl)
3. [Languages, themes, fonts and backgrounds](#3-languages-themes-fonts-and-backgrounds)
4. [Help window (video + command guide)](#4-help-window-video--command-guide)
5. [stunt_tools — Warp & TAS Manager (F7 Hub)](#5-stunt_tools--warp--tas-manager-f7-hub)
6. [Saves and Warps](#6-saves-and-warps)
7. [Shortcuts and training tools](#7-shortcuts-and-training-tools)
8. [Spectator mode](#8-spectator-mode)
9. [Segmented Replay / TAS](#9-segmented-replay--tas)
10. [Replay Gallery and Player](#10-replay-gallery-and-player)
11. [Ghost mode, 3D trail and A-B loop](#11-ghost-mode-3d-trail-and-a-b-loop)
12. [Cut editor](#12-cut-editor)
13. [Admin panel: /configwarp](#13-admin-panel-configwarp)
14. [stunt_system — Arena Manager](#14-stunt_system--arena-manager)
15. [Settings & Difficulties](#15-settings--difficulties)
16. [Stunt notes](#16-stunt-notes)
17. [F2 map, radar, CV Zones and audio](#17-f2-map-radar-cv-zones-and-audio)
18. [Map Tools Hub (mmth) — overview and architecture](#18-map-tools-hub-mmth--overview-and-architecture)
19. [MMST — creating mechanics](#19-mmst--creating-mechanics)
20. [Air Jump & Turbo Boost](#20-air-jump--turbo-boost)
21. [Integrated modules and credits](#21-integrated-modules-and-credits)
22. [Export: mmst_script.lua](#22-export-mmst_scriptlua)
23. [Commands — reference](#23-commands--reference)
24. [Auto-Update](#24-auto-update)
25. [Data files and backups](#25-data-files-and-backups)
26. [Troubleshooting](#26-troubleshooting)

---

## 1. Overview

- **`stunt_system`** (v1.1.0) handles the *arena*: loads the map's stunts, records completions, records and ranking, draws the F2 map and provides the Arena Manager.
- **`stunt_tools`** (v1.1.0) — **Warp & TAS Manager** — handles *training and creation*: saves/warps, replay recording and playback, Ghost mode, freecam and utilities.
- **`mmth`** (v1.0.0) — **Map Tools Hub** + **Maxral Map Script Tool (MMST)** — handles *mapping*: visual 3D scripting of mechanics inside the Map Editor, integrated mapping tools and export of the map's final script.

Each resource works alone. When `stunt_system` and `stunt_tools` run together, **language, theme and font are synchronized** both ways.

### What's new in v1.1.0

| Resource | Change |
|---|---|
| both | 5 languages (`EN`, `PT`, `ES`, `RU`, `SA`) · default theme **Carbon Orange** · **APPEARANCE** window (theme, font, background) · **Help** window with embedded video |
| `stunt_system` | Smart audio (muted while MTA is minimized) · CV Zone resized to ~4 Infernus |
| `stunt_tools` | **Warp & TAS Manager** title · command guide (`>_`) in Help · `/watch` no longer drops you through the ground · NoBlur + default HUD hidden in Play / Race tests |

## 2. Installation and ACL

See the [README](../README.md#installation). Summary:

- Folders in `resources/`, `refresh`, `start stunt_system`, `start stunt_tools`, `start mmth`.
- Admin account in the ACL group **Admin**.
- Resources with `function.fetchRemote` and `function.restartResource` (auto-update); `mmth` also with `general.ModifyOtherObjects` (EXPORT into the map resource).
- **Disable other Freecam/CamHack scripts that use `H`.**
- **Coming from v1.0.0:** install v1.1.0 from the zip once (the v1.0.0 updater queried a wrong URL and does not detect the new version). Keep `*.db`, `config_warp.json` and `replays_publicos/`.

## 3. Languages, themes, fonts and backgrounds

- **Languages:** selector at the left of the menu header with **EN, PT, ES, RU and SA** (Arabic; uses the Tajawal font automatically). The default on first join is **English**; the choice is saved and applies to both resources. New languages: copy `lang/en.xml` to `lang/xx.xml` (no `meta.xml` change needed).
- **APPEARANCE window** (F7 → Settings → APPEARANCE, or Settings & Difficulties → APPEARANCE). Everything applies **instantly**, with live preview, and is saved only on your PC:

  | Option | Values |
  |---|---|
  | **Theme** | **Carbon Orange** (default) · Classic Dark (previous default) · Modern · Minimalist · Classic |
  | **Menu font** | Bahnschrift · Studio Sans · Play · Russo One · Rajdhani · Unicode (system) |
  | **Menu background** | Solid · Gradient · **Carbon** (default) · Grid · Custom (image URL or `custom_bg.png` in the resource) + **Dim 0–90 %** slider |

  Play, Russo One, Rajdhani and Tajawal are only downloaded when chosen. For a server-wide background, put `custom_bg.png` in the resource folder and uncomment the `<file src="custom_bg.png" />` line in `meta.xml`.
- **Version badge:** the menus' footer shows `v1.1.0` in discreet grey, read from `meta.xml`. For Admins, when a newer version exists on GitHub, it becomes `v1.1.0 • New version available` in orange.

## 4. Help window (video + command guide)

**`?`** button in the header of the Arena Manager (`stunt_system`), of F7 and of the F4 Gallery (`stunt_tools`).

- **Right:** embedded YouTube player (`createBrowser`, drawn in DX). If MTA blocks the domain, an **AUTHORIZE PLAYER** button appears.
- **Left:** clickable chapters (jump the video), **Copy video link**, player sound and social links (YouTube / Discord / GitHub — the button copies the link).
- **`>_` COMMANDS** (`stunt_tools`): button of the video window that opens the **HELP · COMMANDS** guide, with the resource's commands and keys in the chosen language.
- The browser only exists while the window is open: closing it destroys the player immediately (frees memory and cuts the audio).
- **For server owners:** video, chapters and links are at the top of `ajuda_video_c.lua` (`HELP_VIDEO_URL`, `HELP_VIDEO_EMBED`, `HELP_CAPITULOS`, `HELP_LINKS`). If the embed shows "Error 153", use `HELP_VIDEO_EMBED = false`.

## 5. stunt_tools — Warp & TAS Manager (F7 Hub)

Open with **F7** (closes every hub window if one is already open). The header now shows **STUNT TOOLS · WARP & TAS** (the Warp & TAS Manager).

- **Player list** with ID, name, vehicle and **Status** (AFK, in replay, etc.).
- Buttons: **TELEPORT** (warp to the selected player's save), **COPY SAVE**, **WATCH**, **HELP**, **CONFIGURE KEYS** (Settings), **REPLAYS** (Gallery), **MY WARP: PRIVATE**, **/CV COMMAND**.
- **ADM gear** (Admin only): opens the `/configwarp` panel.
- Footer: description of the hovered button, version and credits.

### Settings (CONFIGURE KEYS)

Default keys (all rebindable; `Backspace` clears a key; APPLY AND SAVE stores them):

| Action | Key | Action | Key |
|---|---|---|---|
| Save (`/sw`) | `1` | Record Replay | `F10` |
| Load (`/lw`) | `2` | Stop Ghost | `L` |
| Delete (`/dw`) | `3` | Open Gallery | `F4` |
| Private | `4` | Freecam + Teleport | `H` |
| Bike Auto-Tap | `Left Shift` | Repair / Flip | `R` |
| Invisible Objects | `I` | Install / Refill Nitro | `N` |
| Hide Players | `O` | Engine On / Off | `J` |
| Transparent Players | `K` | | |

Instant options (saved automatically): **Auto-Tap mode** (hold/toggle), **Speedometer HUD**, **Camera reset on /lw**, **GHOST 3D TRAIL** (ON/OFF, default ON), **APPEARANCE** (theme, font, background), **RESTORE DEFAULTS**.

## 6. Saves and Warps

| Command | Key | Function |
|---|---|---|
| `/save` or `/sw` | `1` | Saves position, rotation, velocity and vehicle |
| `/warp` or `/lw` | `2` | Returns to the last save |
| `/delwarp` or `/dw` | `3` | Deletes the last save |
| `/sw 1` … `/sw 5` / `/lw 1` … `/lw 5` | — | **Fixed training slots** (requires login; stored in the account) |
| `/privado` | `4` | Toggles MY WARP private (others cannot copy/teleport) |
| `/copiarsave` / `/cwarp` | — | Copies the save of the player you are watching (or `[id/name]`) |

In **Play mode** (dimension 0) `/sw` only saves with the vehicle stopped (up to 5 km/h) and on the ground; staff (Admin / SuperModerator / Moderator) save freely. History keeps up to 20 saves per player (configurable).

## 7. Shortcuts and training tools

- `/cv [name or ID]`, `/v` — vehicle spawn (respects the CV Zone in Gamemode mode); `/del` — removes your vehicle; `/gm` or `/ghostmode` — toggles **collision with other players and vehicles** (default: on = no collision).
- `/timeset [time]` (e.g. `17:30`) and `/w [id]` — time and weather **only in your game**; the clock is frozen at 12:00 by default.
- `/stanthud` or `/stunthud` — speedometer HUD (KM/H, MPH, gear/RPM, nitro). Off by default.
- **`I`** Invisible Objects · **`O`** Hide Players · **`K`** Transparent Players (`O` and `K` replace each other).
- **`H`** Freecam + Teleport · **`R`** repair/flip · **`N`** nitro · **`J`** engine.
- **Test modes (Play / Race):** while testing a map (Map Editor test or race gamemode), `stunt_tools` applies **NoBlur** (`setBlurLevel(0)`) and **hides GTA's default HUD**, keeping the screen clean; on exit everything returns to the hub defaults.
- `/objdebug` — diagnoses how the map hides objects (alpha, scale, dimension); `/fixdim [id or name]` — **staff only**: ends the player's watch/replay and moves them and their vehicle to dimension 200 (editor) or 0 (Play).

## 8. Spectator mode

`/watch [id or name]` or the **WATCH** button in F7. The camera follows the player; you are parked (frozen, invisible, no collision). `Backspace` or `/watch` exits and returns you to the same spot and vehicle. Respects MY WARP PRIVATE. In Play mode you must be stopped and on the ground to start.

**v1.1.0:** leaving `/watch` was fixed — you no longer fall through the ground when returning to your spot.

## 9. Segmented Replay / TAS

- **`F10`** starts recording your inputs. Each **save (`/sw`)** becomes a checkpoint and each **warp (`/lw`)** discards the failed attempt and rewinds the recording to the save, so **only the clean run remains**.
- `F10` again finishes: name it and choose **SAVE LOCAL (.CSV)**, **SAVE AND PUBLISH TO GALLERY** or **DISCARD**.
- You can **continue recording** a replay (CONTINUE FROM HERE / CONTINUE RECORDING), **clone to draft** and **merge replays**.
- `/gravarstunt <id>` or `/gravarstunt l<index>` — opens a replay (published by id, or from the local list by index) in the player in recording/queue mode (Cinema Mode).

## 10. Replay Gallery and Player

Open with **F4**, `/replays` or the REPLAYS button in F7.

- Tabs: **All**, **My Replays (local)**, **Public Gallery**, **Drafts**, **Published**; creator filter and sorting (newest, oldest, longest/shortest, name); search by name/creator/vehicle.
- Actions: **WATCH** (double-click), **CONTINUE**, **CLONE**, **MERGE**, **PUBLISH**, **RENAME**, **EXPORT .CSV**, **DELETE** (with confirmation), copy folder.
- **Player:** `Space` play/pause · `←/→` −3 s/+3 s · click the bar to seek · speeds 0.1x–4x · **LOOP** · `K` **FOLLOW/FLYCAM** camera · `H` hides the interface · `Esc`/`Backspace` exits.
  - **FOLLOW:** GTA camera following the car (`V` changes distance).
  - **FLYCAM:** `WASD` move, `Q/E` down/up, `Shift` fast, `Ctrl` slow, scroll changes speed.
  - Applies the recording's time and weather and restores yours on exit. Diamonds on the timeline mark the saves.
- **A-B loop:** key **L** (or the **A-B** button): 1st click sets **A**, 2nd sets **B** and enables the loop, 3rd clears.
- **Playlist:** `|<` previous / next `>|` following the list you clicked WATCH from; **Cinema Mode** (queue) to record sequences.

## 11. Ghost mode, 3D trail and A-B loop

In the Gallery, pick a mode and click **RACE AGAINST (GHOST)**. You keep driving while a translucent, non-colliding, silent car replays the run.

| Mode | Behavior |
|---|---|
| **Sync with Warp + Loop** | On start the server puts you at the start with an auto-save; the ghost waits for you to accelerate and **starts with you on every `/lw`**. |
| **Continuous Loop Only** | The ghost runs non-stop, ignoring warps. |
| **Record Queue (Cinema Mode)** | Continuous playlist for recording. |

**3D trail (`GHOST 3D TRAIL`):** a continuous 3D line shows the ghost's exact path, on the ground and in the air, with a gradient from the tail (cyan, transparent) to the head (orange, opaque). It is cleared on every loop restart. **ON/OFF**, default **ON**, in the Ghost row of the Gallery and in **F7 → Settings**.

**A-B section:** set **A** and **B** in the player, leave it and enable the Ghost **of the same replay**. The ghost loops **only inside A–B**; Sync mode also starts from A. Without A-B it uses the automatic start and runs to the end. The bottom card shows `A-B 00:05 → 00:09` and the section progress.

To stop: **`L`**, `/stopghost` or **STOP GHOST**.

## 12. Cut editor

In the player, the **scissors** button opens the editor over the timeline: drag **[ START** and **END ]** to trim the ends and use **+ SECTION** to create sections to remove (draggable handles; right-click removes). **APPLY CUT** saves a **`_cut` copy**; the original stays intact.

## 13. Admin panel: /configwarp

Admin only (**ADM** gear in F7 or `/configwarp`). Changes apply live for everyone and are stored in `config_warp.json`:

| Option | Default | Effect |
|---|---|---|
| Settle time (ms) | 400 | Time frozen at the spot before releasing the `/lw` (0–1500) |
| Save velocity | ON | `/lw` restores linear/angular velocity |
| `/lw` cooldown (s) | 0 | Interval between two `/lw` (0–10) |
| Allow copying | ON | COPY SAVE button, `/copiarsave`, `/cwarp` |
| Max saves | 20 | History per player (1–50) |
| Allow saving in the air | ON | `/sw` while falling |
| Repair on `/lw` | ON | Fixes the vehicle when returning |
| Editor returns to spot | ON | Map Editor F6: ON = leaving edit mode returns you to where you were before editing; OFF = goes to where the editor camera was |

**SAVE SETTINGS** stores; **RESTORE DEFAULTS** resets everything.

## 14. stunt_system — Arena Manager

Open with **`Alt+F2`** or `/stunts` (close: same key).

- List of the **active arena**'s stunts (marked `[STUNTAGE]` in the map) with name, vehicle, value, difficulty (name color) and type (touch, 3s, challenge). Filter bar: **Search**, **Type**, **Status** (Testing / Tested), **Difficulty**, **Progress** (Pending / Completed), **Sort by** and **Clear**.
- **Double-click** (or `Enter`) teleports to the selected stunt — **staff** only (ACL groups Admin / SuperModerator / Moderator, the right `resource.stunt_system.manage` or the `command.kick` permission). Footer: `Showing N of M stunts`.
- Buttons: **SYNC MAP**, **TESTED / TESTING** (staff), **TESTED MARKERS** (show/hide in purple), **MARK PENDING**, **SETTINGS**.
- Header: language selector, **`?` Help** (video), sound and version badge.

## 15. Settings & Difficulties

Side panel of the Manager:

- **Difficulty ranges:** `$` caps (increasing; *Demonic* = above the *Very Hard* cap). Only **staff** can change them; on save every online player is updated.
- **Resource mode (Admin only):** **FULL GAMEMODE** (real money, account balance, RANKING in F2, ped spawns and CV Zone on `/cv`) or **CREATOR (PLUGIN)** (creation tools only).
- **APPEARANCE** (theme, font, background — also applied to stunt_tools).
- **RESET MY PROGRESS:** erases only your completed stunts in the current arena.

## 16. Stunt notes

**Right-click** a stunt in the list to **Add / Edit / Remove Note**. Only **staff** can edit; the text is cleaned (no line breaks or `#RRGGBB` codes) and limited to **100 characters**. The note is saved per arena and shows right below the selected stunt, for every player.

## 17. F2 map, radar, CV Zones and audio

- **`F2`** toggles the arena's custom map (`F11` = native map). Scroll = zoom; drag = pan. Drawers **VEHICLES**, **STUNTS** (search; double-click teleports — staff) and **RANKING** (Top Stunters and Top Record Holders; Gamemode mode only).
- Blue **CV** icon: teleports to the CV Zone Spawn Point. Player arrow on the map and radar.
- **CV Zones:** spawn peds + green area configured in `[STUNTAGE]` arenas. **v1.1.0:** the minimum green area was reduced to **~4 Infernus** (18.6 m side; previously ~6.5), keeping the zone proportional to the spawn.
- **Smart audio (v1.1.0):** interface sounds (window open/close, hover, click, success/alert) are **muted while MTA is minimized or in the background** and come back when the window is restored. The header sound button toggles them (saved in `somui_pref.xml`).

## 18. Map Tools Hub (mmth) — overview and architecture

The **Map Tools Hub** is a mapping hub that runs **inside the Map Editor** and gathers, in a single DX panel, the **Maxral Map Script Tool (MMST)** — visual 3D scripting of mechanics — and well-known open-source mapping tools.

- **Open:** `Alt+F5` (key configurable in CONFIG; plain `F5` remains the Map Editor test), `/mth` or `/mmst` (`/smt` = compatibility alias).
- **Permission:** ACL groups of the `allowed_groups` setting (default `Admin,Mapper,SMT`).
- **Architecture:**
  | Layer | Files | Role |
  |---|---|---|
  | Server | `smt_server.lua`, `smt_export_s.lua`, `updater_s.lua`, `lang_s.lua` | Stores mechanics per map in `data/<map>.json`, syncs everyone, generates the export and handles auto-update |
  | Runtime | `smt_runtime_c.lua` | Runs the mechanics in game (the **same file** is the base of the exported script) |
  | Editor | `editor_c.lua`, `preview3d_c.lua`, `ui_c.lua`, `help_c.lua` | Main menu, Inspector, Edit Mode with 3D preview, CONFIG (audio, export, modules, theme/font/background) and Help with video |
  | Modules | `modules/manifest.lua`, `modules/sandbox.lua`, `modules/loader_*.lua` | Load the integrated tools, each in an isolated **sandbox** |
- **Module sandbox:** the integrated tools are kept **original and unedited** in `modules/<id>/`. They are not `<script>` entries in `meta.xml`: the sandbox reads the files and runs each one in its own Lua environment, tracking binds, commands, events, timers, elements and rendering. Result: no global collides with MMST or another module, and **OFF in CONFIG undoes everything** (zero active bind / render). If the standalone resource of the same tool is running (e.g. `mstu`), the integrated version does not start, to avoid duplicates.
- **Look:** the same 5 languages and the same appearance options (theme, font, background) as the suite, in CONFIG → visual tab.

## 19. MMST — creating mechanics

1. Open the Map Editor, load the map and open the hub (`Alt+F5` / `/mth`).
2. Choose **STUNTAGE** mode (stunt mechanics) or **FULL** (all) and click the mechanic under **NEW MECHANIC**.
3. **Visual flow:** on creation the menu closes by itself.
   - *Moving / Rotating:* object picker with the cursor → Inspector.
   - *Zones and markers:* an **anchor** is created (a real Map Editor object, an orange cone) already selected; arrows / PgUp / PgDn / rotation / scale move the zone. In game the anchors are invisible and non-colliding.
4. **Compact Inspector** (right side): double-click an object with a script or an anchor to edit it; every field has contextual help.
5. Every change goes to the server (`data/<map>.json`) and back to everyone instantly.
6. The **MAP ELEMENTS** list has search, filters (default, newest, oldest, groups, type) and groups shown as an orange-outlined tree.

| Mode | Mechanics |
|---|---|
| **STUNTAGE** | Moving Object, Rotating, Teleport, **Air Jump**, Wallride, **Turbo Boost**, Gravity, Air Control Assist |
| **FULL** | + 3D Text, Particles (effects), Slow Motion, Environment (weather/time/sky/water/clouds), Camera, Moving Vehicle (vehicle attached to an object animated like the Moving Object) |

`/smtmap <name>` forces the map name when automatic detection gets it wrong.

## 20. Air Jump & Turbo Boost

Both *skills* share the same modular system:

- **Origin:** **3D Zone** (box with size, rotation and scale; enables key, charges and every option) or **Marker** (blue corona that gives the impulse on touch, no key).
- **Scope:** **zone** or **whole map** (no anchor).
- **Key per element:** default `Left Shift` = jump, `Left Ctrl` = boost (keyboard auto-repeat is ignored).
- **Progressive charges** (up to 10, or unlimited):
  | Scale | Behavior |
  |---|---|
  | **Uniform** | Every charge at 1.0x force |
  | **Progressive** | Factor + curve: each charge gets stronger (or weaker) than the previous one |
  | **Individual** | Per charge: force in %, condition (ground / air / both — Jump) and direction (Boost) |
- **Recharge modes:** **landing** (wheels touch the ground after spending) · **time** (1 charge returns every N ms) · **re-enter** (when entering the zone again / respawn) · **group** (when the combo condition of the other script in the group is met). Configurable post-recharge delay.
- **Combos between scripts of the same group:** **free** · **use** (starts locked and unlocks after spending N charges of the other) · **deplete** (unlocks when the other runs out of charges) · **charge**; optional **give back** (spending this one refills the other). E.g. an Air Jump that only unlocks after 2 boosts.
- **Chargeable mode:** hold the key to reach 100 % force (configurable charge time).
- **Skills HUD** (charges, recharge, duration), which may or may not go into the export (CONFIG → "Skills HUD in export").

## 21. Integrated modules and credits

Each module is toggled in **CONFIG → General tab → modules** (saved on your PC). **KEY:** click and press the new key or combination (Esc cancels, right-click restores the default).

| Module (in the hub) | Original tool | Author | Default key |
|---|---|---|---|
| **MSTU** — Groups & Mass Move | Multi Selection Tool Ultimate v1.2.1 | Krzysztof | `Ctrl+B` (HUD) |
| **AutoShade** — Shade Grid | Autoshade v0.0.1 | Gr0x | `Shift+G` |
| **Gute AMT** — Ramps & Loops | Arezu's Mapping Toolbox (AMT) | ~pS\|Arezu (images: ~pS\|Rextox) | `F7` |
| **MTP** — Track Aligner | Magic Tool+ v1.4.1 | chris1384 (original idea: Mirage / MMT) | `X` |

- Credits are shown in the hub's CONFIG. The modules' code ships **as original `.lua`** in `modules/<id>/` (with each tool's `_meta_original.xml`).
- **`F7` conflict:** if `stunt_tools` runs on the server, change the Gute AMT key (the tool's chat notice then shows the new key).
- MSTU writes its add-ons into `:editor_main/` and restarts the editor when installing (that is why `mmth` requests `general.ModifyOtherObjects` and `function.restartResource`).

## 22. Export: mmst_script.lua

**EXPORT** button in the main menu:

1. The server builds **one clean Lua script** from `smt_runtime_c.lua`, keeping **only the code of the mechanics the map uses** (`--#if` / `--#end` blocks), without comments and with the data embedded in a Lua table (no JSON). The result is validated with `loadstring` before being written.
2. It writes `mmst_script.lua` **inside the map resource** and adds `<script src="mmst_script.lua" type="client" />` to its `meta.xml` (files of older exports are removed).
3. It also keeps a safety copy in `mmth/export_<map>/` (script, data, meta lines and README).
4. Without `general.ModifyOtherObjects`, with a zipped map or a map not saved yet: the export stays only in `export_<map>/` and the hub tells you what to copy.

The exported map **does not depend on `mmth`** on the live server. In CONFIG you can export without the skills HUD code.

## 23. Commands — reference

**stunt_system:** `/stunts` (toggles the Manager), `/blips`, `/blipsize [1-25]`, `/mvs` or `/markvehiclestunts`, `/mark`, `/resetstunts` (recreates markers and blips — does **not** erase progress), `/resetstunt [name]` (with `all` at the end, **Admin only**, resets it for everyone), `/resetallstunts`, `/stuntarena` (staff: `/stuntarena [name]` / `/stuntarena off`), `/stuntdiag [name]` (staff), `/cvdiag`, **`/atualizarstunt`** (Admin).

**stunt_tools:** `/sw` `/save` · `/lw` `/warp` · `/dw` `/delwarp` · `/privado` · `/copiarsave` `/cwarp` · `/watch` · `/cv` `/v` · `/del` · `/gm` `/ghostmode` · `/timeset` · `/w` · `/stanthud` `/stunthud` · `/replays` · `/stopghost` · `/gravarstunt` · `/replaysync [file.csv]` (staff) · `/configwarp` (Admin) · `/objdebug` · `/fixdim` (staff) · **`/atualizartools`** (Admin).

**mmth:** `/mth` · `/mmst` · `/smt` (alias) — toggles the hub (`Alt+F5`) · `/smtmap <name>` — forces the map name · **`/atualizarmmth [force]`** (`update_groups` members or the console; `force` reinstalls the same version).

## 24. Auto-Update

| Resource | Command | Manifest | Channel |
|---|---|---|---|
| `stunt_system` | `/atualizarstunt` | `version.json` (repository root), key `stunt_system` | `updates/stunt_system/` |
| `stunt_tools` | `/atualizartools` | `version.json` (root), key `stunt_tools` | `updates/stunt_tools/` |
| `mmth` | `/atualizarmmth [force]` | `updates/mmth/version.json` (setting `update_url`) | `updates/mmth/` |

- Check 5 s after start and every 6 h (`fetchRemote`). New version: console notice, chat message to Admins (changelog in the admin's language: EN, PT, ES, RU or SA) and an orange badge in the menus.
- **stunt_system / stunt_tools:** download the manifest's `.luac` / `.xml` files (nothing is written if any download fails), **back up to `_backup_update/<timestamp>_v<old>/`**, replace and restart; if writing fails, the backup is restored.
- **mmth:** downloads the whole package from the channel (scripts, modules and assets), **backs up to `backup_<date_time>/`**, writes everything while preserving `data/`, `export_*/` and `backup_*/`, and restarts the resource.
- Network/ACL errors are silent (one console line).

## 25. Data files and backups

| Resource | Server data (never overwritten) | Update backups |
|---|---|---|
| `stunt_system` | `stunts.db` | `_backup_update/<timestamp>_v<version>/` |
| `stunt_tools` | `saves_stunt.db`, `replays.db`, `config_warp.json`, `replays_publicos/`, `replays/`, `saves/` | `_backup_update/<timestamp>_v<version>/` |
| `mmth` | `data/<map>.json`, `data/editor_session.json`, `export_<map>/` | `backup_<date_time>/` |

Player preferences live on the **client** (`binds.xml`, `hub_lang.xml` / `stunt_lang.xml`, `tema_pref.xml`, `fonte_pref.xml`, `stunt_visual.xml`, `somui_pref.xml`, `smt_prefs.xml`). To roll back an update, copy the backup files back and `/restart <resource>`.

## 26. Troubleshooting

| Symptom | Likely cause / fix |
|---|---|
| Console: *Auto-update disabled* | `function.fetchRemote` missing in the resources' ACL. |
| v1.0.0 does not announce v1.1.0 | The v1.0.0 updater used a wrong URL; install v1.1.0 from the zip once. |
| `/atualizar…` cannot reach GitHub | No internet or GitHub down; check `manifesto` in `updater_s.lua` (stunt) or `update_url` (mmth). |
| `H` does not open the freecam | Another resource uses `H`; disable it or change the key. |
| `F7` opens AMT together with the Hub | Change the Gute AMT module key in MMST's CONFIG. |
| Help shows "Error 153" / black screen | Use `HELP_VIDEO_EMBED = false` in `ajuda_video_c.lua` or click **AUTHORIZE PLAYER**. |
| EXPORT only created `export_<map>/` | `mmth` lacks `general.ModifyOtherObjects`, or the map is zipped / not saved. |
| Integrated module does not start | The standalone resource of the same tool is running (e.g. `mstu`); stop it or use the standalone. |
| MMST hub does not open | The account is not in `allowed_groups` (default `Admin,Mapper,SMT`). |
| Ghost ignores A-B | A-B must be set in the player **of the same replay** and the player closed before enabling the Ghost. |
| "New version" badge does not show | Only Admins (ACL) get the notice; check the group and the 6 h check. |
