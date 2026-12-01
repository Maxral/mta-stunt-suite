-- =====================================================================
-- krzyLib.lua — biblioteca de GUI DX do MSTU (Krzysztof)
-- Reconstruída em Lua aberto a partir do bytecode original (Lua 5.1), função por função,
-- mantendo nomes, parâmetros, valores padrão, ordem dos handlers e comportamento.
--
-- Globais expostos (usados pelo resto do MSTU): krzyLib, sx, sy, scale, animTo,
--   toggleKeys, onButtonsClick, outputPressedCharacter, onClick
-- Elementos: krzyLib.dxButton / dxImageButton / dxRectangle / dxImage / dxImageSection /
--   dxLine / dxText / dxBrowser / dxRadioButton / valueChanger / dxEditBox / dxAnim
--   — todos criados com <classe>.draw(...) e desenhados por krzyLib.onRender.
-- =====================================================================

krzyLib = {}
krzyLib.__index = krzyLib
krzyLib.DXs = {}
krzyLib.DXs_display = {}

-- estado interno compartilhado (era um local anônimo no original)
local lib = {}
sx, sy = guiGetScreenSize()
scale = sy / 1080
lib.borderSize = math.ceil(sy * 0.00125)

-- [[ UTILITÁRIOS ]]

-- valores únicos de uma tabela (ordem de pairs)
function krzyLib.notRepeatingNumbers(t)
    if type(t) == "table" then
        local seen = {}
        for _, v in pairs(t) do
            if not seen[v] then seen[v] = 1 end
        end
        local result = {}
        for v, count in pairs(seen) do
            if count == 1 then table.insert(result, v) end
        end
        return result
    end
end

function krzyLib.round(number, decimals, method)
    decimals = decimals or 0
    local factor = 10 ^ decimals
    if method == "ceil" or method == "floor" then
        return math[method](number * factor) / factor
    else
        return tonumber(("%." .. decimals .. "f"):format(number))
    end
end

function krzyLib.convertTimeToMinSec(seconds)
    return string.format("%02d:%02d", math.floor(seconds / 60), seconds % 60)
end

-- junta os argumentos numa lista (tabelas são "abertas" um nível)
function krzyLib.pack(...)
    local result = {}
    local args = { ... }
    if #args > 0 then
        for _, v in pairs(args) do
            if type(v) == "table" then
                for _, item in pairs(v) do table.insert(result, item) end
            else
                table.insert(result, v)
            end
        end
    end
    return result
end

function krzyLib.arrayDeepCopy(orig)
    local copy
    if type(orig) == "table" then
        copy = {}
        for k, v in next, orig, nil do
            copy[krzyLib.arrayDeepCopy(k)] = krzyLib.arrayDeepCopy(v)
        end
        setmetatable(copy, krzyLib.arrayDeepCopy(getmetatable(orig)))
    else
        copy = orig
    end
    return copy
end

-- valores da tabela ordenados pela chave (crescente)
function krzyLib.tableSortIndex(t)
    if t and type(t) == "table" then
        local keys, result = {}, {}
        for k in pairs(t) do table.insert(keys, k) end
        table.sort(keys, function(a, b) return a < b end)
        for _, k in pairs(keys) do table.insert(result, t[k]) end
        return result
    end
    return false
end

-- aproxima "from" de "to" em passos de "speed" (escalado pelo tempo do frame)
function animTo(from, to, speed)
    local a, b = tonumber(from), tonumber(to)
    lib.progress = lib.progress or 1
    local step = tonumber(speed * lib.progress)
    if a == b then
        return b
    elseif b < a then
        local v = a - math.abs(step)
        if v < b then v = b end
        return v
    elseif a < b then
        local v = a + math.abs(step)
        if b < v then
            v = b
            tick = nil
        end
        return v
    end
    return b
end

