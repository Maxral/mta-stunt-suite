-- =====================================================================
-- Magic Tool+ (MTP) - camada SERVER de compatibilidade (escrita para a integração no MMST)
--   O pacote de referência trouxe só client.lua + offsets.lua (v1.4.1); o server.lua original
--   não veio, e o server.luac instalado (v1.3) é criptografado e de outra versão. Este arquivo
--   implementa APENAS os eventos que o client.lua v1.4.1 dispara / espera:
--     mtp:applyProperty   (source = elemento)  aplica posição / rotação pelo edf (sincroniza)
--     mtp:adjacentAccept  (source = jogador)   guarda escala / doublesided / collisions do
--                                               próximo objeto que o MESMO jogador criar com
--                                               doCreateElement (editor_main)
--     mtp:response        (para o client)      novo elemento criado (modo "click" / "bind")
--                                               ou "newMap" ao abrir / criar outro mapa
--   Magic Tool+ é de chris1384 (ideia original: Mirage / MMT). Todo o resto é o código original.
-- =====================================================================
local fila = {}          -- [jogador] = { { d = dados, t = tick }, ... }
local VALIDADE = 5000    -- ms: dado do adjacentAccept sem doCreateElement depois disso é descartado
local MAX_FILA = 64

local function dimensaoEditor()
    local ok, d = pcall(function() return exports.editor_main:getWorkingDimension() end)
    return ok and d or nil
end

-- só mexe em elementos do mapa em edição (dimensão de trabalho do Map Editor)
local function elementoDoEditor(el)
    if not isElement(el) then return false end
    local tipo = getElementType(el)
    if tipo ~= "object" and tipo ~= "vehicle" and tipo ~= "ped" and tipo ~= "marker" and tipo ~= "pickup" then
        return false
    end
    local d = dimensaoEditor()
    return d == nil or getElementDimension(el) == d
end

local function num(v) return type(v) == "number" and v == v end

addEvent("mtp:applyProperty", true)
addEventHandler("mtp:applyProperty", root, function(props)
    if not client or type(props) ~= "table" or not elementoDoEditor(source) then return end
    local p, r = props.position, props.rotation
    if type(p) == "table" and num(p[1]) and num(p[2]) and num(p[3]) then
        exports.edf:edfSetElementPosition(source, p[1], p[2], p[3])
    end
    if type(r) == "table" and num(r[1]) and num(r[2]) and num(r[3]) then
        exports.edf:edfSetElementRotation(source, r[1], r[2], r[3])
    end
end)

addEvent("mtp:adjacentAccept", true)
addEventHandler("mtp:adjacentAccept", root, function(dados)
    if not client or source ~= client or type(dados) ~= "table" then return end
    local f = fila[client]
    if not f then f = {}; fila[client] = f end
    f[#f + 1] = { d = dados, t = getTickCount() }
    if #f > MAX_FILA then table.remove(f, 1) end
end)

-- editor_main: triggerEvent("onElementCreate", elemento) logo depois do doCreateElement
addEventHandler("onElementCreate", root, function()
    local el = source
    if not isElement(el) then return end
    local ok, criador = pcall(function() return exports.edf:edfGetCreatorClient(el) end)
    if not ok or not isElement(criador) then return end
    local f = fila[criador]
    if not f then return end
    local agora = getTickCount()
    local item
    while #f > 0 do
        item = table.remove(f, 1)
        if agora - item.t <= VALIDADE then break end
        item = nil
    end
    if #f == 0 then fila[criador] = nil end
    if not item then return end
    local d = item.d
    if getElementType(el) == "object" then
        if num(d.scale) and d.scale ~= 1 then
            exports.edf:edfSetElementProperty(el, "scale", d.scale)
        end
        if type(d.doublesided) == "boolean" then
            exports.edf:edfSetElementProperty(el, "doublesided", tostring(d.doublesided))
        end
        if type(d.collisions) == "boolean" then
            exports.edf:edfSetElementProperty(el, "collisions", tostring(d.collisions))
        end
    end
    if d.mode == "click" or d.mode == "bind" then
        triggerClientEvent(criador, "mtp:response", criador, el, d.mode)
    end
end)

local function mapaNovo()
    fila = {}
    triggerClientEvent(root, "mtp:response", root, false, "newMap")
end
addEventHandler("onNewMap", root, mapaNovo)
addEventHandler("onMapOpened", root, mapaNovo)

addEventHandler("onPlayerQuit", root, function() fila[source] = nil end)
