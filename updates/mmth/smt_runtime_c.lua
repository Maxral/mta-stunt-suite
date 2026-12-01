-- =====================================================================
-- Map Tools Hub (MMST) - RUNTIME   (client)
-- Mecânicas STUNTAGE: moving, rotating, teleport, airjump, wallride, boost, gravity,
--                     aircontrol (Air Control Assist)
-- Mecânicas FULL:     text3d, particle, slowmo, ambiente (clima/hora/céu/água/nuvens), camera,
--                     movingvehicle (veículo preso a um objeto invisível que anima como o Moving Object)
--
-- Roda DENTRO do resource mmth (SMT_EDITOR = true): os dados chegam do servidor do MMST
-- (evento "smt:dados") e o editor controla preview e âncoras.
--
-- EXPORTAR (smt_export_s.lua) gera a partir DESTE arquivo um mmst_script.lua enxuto para o mapa:
--   --#if a|b   ...  --#end   bloco mantido só se o mapa usa a mecânica / recurso a ou b
--   --#if !a    ...  --#end   bloco mantido só se a flag a estiver desligada ("editor" = sempre
--                              desligada no export: código que só existe dentro do editor)
--   --@ código                 linha que só existe no script exportado (aqui é comentário)
--   Comentários e linhas em branco repetidas saem; os dados vão embutidos numa tabela Lua.
--
-- Zonas: centro c, meia-medida tam (x, y, z), giro yaw (graus) e escala esc. Podem ser
-- guiadas por "âncoras" (objetos reais do Map Editor com ID SMT_ANC_<id>_<papel>), que o
-- runtime deixa invisíveis e sem colisão no jogo (e no teste do Map Editor).
--
-- Jump / Boost com Origem = Marker: marker "corona" azul, impulso na hora em que encosta.
-- Skills (Jump / Boost): escopo "zona" (caixa 3D) ou "mapa" (mapa inteiro, sem âncora),
-- tecla configurável por elemento (padrão novo: LSHIFT = pulo, LCTRL = boost; elementos antigos
-- sem o campo continuam com LCTRL = pulo, LSHIFT = boost), cargas, recarga, duração e HUD.
-- =====================================================================
--#if editor
local EMBUTIDO = (SMT_EDITOR == true)
--#end
--@ local NOME_RES = getResourceName(getThisResource())
--@ local DADOS = __DADOS__
--#if skills
local TECLA_PULO_LEGADO, TECLA_BOOST_LEGADO = "lctrl", "lshift"
--#end
--#if teleport
local COOLDOWN_TELEPORTE = 1200
--#end