function krzyLib.generate_id()
    local letters = { "a", "b", "c", "d", "e", "f", "g", "h", "i", "j", "k", "l", "m",
        "n", "o", "p", "q", "r", "s", "t", "u", "v", "w", "x", "y", "z" }
    local str = ""
    for _ = 1, math.random(4, 8) do
        str = str .. letters[math.random(1, #letters)]
    end
    local id = md5(md5(math.random(1, 1000)) .. str)
    if id then return id end
end

function krzyLib.generate_id_in_order()
    if lib and not lib.number then lib.number = 0 end
    lib.number = lib.number + 1
    return lib.number
end

-- [[ BOTÃO ]]
krzyLib.dxButton = {}
krzyLib.dxButton.__index = krzyLib.dxButton

function krzyLib.dxButton.draw(index, text, posX, posY, width, height, fontSize, font, textColor, buttonColor, borderColor, postGui, alpha)
    local self = {}
    setmetatable(self, krzyLib.dxButton)
    self.type = "button"
    self.index = index
    self.text = text
    self.posX = posX
    self.posY = posY
    self.width = width
    self.height = height
    self.font = font or "clear"
    self.fontSize = fontSize or 1
    self.textColor = textColor or { 255, 155, 0 }
    self.postGui = postGui or false
    self.animFontSize = self.fontSize
    self.alpha = alpha or 255
    self.animAlpha = self.alpha
    self.buttonColor = buttonColor or { 100, 50, 0 }
    self.borderColor = borderColor or { 50, 25, 0 }
    self.ID = krzyLib.generate_id_in_order()
    table.insert(krzyLib.DXs, self.ID, self)
    return self
end

-- [[ BOTÃO DE IMAGEM ]]
krzyLib.dxImageButton = {}
krzyLib.dxImageButton.__index = krzyLib.dxImageButton

function krzyLib.dxImageButton.draw(index, imagePath, posX, posY, width, height, color, rotation, postGui, alpha)
    local self = {}
    setmetatable(self, krzyLib.dxImageButton)
    self.type = "imageButton"
    self.index = index
    self.imagePath = imagePath
    self.posX = posX
    self.posY = posY
    self.width = width
    self.height = height
    self.color = color or { 255, 255, 255 }
    self.rotation = rotation or 0
    self.postGui = postGui or false
    self.alpha = alpha or 255
    self.animAlpha = self.alpha
    self.ID = krzyLib.generate_id_in_order()
    table.insert(krzyLib.DXs, self.ID, self)
    return self
end

function krzyLib.getHoverButton()
    return lib.hoverButton
end

-- liga / desliga (mostra / esconde) um elemento
function krzyLib.dxSetEnabled(element, state)
    if not element then return end
    if not state then
        krzyLib.DXs[element.ID] = nil
        if element.type == "button" then
            if element.animFontSize then element.fontSize = element.animFontSize end
            element.alpha = element.animAlpha
        elseif element.type == "editBox" then
            if not element.lockText then element:setText("") end
            if lib.editBox and lib.editBox.ID == element.ID then
                lib.editBox = nil
                element.postGui = false
            end
            element.selected = nil
            guiSetVisible(element.guiEdit, false)
        elseif element.type == "browser" then
            element.chosen = nil
            lib.browser_current = nil
        elseif element.type == "valueChanger" then
            element.left_button = nil
            element.start_posY = nil
        end
    else
        if element.type == "editBox" then guiSetVisible(element.guiEdit, true) end
        krzyLib.DXs[element.ID] = element
    end
    krzyLib.DXs_display = krzyLib.tableSortIndex(krzyLib.DXs)
end

function krzyLib.initDx()
    krzyLib.DXs_display = krzyLib.tableSortIndex(krzyLib.DXs)
end

function krzyLib.dxGetEnabled(element)
    if element and krzyLib.DXs[element.ID] then
        return true
    end
    return false
end

-- [[ ANIMAÇÕES DE "PULSO" ]]
krzyLib.pulseAnims = {}

function krzyLib.setPulseAnimation(element, state, animScale, animSteps)
    if not element then return end
    local ratio = element.width / element.height
    if not state then
        if not krzyLib.pulseAnims[element.ID] then return end
        element.old_posX = element.posX
        element.old_posY = element.posY
        element.old_width = element.width
        element.old_height = element.height
        local anim = krzyLib.pulseAnims[element.ID]
        element.posX = anim.posX + anim.animScale / 2 * ratio
        element.posY = anim.posY + anim.animScale / 2
        element.width = anim.width - anim.animScale * ratio
        element.height = anim.height - anim.animScale
        krzyLib.pulseAnims[element.ID] = nil
    else
        local s = animScale * scale
        element.posX = element.old_posX or element.posX
        element.posY = element.old_posY or element.posY
        element.width = element.old_width or element.width
        element.height = element.old_height or element.height
        krzyLib.pulseAnims[element.ID] = {
            Element = element, animScale = s, animSteps = animSteps, progress = 1,
            posX = element.posX, posY = element.posY, width = element.width, height = element.height,
        }
    end
end

krzyLib.pulseTextAnims = {}

function krzyLib.setPulseTextAnimation(element, state, animScale, animSteps)
    if not element then return end
    if not state then
        element.fontSize = krzyLib.pulseTextAnims[element.ID].fontSize + krzyLib.pulseTextAnims[element.ID].animScale / 2
        krzyLib.pulseTextAnims[element.ID] = nil
    else
        local s = animScale * scale
        element.fontSize = element.fontSize - s / 2
        krzyLib.pulseTextAnims[element.ID] = { Element = element, animScale = s, animSteps = animSteps, progress = 1, fontSize = element.fontSize }
    end
end

-- [[ IMAGEM ANIMADA (sprite sheet) ]]
krzyLib.dxAnim = {}
krzyLib.dxAnim.__index = krzyLib.dxAnim

function krzyLib.dxAnim.createAnimatedImage(posX, posY, width, height, imageWidth, imageHeight, imagePath, numberOfImagesInRow, numberOfImagesInColumn, looped)
    local self = {}
    setmetatable(self, krzyLib.dxAnim)
    self.type = "imageAnimation"
    self.posX = posX
    self.posY = posY
    self.width = width
    self.height = height
    self.imageWidth = imageWidth
    self.imageHeight = imageHeight
    self.numberOfImagesInRow = numberOfImagesInRow
    self.numberOfImagesInColumn = numberOfImagesInColumn
    self.imagePath = imagePath
    self.looped = looped or false
    self.currentImage = { row = 0, column = 0 }
    self.ID = krzyLib.generate_id_in_order()
    table.insert(krzyLib.DXs, self.ID, self)
    return self
end

-- [[ RETÂNGULO ]]
krzyLib.dxRectangle = {}
krzyLib.dxRectangle.__index = krzyLib.dxRectangle

function krzyLib.dxRectangle.draw(posX, posY, width, height, color, postGui, borderColor)
    local self = {}
    setmetatable(self, krzyLib.dxRectangle)
    self.type = "rectangle"
    self.posX = posX
    self.posY = posY
    self.width = width
    self.height = height
    self.color = color
    if borderColor ~= false then
        self.borderColor = borderColor or {
            math.max(color[1] - 50, 0), math.max(color[2] - 50, 0),
            math.max(color[3] - 50, 0), math.max(color[4] - 50, 0),
        }
    end
    self.postGui = postGui or false
    self.ID = krzyLib.generate_id_in_order()
    table.insert(krzyLib.DXs, self.ID, self)
    return self
end

-- [[ IMAGEM ]]
krzyLib.dxImage = {}
krzyLib.dxImage.__index = krzyLib.dxImage

function krzyLib.dxImage.draw(posX, posY, width, height, imagePath, color, rotation, postGui)
    local self = {}
    setmetatable(self, krzyLib.dxImage)
    self.type = "image"
    self.posX = posX
    self.posY = posY
    self.width = width
    self.height = height
    self.imagePath = imagePath
    self.color = color or { 255, 255, 255, 255 }
    self.rotation = rotation or 0
    self.postGui = postGui or false
    self.ID = krzyLib.generate_id_in_order()
    table.insert(krzyLib.DXs, self.ID, self)
    return self
end

-- [[ SEÇÃO DE IMAGEM ]]
krzyLib.dxImageSection = {}
krzyLib.dxImageSection.__index = krzyLib.dxImageSection

function krzyLib.dxImageSection.draw(posX, posY, width, height, imagePosX, imagePosY, imageWidth, imageHeight, imagePath, color, postGui)
    local self = {}
    setmetatable(self, krzyLib.dxImageSection)
    self.type = "imageSection"
    self.posX = posX
    self.posY = posY
    self.width = width
    self.height = height
    self.imagePosX = imagePosX
    self.imagePosY = imagePosY
    self.imageWidth = imageWidth
    self.imageHeight = imageHeight
    self.imagePath = imagePath
    self.color = color or { 255, 255, 255, 255 }
    self.postGui = postGui or false
    self.ID = krzyLib.generate_id_in_order()
    table.insert(krzyLib.DXs, self.ID, self)
    return self
end

-- [[ LINHA ]]
krzyLib.dxLine = {}
krzyLib.dxLine.__index = krzyLib.dxLine

function krzyLib.dxLine.draw(posX, posY, endX, endY, color, width, postGui)
    local self = {}
    setmetatable(self, krzyLib.dxLine)
    self.type = "line"
    self.posX = posX
    self.posY = posY
    self.endX = endX
    self.endY = endY
    self.width = width
    self.color = color or { 255, 255, 255, 255 }
    self.postGui = postGui or false
    self.ID = krzyLib.generate_id_in_order()
    table.insert(krzyLib.DXs, self.ID, self)
    return self
end

-- [[ TEXTO ]]
krzyLib.dxText = {}
krzyLib.dxText.__index = krzyLib.dxText

function krzyLib.dxText.draw(text, posX, posY, width, height, fontSize, font, color, allignment, height_allignment, postGui)
    local self = {}
    setmetatable(self, krzyLib.dxText)
    self.type = "text"
    self.text = text
    self.posX = posX
    self.posY = posY
    self.width = width
    self.height = height
    self.font = font or "clear"
    self.fontSize = fontSize or 1
    self.color = color or { 255, 255, 255, 255 }
    self.ID = krzyLib.generate_id_in_order()
    table.insert(krzyLib.DXs, self.ID, self)
    self.allignment = allignment or "center"
    self.height_allignment = height_allignment or "center"
    self.postGui = postGui or false
    return self
end

-- [[ NOTIFICAÇÃO ]]
lib.notifData = {}

function krzyLib.drawNotification(text, offsetX, offsetY, notifType, fontSize, maxAlpha)
    local n = lib.notifData
    n.text = text
    n.fontSize = fontSize or 1
    local textWidth = dxGetTextWidth(n.text, n.fontSize, "clear")
    local fontHeight = dxGetFontHeight(n.fontSize, "clear")
    n.posX = sx / 2 - textWidth / 2 - 15 + offsetX
    n.posY = sy / 2 - fontHeight / 2 - 10 + offsetY
    n.width = textWidth + 30
    n.height = fontHeight + 20
    n.alpha = 0
    n.maxAlpha = maxAlpha or 255
    lib.notificationTick = getTickCount()
    if notifType == "error" then
        n.color = { 111, 0, 0 }
    elseif notifType == "info" then
        n.color = { 0, 111, 0 }
    else
        n.color = { 69, 69, 69 }
    end
    n.borderColor = { math.max(n.color[1] - 69, 0), math.max(n.color[2] - 69, 0), math.max(n.color[3] - 69, 0) }
end

function krzyLib.drawNotificationRender()
    if not lib.notificationTick then return end
    local n = lib.notifData
    if getTickCount() - lib.notificationTick > 5000 then
        n.alpha = math.max(n.alpha - 15, 0)
        if n.alpha <= 0 then lib.notificationTick = false end
    elseif n.alpha < n.maxAlpha then
        n.alpha = math.min(n.alpha + 15, n.maxAlpha)
    end
    local b = lib.borderSize
    dxDrawRectangle(n.posX, n.posY, n.width, n.height, tocolor(n.borderColor[1], n.borderColor[2], n.borderColor[3], n.alpha))
    dxDrawRectangle(n.posX + b, n.posY + b, n.width - b * 2, n.height - b * 2, tocolor(n.color[1], n.color[2], n.color[3], n.alpha))
    dxDrawText(n.text, n.posX, n.posY, n.posX + n.width, n.posY + n.height, tocolor(255, 255, 255, n.alpha), n.fontSize, "clear", "center", "center")
end

function krzyLib.closeNotification()
    lib.notificationTick = false
end

-- [[ LISTA / NAVEGADOR (browser) ]]
krzyLib.dxBrowser = {}
krzyLib.dxBrowser.__index = krzyLib.dxBrowser
krzyLib.browsers = {}

function krzyLib.dxBrowser.draw(posX, posY, width, height, columnNames, posX_column, fontSize, font, color, borderColor, headerColor, headerBorderColor, scrollColor, textColor, postGui)
    local self = {}
    setmetatable(self, krzyLib.dxBrowser)
    self.type = "browser"
    self.posX = posX
    self.posY = posY
    self.width = width
    self.height = height * scale + 2 * math.ceil(sy * 0.00125)
    self.visibleElements = math.floor(height / 30 - 1)
    self.posX_column = posX_column
    self.columnNames = columnNames
    self.scrollBarPosY = self.posY + lib.borderSize + 30 * scale
    self.topIndex = 1
    if self.posX_column then
        -- escala as colunas na própria tabela recebida (como no original)
        for i in pairs(self.posX_column) do
            self.posX_column[i] = self.posX_column[i] * scale
        end
    end
    self.color = color or { 255, 255, 255, 255 }
    self.borderColor = borderColor or { 255, 255, 255, 255 }
    self.headerColor = headerColor or { 255, 255, 255, 255 }
    self.headerBorderColor = headerBorderColor or { 255, 255, 255, 255 }
    self.scrollColor = scrollColor or { 100, 50, 0, 210 }
    self.textColor = textColor or { 255, 255, 255, 255 }
    self.font = font or "clear"
    self.fontSize = fontSize or 1
    self.postGui = postGui or false
    table.insert(krzyLib.browsers, self)
    self.ID = krzyLib.generate_id_in_order()
    table.insert(krzyLib.DXs, self.ID, self)
    return self
end

addEvent("onBrowserSelectionChange", true)

function krzyLib.dxBrowser.addElement(self, ...)
    local row = { ... }
    if not row then return false end
    if not self.elements then self.elements = {} end
    if #row ~= #self.columnNames then return false end
    table.insert(self.elements, row)
    return #self.elements
end

function krzyLib.dxBrowser.removeElement(self, index)
    table.remove(self.elements, index)
    if self.elements and #self.elements == 0 then
        self.elements = false
    end
    if self.icons and self.icons[index] then
        self.icons[index] = nil
    end
    if self.chosen and self.chosen >= #self.elements then
        self:setChosenIndex(self.chosen - 1)
    end
end

function krzyLib.dxBrowser.removeAllElements(self)
    if not self.elements then return end
    self.elements = false
    self.icons = false
end

function krzyLib.dxBrowser.setSelectedIndex(self, index)
    self.selected = index
    self.previousIndex = index
    self.scrollBarPosY = self.posY + lib.borderSize + 30 * scale
    self.topIndex = index
end

function krzyLib.dxBrowser.setChosenIndex(self, index)
    self:setSelectedIndex(index)
    self.chosen = index
end

function krzyLib.dxBrowser.getAllElements(self)
    return self.elements
end

function krzyLib.dxBrowser.getSelectedName(self, column)
    if self.selected then
        return self.elements[self.selected][column or 1]
    end
    return false
end

function krzyLib.dxBrowser.getChosenName(self, column)
    if self.elements and self.chosen then
        local c = column or 1
        return self.elements[self.chosen] and self.elements[self.chosen][c]
    end
    return false
end

function krzyLib.dxBrowser.setSelectedName(self, index, column, value)
    self.elements[index][column] = tostring(value)
end

function krzyLib.dxBrowser.addIconToElement(self, offsetX, imagePath, color)
    if not self.elements then return end
    local id = #self.elements
    local icon = { id = id, posX = sx / 2 + offsetX, imagePath = imagePath, color = color }
    if not self.icons then self.icons = {} end
    self.icons[id] = icon
end

-- [[ BOTÃO DE OPÇÕES (radio) ]]
krzyLib.dxRadioButton = {}
krzyLib.dxRadioButton.__index = krzyLib.dxRadioButton

function krzyLib.dxRadioButton.draw(posX, posY, width, height, fontSize, font, choiceText, mainColor, borderColor, selectedColor, textColor, hoverColor, postGui)
    local self = {}
    setmetatable(self, krzyLib.dxRadioButton)
    self.type = "radioButton"
    self.posX = posX
    self.posY = posY
    self.width = width
    self.height = height
    self.fontSize = fontSize or 1
    self.font = font or "default"
    self.choiceText = choiceText or { "none" }
    self.mainColor = mainColor or tocolor(50, 25, 0, 255)
    self.borderColor = borderColor or tocolor(100, 50, 0, 255)
    self.selectedColor = selectedColor or { 0, 200, 0, 255 }
    self.textColor = textColor or tocolor(255, 255, 255, 255)
    self.postGui = postGui or false
    self.selectionPosY = 0
    self.hoverColor = hoverColor or self.textColor
    self.ID = krzyLib.generate_id_in_order()
    table.insert(krzyLib.DXs, self.ID, self)
    return self
end

function krzyLib.dxRadioButton.getSelected(self)
    return self.choiceText[krzyLib.round(self.selectionPosY / ((self.width - 2 * lib.borderSize) / #self.choiceText) + 1)]
end

function krzyLib.dxRadioButton.getSelectedIndex(self)
    return krzyLib.round(self.selectionPosY / ((self.width - 2 * lib.borderSize) / #self.choiceText) + 1)
end

function krzyLib.dxRadioButton.setIndex(self, index)
    self.selectionPosY = (self.width - 2 * lib.borderSize) / #self.choiceText * (math.min(math.max(1, index), #self.choiceText) - 1)
end

-- [[ ALTERADOR DE VALOR (setas + arrastar) ]]
krzyLib.valueChanger = {}
krzyLib.valueChanger.__index = krzyLib.valueChanger

function krzyLib.valueChanger.draw(posX, posY, width, height, path, editbox, arrowColor, backgroundColor, backgroundBorderColor, normal, fast, slow, updateIndex, updateFunction, postGui)
    local self = {}
    setmetatable(self, krzyLib.valueChanger)
    self.type = "valueChanger"
    self.posX = posX
    self.posY = posY
    self.width = width
    self.height = height
    self.path = path
    self.editbox = editbox
    self.backgroundColor = backgroundColor or tocolor(50, 25, 0, 255)
    self.arrowColor = arrowColor or tocolor(255, 255, 255)
    self.backgroundBorderColor = backgroundBorderColor or tocolor(50, 25, 0, 255)
    self.normal = normal or 0.1
    self.fast = fast or 1
    self.slow = slow or 0.01
    self.postGui = postGui or false
    self.alpha = 255 -- o original lia um global "alpha" inexistente (sempre nil -> 255)
    self.updateIndex = updateIndex
    self.updateFunction = updateFunction
    self.animAlpha = self.alpha
    self.ID = krzyLib.generate_id_in_order()
    table.insert(krzyLib.DXs, self.ID, self)
    return self
end

-- [[ CAIXA DE TEXTO (editbox) ]]
krzyLib.dxEditBox = {}
krzyLib.dxEditBox.__index = krzyLib.dxEditBox
lib.caretTick = getTickCount()
krzyLib.DXeditBoxes = {}
lib.caretWidth = 1.2 * scale
lib.tab = 10 * scale

function krzyLib.dxEditBox.draw(posX, posY, width, height, text, fontSize, masked, font, color, borderColor, fontColor, lockText)
    local self = {}
    setmetatable(self, krzyLib.dxEditBox)
    self.type = "editBox"
    self.posX = posX
    self.posY = posY
    self.width = width
    self.height = height
    self.text = text or ""
    self.fontSize = fontSize or 1
    self.masked = masked or false
    self.font = font or "clear"
    self.color = color or { 100, 50, 0, 255 }
    self.borderColor = borderColor or { 50, 25, 0, 255 }
    self.fontColor = fontColor or { 255, 155, 0, 255 }
    self.postGui = false
    self.lockText = lockText
    self.caretIndex = 0
    self.selected = false
    self.guiEdit = guiCreateEdit(posX, posY, width, height, "", false)
    guiSetProperty(self.guiEdit, "AlwaysOnTop", "True")
    guiSetAlpha(self.guiEdit, 0)
    addEventHandler("onClientGUIChanged", self.guiEdit, krzyLib.onGuiChange)
    table.insert(krzyLib.DXeditBoxes, self)
    self.editID = #krzyLib.DXeditBoxes
    self.ID = krzyLib.generate_id_in_order()
    table.insert(krzyLib.DXs, self.ID, self)
    self.allignment = "center" -- o original lia um global "allignment" inexistente (sempre nil -> "center")
    return self
end

function krzyLib.dxEditBox.getText(self)
    return self.text
end

function krzyLib.dxEditBox.setText(self, text)
    self.text = text
    if lib.editBox and lib.editBox.ID == self.ID then
        self.selected = nil
        self.postGui = false
        lib.editBox = nil
    end
end

-- posiciona o cursor de texto mais perto da posição X do mouse
local function caretIndexFromX(box, cursorX)
    local i = utf8.len(box.text)
    local best = 4000
    while i > -1 do
        local w = dxGetTextWidth(utfSub(box.text, 0, i), box.fontSize, box.font)
        local previous = best
        best = math.abs(cursorX - w)
        if previous < best then break end
        i = i - 1
    end
    return i
end

function krzyLib.dxEditBox.setSelected(self)
    self.selected = true
    self.postGui = true
    lib.caretTick = getTickCount()
    lib.caretAlpha = 255
    lib.editBox = self
    lib.selected = true
    lib.selectionFrom = nil
    if utf8.len(self.text) > 0 then
        local cursorX = getCursorPosition()
        cursorX = cursorX * sx
        local i = caretIndexFromX(self, cursorX)
        self.caretIndex = i + 1
        lib.caretPosX = self.posX + lib.tab + lib.caretWidth + dxGetTextWidth(utfSub(self.text, 0, i + 1), self.fontSize, "clear")
    else
        lib.caretPosX = self.posX + lib.tab + lib.caretWidth
    end
end

lib.allowedKeys = {
    enter = true, backspace = true, lctrl = true, rctrl = true, lalt = true, ralt = true, escape = true,
    lshift = true, rshift = true, F1 = true, F2 = true, pgup = true, pgdn = true,
}
lib.disallowedChars = { ["["] = true, ["]"] = true, ["("] = true, [")"] = true }

local function ctrlDown()
    return getKeyState("lctrl") == true or getKeyState("rctrl") == true
end

function toggleKeys(key, press)
    if not press then return end
    if lib.editBox then
        if not lib.allowedKeys[key] then cancelEvent() end
        if key == "backspace" then
            if krzyLib.removeSelection() then return end
            if lib.editBox.caretIndex > 0 then
                local eb = lib.editBox
                local w = dxGetTextWidth(utfSub(eb.text, eb.caretIndex, eb.caretIndex), eb.fontSize, eb.font)
                lib.undoTick = getTickCount()
                eb.text = utfSub(eb.text, 0, eb.caretIndex - 1) .. utfSub(eb.text, eb.caretIndex + 1, utf8.len(eb.text))
                eb.caretIndex = math.max(eb.caretIndex - 1, 0)
                lib.caretPosX = math.max(lib.caretPosX - w, eb.posX + lib.tab + lib.caretWidth)
                krzyLib.showCaret()
                triggerEvent("onEditboxContentChange", root, lib.editBox)
            end
        elseif key == "arrow_l" then
            local eb = lib.editBox
            if lib.selectionFrom ~= nil and getKeyState("lshift") == false and getKeyState("rshift") == false then
                lib.selectionFrom = nil
                eb.caretIndex = math.min(lib.selectionStartIndex, eb.caretIndex)
                lib.caretPosX = eb.posX + lib.tab + lib.caretWidth + dxGetTextWidth(utfSub(eb.text, 0, eb.caretIndex), eb.fontSize, eb.font)
                return
            end
            local w = dxGetTextWidth(utfSub(eb.text, eb.caretIndex, eb.caretIndex), eb.fontSize, eb.font)
            lib.caretPosX = math.max(lib.caretPosX - w, eb.posX + lib.tab + lib.caretWidth)
            eb.caretIndex = math.max(eb.caretIndex - 1, 0)
            lib.caretLeftTick = getTickCount()
            krzyLib.showCaret()
        elseif key == "arrow_r" then
            local eb = lib.editBox
            if lib.selectionFrom ~= nil and getKeyState("lshift") == false and getKeyState("rshift") == false then
                lib.selectionFrom = nil
                eb.caretIndex = math.max(lib.selectionStartIndex, eb.caretIndex)
                lib.caretPosX = eb.posX + lib.tab + lib.caretWidth + dxGetTextWidth(utfSub(eb.text, 0, eb.caretIndex), eb.fontSize, eb.font)
                return
            end
            local w = dxGetTextWidth(utfSub(eb.text, eb.caretIndex + 1, eb.caretIndex + 1), eb.fontSize, eb.font)
            lib.caretPosX = math.min(lib.caretPosX + w, eb.posX + eb.width - lib.tab + lib.caretWidth)
            eb.caretIndex = math.min(eb.caretIndex + 1, utf8.len(eb.text))
            lib.caretRightTick = getTickCount()
            krzyLib.showCaret()
        elseif key == "c" or key == "x" then
            if lib.selectionFrom ~= nil and ctrlDown() then
                local from = math.min(lib.selectionStartIndex, lib.editBox.caretIndex)
                local to = math.max(lib.selectionStartIndex, lib.editBox.caretIndex)
                setClipboard(utfSub(lib.editBox.text, from + 1, to))
                if key == "x" then krzyLib.removeSelection() end
            end
        elseif key == "a" then
            if ctrlDown() then
                local eb = lib.editBox
                lib.caretPosX = math.min(eb.posX + lib.tab + dxGetTextWidth(eb.text, eb.fontSize, eb.font), eb.posX + eb.width - lib.tab) + lib.caretWidth
                eb.caretIndex = utf8.len(eb.text)
                lib.selectionFrom = eb.posX + lib.tab + lib.caretWidth
                lib.selectionStartIndex = 0
            end
        elseif key == "tab" then
            -- próxima caixa de texto habilitada (circular)
            local i = lib.editBox.editID + 1
            lib.editBox.selected = false
            while true do
                if #krzyLib.DXeditBoxes < i then i = 1 end
                local box = krzyLib.DXeditBoxes[i]
                if krzyLib.DXs[box.ID] then
                    box.selected = true
                    box.postGui = true
                    lib.caretTick = getTickCount()
                    lib.caretAlpha = 255
                    lib.editBox = box
                    lib.selectionFrom = nil
                    lib.caretPosX = math.min(box.posX + lib.tab + dxGetTextWidth(box.text, box.fontSize, box.font), box.posX + box.width - lib.tab) + lib.caretWidth
                    box.caretIndex = utf8.len(box.text)
                    break
                end
                i = i + 1
            end
        end
    end

    -- setas para cima / baixo na lista escolhida
    local browser = lib.browser_current
    if browser and (key == "arrow_u" or key == "arrow_d") then
        local count = #browser.elements
        local startY = browser.posY + lib.borderSize + 30 * scale
        local track = browser.height - lib.borderSize * 2 - 30 * scale
        local barHeight = math.max(math.min(track * browser.visibleElements / count, track), 20 * scale)
        local step = (browser.height - lib.borderSize * 2 - 30 * scale - barHeight) / (count - browser.visibleElements)
        local oldChosen = tonumber(browser.chosen)
        if key == "arrow_u" then
            if browser.chosen then browser.chosen = math.max(browser.chosen - 1, 1) end
        else
            if browser.chosen then browser.chosen = math.min(browser.chosen + 1, count) end
        end
        if oldChosen and oldChosen ~= browser.chosen then
            triggerEvent("onBrowserSelectionChange", resourceRoot, browser)
        end
        local index
        if browser.chosen < browser.topIndex then
            index = browser.chosen - 1
        elseif browser.topIndex + browser.visibleElements - 1 < browser.chosen then
            index = browser.chosen - browser.visibleElements
        end
        if index then
            browser.previousIndex = index
            browser.scrollBarPosY = math.max(browser.posY + lib.borderSize + 30 * scale, math.min(startY + index * step, browser.posY + browser.height - barHeight - lib.borderSize))
            browser.topIndex = math.min(math.max(index + 1, 1), count - browser.visibleElements + 1)
        end
    end
end
addEventHandler("onClientKey", root, toggleKeys)

function onButtonsClick(_, state)
    if (state == "up" and lib.hoverButton) or lib.hoverRadioButton then
        cancelEvent()
    end
end
addEventHandler("onClientClick", root, onButtonsClick, true, "high")
addEvent("onEditboxContentChange", true)

function outputPressedCharacter(character)
    if not lib.editBox then return end
    krzyLib.removeSelection()
    local eb = lib.editBox
    if eb.masked then character = "*" end
    local charWidth = dxGetTextWidth(character, eb.fontSize, eb.font)
    local textWidth = dxGetTextWidth(eb.text, eb.fontSize, eb.font)
    if lib.disallowedChars[character] or eb.width - 2 * lib.tab < textWidth + charWidth then
        return
    end
    eb.text = utfSub(eb.text, 0, eb.caretIndex) .. character .. utfSub(eb.text, eb.caretIndex + 1, utf8.len(eb.text))
    eb.caretIndex = eb.caretIndex + 1
    lib.caretPosX = lib.caretPosX + charWidth
    krzyLib.showCaret()
    triggerEvent("onEditboxContentChange", root, lib.editBox)
end
addEventHandler("onClientCharacter", getRootElement(), outputPressedCharacter)

-- apaga o texto selecionado (devolve true se havia seleção)
function krzyLib.removeSelection()
    if lib.selectionFrom ~= nil then
        local eb = lib.editBox
        local selectionEnd = math.max(lib.selectionStartIndex, eb.caretIndex)
        lib.selectionFrom = nil
        eb.caretIndex = math.min(lib.selectionStartIndex, eb.caretIndex)
        lib.caretPosX = eb.posX + lib.tab + lib.caretWidth + dxGetTextWidth(utfSub(eb.text, 0, eb.caretIndex), eb.fontSize, eb.font)
        eb.text = utfSub(eb.text, 0, eb.caretIndex) .. utfSub(eb.text, selectionEnd + 1, utf8.len(eb.text))
        triggerEvent("onEditboxContentChange", root, lib.editBox)
        return true
    end
    return false
end

function krzyLib.dxEditBox.moveLeftCaretIndex(self)
    lib.caretPosX = math.max(lib.caretPosX - dxGetTextWidth(utfSub(self.text, self.caretIndex, self.caretIndex), self.fontSize, lib.editBox.font), self.posX + lib.tab + lib.caretWidth)
    self.caretIndex = math.max(self.caretIndex - 1, 0)
    krzyLib.showCaret()
end

function krzyLib.dxEditBox.moveRightCaretIndex(self)
    lib.caretPosX = math.min(lib.caretPosX + dxGetTextWidth(utfSub(self.text, self.caretIndex + 1, self.caretIndex + 1), self.fontSize, lib.editBox.font), self.posX + self.width - lib.tab + lib.caretWidth)
    self.caretIndex = math.min(self.caretIndex + 1, utf8.len(self.text))
    krzyLib.showCaret()
end

-- Ctrl+V: o texto chega pelo guiEdit invisível
function krzyLib.onGuiChange()
    if lib.editBox and getKeyState("v") == true and ctrlDown() then
        local pasted = guiGetText(source)
        krzyLib.removeSelection()
        local eb = lib.editBox
        if dxGetTextWidth(eb.text .. pasted, eb.fontSize, eb.font) < eb.width - 2 * lib.tab then
            lib.caretPosX = lib.caretPosX + dxGetTextWidth(pasted, eb.fontSize, eb.font)
            eb.text = utfSub(eb.text, 0, eb.caretIndex) .. pasted .. utfSub(eb.text, eb.caretIndex + 1, utf8.len(eb.text))
            eb.caretIndex = eb.caretIndex + utf8.len(pasted)
            triggerEvent("onEditboxContentChange", root, lib.editBox)
        end
    end
    guiSetText(source, "")
end

function krzyLib.showCaret()
    lib.caretTick = getTickCount()
    lib.caretAlpha = 255
end

lib.editBoxTick = getTickCount()

function krzyLib.timePassed(ms)
    if ms < getTickCount() - lib.editBoxTick then
        lib.editBoxTick = getTickCount()
        return true
    end
end

function krzyLib.isTyping()
    return lib.editBox and true or false
end

-- [[ RENDER ]]
lib.tickProgress = getTickCount()
krzyLib.renderAction = {}
local cursorX, cursorY

local function cursorInside(x, y, w, h)
    return x < cursorX and y < cursorY and cursorX < x + w and cursorY < y + h
end

function krzyLib.onRender()
    lib.progress = (getTickCount() - lib.tickProgress) / 17
    lib.tickProgress = getTickCount()
    cursorX, cursorY = getCursorPosition()
    if isCursorShowing() then
        cursorX, cursorY = cursorX * sx, cursorY * sy
        lib.hoverButton = false
        lib.hoverRadioButton = false
        for _, element in pairs(krzyLib.DXs_display) do
            _G.krzyLib.renderAction[element.type](element)
        end
    end
    krzyLib.drawNotificationRender()

    for _, anim in pairs(krzyLib.pulseAnims) do
        local ratio = anim.width / anim.height
        local el = anim.Element
        el.posX = animTo(el.posX, anim.posX - ratio * anim.animScale * anim.progress, ratio * anim.animScale / anim.animSteps)
        el.posY = animTo(el.posY, anim.posY - anim.animScale * anim.progress, anim.animScale / anim.animSteps)
        el.width = animTo(el.width, anim.width + anim.animScale * 2 * ratio * anim.progress, anim.animScale * 2 * ratio / anim.animSteps)
        el.height = animTo(el.height, anim.height + anim.animScale * 2 * anim.progress, anim.animScale * 2 / anim.animSteps)
        if el.height == anim.height + anim.animScale * 2 * anim.progress then
            anim.progress = -anim.progress
        end
    end
    for _, anim in pairs(krzyLib.pulseTextAnims) do
        local el = anim.Element
        el.fontSize = animTo(el.fontSize, anim.fontSize + anim.animScale * anim.progress, anim.animScale / anim.animSteps)
        if el.fontSize == anim.fontSize + anim.animScale * anim.progress then
            anim.progress = -anim.progress
        end
    end
end
addEventHandler("onClientRender", root, krzyLib.onRender)

function krzyLib.renderAction.rectangle(self)
    local b = lib.borderSize
    dxDrawRectangle(self.posX, self.posY, self.width, self.height, tocolor(unpack(self.color)), self.postGui)
    if self.borderColor then
        dxDrawRectangle(self.posX + b, self.posY + b, self.width - b * 2, self.height - b * 2, tocolor(unpack(self.borderColor)), self.postGui)
    end
end

function krzyLib.renderAction.text(self)
    dxDrawText(self.text, self.posX, self.posY, self.posX + self.width, self.posY + self.height, tocolor(unpack(self.color)),
        self.fontSize, self.font, self.allignment, self.height_allignment, false, false, self.postGui, true)
end

function krzyLib.renderAction.button(self)
    local b = lib.borderSize
    local r, g, bl = unpack(self.buttonColor)
    local br, bg, bb = unpack(self.borderColor)
    local tr, tg, tb = unpack(self.textColor)
    dxDrawRectangle(self.posX, self.posY, self.width, self.height, tocolor(br, bg, bb, self.alpha), self.postGui, true)
    dxDrawRectangle(self.posX + b, self.posY + b, self.width - b * 2, self.height - b * 2, tocolor(r, g, bl, self.alpha), self.postGui, true)
    dxDrawText(self.text, self.posX + b / 2, self.posY + b / 2, self.posX + self.width, self.posY + self.height,
        tocolor(tr, tg, tb, self.alpha), self.fontSize, self.font, "center", "center", false, false, self.postGui)
    if cursorInside(self.posX, self.posY, self.width, self.height) then
        lib.hoverButton = self
        self.alpha = animTo(self.alpha, self.animAlpha * 0.6, 20)
    elseif self.alpha ~= 255 then
        self.alpha = animTo(self.alpha, self.animAlpha, 20)
    end
end

function krzyLib.renderAction.imageButton(self)
    local r, g, b = unpack(self.color)
    dxDrawImage(self.posX, self.posY, self.width, self.height, self.imagePath, self.rotation, 0, 0, tocolor(r, g, b, self.alpha), self.postGui)
    if cursorInside(self.posX, self.posY, self.width, self.height) then
        lib.hoverButton = self
        if self.alpha ~= self.animAlpha * 0.5 then
            self.alpha = animTo(self.alpha, self.animAlpha * 0.5, 20)
        end
    elseif self.alpha ~= 255 then
        self.alpha = animTo(self.alpha, self.animAlpha, 20)
    end
end

function krzyLib.renderAction.imageAnimation(self)
    local frame = self.currentImage
    dxDrawImageSection(self.posX, self.posY, self.width, self.height, frame.row * self.imageWidth, frame.column * self.imageHeight,
        self.imageWidth, self.imageHeight, self.imagePath, 0, 0, 0, tocolor(100, 100, 100, 255))
    frame.row = frame.row + 1
    if self.numberOfImagesInRow <= frame.row then
        frame.column = frame.column + 1
        frame.row = 0
        if self.numberOfImagesInColumn <= frame.column then
            if self.looped then
                frame.column = 0
            else
                krzyLib.anims[self.animID] = nil
                imageAnim = nil
            end
        end
    end
end

function krzyLib.renderAction.image(self)
    dxDrawImage(self.posX, self.posY, self.width, self.height, self.imagePath, self.rotation, 0, 0, tocolor(unpack(self.color)), self.postGui)
end

function krzyLib.renderAction.imageSection(self)
    dxDrawImageSection(self.posX, self.posY, self.width, self.height, self.imagePosX, self.imagePosY, self.imageWidth, self.imageHeight,
        self.imagePath, 0, 0, 0, tocolor(unpack(self.color)), self.postGui)
end

function krzyLib.renderAction.line(self)
    dxDrawLine(self.posX, self.posY, self.endX, self.endY, tocolor(unpack(self.color)), self.width, self.postGui)
end

addEvent("onRadioButtonOptionChange", true)

function krzyLib.renderAction.radioButton(self)
    local b = lib.borderSize
    local segment = (self.width - 2 * b) / #self.choiceText
    dxDrawRectangle(self.posX, self.posY, self.width, self.height, tocolor(unpack(self.mainColor)), self.postGui)
    dxDrawRectangle(self.posX + b, self.posY + b, self.width - b * 2, self.height - b * 2, tocolor(unpack(self.borderColor)), self.postGui)
    dxDrawRectangle(self.posX + b + self.selectionPosY, self.posY + b, segment, self.height - b * 2, tocolor(unpack(self.selectedColor)), self.postGui)

    local anim = lib.hoverRadioButtonAnim
    local animatingThis = anim and (anim[1].ID == self.ID)
    if lib.hoverRadioButtonAnim and animatingThis then
        local radio, index = anim[1], anim[2]
        local seg = (radio.width - 2 * b) / #radio.choiceText
        radio.selectionPosY = animTo(radio.selectionPosY, seg * (index - 1), self.width / 20)
        if radio.selectionPosY == seg * (index - 1) then
            lib.hoverRadioButtonAnim = false
            triggerEvent("onRadioButtonOptionChange", root, self)
        end
    end

    for i, text in pairs(self.choiceText) do
        local color = self.textColor
        local left = self.posX + b + segment * (i - 1)
        local right = self.posX + b + segment * i
        if left < cursorX and self.posY < cursorY and cursorX < right and cursorY < self.posY + self.height then
            if not lib.hoverRadioButtonAnim or animatingThis then
                lib.hoverRadioButton = { self, i }
                color = self.hoverColor
            end
        end
        dxDrawText(text, left, self.posY, right, self.posY + self.height, tocolor(unpack(color)), self.fontSize, self.font,
            "center", "center", false, false, self.postGui)
    end
end

function krzyLib.renderAction.editBox(self)
    local b = lib.borderSize
    local fontHeight = dxGetFontHeight(self.fontSize, self.font)
    local offsetY
    if self.masked then offsetY = fontHeight * 0.25 else offsetY = 0 end
    dxDrawRectangle(self.posX, self.posY, self.width, self.height, tocolor(unpack(self.borderColor)), self.postGui)
    dxDrawRectangle(self.posX + b, self.posY + b, self.width - b * 2, self.height - b * 2, tocolor(unpack(self.color)), self.postGui)

    if self.selected then
        -- repetição ao segurar backspace / setas
        if lib.undoTick then
            if getKeyState("backspace") == true and self.caretIndex > 0 and getTickCount() - lib.undoTick > 500 and krzyLib.timePassed(25) then
                local w = dxGetTextWidth(utfSub(self.text, self.caretIndex, self.caretIndex), self.fontSize, self.font)
                lib.caretPosX = math.max(lib.caretPosX - w, self.posX + lib.tab + lib.caretWidth)
                self.text = utfSub(self.text, 0, self.caretIndex - 1) .. utfSub(self.text, self.caretIndex + 1, utf8.len(self.text))
                self.caretIndex = math.max(self.caretIndex - 1, 0)
                krzyLib.showCaret()
            elseif getKeyState("backspace") == false then
                lib.undoTick = false
            end
        elseif lib.caretRightTick then
            if getKeyState("arrow_r") == true and getTickCount() - lib.caretRightTick > 500 and krzyLib.timePassed(25) then
                self:moveRightCaretIndex()
            elseif getKeyState("arrow_r") == false then
                lib.caretRightTick = false
            end
        elseif lib.caretLeftTick then
            if getKeyState("arrow_l") == true and getTickCount() - lib.caretLeftTick > 500 and krzyLib.timePassed(25) then
                self:moveLeftCaretIndex()
            elseif getKeyState("arrow_l") == false then
                lib.caretLeftTick = false
            end
        end

        -- cursor piscando
        if getTickCount() - lib.caretTick > 500 then
            lib.caretTick = getTickCount()
            if lib.caretAlpha == 255 then lib.caretAlpha = 0 else lib.caretAlpha = 255 end
        end

        -- seleção com mouse / shift
        if getKeyState("mouse1") == true or getKeyState("lshift") == true or getKeyState("rshift") == true then
            if lib.selectionFrom == nil then
                lib.selectionFrom = lib.caretPosX
                lib.selectionStartIndex = self.caretIndex
                lib.selectionCursorStart = cursorX
            end
            local baseX = self.posX + lib.tab + lib.caretWidth
            if 2 * scale < math.abs(lib.selectionCursorStart - cursorX) then
                if cursorX < self.posX + lib.tab then
                    self.caretIndex = 0
                    lib.caretPosX = self.posX + lib.tab + lib.caretWidth
                elseif self.posX + self.width - lib.tab < cursorX then
                    self.caretIndex = utf8.len(self.text)
                    lib.caretPosX = math.min(self.posX + lib.tab + lib.caretWidth + dxGetTextWidth(self.text, self.fontSize, self.font),
                        lib.editBox.posX + lib.editBox.width - lib.tab + lib.caretWidth)
                elseif baseX + dxGetTextWidth(utfSub(self.text, 0, self.caretIndex + 1), self.fontSize, self.font)
                    - dxGetTextWidth(utfSub(self.text, self.caretIndex + 1, self.caretIndex + 1), self.fontSize, self.font) / 2 < cursorX then
                    self:moveRightCaretIndex()
                elseif cursorX < baseX + dxGetTextWidth(utfSub(self.text, 0, self.caretIndex - 1), self.fontSize, self.font)
                    + dxGetTextWidth(utfSub(self.text, self.caretIndex, self.caretIndex), self.fontSize, self.font) / 2 then
                    self:moveLeftCaretIndex()
                end
            end
        elseif lib.selectionFrom ~= nil and lib.selectionStartIndex == self.caretIndex then
            lib.selectionFrom = nil
        end

        if lib.selectionFrom ~= nil and lib.selectionFrom ~= self.caretIndex then
            local selX = math.min(lib.selectionFrom, lib.caretPosX)
            local selY = self.posY + self.height / 2 - fontHeight * 0.55
            local selW = math.abs(lib.selectionFrom - lib.caretPosX)
            if lib.caretWidth < selW then
                dxDrawRectangle(selX, selY, selW, fontHeight * 1.1, tocolor(50, 25, 0, 125), self.postGui, true)
            end
        end

        local caretColor = (self.color[1] + self.color[2] + self.color[3] < 500) and { 255, 255, 255 } or { 0, 0, 0 }
        dxDrawRectangle(lib.caretPosX, self.posY + 0.5 * self.height - fontHeight * 0.55, lib.caretWidth, fontHeight * 1.1,
            tocolor(caretColor[1], caretColor[2], caretColor[3], lib.caretAlpha), self.postGui, true)
    end

    dxDrawText(self.text, self.posX + b + lib.tab, self.posY, self.posX + b + self.width - lib.tab, self.posY + self.height + offsetY,
        tocolor(unpack(self.fontColor)), self.fontSize, self.font, "left", "center", true, false, self.postGui)
end

function krzyLib.renderAction.valueChanger(self)
    local b = lib.borderSize
    local r, g, bl = unpack(self.arrowColor)
    dxDrawRectangle(self.posX, self.posY, self.width, self.height, tocolor(unpack(self.backgroundColor)), self.postGui)
    dxDrawRectangle(self.posX + b, self.posY + b, self.width - 2 * b, self.height - 2 * b, tocolor(unpack(self.backgroundBorderColor)), self.postGui)
    dxDrawImage(self.posX + self.width / 4, self.posY + self.height * 0.625, self.width / 2, self.height / 4, self.path, 0, 0, 0,
        tocolor(r, g, bl, self.alpha1 or 255), self.postGui)
    dxDrawImage(self.posX + self.width / 4, self.posY + self.height / 8, self.width / 2, self.height / 4, self.path, 180, 0, 0,
        tocolor(r, g, bl, self.alpha2 or 255), self.postGui)

    -- outro alterador está ativo: este não reage
    local hover = lib.hoverValueChanger
    if hover and ((hover.ID and hover.ID ~= self.ID) or (hover[2] and hover[2] ~= self.ID)) then
        return
    end

    -- botão pressionado sobre este alterador ({ tick, ID })
    if lib.hoverValueChanger and lib.hoverValueChanger[1] then
        local speed = (getKeyState("lshift") and self.fast) or (getKeyState("lalt") and self.slow) or self.normal
        local oldText = self.editbox.text
        local inside = cursorInside(self.posX, self.posY, self.width, self.height)
        if getKeyState("mouse1") then
            if not self.left_button and getTickCount() - lib.hoverValueChanger[1] > 1500 and inside then
                -- segurando parado: passo contínuo na direção da seta
                self.editbox.text = tonumber(self.editbox.text) or 0
                local direction = (self.posY + self.height / 2 < cursorY) and -1 or 1
                self.editbox.text = self.editbox.text + speed * direction
            else
                -- arrastando: o valor acompanha o movimento vertical do mouse
                if not self.start_posY then self.start_posY = cursorY end
                self.editbox.text = tonumber(self.editbox.text) or 0
                self.editbox.text = self.editbox.text + (self.start_posY - cursorY) * speed
                self.start_posY = cursorY
            end
        else
            -- soltou: clique simples sobre uma das setas
            if not self.left_button and inside then
                self.editbox.text = tonumber(self.editbox.text) or 0
                local direction = (self.posY + self.height / 2 < cursorY) and -1 or 1
                self.editbox.text = self.editbox.text + speed * direction
            end
            lib.hoverValueChanger = nil
            self.left_button = nil
            self.start_posY = nil
        end
        self.editbox.text = krzyLib.round(self.editbox.text, 3)
        if oldText ~= self.editbox.text and self.updateIndex then
            self.updateFunction(self.updateIndex)
        end
    end

    if cursorInside(self.posX, self.posY, self.width, self.height) then
        if not lib.hoverValueChanger then lib.hoverValueChanger = self end
        if not lib.hoverValueChanger[1] then
            if self.alpha ~= self.animAlpha * 0.5 then
                self.alpha = animTo(self.alpha, self.animAlpha * 0.5, 20)
            end
            if self.posY + self.height / 2 < cursorY then
                self.alpha1 = self.alpha
                self.alpha2 = 255
            else
                self.alpha2 = self.alpha
                self.alpha1 = 255
            end
        end
    elseif lib.hoverValueChanger and lib.hoverValueChanger[1] then
        self.left_button = true
    else
        if lib.hoverValueChanger then lib.hoverValueChanger = nil end
        if self.alpha ~= 255 then
            self.alpha = animTo(self.alpha, self.animAlpha, 20)
            self.alpha1 = math.max(self.alpha, self.alpha1 or 255)
            self.alpha2 = math.max(self.alpha, self.alpha2 or 255)
        end
    end
end

function krzyLib.renderAction.browser(self)
    local b = lib.borderSize
    local count = self.elements and #self.elements or 1
    local trackY = self.posY + b + 30 * scale
    local headerX, headerY = self.posX + b, self.posY + b
    local headerW, headerH = self.width - b * 2, 30 * scale

    dxDrawRectangle(self.posX, self.posY, self.width, self.height, tocolor(unpack(self.borderColor)), self.postGui)
    dxDrawRectangle(self.posX + b, self.posY + b, self.width - b * 2, self.height - b * 2, tocolor(unpack(self.color)), self.postGui)
    dxDrawRectangle(self.posX + self.width - b - 10 * scale, trackY, 10 * scale, self.height - b * 2 - 30 * scale, tocolor(unpack(self.headerBorderColor)), self.postGui)
    dxDrawRectangle(headerX, headerY, headerW, headerH, tocolor(unpack(self.headerColor)), self.postGui)

    local barX = self.posX + self.width - b - 10 * scale
    local barY = self.scrollBarPosY
    local barW = 10 * scale
    local track = self.height - b * 2 - 30 * scale
    local barH = math.max(math.min(track * self.visibleElements / count, track), 20 * scale)
    local cr, cg, cb, ca = unpack(self.scrollColor)

    lib.browserHeaderHover = nil
    if cursorInside(headerX, headerY, headerW, headerH) then
        lib.browserHeaderHover = self
    elseif cursorInside(barX, barY, barW, barH) then
        cg, cb, ca = math.max(cg - 15, 0), math.max(cb - 15, 0), math.min(ca + 10, 255)
        cr = math.max(cr - 15, 0)
        if not lib.scrollBarCursorStartPosY and getKeyState("mouse1") == true then
            lib.scrollBarCursorStartPosY = cursorY
            lib.scrollBarStartPosY = barY
            self.previousIndex = self.previousIndex or 0
        end
    end
    if lib.scrollBarCursorStartPosY and getKeyState("mouse1") == false then
        lib.scrollBarCursorStartPosY = false
        self.previousIndex = self.topIndex - 1
    end
    if lib.scrollBarCursorStartPosY then
        cg, cb, ca = math.max(cg - 15, 0), math.max(cb - 15, 0), math.min(ca + 20, 255)
        cr = math.max(cr - 15, 0)
        if self.visibleElements < count then
            local step = (self.height - b * 2 - 30 * scale - barH) / (count - self.visibleElements)
            local index = math.floor((cursorY - lib.scrollBarCursorStartPosY) / step) + self.previousIndex
            self.scrollBarPosY = math.max(self.posY + b + 30 * scale, math.min(trackY + index * step, self.posY + self.height - barH - b))
            self.topIndex = math.min(math.max(index + 1, 1), count - self.visibleElements + 1)
        end
    end
    -- a barra usa a posição lida no início do frame (como no original)
    dxDrawRectangle(barX, barY, barW, barH, tocolor(cr, cg, cb, ca), self.postGui)

    for i, name in pairs(self.columnNames) do
        dxDrawText(name, self.posX + self.posX_column[i], self.posY + 30 * scale + 5 * scale, self.posX + self.posX_column[i] + self.width, self.posY,
            tocolor(unpack(self.textColor)), self.fontSize, self.font, "left", "center", false, false, self.postGui)
    end

    self.selected = false
    if not self.elements then
        dxDrawText("Empty", self.posX, self.posY, self.posX + self.width, self.posY + 95 * scale, tocolor(unpack(self.textColor)),
            self.fontSize, self.font, "center", "center", false, false, self.postGui)
        return
    end

    local rowW = self.width - 10 * scale - b * 2
    local rowH = 30 * scale
    lib.scroll_browser = nil
    for i = self.topIndex, math.min(#self.elements, self.topIndex + self.visibleElements - 1) do
        local rowX = self.posX + b
        local rowY = self.posY + rowH * i + b - (self.topIndex - 1) * rowH
        if cursorInside(rowX, rowY, rowW, rowH) then
            self.selected = i
            lib.scroll_browser = self
            if self.chosen ~= i then
                dxDrawRectangle(rowX, rowY, rowW, rowH, tocolor(math.max(self.color[1] - 35, 0), math.max(self.color[2] - 35, 0), math.max(self.color[3] - 35, 0), 150), self.postGui)
            end
        end
        if self.chosen and self.chosen == i then
            dxDrawRectangle(rowX, rowY, rowW, rowH, tocolor(60, 60, 52, 150), self.postGui)
        end
        if self.elements[i] then
            for k, text in pairs(self.elements[i]) do
                local cellW
                if #self.elements[i] < k + 1 then
                    cellW = self.width - self.posX_column[k] - 15 * scale
                else
                    cellW = self.posX_column[k + 1] - self.posX_column[k] - 15 * scale
                end
                -- obs.: a borda direita não soma posX (idêntico ao original)
                dxDrawText(text, self.posX + self.posX_column[k], rowY, self.posX_column[k] + cellW, rowY + rowH, tocolor(unpack(self.textColor)),
                    self.fontSize, self.font, "left", "center", true, false, self.postGui, true)
            end
        end
    end
    if self.icons then
        for _, icon in pairs(self.icons) do
            dxDrawImage(self.posX + self.width / 2 - rowH * 0.25 + icon.posX,
                self.posY + rowH * icon.id + b - (self.topIndex - 1) * rowH + rowH * 0.25,
                rowH * 0.5, rowH * 0.5, icon.imagePath, 0, 0, 0, tocolor(unpack(icon.color)), self.postGui)
        end
    end
end

-- rolagem da lista sob o mouse
function krzyLib.onScroll(direction)
    local browser = lib.scroll_browser
    if browser and not getKeyState("mouse1") then
        local count = browser.elements and #browser.elements or 1
        local track = browser.height - lib.borderSize * 2 - 30 * scale
        local barH = math.min(track * browser.visibleElements / count, track)
        browser.scrollBarPosY = math.max(browser.posY + lib.borderSize + 30 * scale,
            math.min(browser.scrollBarPosY - (browser.height - lib.borderSize * 2 - 30 * scale - barH) / (count - browser.visibleElements) * direction,
                browser.posY + browser.height - barH - lib.borderSize))
        browser.topIndex = math.min(math.max(browser.topIndex - 1 * direction, 1), count - browser.visibleElements + 1)
        browser.previousIndex = browser.previousIndex and (browser.previousIndex - 1 * direction) or (-1 * direction)
    end
end
addEventHandler("onClientMouseWheel", root, krzyLib.onScroll)
addEvent("onButtonClick", true)

function krzyLib.lockClicking(state)
    lib.clickingLocked = state
end

function onClick(button, state, absoluteX, absoluteY)
    if lib.clickingLocked then return end
    if button ~= "left" or state ~= "down" then return end

    -- botões: index "func" ou "tabela.func" (resolvido no ambiente global)
    if lib.hoverButton then
        local index = lib.hoverButton.index
        if string.find(index, "%.") then
            local dotStart, dotEnd = string.find(lib.hoverButton.index, "%.")
            _G[string.sub(lib.hoverButton.index, 1, dotStart - 1)][string.sub(lib.hoverButton.index, dotEnd + 1)](lib.hoverButton)
        else
            _G[lib.hoverButton.index](lib.hoverButton)
        end
        triggerEvent("onButtonClick", root, lib.hoverButton)
    elseif lib.hoverRadioButton then
        lib.hoverRadioButtonAnim = lib.hoverRadioButton
    elseif lib.hoverValueChanger then
        lib.hoverValueChanger = { getTickCount(), lib.hoverValueChanger.ID }
    end

    -- caixas de texto: seleciona a clicada, desmarca as outras
    lib.selected = false
    for _, box in pairs(krzyLib.DXeditBoxes) do
        if krzyLib.DXs[box.ID] and box.posX < absoluteX and box.posY < absoluteY and absoluteX < box.posX + box.width and absoluteY < box.posY + box.height then
            box.selected = true
            box.postGui = true
            lib.caretTick = getTickCount()
            lib.caretAlpha = 255
            lib.editBox = box
            lib.selected = true
            lib.selectionFrom = nil
            if utf8.len(box.text) > 0 then
                local i = caretIndexFromX(box, absoluteX - box.posX - lib.tab)
                box.caretIndex = i + 1
                lib.caretPosX = box.posX + lib.tab + lib.caretWidth + dxGetTextWidth(utfSub(box.text, 0, i + 1), box.fontSize, box.font)
            else
                lib.caretPosX = box.posX + lib.tab + lib.caretWidth
            end
        elseif box.selected then
            box.selected = false
        end
    end
    if not lib.selected and lib.editBox then
        if krzyLib.DXs[lib.editBox.ID] then
            krzyLib.DXs[lib.editBox.ID].postGui = false
        end
        lib.editBox = false
    end

    -- listas: a linha sob o mouse vira a escolhida
    for _, browser in pairs(krzyLib.browsers) do
        if krzyLib.DXs[browser.ID] and browser.selected then
            local oldChosen = tonumber(browser.chosen)
            browser.chosen = browser.selected
            lib.browser_current = browser
            if not oldChosen or oldChosen ~= browser.chosen then
                triggerEvent("onBrowserSelectionChange", resourceRoot, browser)
            end
        end
    end

    -- clique no cabeçalho: ordena pela coluna (alterna crescente / decrescente)
    if lib.browserHeaderHover then
        local column
        local browser = lib.browserHeaderHover
        local columns = #browser.posX_column
        for i, x in pairs(browser.posX_column) do
            local right = math.min(i < columns and browser.posX_column[i + 1] or 5000, x + dxGetTextWidth(browser.columnNames[i], browser.fontSize, browser.font))
            if browser.posX + x < absoluteX and absoluteX < browser.posX + right then
                browser.sortType = browser.sortType and (browser.sortType + 1) % 2 or 1
                column = i
                break
            end
        end
        if column then
            local key = #browser.elements[1] + 1
            for i, row in pairs(browser.elements) do
                browser.elements[i][key] = tonumber(row[column]) or tostring(row[column]):lower()
            end
            if browser.sortType == 0 then
                table.sort(browser.elements, function(a, c) return a[key] < c[key] end)
            else
                table.sort(browser.elements, function(a, c) return a[key] > c[key] end)
            end
            for i in pairs(browser.elements) do
                table.remove(browser.elements[i])
            end
        end
    end
end
addEventHandler("onClientClick", getRootElement(), onClick)

function krzyLib.destroyGUI()
    for k in pairs(krzyLib.DXs) do krzyLib.DXs[k] = nil end
    for k in pairs(krzyLib.DXs_display) do krzyLib.DXs_display[k] = nil end
    krzyLib.DXs_display = {}
    krzyLib.DXs = {}
end
