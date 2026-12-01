--Visit: thecrewgaming.com
--copyright by Krzysztof


-----------------------------------

mstu.undo_redo = {}
mstu.undo_redo.__index = mstu.undo_redo

function mstu.undo_redo:start()

    self.tick = getTickCount()
    self.undo_array = {}
    self.redo_array = {}
    self.description = {
        ["select"] = "select elements",
        ["unselect"] = "unselect elements",
        ["delete"] = "delete group",
        ["create"] = "create elements",
        ["clone"] = "clone group",
        ["destroy_group"] = "destroy group",
        ["create_group"] = "create group",
        ["change_pos"] = "move group",
        ["set_property"] = "set group properties",
        ["mirror"] = "mirror group",
        ["duplicate"] = "duplicate elements"
    }

    addEvent("addUndoRedoAction", true)
    addEventHandler("addUndoRedoAction", root, function(...) mstu.undo_redo.insertAction(mstu.undo_redo, ...) end)
    
end
 
function mstu.undo_redo:undoRedoOnRender()

    if mstu.gui.main_elements.undoButton.alpha == mstu.gui.main_elements.undoButton.animAlpha * 0.5 then

        local undoMessage = "Nothing to undo"
        if self.undo_array[1] then
            undoMessage = "Undo: "..tostring(self.description[self.undo_array[#self.undo_array][1]])
        end

        dxDrawText(undoMessage, sx-sy*0.32, sy*0.2, sx-sy*0.32+sy*0.32, sy*0.23, tocolor(255,255,255,255), 1, "clear", "center", "center", false, false, false ) 
        
    elseif mstu.gui.main_elements.redoButton.alpha == mstu.gui.main_elements.undoButton.animAlpha * 0.5 then

        local redoMessage = "Nothing to redo"
        if self.redo_array[1] then
            redoMessage = "Redo: "..self.description[self.redo_array[#self.redo_array][1]]
        end

        dxDrawText(redoMessage, sx-sy*0.32, sy*0.2, sx-sy*0.32+sy*0.32, sy*0.23, tocolor(255,255,255,255), 1, "clear", "center", "center", false, false, false )

    end

end

function mstu.undo_redo:insertAction(atype, data)

    if self.block_action or not data then
        return
    end

    local len = #self.undo_array
    if self.undo_array[len] then

        if type(data) == "table" and atype == tostring(self.last_action) and (atype == "select" or atype == "unselect" or atype == "clone" or atype == "mirror" or atype == "duplicate") and (not self.select_tick or getTickCount() - self.select_tick < 500) then

            local array = self.undo_array[len][2]
            for element, element_type in pairs(data) do
                array[element] = element_type
            end

            self.undo_array[len][2] = array
            self.select_tick = getTickCount()
            
            return

        elseif self.posChanged and atype ~= "change_pos" and tostring(self.last_action) == "change_pos" and self.undo_array[len][2] and self.undo_array[len][2][2] then

            mstu.selection.data.start_pos = mstu.selection:getSavePos()
            self.undo_array[len][2][2] = mstu.selection.data.start_pos
            self.posChanged = false

        end

        if self.select_tick and getTickCount() - self.select_tick > 500 then
            self.select_tick = getTickCount()
        end

    end

    table.insert(self.undo_array, {atype, data})
    if len > mstu.SETTING[9] then
        table.remove(self.undo_array, 1)
    end

    self.last_action = atype
    self.redo_array = {}

end

function mstu.undo_redo:onPosChange()

    if not self.posChanged and mstu.selection then
        mstu.undo_redo:insertAction("change_pos", {mstu.selection.data.start_pos, mstu.selection:getSavePos()})
        self.posChanged = true
    end

end

function mstu.undo()
    
    if getTickCount() - mstu.undo_redo.tick < 50 then
        return
    end
    mstu.undo_redo.tick = getTickCount()

    local self = mstu.undo_redo
    local len = math.max(#self.undo_array, 1)
    local action = self.undo_array[len]
    if type(action) == "table" and mstu.undo_redo[action[1]] then
        
        if tostring(self.last_action) == "change_pos" and type(self.undo_array[len][2]) == "table" and self.undo_array[len][2][2] then
            mstu.selection.data.start_pos = mstu.selection:getSavePos()
            self.undo_array[len][2][2] = mstu.selection.data.start_pos
            self.posChanged = false
        end

        mstu.undo_redo.block_action = getTickCount()
        local result = mstu.undo_redo[action[1]](mstu.undo_redo, "undo", action[2])
        if result ~= false then
            table.insert(self.redo_array, action)
        end
        table.remove(self.undo_array)

        exports.editor_gui:outputMessage("Undo action: "..self.description[action[1]], 50, 225, 50, 3500)
    end

end

function mstu.redo()

    if getTickCount() - mstu.undo_redo.tick < 50 then
        return
    end

    local self = mstu.undo_redo
    local action = self.redo_array[math.max(#self.redo_array, 1)]
    if type(action) == "table" and mstu.undo_redo[action[1]] then
        
        mstu.undo_redo.block_action = getTickCount()
        local result = mstu.undo_redo[action[1]](mstu.undo_redo, "redo", action[2])
        if result ~= false then
            table.insert(self.undo_array, action)
        end
        table.remove(self.redo_array)

        exports.editor_gui:outputMessage("Redo action: "..self.description[action[1]], 50, 225, 50, 3500)
    end

end

--@data   array [element] = elementType
function mstu.undo_redo:select(action, data)

    if action == "redo" then

        if not mstu.selection.enabled then
            mstu:enable_selecting()
        end

        for element in pairs(data) do
            if isElement(element) then
                mstu.selection:select(element)
            end
        end

    else

        for element in pairs(data) do
            if isElement(element) then
               mstu.selection:unselect(element)
            end
        end

        if mstu.selection.enabled and tableLength(mstu.selection.data.elements) == 0 then
            mstu:disable_selecting()
        end

    end

end

--@data   array [element] = elementType
function mstu.undo_redo:unselect(action, data)

    if action == "undo" then
        self:select("redo", data)
    else
        self:select("undo", data)
    end

end

--@data   array {[1] = {[element] = element_type}, [2] = {[hidden_element] = element_type}}
function mstu.undo_redo:delete(action, data)

    triggerServerEvent("onUndoRedoDelete", localPlayer, action, data[1])

    if action == "redo" then
        mstu.selection:delete()
    else
        mstu.undo_redo:destroy_group("undo", data)
    end

end

--@data   string ID | SERVER array {[element] = element_type}
function mstu.undo_redo:create(action, data)
    triggerServerEvent("onUndoRedoDelete", localPlayer, action=="redo" and "undo" or "redo", data)
end

--@data   string ID | SERVER array {[element] = element_type}
function mstu.undo_redo:clone(action, data)
    self:create(action, data)
end

--@data   string ID | SERVER array {[element] = element_type}
function mstu.undo_redo:duplicate(action, data)
    self:create(action, data)
end

--@data   string ID | SERVER array {[element] = element_type}
function mstu.undo_redo:mirror(action, data)
    self:create(action, data)
end

--@data   array {[1] = {[element] = element_type array}, [2] = {[hidden_element] = element_type}}
function mstu.undo_redo:destroy_group(action, data)

    if action == "undo" then

        self:select("undo", data[1])
        mstu.selection.data.elements = shallowCopy(data[1])
        mstu.selection.data.hidden_group = shallowCopy(data[2])
        for element, element_type in pairs(mstu.selection.data.elements) do
            mstu.selection:applySelectionShader(element, mstu.selection.solid_shader, mstu.SETTING[5], element_type == "marker")
        end

        mstu.selection:createGroup()

    else
        mstu.selection:destroyGroup()
    end

end

--@data   array {[1] = {[element] = element_type array}, [2] = {[hidden_element] = element_type}}
function mstu.undo_redo:create_group(action, data)

    if action == "undo" then
        mstu:enable_selecting()
    else
        self:destroy_group("undo", data)
    end

end

--@data   array {[1] = {[element] = {x,y,z, rx,ry,rz}}, [2] = {[element] = {x,y,z, rx,ry,rz}}}
function mstu.undo_redo:change_pos(action, data)

    if not mstu.selection:groupExists() then
        outputDebugString("[MSTU] Failed undo update position, group doesn't exist", 1)
        return false
    end

    local posData = action == "undo" and data[1] or data[2]
    for element, pos in pairs(posData[1]) do
        if isElement(element) then
            element:setPosition(Vector3(pos[1], pos[2], pos[3]))
            element:setRotation(Vector3(pos[4], pos[5], pos[6]))
        end
    end

    attach.centre_object:setPosition(Vector3(posData[2][1], posData[2][2], posData[2][3]))
    attach.centre_object:setRotation(Vector3(posData[2][4], posData[2][5], posData[2][6]))
    attach.pivot_object:setPosition(Vector3(posData[3][1], posData[3][2], posData[3][3]))
    attach.pivot_object:setRotation(Vector3(posData[3][4], posData[3][5], posData[3][6]))
    mstu.selection.data.start_pos = posData

end

--@data   array {[1] = {[element] = old_property_value}, [2] = property_name, [3] = new_value}
function mstu.undo_redo:set_property(action, data)

    for element, value in pairs(data[1]) do
        if isElement(element) then
            exports.edf:edfSetElementProperty(element, data[2], action == "undo" and value or data[3])
        end
    end

    if mstu.attachment and data[2] == "model" then
        mstu.attachment:updateBoundingBox()
    end

    if mstu.selection.data.properties_to_be_updated then
        mstu.selection.data.properties_to_be_updated[data[2]] = action == "redo" and data[3] or nil
    end

end