--#if editor
SMTR = {
--#end
--@ local SMTR = {
    elementos = {},
--#if editor
    preview = {},          -- [id] = true: anima no Map Editor mesmo editando
    previewTodos = false,
    mostrarAncoras = false, -- editor: âncoras visíveis (Modo Edição MMST ligado)
--#end
--#if skills
    ouvindoTecla = false,   -- editor: capturando uma tecla de skill (o runtime ignora o teclado)
    skill = { jump = nil, boost = nil },
--#end
}

--#if cilindro
local CORES = {
    moving = { 255, 214, 10 }, rotating = { 255, 90, 170 }, teleport = { 46, 220, 113 },
    airjump = { 0, 220, 255 }, wallride = { 170, 90, 255 }, boost = { 255, 122, 0 },
    gravity = { 70, 130, 255 }, aircontrol = { 120, 255, 200 },
    text3d = { 230, 230, 230 }, particle = { 255, 80, 60 }, slowmo = { 150, 200, 255 },
    ambiente = { 255, 190, 120 }, camera = { 200, 120, 255 }, movingvehicle = { 255, 170, 40 },
}
--#end
-- Tipos baseados em zona (caixa) e os que aceitam marker no lugar da caixa
local ZONA = { teleport = true, airjump = true, boost = true, wallride = true, gravity = true,
    aircontrol = true, slowmo = true, ambiente = true, camera = true }
local ACEITA_MARKER = { teleport = true, airjump = true, boost = true }
--#if legado
local PONTO = { text3d = true, particle = true, movingvehicle = true }
--#end
--#if zona
-- Funcionam também a pé (DM)
local A_PE = { teleport = true, slowmo = true, ambiente = true, camera = true }
-- Mexem na câmera/tempo/clima: nunca enquanto o mapper edita no Map Editor
local SO_JOGANDO = { slowmo = true, ambiente = true, camera = true }
--#end
--#if editor
SMTR.ZONA, SMTR.ACEITA_MARKER, SMTR.PONTO = ZONA, ACEITA_MARKER, PONTO
--#end

local st = {}           -- [id] = estado de execução
--#if marker
local donoMarker = {}   -- [marker azul] = elemento (Jump / Boost por toque)
--#end
--#if editor
function SMTR.veiculo(id) local s = st[id]; return s and s.veh and isElement(s.veh) and s.veh or nil end
--#end
--#if grav
local donoGrav = nil
--#end
--#if skills
local skill = SMTR.skill
--#end
--#if ancoras
local ancEstado = {}    -- [objeto âncora] = "v" | "h"
--#end
--#if slowmo
local velOriginal = nil
--#end
--#if ambiente
local ambOriginal = nil
--#end
--#if camera
local camAtiva = false
--#end
local sqrt, sin, cos, rad, max, min, abs = math.sqrt, math.sin, math.cos, math.rad, math.max, math.min, math.abs

-- [[ UTILITÁRIOS ]]
local function veiculoLocal()
    local v = getPedOccupiedVehicle(localPlayer)
    if v and getVehicleController(v) == localPlayer then return v end
end

--#if editor
-- Map Editor aberto E o mapper editando (câmera livre). No teste do editor a câmera
-- segue o jogador: aí tudo roda como no jogo real.
local editorRodando, ultimaChecagemEditor = false, 0
local function editorEditando()
    if not EMBUTIDO then return false end
    local agora = getTickCount()
    if agora - ultimaChecagemEditor > 1000 then
        ultimaChecagemEditor = agora
        editorRodando = getResourceFromName("editor_main") and true or false
    end
    if not editorRodando then return false end
    local alvo = getCameraTarget()
    if alvo and (alvo == localPlayer or alvo == getPedOccupiedVehicle(localPlayer)) then return false end
    return true
end
SMTR.editorEditando = editorEditando

local function animAtiva(e)
    if SMTR.preview[e.id] or SMTR.previewTodos then return true end
    return not editorEditando()
end
--#end
--@ local function editorEditando() return false end
--#if objeto
--@ local function animAtiva() return true end
--#end

--#if filtro
local function filtroOk(e, v)
    local f = e.veiculos
    if f == nil or f == "" then return true end
    f = tostring(f):lower()
    if f == "all" or f == "todos" or f == "*" then return true end
    if not v then return false end
    local m = tostring(getElementModel(v))
    for id in f:gmatch("%d+") do if id == m then return true end end
    return false
end
--#end
--#if !filtro
--@ local function filtroOk() return true end
--#end
--#if editor
SMTR.filtroOk = filtroOk
--#end

--#if teleport|camera
-- Matriz (direita, frente, cima) a partir de rotação em graus (mesma convenção do MTA)
function SMTR.matrizRot(rx, ry, rz)
    rx, ry, rz = rad(rx or 0), rad(ry or 0), rad(rz or 0)
    return {
        { cos(rz) * cos(ry) - sin(rz) * sin(rx) * sin(ry), cos(ry) * sin(rz) + cos(rz) * sin(rx) * sin(ry), -cos(rx) * sin(ry) },
        { -cos(rx) * sin(rz), cos(rz) * cos(rx), sin(rx) },
        { cos(rz) * sin(ry) + cos(ry) * sin(rz) * sin(rx), sin(rz) * sin(ry) - cos(rz) * cos(ry) * sin(rx), cos(rx) * cos(ry) },
    }
end
--#end

--#if fixa|editor
-- Direção de um rumo (graus) + inclinação: usada pela direção "Rotação da zona" do Boost
function SMTR.direcaoRumo(rumo, incl)
    local h, p = rad(rumo or 0), rad(incl or 0)
    return -sin(h) * cos(p), cos(h) * cos(p), sin(p)
end
--#end

--#if skills
-- [[ ESCALA DAS CARGAS (Jump / Boost) ]]
-- escala: "uniforme" (1.0x sempre) · "progressivo" (fator + curva) · "individual" (porCarga[n])
-- porCarga[n] = { f = força em %, cond = "ambos"|"chao"|"ar" (Jump), dir = "herdar"|direção (Boost) }
-- Campos ausentes = "uniforme": mapas já exportados se comportam exatamente como antes.
local MAX_CARGAS = 10
local DIR_BOOST = { veiculo = true, cima = true, baixo = true, esquerda = true, direita = true, wasd = true, wasd_hibrido = true, wasd_horizontal = true, fixa = true }
SMTR.MAX_CARGAS = MAX_CARGAS

local function normalizarEscala(e)
    if e.escala ~= "progressivo" and e.escala ~= "individual" then e.escala = "uniforme" end
    if e.curva ~= "linear" then e.curva = "geometrica" end
    e.fator = max(0.05, min(10, tonumber(e.fator) or 1))
    local l, r = type(e.porCarga) == "table" and e.porCarga or {}, {}
    for i = 1, MAX_CARGAS do
        local c = l[i] or l[tostring(i)]
        if type(c) ~= "table" then break end
        local item = { f = max(5, min(1000, tonumber(c.f) or 100)) }
        if e.tipo == "airjump" then
            item.cond = (c.cond == "chao" or c.cond == "ar" or c.cond == "ambos") and c.cond or e.modoPulo
        else
            item.dir = DIR_BOOST[c.dir] and c.dir or "herdar"
            item.cond = (c.cond == "chao" or c.cond == "ar" or c.cond == "ambos") and c.cond or e.condUso
        end
        r[i] = item
    end
    e.porCarga = r
end

-- Entrada da carga n (ilimitado: além da lista vale a última linha)
local function entradaCarga(e, n)
    local l = e.porCarga
    if e.escala ~= "individual" or type(l) ~= "table" or #l == 0 then return nil end
    return l[n] or ((tonumber(e.cargas) or 0) <= 0 and l[#l]) or nil
end

-- Multiplicador de força da carga n (1 = 1ª carga)
function SMTR.multCarga(e, n)
    n = max(1, math.floor(n or 1))
    if e.escala == "progressivo" then
        local f = tonumber(e.fator) or 1
        local m = e.curva == "linear" and (1 + (f - 1) * (n - 1)) or f ^ (n - 1)
        return max(0.05, min(20, m))
    elseif e.escala == "individual" then
        local c = entradaCarga(e, n)
        return max(0.05, min(20, (tonumber(c and c.f) or 100) / 100))
    end
    return 1
end

-- Condição de uso global: Jump = modoPulo (padrão "ar") · Boost = condUso (padrão "ambos")
function SMTR.condGlobal(e)
    if e.tipo == "boost" then return e.condUso or "ambos" end
    return e.modoPulo or "ar"
end

-- Condição de uso da carga n ("ambos" / "chao" / "ar"): da própria carga (Individual) ou a global
function SMTR.condCarga(e, n)
    local c = entradaCarga(e, n)
    return (c and c.cond) or SMTR.condGlobal(e)
end

-- Direção da carga n do Boost ("herdar" = direção global)
function SMTR.dirCarga(e, n)
    local c = entradaCarga(e, n)
    local d = c and c.dir
    if d and d ~= "herdar" and not (d == "fixa" and e.escopo == "mapa") then return d end
    return e.direcao or "veiculo"
end

-- [[ MODO DE RECARGA + COMBO ENTRE SCRIPTS DO GRUPO (Jump / Boost) ]]
-- modoRecarga: "pouso" (rodas tocam o chão DEPOIS de gastar) · "tempo" (1 carga volta a cada
--   tempoRecarga ms) · "reentrar" (só ao entrar de novo na zona / respawn) · "grupo" (só quando a
--   condição de combo do outro script do grupo for cumprida).
-- combo: "livre" · "usar" (começa bloqueado; libera após gastar comboN cargas do outro) ·
--   "esgotar" (libera quando o outro fica sem cargas). comboDevolver: gastar ESTE repõe o outro.
-- Dados antigos sem modoRecarga: resetChao = true -> "pouso"; Hold -> "tempo"; senão "reentrar"
-- (exatamente o comportamento de antes).
local MODOS_RECARGA = { pouso = true, tempo = true, reentrar = true, grupo = true }
local MODOS_COMBO = { livre = true, usar = true, esgotar = true, carga = true }
local function normalizarRecarga(e)
    if not MODOS_RECARGA[e.modoRecarga] then
        if e.resetChao == true then e.modoRecarga = "pouso"
        elseif e.tipo == "boost" and e.comportamento == "segurar" then
            e.modoRecarga = "tempo"
            e.tempoRecarga = e.tempoRecarga or max(500, tonumber(e.recarga) or 0)
        else e.modoRecarga = "reentrar" end
    end
    e.resetChao = e.modoRecarga == "pouso"
    e.tempoRecarga = max(100, min(600000, math.floor(tonumber(e.tempoRecarga) or 3000)))
    if not MODOS_COMBO[e.combo] then e.combo = "livre" end
    if e.modoRecarga == "grupo" and e.combo == "livre" then e.combo = "usar" end
    e.comboN = max(1, min(10, math.floor(tonumber(e.comboN) or 2)))
    e.comboCarga = max(1, min(10, math.floor(tonumber(e.comboCarga) or 1)))
    e.postRechargeDelay = max(0, min(600000, math.floor(tonumber(e.postRechargeDelay) or 0)))
    e.travarNoCiclo = e.travarNoCiclo == true
    e.comboDevolver = e.comboDevolver == true
end
--#end

-- Converte dados antigos (cantos a/b, marker mk) para centro/medida/giro
--#if legado|skills
function SMTR.normalizar(e)
    if type(e) ~= "table" then return e end
--#if legado
    if (ZONA[e.tipo] or PONTO[e.tipo]) and not e.c then
        if e.modo == "marker" and e.mk then
            e.c, e.tam = { e.mk[1], e.mk[2], e.mk[3] }, { 3, 3, 3 }
        elseif e.a and e.b then
            local a, b = e.a, e.b
            e.c = { (a[1] + b[1]) / 2, (a[2] + b[2]) / 2, (a[3] + b[3]) / 2 }
            e.tam = { abs(b[1] - a[1]) / 2, abs(b[2] - a[2]) / 2, abs(b[3] - a[3]) / 2 }
        else
            e.c = { 0, 0, 0 }
        end
        if e.tipo == "boost" and e.rumo and not e.yaw then e.yaw = e.rumo end
        e.a, e.b = nil, nil
    end
    if ZONA[e.tipo] then e.tam = e.tam or { 3, 3, 3 } end
    if ZONA[e.tipo] or PONTO[e.tipo] then e.yaw, e.esc = tonumber(e.yaw) or 0, tonumber(e.esc) or 1 end
--#end
--#if skills
    -- Skills: campos ausentes = comportamento antigo (mapas já exportados não mudam)
    if e.tipo == "airjump" then
        if e.escopo ~= "mapa" then e.escopo = "zona" end
--#if skills
        if type(e.teclaNome) ~= "string" or e.teclaNome == "" then e.teclaNome = TECLA_PULO_LEGADO end
--#end
        if e.modoPulo ~= "chao" and e.modoPulo ~= "ambos" then e.modoPulo = "ar" end
        e.cargas = max(0, min(10, math.floor(tonumber(e.cargas) or 2)))
        e.resetChao = e.resetChao == true
        e.recarga = max(0, tonumber(e.recarga) or 0)
        e.empurrao = tonumber(e.empurrao) or 0
        if e.comportamento ~= "segurar" and e.comportamento ~= "carregar" then e.comportamento = "instantaneo" end
        e.energia = max(0.2, tonumber(e.energia) or 2)
        e.regen = max(0.2, tonumber(e.regen) or 3)
        e.tempoCarga = max(100, tonumber(e.tempoCarga) or 1200)
        e.forcaMin = max(0, min(100, tonumber(e.forcaMin) or 20))
        e.tempo = max(0, tonumber(e.tempo) or 0)
        e.soDentro = e.soDentro == true
    elseif e.tipo == "boost" then
        if e.escopo ~= "mapa" then e.escopo = "zona" end
--#if skills
        if type(e.teclaNome) ~= "string" or e.teclaNome == "" then e.teclaNome = TECLA_BOOST_LEGADO end
--#end
        if e.comportamento ~= "segurar" and e.comportamento ~= "carregar" then e.comportamento = "instantaneo" end
        e.cargas = max(0, min(10, math.floor(tonumber(e.cargas) or 0)))
        e.resetChao = e.resetChao == true
        e.tempo = max(0, tonumber(e.tempo) or 0)
        e.soDentro = e.soDentro ~= false -- antigo: boost na tecla só valia dentro da zona
        if e.condUso ~= "chao" and e.condUso ~= "ar" then e.condUso = "ambos" end -- antigo: sem condição
        e.energia = max(0.2, tonumber(e.energia) or 2)
        e.regen = max(0.2, tonumber(e.regen) or 3)
        e.tempoCarga = max(100, tonumber(e.tempoCarga) or 1200)
    end
--#if skills
    if e.tipo == "airjump" or e.tipo == "boost" then
        normalizarEscala(e)
        normalizarRecarga(e)
    end
--#end
--#end
    return e
end
--#end

-- Skill de mapa inteiro: dispensa caixa, âncora e marker
local function mapaInteiro(e) return e.escopo == "mapa" and (e.tipo == "airjump" or e.tipo == "boost") end
--#if editor
SMTR.mapaInteiro = mapaInteiro
--#end

--#if combo
-- [[ GRUPOS (scripts atrelados) ]]
-- Chave do grupo: e.grupo (Mapa inteiro e grupos novos) ou a âncora de origem compartilhada
-- (SMT_ANC_..., grupos antigos de Zona 3D / Marker). Grupo de verdade = 2+ scripts na mesma chave.
function SMTR.grupoDe(e)
    if type(e) ~= "table" then return nil end
    if type(e.grupo) == "string" and e.grupo ~= "" then return "g:" .. e.grupo end
    if not mapaInteiro(e) and type(e.anc) == "table" and type(e.anc.o) == "string" then return "a:" .. e.anc.o end
end
--#end

--#if editor
-- 8 cantos da zona (para o preview 3D): 1..4 embaixo, 5..8 em cima
function SMTR.cantosZona(e)
    local c, t, esc = e.c or { 0, 0, 0 }, e.tam or { 3, 3, 3 }, e.esc or 1
    local a = rad(e.yaw or 0)
    local ca, sa = cos(a), sin(a)
    local hx, hy, hz = t[1] * esc, t[2] * esc, t[3] * esc
    local r = {}
    for _, z in ipairs({ -hz, hz }) do
        for _, p in ipairs({ { -hx, -hy }, { hx, -hy }, { hx, hy }, { -hx, hy } }) do
            r[#r + 1] = { c[1] + p[1] * ca - p[2] * sa, c[2] + p[1] * sa + p[2] * ca, c[3] + z }
        end
    end
    return r
end
--#end

--#if zona
local function dentroZona(e, px, py, pz)
    local c, t, esc = e.c, e.tam, e.esc or 1
    if not c or not t then return false end
    local dx, dy, dz = px - c[1], py - c[2], pz - c[3]
    local a = rad(-(e.yaw or 0))
    local ca, sa = cos(a), sin(a)
    local lx, ly = dx * ca - dy * sa, dx * sa + dy * ca
    return abs(lx) <= t[1] * esc and abs(ly) <= t[2] * esc and abs(dz) <= t[3] * esc
end
--#if editor
SMTR.dentroZona = dentroZona
--#end
--#end

local function usaMarker(e) return e.modo == "marker" and ACEITA_MARKER[e.tipo] and not mapaInteiro(e) end
--#if editor
SMTR.usaMarker = usaMarker
--#end

--#if objeto
-- [[ OBJETOS (moving / rotating) ]]
-- Vínculo SOMENTE pelo ID do elemento no Map Editor (e o modelo tem de bater). NUNCA se
-- procura "o objeto mais próximo do mesmo modelo": se o original foi apagado, o vínculo fica
-- vazio até o mapper clicar em SELECIONAR de novo. ref.removido = o original foi apagado.
local function acharObjeto(ref)
    if type(ref) ~= "table" or not ref.model or ref.removido then return nil end
    if not ref.eid or ref.eid == "" then return nil end
    local o = getElementByID(ref.eid)
    if o and getElementType(o) == "object" and getElementModel(o) == ref.model then return o end
    return nil
end

--#if editor
SMTR.acharObjeto = acharObjeto

function SMTR.objeto(id)
    local s = st[id]
    return s and s.obj and isElement(s.obj) and s.obj or nil
end

function SMTR.origem(id)
    local s = st[id]
    if s and s.ox then return s.ox, s.oy, s.oz, s.orx, s.ory, s.orz end
end

function SMTR.estado(id) return st[id] end
--#end

-- [[ OBJETO VINCULADO APAGADO ]]
-- Esquece o objeto na hora: sem caixa 3D fantasma e sem animar um objeto que não existe mais.
local function esquecerObjeto(s)
    s.obj, s.ativo, s.fase = nil, false, "parado"
    s.ox, s.oy, s.oz, s.orx, s.ory, s.orz = nil, nil, nil, nil, nil, nil
end

-- Qualquer destruição (fechar / reabrir o mapa, undo...): só solta a referência. Reabrir o
-- mapa recarrega os dados e o vínculo volta pelo ID.
addEventHandler("onClientElementDestroy", root, function()
    if getElementType(source) ~= "object" then return end
    for _, s in pairs(st) do
        if s.obj == source then esquecerObjeto(s) end
    end
end)

--#if editor
-- Map Editor: o mapper APAGOU o objeto (evento do editor_main, não dispara ao fechar o mapa).
-- Marca o vínculo como removido (persistente): nenhum objeto novo, nem com o mesmo ID, é
-- assumido sozinho. SMTR.aoObjetoRemovido avisa o editor para salvar a marca.
addEvent("onClientElementDestroyed", true)
addEventHandler("onClientElementDestroyed", root, function()
    if not EMBUTIDO or not isElement(source) or getElementType(source) ~= "object" then return end
    local eid = getElementID(source)
    for _, e in ipairs(SMTR.elementos) do
        local ref = e.obj
        local s = st[e.id]
        if type(ref) == "table" and not ref.removido and ((s and s.obj == source) or (eid and eid ~= "" and ref.eid == eid)) then
            ref.removido = true
            if s then
                if s.obj and isElement(s.obj) then stopObject(s.obj) end
                esquecerObjeto(s)
            end
            if SMTR.aoObjetoRemovido then SMTR.aoObjetoRemovido(e.id) end
        end
    end
end)
--#end

local function capturar(s)
    s.ox, s.oy, s.oz = getElementPosition(s.obj)
    s.orx, s.ory, s.orz = getElementRotation(s.obj)
end

local function restaurar(s)
    if s.obj and isElement(s.obj) and s.ox then
        stopObject(s.obj)
        setElementPosition(s.obj, s.ox, s.oy, s.oz)
        setElementRotation(s.obj, s.orx, s.ory, s.orz)
    end
    s.ativo, s.fase = false, "parado"
end

local function ida(e, s, agora)
    local off, rot = e.off or { 0, 0, 0 }, e.rotOff or { 0, 0, 0 }
    local dur = max(50, tonumber(e.duracao) or 2000)
    stopObject(s.obj)
    moveObject(s.obj, dur, s.ox + off[1], s.oy + off[2], s.oz + off[3], rot[1], rot[2], rot[3], e.easing or "Linear")
    s.fase, s.tFim = "ida", agora + dur
end

local function volta(e, s, agora)
    local rot = e.rotOff or { 0, 0, 0 }
    local dur = max(50, tonumber(e.duracao) or 2000)
    stopObject(s.obj)
    moveObject(s.obj, dur, s.ox, s.oy, s.oz, -rot[1], -rot[2], -rot[3], e.easing or "Linear")
    s.fase, s.tFim = "volta", agora + dur
end

--#if editor
function SMTR.disparar(id)
    local s, e = st[id], nil
    for _, x in ipairs(SMTR.elementos) do if x.id == id then e = x end end
    if not (s and e and s.obj and isElement(s.obj)) then return false end
    if not s.ativo then capturar(s); s.ativo = true; s.fase = "parado" end
    if s.fase == "parado" or s.fase == "fim" then
        if s.fase == "fim" then restaurar(s); s.ativo = true end
        ida(e, s, getTickCount())
    end
    return true
end
--#end

local function buscarObjeto(e, s, agora)
    if s.obj and isElement(s.obj) then return true end
    if agora >= (s.proxBusca or 0) then s.obj, s.proxBusca = acharObjeto(e.obj), agora + 2000 end
    return false
end

--#if moving
local function atualizarMovel(e, s, agora, px, py, pz, v)
    if not buscarObjeto(e, s, agora) then return end
    if not animAtiva(e) then
        if s.ativo then restaurar(s) end
        return
    end
    if not s.ativo then capturar(s); s.ativo = true; s.fase = "parado" end
    local gat = e.gatilho or "loop"
    local pausa = max(0, tonumber(e.pausa) or 0)
    if s.fase == "parado" then
        if gat == "loop" then
            ida(e, s, agora)
        elseif filtroOk(e, v) then
            if gat == "proximidade" then
                if getDistanceBetweenPoints3D(px, py, pz, s.ox, s.oy, s.oz) <= (tonumber(e.raio) or 15) then ida(e, s, agora) end
            elseif gat == "marker" and s.marker then
                if isElementWithinMarker(v or localPlayer, s.marker) then ida(e, s, agora) end
            end
        end
    elseif s.fase == "ida" and agora >= s.tFim then
        if gat == "loop" or e.voltar ~= false then s.fase, s.tFim = "espera", agora + pausa
        else s.fase = "fim" end
    elseif s.fase == "espera" and agora >= s.tFim then
        volta(e, s, agora)
    elseif s.fase == "volta" and agora >= s.tFim then
        setElementPosition(s.obj, s.ox, s.oy, s.oz)
        setElementRotation(s.obj, s.orx, s.ory, s.orz)
        s.fase, s.tFim = "descanso", agora + (gat == "loop" and pausa or max(500, pausa))
    elseif s.fase == "descanso" and agora >= s.tFim then
        s.fase = "parado"
    end
end
--#end

--#if rotating
local function atualizarRot(e, s, agora)
    if not buscarObjeto(e, s, agora) then return end
    if not animAtiva(e) then
        if s.ativo then restaurar(s) end
        return
    end
    if not s.ativo then capturar(s); s.ativo = true; s.t0 = agora end
    local t = (agora - s.t0) / 1000
    local vel = e.vel or { 0, 0, 30 }
    setElementRotation(s.obj, (s.orx + vel[1] * t) % 360, (s.ory + vel[2] * t) % 360, (s.orz + vel[3] * t) % 360)
end
--#end
--#end

--#if teleport
-- [[ MECÂNICAS ]]
local function teleportar(e, ator)
    local d, r = e.dst or { 0, 0, 0 }, e.dstr or { 0, 0, 0 }
    if getElementType(ator) == "ped" or getElementType(ator) == "player" then
        setElementPosition(ator, d[1], d[2], d[3])
        setElementRotation(ator, 0, 0, r[3], "default", true)
        playSoundFrontEnd(46)
        return
    end
    local vx, vy, vz = getElementVelocity(ator)
    local vel = sqrt(vx * vx + vy * vy + vz * vz)
    setElementPosition(ator, d[1], d[2], d[3])
    setElementRotation(ator, r[1], r[2], r[3])
    setElementAngularVelocity(ator, 0, 0, 0)
    local modo = e.velModo or "manter"
    if modo == "zerar" then
        setElementVelocity(ator, 0, 0, 0)
    else
        if modo == "multiplicar" then vel = vel * (tonumber(e.mult) or 1) end
        local f = SMTR.matrizRot(r[1], r[2], r[3])[2]
        setElementVelocity(ator, f[1] * vel, f[2] * vel, f[3] * vel)
    end
    playSoundFrontEnd(46)
end
--#end

-- [[ SKILLS: JUMP / BOOST ]]
--#if impulso
--#if wasd
local function controle(c) return getPedControlState(localPlayer, c) end
--#end

-- Direção do boost: frente / cima / baixo / esquerda / direita / rotação da zona / WASD
local function direcaoBoost(e, v, d)
    d = d or e.direcao or "veiculo"
--#if fixa
    if d == "fixa" then return SMTR.direcaoRumo(e.yaw, e.inclinacao) end
--#end
    if d == "cima" then return 0, 0, 1 end
    if d == "baixo" then return 0, 0, -1 end
    local m = getElementMatrix(v)
    local dir, fr = m[1], m[2]
    if d == "esquerda" then return -dir[1], -dir[2], -dir[3] end
    if d == "direita" then return dir[1], dir[2], dir[3] end
--#if wasd
    if d == "wasd" or d == "wasd_hibrido" or d == "wasd_horizontal" then
        local function k(tecla, ctrl) return (getKeyState(tecla) or controle(ctrl)) and 1 or 0 end
        local f = k("w", "accelerate") - k("s", "brake_reverse")
        local r = k("d", "vehicle_right") - k("a", "vehicle_left")
        if f == 0 and r == 0 then f = 1 end
        local x, y, z
        if d == "wasd" then
            x, y, z = fr[1] * f + dir[1] * r, fr[2] * f + dir[2] * r, fr[3] * f + dir[3] * r
        else
            -- frente horizontal nivelada (projeção XY do nariz; se vertical, usa a câmera)
            local hx, hy = fr[1], fr[2]
            local hn = sqrt(hx * hx + hy * hy)
            if hn < 0.05 then
                local cx, cy, _, tx, ty = getCameraMatrix()
                hx, hy = tx - cx, ty - cy
                hn = sqrt(hx * hx + hy * hy)
            end
            if hn > 0.001 then hx, hy = hx / hn, hy / hn else hx, hy = 0, 1 end
            local rx, ry = hy, -hx -- direita horizontal (Z = 0)
            if d == "wasd_hibrido" then
                x, y, z = fr[1] * f + rx * r, fr[2] * f + ry * r, fr[3] * f
            else
                x, y, z = hx * f + rx * r, hy * f + ry * r, 0
            end
        end
        local n = sqrt(x * x + y * y + z * z)
        if n > 0.001 then return x / n, y / n, z / n end
    end
--#end
    return fr[1], fr[2], fr[3]
end

-- mult: fração da força (Chargeable × escala da carga) · continuo = sempre somar (Hold, por quadro)
-- dir: direção da carga (Individual por carga); nil = direção global
local function aplicarBoost(e, v, mult, continuo, dir)
    local dx, dy, dz = direcaoBoost(e, v, dir)
    local f = (tonumber(e.forca) or 0.5) * (mult or 1)
    local vx, vy, vz = getElementVelocity(v)
    if e.aplicacao == "definir" and not continuo then
        setElementVelocity(v, dx * f, dy * f, dz * f)
    else
        setElementVelocity(v, vx + dx * f, vy + dy * f, vz + dz * f)
    end
    if not continuo then playSoundFrontEnd(42) end
end
--#end

--#if skills
local function chaveSkill(e) return e.tipo == "airjump" and "jump" or "boost" end
local function outraChave(k) return k == "jump" and "boost" or "jump" end

-- Parceiro de combo: o script do OUTRO tipo (Jump <-> Boost) no mesmo grupo. Calculado em
-- SMTR.carregar (parDe[id] = elemento parceiro).
--#if combo
local parDe = {}
function SMTR.parDe(e) return e and parDe[e.id] end
local function mesmoGrupo(a, b)
    local ga = SMTR.grupoDe(a)
    return ga ~= nil and ga == SMTR.grupoDe(b)
end
-- Regra de combo ativa (tem parceiro e não é "livre")
local function comboAtivo(e) return e.combo ~= nil and e.combo ~= "livre" and parDe[e.id] ~= nil end
--#end
--#if !combo
--@ local function comboAtivo() return false end
--#end

-- CICLO de um script: começa quando as cargas dele voltam ao início (ativar, pousar, reentrar,
-- recarga completa, devolução do combo). O parceiro que espera por ele só é liberado UMA vez por
-- ciclo (cicloLib): usar mais cargas no mesmo ciclo não libera de novo.
local cicloSeq = 0
-- semTravar: não aplica "Travar ao reiniciar ciclo do parceiro" (devolução do combo / liberação)
local function novoCiclo(sk, semTravar)
    cicloSeq = cicloSeq + 1
    sk.ciclo = cicloSeq
    if semTravar then return end
--#if combo
    -- O parceiro reiniciou o ciclo (ex.: pousou e recarregou) e quem foi liberado por ele não usou
    -- (ou ainda tem cargas): com travarNoCiclo, zera as cargas e volta para BLOQUEADO
    local w = skill[outraChave(chaveSkill(sk.e))]
    if w and w ~= sk and w.liberado and not w.bloq and w.e.travarNoCiclo and w.e.modoRecarga == "grupo"
        and comboAtivo(w.e) and mesmoGrupo(w.e, sk.e) then
        w.bloq, w.prog, w.liberado = true, 0, false
        w.cargas, w.energia, w.carregando, w.segurando, w.esgotado = 0, 0, false, false, false
        w.cicloVisto = sk.ciclo
    end
--#end
end

-- Delay após recarregar (só Air Jump): bloqueia o disparo por postRechargeDelay ms
local function aplicarEspera(sk, agora)
    local d = sk.e.tipo == "airjump" and (tonumber(sk.e.postRechargeDelay) or 0) or 0
    sk.espera = d > 0 and (agora + d) or nil
end

-- Ativa (ou recarrega) a skill do elemento. Zona: ao entrar · Mapa inteiro: automático.
-- Com regra de combo, a skill começa BLOQUEADA (0 cargas) até a condição do parceiro.
local function ativarSkill(e, agora, silencioso)
    local k = chaveSkill(e)
    local atual = skill[k]
    local n = tonumber(e.cargas) or 0
    local inf = n <= 0
    local tempo = tonumber(e.tempo) or 0
    local mesma = atual and atual.e == e
    local novo = {
        e = e, inf = inf, max = inf and 0 or n, cargas = inf and 0 or n,
        fim = tempo > 0 and (agora + tempo * 1000) or nil, dur = tempo * 1000,
        ult = mesma and atual.ult or 0,
        -- "Ao reentrar" enche a barra do Hold de novo; nos outros modos ela continua de onde estava
        energia = (mesma and e.modoRecarga ~= "reentrar") and atual.energia or 1,
        carga = 0, carregando = false, esgotado = false,
        usados = 0, -- cargas já gastas na sequência atual (define a escala da próxima)
        recDesde = agora, saiuChao = false,
    }
    novoCiclo(novo)
    aplicarEspera(novo, agora)
--#if combo
    if comboAtivo(e) then
        novo.bloq, novo.prog, novo.cargas, novo.energia = true, 0, 0, 0
    end
--#end
    local mudou = not atual or atual.e ~= e or atual.cargas ~= novo.cargas or atual.fim ~= novo.fim
    skill[k] = novo
    if mudou and not silencioso then playSoundFrontEnd(43) end
end

--#if combo
-- Condição do combo cumprida: a skill acende com todas as cargas
local function liberarSkill(sk, agora, cicloParceiro)
    sk.bloq, sk.prog = false, 0
    sk.cicloLib = cicloParceiro -- travado até o parceiro começar outro ciclo
    sk.liberado = true
    novoCiclo(sk, true)
    if not sk.inf then sk.cargas = sk.max end
    sk.usados, sk.energia, sk.esgotado = 0, 1, false
    sk.recDesde, sk.saiuChao = agora, false
    aplicarEspera(sk, agora)
    sk.flash = agora + 700
    playSoundFrontEnd(43)
end
--#end

-- Repõe todas as cargas (pouso / devolução do combo)
local function encherSkill(sk, agora, semTravar)
    if not sk.inf then sk.cargas = sk.max end
    novoCiclo(sk, semTravar)
    sk.usados, sk.energia, sk.esgotado = 0, 1, false
    sk.recDesde, sk.saiuChao = agora, false
    aplicarEspera(sk, agora)
end

local function encerrarSkill(k)
    local sk = skill[k]
    if sk and mapaInteiro(sk.e) and sk.fim then
        local s = st[sk.e.id]
        if s then s.gasto = true end -- mapa inteiro com tempo: uma vez por vida
    end
    skill[k] = nil
end

local function podeUsar(sk, agora, recarga)
    if not sk or sk.bloq then return false end
    if not sk.inf and sk.cargas <= 0 then return false end
    if sk.espera and agora < sk.espera then return false end
    return agora - (sk.ult or 0) >= recarga
end

--#if combo
-- Depois de gastar `sk`: trava de novo (recarga "por outro script"), devolve as cargas do
-- parceiro (comboDevolver) e conta o progresso da skill do parceiro que espera por esta.
local function aoGastar(sk, agora, qtd)
    local e = sk.e
    if e.modoRecarga == "grupo" and comboAtivo(e) and not sk.inf and sk.cargas <= 0 then
        sk.bloq, sk.prog = true, 0
    end
    local o = skill[outraChave(chaveSkill(e))]
    if not (o and mesmoGrupo(o.e, e)) then return end
    if e.comboDevolver and comboAtivo(e) and not o.bloq then encherSkill(o, agora, true) end
    if o.bloq and comboAtivo(o.e) then
        -- novo ciclo do parceiro: a contagem recomeça (e a trava de 1 liberação por ciclo se solta)
        if o.cicloVisto ~= sk.ciclo then o.cicloVisto, o.prog = sk.ciclo, 0 end
        if o.cicloLib == sk.ciclo then return end -- já liberou neste ciclo
        o.prog = (o.prog or 0) + qtd
        local modo, ok = o.e.combo, false
        if modo == "usar" then ok = o.prog >= (tonumber(o.e.comboN) or 1)
        elseif modo == "carga" then ok = (sk.usados or 0) == (tonumber(o.e.comboCarga) or 1) -- a carga N acabou de disparar
        else ok = not sk.inf and sk.cargas <= 0 end -- "esgotar"
        if ok then liberarSkill(o, agora, sk.ciclo) end
    end
end
--#end
--#if !combo
--@ local function aoGastar() end
--#end

-- qtd > 1: cargas puladas (condição individual não batia) também se perdem
local function gastar(sk, agora, qtd)
    qtd = qtd or 1
    sk.ult = agora
    sk.recDesde, sk.saiuChao = agora, false -- recarga por tempo / ao pousar conta a partir daqui
    sk.usados = (sk.usados or 0) + qtd
    if not sk.inf then sk.cargas = max(0, sk.cargas - qtd) end
    aoGastar(sk, agora, qtd)
end

-- Índice (1..) da próxima carga a disparar
local function proximaCarga(sk) return (sk.usados or 0) + 1 end
--#if editor|hud
SMTR.proximaCarga = proximaCarga
--#end

local function condOk(cond, chao)
    if cond == "ar" then return not chao end
    if cond == "chao" then return chao end
    return true
end

-- Escolhe a carga a disparar conforme a condição de uso (chão / ar). Devolve n, qtd (cargas
-- consumidas) ou nil se nenhuma serve agora. Vale para Jump e Boost.
local function escolherCarga(sk, chao)
    local e = sk.e
    local n = proximaCarga(sk)
    if e.escala == "individual" then
        -- condição própria de cada carga: usa a próxima que bate (as anteriores puladas se perdem,
        -- ex.: Double Jump Clássico caindo de uma rampa sem ter pulado do chão usa direto a do ar)
        local ate = sk.inf and n or (n + sk.cargas - 1)
        for i = n, ate do
            if condOk(SMTR.condCarga(e, i), chao) then return i, i - n + 1 end
        end
        return nil
    end
    if not condOk(SMTR.condGlobal(e), chao) then return nil end
    return n, 1
end

-- Pulo: Ground Only / Air Only / Ground + Air (double / multi jump)
-- Aplica o impulso do pulo (vertical + frontal). dt = modo contínuo (Segurar): valores por segundo
local function aplicarPulo(v, e, mult, dt)
    local vx, vy, vz = getElementVelocity(v)
    local k = dt and (dt / 1000) or 1
    local push = (tonumber(e.empurrao) or 0) * mult * k
    local fx, fy = 0, 0
    if push ~= 0 then
        local m = getElementMatrix(v)
        fx, fy = m[2][1] * push, m[2][2] * push
    end
    local up = (tonumber(e.forca) or 0.35) * mult * k
    setElementVelocity(v, vx + fx, vy + fy, (dt and vz or max(vz, 0)) + up)
end

local function pular(v, agora)
    local sk = skill.jump
    if not sk then return end
    local e = sk.e
    if e.comportamento == "segurar" then return end -- contínuo: tratado por quadro
    if not podeUsar(sk, agora, max(0, tonumber(e.recarga) or 0)) then return end
    local n, qtd = escolherCarga(sk, isVehicleOnGround(v))
    if not n then return end
    if e.comportamento == "carregar" then
        sk.carregando, sk.carga, sk.nSel, sk.qtdSel = true, 0, n, qtd
        return
    end
    aplicarPulo(v, e, SMTR.multCarga(e, n))
    gastar(sk, agora, qtd)
    sk.tChao = agora + 350 -- o carro ainda "toca o chão" logo após pular: não recarrega na hora
    playSoundFrontEnd(44)
end

-- Carregável: soltar a tecla dispara o pulo proporcional à carga (mínimo = forcaMin)
local function pularSolto(v, agora)
    local sk = skill.jump
    if not (sk and sk.carregando) then return end
    sk.carregando = false
    local e = sk.e
    local frac = max((tonumber(e.forcaMin) or 0) / 100, sk.carga or 0)
    sk.carga = 0
    local n, qtd = sk.nSel or proximaCarga(sk), sk.qtdSel or 1
    sk.nSel, sk.qtdSel = nil, nil
    aplicarPulo(v, e, frac * SMTR.multCarga(e, n))
    gastar(sk, agora, qtd)
    sk.tChao = agora + 350
    playSoundFrontEnd(44)
end
--#end

--#if pulo
-- Pulo do marker azul (Origem = Marker): altura + impulso frontal, em qualquer situação
local function pularToque(e, v)
    local vx, vy, vz = getElementVelocity(v)
    local push = tonumber(e.empurrao) or 0
    local m = getElementMatrix(v)
    setElementVelocity(v, vx + m[2][1] * push, vy + m[2][2] * push, max(vz, 0) + (tonumber(e.forca) or 0.35))
    playSoundFrontEnd(44)
end
--#end

--#if skills
local function boostPressionado(v, agora)
    local sk = skill.boost
    if not sk then return end
    local e = sk.e
    local rec = max(150, tonumber(e.recarga) or 0)
    if not podeUsar(sk, agora, rec) then return end
    -- condição de uso (chão / ar): fora dela o boost nem dispara nem gasta carga
    local n, qtd = escolherCarga(sk, isVehicleOnGround(v))
    if not n then return end
    if e.comportamento == "carregar" then
        sk.carregando, sk.carga, sk.nSel, sk.qtdSel = true, 0, n, qtd
    elseif e.comportamento == "instantaneo" then
        do
            gastar(sk, agora, qtd)
            aplicarBoost(e, v, SMTR.multCarga(e, n), false, SMTR.dirCarga(e, n))
        end
    end
end

local function boostSolto(v, agora)
    local sk = skill.boost
    if not (sk and sk.carregando) then return end
    sk.carregando = false
    local frac = max(0.1, sk.carga or 0)
    sk.carga = 0
    local n, qtd = sk.nSel or proximaCarga(sk), sk.qtdSel or 1 -- carga escolhida ao apertar
    sk.nSel, sk.qtdSel = nil, nil
    gastar(sk, agora, qtd)
    aplicarBoost(sk.e, v, frac * SMTR.multCarga(sk.e, n), false, SMTR.dirCarga(sk.e, n))
    sk.tChao = agora + 350
end

-- Por quadro: cargas no chão, Hold (energia), Chargeable (barra) e fim do tempo
local function atualizarSkills(v, agora, dt, digitando)
    local noChao = isVehicleOnGround(v)
    for _, k in ipairs({ "jump", "boost" }) do
        local sk = skill[k]
        if sk then
            if sk.fim and agora >= sk.fim then
                encerrarSkill(k)
                playSoundFrontEnd(45)
                sk = nil
            elseif not filtroOk(sk.e, v) then
                encerrarSkill(k)
                sk = nil
            end
        end
        if sk then
            local e = sk.e
            -- "saiu do chão" = 200 ms no ar (solavanco na pista não conta como pouso)
            if noChao then sk.arDesde = nil
            else
                sk.arDesde = sk.arDesde or agora
                if agora - sk.arDesde >= 200 then sk.saiuChao = true end
            end
            if agora > (sk.tChao or 0) and (sk.usados or 0) > 0 and noChao then
                if sk.inf then
                    sk.usados = 0 -- ilimitado: a sequência de escala recomeça ao pousar
                    novoCiclo(sk)
                elseif e.modoRecarga == "pouso" and not sk.bloq and sk.saiuChao and (sk.cargas < sk.max or sk.energia < 1) then
                    -- "Ao pousar": só depois que o carro SAIU do chão e voltou (gastar no chão não recarrega)
                    encherSkill(sk, agora)
                end
            end
            -- "Por tempo": 1 carga volta a cada tempoRecarga ms desde o último gasto / recarga
            if e.modoRecarga == "tempo" and not sk.inf and not sk.bloq and sk.cargas < sk.max
                and agora - (sk.recDesde or 0) >= (tonumber(e.tempoRecarga) or 3000) then
                sk.cargas = sk.cargas + 1
                aplicarEspera(sk, agora)
                sk.usados = sk.cargas >= sk.max and 0 or max(0, (sk.usados or 0) - 1)
                if sk.cargas >= sk.max then novoCiclo(sk) end
                sk.recDesde = agora
            end
        end
    end
    for _, kk in ipairs({ "jump", "boost" }) do
    local sk = skill[kk]
    if sk then
    local e = sk.e
    if e.comportamento == "segurar" then
        local segurando = not digitando and not SMTR.ouvindoTecla and getKeyState(e.teclaNome)
        if sk.espera and agora < sk.espera then segurando = false end -- delay após recarregar
        if sk.esgotado and not segurando and sk.energia >= 0.25 then sk.esgotado = false end
        -- Hold: a condição de uso (chão / ar) da próxima carga precisa valer enquanto segura
        local condOkHold = condOk(SMTR.condCarga(e, proximaCarga(sk)), noChao)
        if segurando and condOkHold and not sk.bloq and not sk.esgotado and sk.energia > 0 and (sk.inf or sk.cargas > 0) then
            if not sk.segurando then playSoundFrontEnd(42) end
            sk.segurando = true
            local n = proximaCarga(sk)
            if kk == "jump" then aplicarPulo(v, e, SMTR.multCarga(e, n), dt)
            else aplicarBoost(e, v, dt / 1000 * SMTR.multCarga(e, n), true, SMTR.dirCarga(e, n)) end
            sk.energia = max(0, sk.energia - dt / (e.energia * 1000))
            if sk.energia <= 0 then
                sk.esgotado = true
                gastar(sk, agora) -- barra zerada = 1 carga gasta
                -- ainda há cargas: a próxima barra já vem cheia (solte e segure de novo)
                if not sk.inf and sk.cargas > 0 and not sk.bloq then sk.energia = 1 end
            end
        else
            if sk.segurando and not sk.esgotado then sk.ult, sk.recDesde = agora, agora end
            sk.segurando = false
            -- A barra só se refaz sozinha conforme o Modo de Recarga
            local espera = max(0, tonumber(e.recarga) or 0)
            local regenOk = false
            if sk.bloq then regenOk = false
            elseif e.modoRecarga == "tempo" then regenOk = agora - (sk.ult or 0) >= max(espera, tonumber(e.tempoRecarga) or 0)
            elseif e.modoRecarga == "pouso" then regenOk = isVehicleOnGround(v) and agora - (sk.ult or 0) >= espera end
            if regenOk then sk.energia = min(1, sk.energia + dt / (e.regen * 1000)) end
        end
    elseif e.comportamento == "carregar" and sk.carregando then
        if digitando or not getKeyState(e.teclaNome) then
            if kk == "jump" then pularSolto(v, agora) else boostSolto(v, agora) end -- soltou sem o evento chegar (foco / chat)
        else
            sk.carga = min(1, (sk.carga or 0) + dt / e.tempoCarga)
        end
    end
    end
    end
end
--#end

--#if wallride
local function raio(v, x, y, z, dx, dy, dz, alcance)
    local hit, hx, hy, hz, _, nx, ny, nz = processLineOfSight(x, y, z, x + dx * alcance, y + dy * alcance, z + dz * alcance,
        true, false, false, true, false, false, false, false, v)
    if hit and nx then return getDistanceBetweenPoints3D(x, y, z, hx, hy, hz), nx, ny, nz end
end

local function gravidadeWallRide(e, s, v, px, py, pz, agora)
    local alcance = tonumber(e.distancia) or 4
    local forca = tonumber(e.forca) or 1
    local m = getElementMatrix(v)
    local dir, cima = m[1], m[3]
    local melhor
    for _, sinal in ipairs({ 1, -1 }) do
        local d, nx, ny, nz = raio(v, px, py, pz, dir[1] * sinal, dir[2] * sinal, dir[3] * sinal, alcance)
        if d and (not melhor or d < melhor[1]) then melhor = { d, nx, ny, nz } end
    end
    if not melhor then
        local d, nx, ny, nz = raio(v, px, py, pz, -cima[1], -cima[2], -cima[3], alcance * 1.5)
        if d then melhor = { d, nx, ny, nz } end
    end
    if melhor then
        s.grav, s.tGrav = { -melhor[2] * forca, -melhor[3] * forca, -melhor[4] * forca }, agora
    elseif s.grav and agora - (s.tGrav or 0) > 350 then
        s.grav = nil
    end
    return s.grav
end
--#end

--#if aircontrol
-- Air Control Assist: rotação aérea pelos controles (W/S = arfagem, A/D = rolagem)
local function controleAereo(e, v, dt)
    if e.soNoAr ~= false and isVehicleOnGround(v) then return end
    local function cs(c) return getPedControlState(localPlayer, c) and 1 or 0 end
    local frente = max(cs("accelerate"), cs("steer_forward"))
    local tras = max(cs("brake_reverse"), cs("steer_back"))
    local esq, dir = cs("vehicle_left"), cs("vehicle_right")
    local p, r = tras - frente, dir - esq
    local m = getElementMatrix(v)
    local ax, ay, az = getElementAngularVelocity(v)
    local k = 0.0022 * (tonumber(e.forca) or 1) * (dt / 16.6)
    ax = ax + m[1][1] * p * k + m[2][1] * r * k
    ay = ay + m[1][2] * p * k + m[2][2] * r * k
    az = az + m[1][3] * p * k + m[2][3] * r * k
    if e.estabilizar ~= false and p == 0 and r == 0 then
        local damp = max(0, 1 - 0.035 * (tonumber(e.forca) or 1) * (dt / 16.6))
        ax, ay, az = ax * damp, ay * damp, az * damp
    end
    setElementAngularVelocity(v, ax, ay, az)
end
--#end

--#if zona
local function estaDentro(e, s, ator, px, py, pz)
    if usaMarker(e) then return s.marker and isElementWithinMarker(ator, s.marker) or false end
    return dentroZona(e, px, py, pz)
end
--#end

--#if ancoras
-- [[ ÂNCORAS: visíveis/clicáveis só editando com o Modo Edição MMST ligado ]]
local function atualizarAncoras(editando)
--#if editor
    local mostrar = EMBUTIDO and editando and SMTR.mostrarAncoras
--#end
--@     local mostrar = false
    local estado = mostrar and "v" or "h"
    for _, e in ipairs(SMTR.elementos) do
        if type(e.anc) == "table" then
            for _, id in pairs(e.anc) do
                local o = type(id) == "string" and getElementByID(id)
                if o and ancEstado[o] ~= estado then
                    ancEstado[o] = estado
                    setElementAlpha(o, mostrar and 255 or 0)
                    setElementCollisionsEnabled(o, mostrar and true or false)
                end
            end
        end
    end
end
--#end

--#if ambiente
-- [[ AMBIENTE: clima / hora / céu / água / nuvens ]]
-- ambOriginal guarda o que o jogo tinha ANTES e o que mudamos, para restaurar só isso.
local function aplicarAmbienteExtra(a)
    local o = ambOriginal
    if not o then return end
    if a.ceuOn then
        local t, b = a.ceuTopo or { 70, 130, 200 }, a.ceuBase or { 170, 210, 255 }
        setSkyGradient(t[1], t[2], t[3], b[1], b[2], b[3])
        o.ceu = true
    elseif o.ceu then
        resetSkyGradient()
        o.ceu = false
    end
    if a.aguaOn then
        local w = a.agua or { 30, 100, 160 }
        setWaterColor(w[1], w[2], w[3], math.max(0, math.min(255, tonumber(a.aguaA) or 200)))
        o.agua = true
    elseif o.agua then
        resetWaterColor()
        o.agua = false
    end
    if a.nuvens == "ligar" or a.nuvens == "desligar" then
        setCloudsEnabled(a.nuvens == "ligar")
        o.nuvensMud = true
    elseif o.nuvensMud then
        if o.nuvens ~= nil then setCloudsEnabled(o.nuvens) end
        o.nuvensMud = false
    end
end

local function restaurarAmbiente()
    local o = ambOriginal
    if not o then return end
    setWeather(o[1])
    setTime(o[2], o[3])
    if o.ceu then resetSkyGradient() end
    if o.agua then resetWaterColor() end
    if o.nuvensMud and o.nuvens ~= nil then setCloudsEnabled(o.nuvens) end
    ambOriginal, SMTR._ambAtual = nil, nil
end
--#end

-- [[ LOOP PRINCIPAL ]]
-- Cada mecânica é um bloco "if t == ..." independente (o EXPORTAR mantém só os que o mapa usa).
-- Mapa só com markers / texto / partículas nem precisa deste loop (fica de fora do export).
--#if zona|moving|rotating|skills
--#if editor
local ultimaAnc = 0
--#end
--#if skills|aircontrol|editor
local ultimoFrame = getTickCount()
--#end
addEventHandler("onClientPreRender", root, function()
    local els = SMTR.elementos
    local agora = getTickCount()
--#if skills|aircontrol|editor
    local dt = min(100, agora - ultimoFrame)
    ultimoFrame = agora
--#end
    if #els == 0 then return end
--#if editor|ambiente
    local editando = editorEditando()
--#end
    local v = veiculoLocal()
    local ator = v or localPlayer
    local px, py, pz = getElementPosition(ator)

--#if editor
    -- âncoras aparecem / somem com o Modo Edição (no mapa exportado: escondidas uma vez ao carregar)
    if agora - ultimaAnc > 400 then
        ultimaAnc = agora
        atualizarAncoras(editando)
    end
--#end

--#if grav
    local gravDesejada, novoDono = nil, nil
--#end
--#if slowmo
    local velDesejada = nil
--#end
--#if ambiente
    local ambDesejado = nil
--#end
--#if camera
    local camDesejada = nil
--#end
--#if skills
    local mapaSkill = { jump = nil, boost = nil } -- 1ª skill de mapa inteiro válida para este veículo
--#end
    for _, e in ipairs(els) do
        local s = st[e.id]
        local t = e.tipo
--#if skills
        if s and mapaInteiro(e) then
            local k = chaveSkill(e)
            if v and not mapaSkill[k] and not s.gasto and filtroOk(e, v) then mapaSkill[k] = e end
        elseif s then
--#end
--#if !skills
--@         if s then
--#end
--#if moving
            if t == "moving" or t == "movingvehicle" then atualizarMovel(e, s, agora, px, py, pz, v) end
--#end
--#if rotating
            if t == "rotating" then atualizarRot(e, s, agora) end
--#end
--#if ambiente
            if t == "ambiente" and e.global and not editando then ambDesejado = e end
--#end
--#if zona
            local zonaFrame = ZONA[t] and not (t == "ambiente" and e.global) and not ((t == "boost" or t == "airjump") and usaMarker(e))
--#if editor
            if zonaFrame and not (SO_JOGANDO[t] and editando) then
--#end
--#if !editor
--@             if zonaFrame then
--#end
                local ok = v and filtroOk(e, v) or (not v and A_PE[t] and filtroOk(e, nil))
                local dentro = ok and estaDentro(e, s, ator, px, py, pz) or false
                local entrou = dentro and not s.dentro
--#if teleport
                if t == "teleport" and entrou and agora - (s.ultimo or 0) > COOLDOWN_TELEPORTE then
                    s.ultimo = agora
                    teleportar(e, ator)
                    dentro = false
                end
--#end
--#if pad
                -- pad clássico (Boost sem "Skill na tecla"): impulso ao entrar
                if t == "boost" and not usaMarker(e) and not e.tecla and dentro and v
                    and entrou and agora - (s.ultimo or 0) > (tonumber(e.recarga) or 0) then
                    s.ultimo = agora
                    aplicarBoost(e, v)
                end
--#end
--#if skills
                if t == "boost" and not usaMarker(e) and e.tecla then
                    if dentro and v and entrou then ativarSkill(e, agora) end
                    if not dentro and e.soDentro and skill.boost and skill.boost.e == e then encerrarSkill("boost") end
                end
                if t == "airjump" and not usaMarker(e) then
                    if entrou then ativarSkill(e, agora) end
                    if not dentro and e.soDentro and skill.jump and skill.jump.e == e then encerrarSkill("jump") end
                end
--#end
--#if gravity
                if t == "gravity" and dentro then
                    local g = e.grav or { 0, 0, -0.3 }
                    gravDesejada, novoDono = { g[1], g[2], g[3] }, e.id
                end
--#end
--#if wallride
                if t == "wallride" then
                    if dentro then
                        local g = gravidadeWallRide(e, s, v, px, py, pz, agora)
                        if g then gravDesejada, novoDono = g, e.id end
                    else
                        s.grav = nil
                    end
                end
--#end
--#if aircontrol
                if t == "aircontrol" and dentro then controleAereo(e, v, dt) end
--#end
--#if slowmo
                if t == "slowmo" and dentro then velDesejada = max(0.05, min(2, tonumber(e.velocidade) or 0.5)) end
--#end
--#if ambiente
                if t == "ambiente" and dentro then ambDesejado = e end
--#end
--#if camera
                if t == "camera" and dentro then camDesejada = e end
--#end
                s.dentro = dentro
            end
--#end
        end
    end

--#if skills
    -- Skills: zona tem prioridade; sem skill de zona, vale a de mapa inteiro
    if v then
        for k, e in pairs(mapaSkill) do
            if not skill[k] then ativarSkill(e, agora, true) end
        end
        atualizarSkills(v, agora, dt, guiGetInputEnabled() or isChatBoxInputActive() or isConsoleActive())
    end
--#end

--#if grav
    -- Gravidade do veículo
    if v then
        if gravDesejada then
            setVehicleGravity(v, gravDesejada[1], gravDesejada[2], gravDesejada[3])
            donoGrav = novoDono
        elseif donoGrav then
            setVehicleGravity(v, 0, 0, -1)
            donoGrav = nil
        end
    else
        donoGrav = nil
    end
--#end

--#if slowmo
    -- Câmera lenta
    if velDesejada then
        velOriginal = velOriginal or getGameSpeed()
        if abs(getGameSpeed() - velDesejada) > 0.001 then setGameSpeed(velDesejada) end
    elseif velOriginal then
        setGameSpeed(velOriginal)
        velOriginal = nil
    end
--#end

--#if ambiente
    -- Clima / hora
    if ambDesejado then
        if not ambOriginal then
            local h, m = getTime()
            ambOriginal = { getWeather(), h, m, nuvens = getCloudsEnabled() }
        end
        if ambDesejado ~= SMTR._ambAtual or agora - (SMTR._ambT or 0) > 1000 then
            SMTR._ambAtual, SMTR._ambT = ambDesejado, agora
            setWeather(math.floor(tonumber(ambDesejado.clima) or 0))
            setTime(math.floor(tonumber(ambDesejado.hora) or 12), math.floor(tonumber(ambDesejado.minuto) or 0))
            aplicarAmbienteExtra(ambDesejado)
        end
    elseif ambOriginal then
        restaurarAmbiente()
    end
--#end

--#if camera
    -- Câmera fixa
    if camDesejada and camDesejada.cam then
        local cp = camDesejada.cam
        local lx, ly, lz
        if camDesejada.olhar == "fixo" then
            local r = camDesejada.camr or { 0, 0, 0 }
            local f = SMTR.matrizRot(r[1], r[2], r[3])[2]
            lx, ly, lz = cp[1] + f[1] * 10, cp[2] + f[2] * 10, cp[3] + f[3] * 10
        else
            lx, ly, lz = px, py, pz
        end
        setCameraMatrix(cp[1], cp[2], cp[3], lx, ly, lz)
        local tremor = math.max(0, math.min(255, math.floor(tonumber(camDesejada.shake) or 0)))
        if tremor ~= (SMTR._tremor or 0) then
            SMTR._tremor = tremor
            setCameraShakeLevel(tremor)
        end
        camAtiva = true
    elseif camAtiva then
        setCameraShakeLevel(0)
        SMTR._tremor = 0
        setCameraTarget(localPlayer)
        camAtiva = false
    end
--#end
end)
--#end

--#if marker
-- [[ MARKER AZUL (Jump / Boost por toque) ]]
-- Impulso na hora em que o veículo encosta: sem tecla e sem cargas (intervalo mínimo 250 ms)
addEventHandler("onClientMarkerHit", resourceRoot, function(el, mesmaDim)
    local e = donoMarker[source]
    if not e or not mesmaDim then return end
    local v = veiculoLocal()
    if not v or (el ~= v and el ~= localPlayer) or not filtroOk(e, v) then return end
    local s, agora = st[e.id], getTickCount()
    if not s or agora - (s.ultimo or 0) <= max(250, tonumber(e.recarga) or 0) then return end
    s.ultimo = agora
    if e.tipo == "boost" then aplicarBoost(e, v) else pularToque(e, v) end
end)
--#end

--#if elementos
-- Markers, efeitos e veículos criados aqui acompanham a dimensão / interior do jogador
local function seguirJogador()
    local dim, int = getElementDimension(localPlayer), getElementInterior(localPlayer)
    for _, s in pairs(st) do
        for _, el in ipairs({ s.marker, s.fx, s.veh, s.helper }) do
            if isElement(el) then setElementDimension(el, dim); setElementInterior(el, int) end
        end
    end
end
addEventHandler("onClientElementDimensionChange", localPlayer, function() setTimer(seguirJogador, 50, 1) end, false)
addEventHandler("onClientElementInteriorChange", localPlayer, function() setTimer(seguirJogador, 50, 1) end, false)
--#end

--#if skills
-- [[ TECLAS DAS SKILLS ]]
-- Tecla por elemento (onClientKey, sem bindKey fixo). Repetição do teclado é ignorada.
local teclaPresa = {}
addEventHandler("onClientKey", root, function(k, press)
    if not press then
        local estava = teclaPresa[k]
        teclaPresa[k] = nil
        if not estava then return end
    elseif teclaPresa[k] then
        return
    else
        teclaPresa[k] = true
    end
    if SMTR.ouvindoTecla then return end
    if guiGetInputEnabled() or isChatBoxInputActive() or isConsoleActive() or isMainMenuActive() then return end
    local v = veiculoLocal()
    if not v then return end
    local agora = getTickCount()
    local j, b = skill.jump, skill.boost
    if press then
        if j and k == j.e.teclaNome then pular(v, agora) end
        if b and k == b.e.teclaNome then boostPressionado(v, agora) end
    else
        if j and k == j.e.teclaNome then pularSolto(v, agora) end
        if b and k == b.e.teclaNome then boostSolto(v, agora) end
    end
end)

local function zerarSkills() skill.jump, skill.boost = nil, nil end
local function novaVida()
    zerarSkills()
    for _, s in pairs(st) do s.gasto = nil end
end
addEventHandler("onClientPlayerWasted", localPlayer, novaVida)
addEventHandler("onClientPlayerSpawn", localPlayer, novaVida)
addEventHandler("onClientPlayerVehicleExit", localPlayer, zerarSkills)
--#end

--#if hud
-- [[ HUD DAS SKILLS ]]
local SW, SH = guiGetScreenSize()
local ESC_HUD = math.max(0.85, math.min(1.6, SH / 900))
local function U(n) return math.floor(n * ESC_HUD + 0.5) end
local FUNDO, FUNDO2, LARANJA = tocolor(14, 17, 23, 215), tocolor(32, 37, 49, 230), { 255, 122, 0 }
local TEXTO, SUAVE = tocolor(236, 239, 245), tocolor(140, 148, 165)
local function laranja(a) return tocolor(LARANJA[1], LARANJA[2], LARANJA[3], a or 255) end

-- Uma linha da HUD: faixa laranja, rótulo, chip da tecla, cargas/valor à direita, barra embaixo
-- bloq = aguardando o combo do outro script (faixa vermelha) · flash = 0..1 (acabou de liberar)
local VERMELHO = { 255, 90, 70 }
local function linhaSkill(x, y, w, h, rotulo, tecla, valor, frac, pips, restante, pronto, bloq, flash)
    dxDrawRectangle(x, y, w, h, FUNDO)
    if flash and flash > 0 then dxDrawRectangle(x, y, w, h, laranja(math.floor(110 * flash))) end
    dxDrawRectangle(x, y, U(3), h, bloq and tocolor(VERMELHO[1], VERMELHO[2], VERMELHO[3], 230) or laranja(pronto and 255 or 110))
    local tx = x + U(10)
    dxDrawText(rotulo, tx, y, tx + U(90), y + h - U(3), pronto and TEXTO or SUAVE, ESC_HUD, "default-bold", "left", "center")
    tx = tx + dxGetTextWidth(rotulo, ESC_HUD, "default-bold") + U(8)
    local tt = tostring(tecla or ""):upper()
    local cw = dxGetTextWidth(tt, ESC_HUD * 0.9, "default") + U(10)
    dxDrawRectangle(tx, y + U(5), cw, h - U(12), FUNDO2)
    dxDrawText(tt, tx, y + U(5), tx + cw, y + h - U(7), laranja(220), ESC_HUD * 0.9, "default", "center", "center")
    local vx0 = tx + cw + U(8) -- o texto do valor pode ocupar tudo até a direita (ex.: BLOQUEADO (...))
    local dx = x + w - U(10)
    if restante then
        local rt = ("%.1fs"):format(math.max(0, restante / 1000))
        dxDrawText(rt, dx - U(60), y, dx, y + h - U(3), restante < 3000 and tocolor(255, 90, 70) or SUAVE, ESC_HUD * 0.9, "default", "right", "center")
        dx = dx - dxGetTextWidth(rt, ESC_HUD * 0.9, "default") - U(8)
    end
    if pips then -- barrinhas de carga: 1ª à esquerda, altura = força da carga, a próxima brilha
        local n, cheios, alt = pips[1], pips[2], pips.alt
        local pw, gap, hMax = U(5), U(3), h - U(11)
        local prox = n - cheios + 1
        for i = n, 1, -1 do
            dx = dx - pw
            local bh = math.max(U(4), math.floor(hMax * (alt and alt[i] or 1) + 0.5))
            local cor
            if i < prox then cor = tocolor(60, 66, 82, 230)
            elseif i == prox then cor = pronto and tocolor(255, 236, 200, 255) or laranja(200)
            else cor = laranja(170) end
            dxDrawRectangle(dx, y + U(4) + (hMax - bh), pw, bh, cor)
            dx = dx - gap
        end
        dx = dx - U(4)
    end
    if valor then
        local cor = bloq and tocolor(VERMELHO[1], VERMELHO[2], VERMELHO[3]) or (pronto and TEXTO or SUAVE)
        dxDrawText(valor, vx0, y, dx, y + h - U(3), cor, ESC_HUD * (bloq and 0.9 or 1), "default-bold", "right", "center", true)
    end
    if frac then
        dxDrawRectangle(x + U(3), y + h - U(3), w - U(3), U(3), tocolor(40, 45, 58, 230))
        local cb = bloq and tocolor(VERMELHO[1], VERMELHO[2], VERMELHO[3], 235) or laranja(235)
        dxDrawRectangle(x + U(3), y + h - U(3), (w - U(3)) * math.max(0, math.min(1, frac)), U(3), cb)
    end
end

--#if combo
-- Texto e progresso (0..1) da skill bloqueada esperando o combo do parceiro.
-- Ex.: BOOST: BLOQUEADO (USE 2 PULOS) / LOCKED (USE 2 JUMPS) · (ESGOTE OS PULOS) / (EMPTY THE JUMPS)
local function textoBloqueio(sk, pt)
    local e = sk.e
    local par = SMTR.parDe(e)
    local parJump = par and par.tipo == "airjump"
    local o = skill[outraChave(chaveSkill(e))]
    local nomeP = pt and (parJump and "PULO" or "BOOST") or (parJump and "JUMP" or "BOOST")
    -- já liberou neste ciclo do parceiro: espera ele recarregar (pouso / reentrar...) e recomeçar
    if o and sk.cicloLib and sk.cicloLib == o.ciclo and mesmoGrupo(o.e, e) then
        return pt and "BLOQUEADO (PRÓXIMO CICLO)" or "LOCKED (NEXT CYCLE)", 0
    end
    if e.combo == "carga" then
        local n = max(1, tonumber(e.comboCarga) or 1)
        local txt = (pt and "BLOQUEADO (USE A CARGA %d DO %s)" or "LOCKED (USE CHARGE %d OF %s)"):format(n, nomeP)
        return txt, o and min(1, (o.usados or 0) / n) or 0
    end
    if e.combo == "usar" then
        local falta = max(1, (tonumber(e.comboN) or 1) - (sk.prog or 0))
        local nome
        if pt then nome = parJump and (falta == 1 and "PULO" or "PULOS") or (falta == 1 and "BOOST" or "BOOSTS")
        else nome = parJump and (falta == 1 and "JUMP" or "JUMPS") or (falta == 1 and "BOOST" or "BOOSTS") end
        local txt = (pt and "BLOQUEADO (USE %d %s)" or "LOCKED (USE %d %s)"):format(falta, nome)
        return txt, (sk.prog or 0) / max(1, tonumber(e.comboN) or 1)
    end
    local txt
    if pt then txt = parJump and "BLOQUEADO (ESGOTE OS PULOS)" or "BLOQUEADO (ESGOTE OS BOOSTS)"
    else txt = parJump and "LOCKED (EMPTY THE JUMPS)" or "LOCKED (EMPTY THE BOOSTS)" end
    local frac = 0
    if o and mesmoGrupo(o.e, e) and not o.inf and o.max > 0 then frac = 1 - o.cargas / o.max end
    return txt, frac
end
--#end
--#if !combo
--@ local function textoBloqueio() return "", 0 end
--#end

-- Barrinhas: altura relativa à força de cada carga (escala uniforme = todas iguais)
local function pipsSkill(sk)
    if sk.inf then return nil end
    local e, alt, maior = sk.e, {}, 0
    for i = 1, sk.max do
        alt[i] = SMTR.multCarga(e, i)
        maior = max(maior, alt[i])
    end
    for i = 1, sk.max do alt[i] = 0.35 + 0.65 * alt[i] / max(0.001, maior) end
    return { sk.max, sk.cargas, alt = alt }
end

-- " [65%]" da próxima carga (só quando a escala não é uniforme) + condição individual do Jump
local COND_HUD = { PT = { chao = "CHÃO", ar = "AR" }, EN = { chao = "GND", ar = "AIR" } }
local function infoCarga(sk, pt)
    local e = sk.e
    if e.escala == "uniforme" or (not sk.inf and sk.cargas <= 0) then return "" end
    local n = SMTR.proximaCarga(sk)
    local txt = math.floor(SMTR.multCarga(e, n) * 100 + 0.5) .. "%"
    if e.escala == "individual" then
        local c = COND_HUD[pt and "PT" or "EN"][SMTR.condCarga(e, n)]
        if c then txt = txt .. " " .. c end
    end
    return " [" .. txt .. "]"
end

local function desenharHudSkills()
    local j, b = skill.jump, skill.boost
    -- "Exibir HUD na tela" desligado na skill: a linha dela não aparece
    if j and j.e.hud == false then j = nil end
    if b and b.e.hud == false then b = nil end
    if not (j or b) then return end
    local agora = getTickCount()
    local pt = getElementData(localPlayer, "hub:lang") == "PT"
    local w, h = U(320), U(26)
    local x = (SW - w) / 2
    local y = SH * 0.80
    local function flashDe(sk) return sk.flash and agora < sk.flash and (sk.flash - agora) / 700 or nil end
    if j then
        local e = j.e
        if j.bloq then
            local txt, frac = textoBloqueio(j, pt)
            linhaSkill(x, y, w, h, pt and "PULO:" or "JUMP:", e.teclaNome, txt, frac, nil, j.fim and (j.fim - agora), false, true)
        else
            local esperaMs = j.espera and (j.espera - agora) or 0
            local pronto = (j.inf or j.cargas > 0) and agora - (j.ult or 0) >= (tonumber(e.recarga) or 0) and esperaMs <= 0
            local valor = (j.inf and "INF" or (j.cargas .. "/" .. j.max)) .. infoCarga(j, pt)
            if esperaMs > 0 then
                valor = (pt and "AGUARDE " or "WAIT ") .. string.format("%.1fs", esperaMs / 1000)
            end
            local pips = pipsSkill(j)
            local frac = (j.fim and j.dur > 0) and ((j.fim - agora) / j.dur) or nil
            -- recarga por tempo: a barra mostra quanto falta para a próxima carga voltar
            if not frac and e.modoRecarga == "tempo" and not j.inf and j.cargas < j.max then
                frac = min(1, (agora - (j.recDesde or 0)) / max(1, tonumber(e.tempoRecarga) or 3000))
            end
            local temCargaJ = j.inf or j.cargas > 0
            if e.comportamento == "segurar" then
                frac = j.energia
                pronto = temCargaJ and not j.esgotado and j.energia > 0 and esperaMs <= 0
                if esperaMs <= 0 then
                    valor = (j.segurando and (pt and "ATIVO" or "ON") or (math.floor(j.energia * 100 + 0.5) .. "%"))
                        .. ((j.segurando or not temCargaJ) and "" or infoCarga(j, pt))
                end
            elseif e.comportamento == "carregar" and j.carregando then
                frac, pronto = j.carga, true
                valor = math.floor((j.carga or 0) * 100 + 0.5) .. "%"
            elseif e.comportamento == "carregar" and pronto then
                valor = (pt and "SEGURE" or "HOLD") .. infoCarga(j, pt)
            end
            if esperaMs > 0 then frac, pips = min(1, esperaMs / max(1, tonumber(e.postRechargeDelay) or 1)), nil end
            linhaSkill(x, y, w, h, pt and "PULO:" or "JUMP:", e.teclaNome, valor, frac, pips, j.fim and (j.fim - agora), pronto, false, flashDe(j))
        end
        y = y + h + U(4)
    end
    if b and b.bloq then
        local txt, frac = textoBloqueio(b, pt)
        linhaSkill(x, y, w, h, "BOOST:", b.e.teclaNome, txt, frac, nil, b.fim and (b.fim - agora), false, true)
    elseif b then
        local e = b.e
        local rec = max(150, tonumber(e.recarga) or 0)
        local temCarga = b.inf or b.cargas > 0
        local frac, valor, pronto
        if e.comportamento == "segurar" then
            frac = b.energia
            pronto = temCarga and not b.esgotado and b.energia > 0
            valor = b.segurando and (pt and "ATIVO" or "ON") or (math.floor(b.energia * 100 + 0.5) .. "%")
        elseif e.comportamento == "carregar" and b.carregando then
            frac, pronto = b.carga, true
            valor = math.floor((b.carga or 0) * 100 + 0.5) .. "%"
        else
            frac = min(1, (agora - (b.ult or 0)) / rec)
            pronto = temCarga and frac >= 1
            if pronto then
                valor = e.comportamento == "carregar" and (pt and "SEGURE" or "HOLD") or (pt and "PRONTO" or "READY")
            end
            -- sem carga e recarga por tempo: a barra mostra a volta da próxima carga
            if not temCarga and e.modoRecarga == "tempo" then
                frac = min(1, (agora - (b.recDesde or 0)) / max(1, tonumber(e.tempoRecarga) or 3000))
            end
        end
        if not temCarga then
            -- diz COMO a carga volta (Modo de Recarga)
            local m = e.modoRecarga
            if m == "tempo" then valor = pt and "RECARREGANDO" or "RECHARGING"
            elseif m == "pouso" then valor = pt and "SEM CARGA (POUSE)" or "EMPTY (LAND)"
            elseif m == "reentrar" then
                if mapaInteiro(e) then valor = pt and "SEM CARGA" or "EMPTY"
                else valor = pt and "SEM CARGA (REENTRE)" or "EMPTY (RE-ENTER)" end
            else valor = pt and "SEM CARGA" or "EMPTY" end
        elseif not b.carregando and not b.segurando then
            local info = infoCarga(b, pt)
            valor = valor and (valor .. info) or (info:gsub("^ ", ""))
        end
        local pips = pipsSkill(b)
        -- tempo limitado: barra mostra o tempo só quando não há outra barra útil
        linhaSkill(x, y, w, h, "BOOST:", e.teclaNome, valor, frac, pips, b.fim and (b.fim - agora), pronto, false, flashDe(b))
    end
end

--#end

--#if text3d|hud
addEventHandler("onClientRender", root, function()
--#if text3d
    -- Texto 3D
    local cx, cy, cz = getCameraMatrix()
    for _, e in ipairs(SMTR.elementos) do
        if e.tipo == "text3d" and e.c and e.texto and e.texto ~= "" then
            local c = e.c
            local dist = getDistanceBetweenPoints3D(cx, cy, cz, c[1], c[2], c[3])
            local maxD = tonumber(e.distancia) or 60
            if dist < maxD then
                local sx, sy = getScreenFromWorldPosition(c[1], c[2], c[3], 0.06)
                if sx then
                    local k = (tonumber(e.tamTexto) or 2) * (e.esc or 1) * max(0.25, 1 - dist / maxD)
                    local cor = e.cor or { 255, 255, 255 }
                    local a = math.floor(255 * min(1, (maxD - dist) / (maxD * 0.2)))
                    dxDrawText(e.texto, sx + 2, sy + 2, sx + 2, sy + 2, tocolor(0, 0, 0, a * 0.8), k, "default-bold", "center", "center")
                    dxDrawText(e.texto, sx, sy, sx, sy, tocolor(cor[1] or 255, cor[2] or 255, cor[3] or 255, a), k, "default-bold", "center", "center")
                end
            end
        end
    end
--#end
--#if hud
    if not veiculoLocal() then return end
    desenharHudSkills()
--#end
end)
--#end

-- [[ CARGA / DESCARGA ]]
-- (no mapa exportado o MTA já destrói markers / efeitos / veículos ao parar o resource: aqui só
-- se desfaz o que mexe no jogo - objeto animado, gravidade, velocidade, clima, câmera)
--#if editor|objeto|grav|slowmo|ambiente|camera
local function descarregar()
--#if editor|objeto
    for _, s in pairs(st) do
--#if objeto
        if s.ativo then restaurar(s) end
--#end
--#if editor
        if s.marker and isElement(s.marker) then destroyElement(s.marker) end
        if s.fx and isElement(s.fx) then destroyElement(s.fx) end
        if s.veh and isElement(s.veh) then destroyElement(s.veh) end
        if s.helper and isElement(s.helper) then destroyElement(s.helper) end
--#end
    end
--#end
--#if editor
    st = {}
--#end
--#if grav
    local v = veiculoLocal()
    if v and donoGrav then setVehicleGravity(v, 0, 0, -1) end
    donoGrav = nil
--#end
--#if slowmo
    if velOriginal then setGameSpeed(velOriginal) end
    velOriginal = nil
--#end
--#if ambiente
    restaurarAmbiente()
    SMTR._ambAtual = nil
--#end
--#if camera
    if camAtiva then setCameraShakeLevel(0); setCameraTarget(localPlayer) end
    camAtiva, SMTR._tremor = false, 0
--#end
end
--#end

--#if editor
-- Âncoras escondidas voltam ao normal (ex.: MMST parado com o Map Editor aberto)
local function restaurarAncoras()
    if not EMBUTIDO then return end
    for o in pairs(ancEstado) do
        if isElement(o) then setElementAlpha(o, 255); setElementCollisionsEnabled(o, true) end
    end
    ancEstado = {}
end
--#end

function SMTR.carregar(lista)
--#if editor
    -- Editar no painel recarrega tudo: skills e "já dentro da zona" sobrevivem pelo id
    local antes = {}
    for id, s in pairs(st) do antes[id] = { dentro = s.dentro, gasto = s.gasto } end
    descarregar()
--#end
    SMTR.elementos = {}
    for _, e in ipairs(type(lista) == "table" and lista or {}) do
        if type(e) == "table" and e.tipo ~= "ring" then SMTR.elementos[#SMTR.elementos + 1] = e end -- "ring" (removido): ignora
    end
--#if ancoras
    ancEstado = {}
--#end
--#if marker
    donoMarker = {}
--#end
    local dim = getElementDimension(localPlayer)
    for _, e in ipairs(SMTR.elementos) do
        if type(e) == "table" and e.id then
--#if legado|skills
            SMTR.normalizar(e)
--#end
            local s = { fase = "parado" }
--#if editor
            if antes[e.id] then s.dentro, s.gasto = antes[e.id].dentro, antes[e.id].gasto end
--#end
            st[e.id] = s
--#if marker
            if usaMarker(e) and e.c and (e.tipo == "airjump" or e.tipo == "boost") then
                -- Jump / Boost por toque: marker redondo azul, visível no editor e no mapa exportado
                s.marker = createMarker(e.c[1], e.c[2], e.c[3], "corona", (tonumber(e.mkTam) or 3) * (e.esc or 1), 0, 0, 255, 255)
                donoMarker[s.marker] = e
            end
--#end
--#if cilindro
            local c = CORES[e.tipo] or { 255, 255, 255 }
            if usaMarker(e) and e.c and e.tipo == "teleport" then
                s.marker = createMarker(e.c[1], e.c[2], e.c[3], "cylinder", (tonumber(e.mkTam) or 3) * (e.esc or 1), c[1], c[2], c[3], 110)
            elseif (e.tipo == "moving" or e.tipo == "movingvehicle") and e.gatilho == "marker" and e.mk then
                s.marker = createMarker(e.mk[1], e.mk[2], e.mk[3], "cylinder", tonumber(e.mkTam) or 3, c[1], c[2], c[3], 110)
            end
--#end
--#if marker|cilindro
            if s.marker then setElementDimension(s.marker, dim) end
--#end
--#if particle
            if e.tipo == "particle" and e.c and e.efeito then
                local r = e.rot or { 0, 0, e.yaw or 0 }
                s.fx = createEffect(e.efeito, e.c[1], e.c[2], e.c[3], r[1], r[2], r[3], tonumber(e.distancia) or 300)
                if s.fx then
                    setElementDimension(s.fx, dim)
                    setEffectSpeed(s.fx, math.max(0.05, tonumber(e.fxVel) or 1))
                    setEffectDensity(s.fx, math.max(0.05, tonumber(e.fxDens) or 1))
                end
            end
--#end
--#if movingvehicle
            -- Moving Vehicle: o veículo vai preso a um objeto invisível (sem colisão) que é o que se move
            if e.tipo == "movingvehicle" and e.c then
                local yaw = tonumber(e.yaw) or 0
                s.helper = createObject(1337, e.c[1], e.c[2], e.c[3], 0, 0, yaw)
                s.veh = createVehicle(math.floor(tonumber(e.modelo) or 411), e.c[1], e.c[2], e.c[3], 0, 0, yaw)
                if s.helper and s.veh then
                    setElementAlpha(s.helper, 0)
                    setObjectScale(s.helper, 0.01)
                    setElementCollisionsEnabled(s.helper, false)
                    attachElements(s.veh, s.helper)
                    setVehicleDamageProof(s.veh, true)
                    setElementDimension(s.helper, dim)
                    setElementDimension(s.veh, dim)
                    local cor = e.cor or { 255, 122, 0 }
                    -- a cor só pega depois que o veículo é carregado (mesmo truque do template clássico)
                    setTimer(function(v, c) if isElement(v) then setVehicleColor(v, c[1], c[2], c[3], c[1], c[2], c[3]) end end, 1000, 1, s.veh, cor)
                    s.obj = s.helper
                else
                    if s.helper and isElement(s.helper) then destroyElement(s.helper) end
                    if s.veh and isElement(s.veh) then destroyElement(s.veh) end
                    s.helper, s.veh = nil, nil
                end
            end
--#end
--#if moving|rotating
            if e.tipo == "moving" or e.tipo == "rotating" then
                s.obj = acharObjeto(e.obj)
                s.proxBusca = getTickCount() + 2000
            end
--#end
        end
    end
--#if combo
    -- Parceiros de combo: Jump <-> Boost por tecla (não marker de toque / pad) no mesmo grupo
    parDe = {}
    local porGrupo = {}
    for _, e in ipairs(SMTR.elementos) do
        local ehSkill = (e.tipo == "airjump" or e.tipo == "boost")
            and (mapaInteiro(e) or (not usaMarker(e) and (e.tipo == "airjump" or e.tecla == true)))
        local g = ehSkill and SMTR.grupoDe(e)
        if g then
            porGrupo[g] = porGrupo[g] or {}
            table.insert(porGrupo[g], e)
        end
    end
    for _, membros in pairs(porGrupo) do
        for _, a in ipairs(membros) do
            for _, b in ipairs(membros) do
                if b.tipo ~= a.tipo and not parDe[a.id] then parDe[a.id] = b end
            end
        end
    end
--#end
--#if editor
    -- Skill ativa aponta para a versão nova do elemento (ou some, se ele foi apagado / mudou)
    for k, sk in pairs(skill) do
        local novo
        for _, e in ipairs(SMTR.elementos) do
            if e.id == sk.e.id and chaveSkill(e) == k and (e.tipo == "airjump" or e.tipo == "boost") then novo = e end
        end
        if not novo or novo.escopo ~= sk.e.escopo or usaMarker(novo) or (novo.tipo == "boost" and not novo.tecla and not mapaInteiro(novo)) then
            skill[k] = nil
        else
            local mudou = novo.cargas ~= sk.e.cargas or novo.tempo ~= sk.e.tempo or novo.comportamento ~= sk.e.comportamento
                or novo.combo ~= sk.e.combo or novo.modoRecarga ~= sk.e.modoRecarga or novo.comboN ~= sk.e.comboN or novo.comboCarga ~= sk.e.comboCarga
                or (sk.bloq and not comboAtivo(novo)) -- parceiro sumiu: não fica travado para sempre
            sk.e = novo
            if mudou then ativarSkill(novo, getTickCount(), true) end
        end
    end
--#end
--#if ancoras
    atualizarAncoras(editorEditando())
--#end
end

--#if editor|objeto|grav|slowmo|ambiente|camera
addEventHandler("onClientResourceStop", resourceRoot, function()
    descarregar()
--#if editor
    restaurarAncoras()
--#end
end)
--#end

--@ -- Liga as mecânicas quando o mapa inicia. Se o editor Map Tools Hub estiver rodando ESTE
--@ -- mapa, ele mesmo já executa tudo: este script fica parado para não duplicar.
--@ addEventHandler("onClientResourceStart", resourceRoot, function()
--@     setTimer(function()
--@         if getResourceFromName("mmth") and getElementData(root, "smt:mapa") == NOME_RES then return end
--@         SMTR.carregar(DADOS)
--@     end, 1000, 1)
--@ end)
