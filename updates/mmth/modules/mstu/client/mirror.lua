function mstu:mirror_start()

    self.mirror_bounding_color = tocolor(0,155,0,255)
    self.mirror_surface_color = tocolor(0,155,0,100)
    self.measure_bounding_color = tocolor(155,0,0,255)
    self.measure_surface_color = tocolor(155,0,0,100)

    self.measure_surface_color_default = self.measure_surface_color
    self.measure_bounding_color_default = self.measure_bounding_color
    self.mirror_shaders = {
        x = dxCreateShader("data/shaders/mirror.fx"),
        y = dxCreateShader("data/shaders/mirror.fx"),
        z = dxCreateShader("data/shaders/mirror.fx")
    }

    self.mirror_normal_shaders = {
        x = dxCreateShader("data/shaders/mirror_orig.fx"),
        y = dxCreateShader("data/shaders/mirror_orig.fx"),
        z = dxCreateShader("data/shaders/mirror_orig.fx")
    }
    self.parent_mirror_elements = {}

    for axis, shader in pairs(self.mirror_shaders) do
        dxSetShaderValue(shader, "mirror"..axis:upper(), true)
        dxSetShaderValue(shader, "COLORIZE", 0.5,0.5,0.5)
    end

    for axis, shader in pairs(self.mirror_normal_shaders) do
        dxSetShaderValue(shader, "mirror"..axis:upper(), true)
    end

    self.previewShader = dxCreateShader("data/shaders/color.fx")	
    dxSetShaderValue(self.previewShader, "COLORIZE", 0.5,0.5,0.5)

    self:updateMirroredObjects()

    self.mirror_window = guiCreateWindow(sx/2-250, sy/2-110, 500, 220, "Apply mirror", false)
    self.mirror_button1 = guiCreateButton(150, 113+65, 101, 28, "Apply", false, self.mirror_window)
    self.mirror_button2 = guiCreateButton(269, 113+65, 101, 28, "Cancel", false, self.mirror_window)
    guiCreateLabel(15, 35, 87, 17, "Map name:", false, self.mirror_window)
    self.mirror_combobox = guiCreateComboBox(sx/2-203+116, sy/2-80+33-30, 285, sy/4, "", false)
    self.mirror_checkbox1 = guiCreateCheckBox(15, 63, 340, 35, "Remember this decision (until reconnect / tool restart)", true, false, self.mirror_window)
    self.mirror_checkbox2 = guiCreateCheckBox(15, 86, 500, 35, "Reduce drawing distance of mirrored objects by 5-10% to fix MTA appearance bug", true, false, self.mirror_window)
    self.mirror_checkbox3 = guiCreateCheckBox(15, 109, 360, 35, "Set drawing distance of mirrored objects (300 - max)", false, false, self.mirror_window)
    self.mirror_checkbox4 = guiCreateCheckBox(15, 132, 360, 35, "Set the same drawing distance for all objects", false, false, self.mirror_window)
    self.mirror_editDist = guiCreateEdit(400, 115, 50, 23, "300", false, self.mirror_window)
    mstu.enableEditDist()

    self.mirror_window2 = guiCreateWindow(sx/2-233, sy/2-137, 466, 273, "Mirror exclude list", false)
    guiCreateLabel(28, 32, 420, 60, "List of object models which won't be mirrored with mirror shader. \nSuch models have collisions by default. Objects should be simetrical. \nYou can add models for just one axis or for global which includes all axes.\nList models 1 by 1 and separate them with comma (e.g. 3358, 3437, 6959)", false, self.mirror_window2)
    self.mirror_memo = guiCreateMemo(26, 133, 413, 98, "", false, self.mirror_window2)
    self.mirror_radio1 = guiCreateRadioButton(36, 111, 59, 18, "Global", false, self.mirror_window2)
    self.mirror_radio2 = guiCreateRadioButton(101, 111, 31, 18, "X", false, self.mirror_window2)
    self.mirror_radio3 = guiCreateRadioButton(138, 111, 31, 18, "Y", false, self.mirror_window2)
    self.mirror_radio4 = guiCreateRadioButton(175, 111, 31, 18, "Z", false, self.mirror_window2)
    self.mirror_button1_1 = guiCreateButton(241, 242, 69, 21, "Cancel", false, self.mirror_window2)
    self.mirror_button1_2 = guiCreateButton(130, 240, 95, 23, "Save", false, self.mirror_window2)    

    self.mirror_radio_selected = self.mirror_radio1
    self.mirror_radio_id = {[self.mirror_radio1] = 1, [self.mirror_radio2] = 2, [self.mirror_radio3] = 3, [self.mirror_radio4] = 4}
    self.mirror_setting = {['col']=2, ['filter']=1}
    guiWindowSetSizable(self.mirror_window2, false)
    guiRadioButtonSetSelected(self.mirror_radio1, true)
    guiSetVisible(self.mirror_window2, false)
    guiWindowSetMovable(self.mirror_window, false)
    guiWindowSetSizable(self.mirror_window, false)
    guiSetVisible(self.mirror_window, false)
    guiSetVisible(self.mirror_combobox, false)
    guiSetProperty(self.mirror_combobox, "AlwaysOnTop", "True")
    addEventHandler("onClientGUIClick", self.mirror_button1, function() self.mirror_apply(false, true) end, false)
    addEventHandler("onClientGUIClick", self.mirror_button1_2, function(...) self.saveExceptionList(self, ...) end, false)
    addEventHandler("onClientGUIClick", self.mirror_button2, self.mirror_close_apply, false)
    addEventHandler("onClientGUIClick", self.mirror_button1_1, self.showEditList, false)
    addEventHandler("onClientGUIClick", self.mirror_radio1, self.updateMemoList, false)
    addEventHandler("onClientGUIClick", self.mirror_radio2, self.updateMemoList, false)
    addEventHandler("onClientGUIClick", self.mirror_radio3, self.updateMemoList, false)
    addEventHandler("onClientGUIClick", self.mirror_radio4, self.updateMemoList, false)
    addEventHandler("onClientGUIClick", self.mirror_checkbox3, self.enableEditDist, false)
    addEventHandler("onClientGUIClick", self.mirror_checkbox4, self.checkDistanceToAll, false)

    addEvent("onClientMapsGetForMirror", true)
    addEventHandler("onClientMapsGetForMirror", root, self.updateMirrorMapList)
    addEvent("onMirrorCreate", true)
    addEventHandler("onMirrorCreate", root, self.onMirrorCreate)
    addEvent("updateMirroredObjects", true)
    addEventHandler("updateMirroredObjects", root, function(...) self.updateMirroredObjects(self, ...) end)
    addEvent("clientLoadMirrorExcludeList", true)
    addEventHandler("clientLoadMirrorExcludeList", root, function(...) self.updateMirrorExcludeList(self, ...) end)
    
    triggerServerEvent("loadMirrorExcludeList", localPlayer)

end

function mstu:updateMirroredObjects(elements)

    local elements = type(elements) == "table" and elements
    if not self.mirrorNormalShader then
        self.mirrorNormalShader = {}
    end

    local dim = exports.editor_main:getWorkingDimension() or 200

    for k, object in pairs(elements or getElementsByType("object", getResourceRootElement(getResourceFromName("editor_main")))) do
        if object:getDimension() == dim then
            local shader = mstu:assignMirrorEffect(object, self.mirror_normal_shaders)
            self.mirrorNormalShader[object] = shader
        end
    end

end

function mstu:assignMirrorEffect(element, shader_array)

    if element and isElement(element) and tostring(element.type) == "object" and shader_array then

        local id = tostring(element.id)
        if string.find(id, "Mirror") then
            for axis, shader in pairs(shader_array) do
                if string.find(id, "Mirror"..axis:upper()) then
                    engineApplyShaderToWorldTexture(shader, "*", element)
                    return shader
                end
            end
        end
        
    end

    return false
end

function mstu.showMirror()
    
    if mstu.gui.enableDxWindow(mstu.gui.mirror_elements) then
        mstu.gui:closeSubWindows("mirror")
        mstu:mirrorRadioSwitch(mstu.gui.mirror_elements.mirror_axis)
    else
        mstu:onMirrorClose()
    end

end

function mstu.mirror_close()
    mstu.gui.enableDxWindow(mstu.gui.mirror_elements, false)
    mstu:onMirrorClose()
end

function mstu.mirror()
    mstu.selection:mirror()
end

function mstu.mirror_preview(axis, dir)

    if not mstu.show_mirror_preview then
        return
    end

    mstu:destroyMirrorPreview()
    mstu.mirror_preview_elements = {}

    local selectedElement = exports.editor_main:getSelectedElement()

    local elements = mstu:getSelectedElements()
    if not elements then
        return
    end

    local dim = localPlayer:getDimension()
    local axis_index = mstu.gui.mirror_elements.mirror_axis:getSelectedIndex()
    for element, type in pairs(elements) do

        if isElement(element) then

            local pos = edfGetPosition(element)
            local rot = edfGetRotation(element)

            if rot then
                
                if pos then
                    pos[axis] = pos[axis]+(mstu.show_mirror_preview[axis]-pos[axis])*2
                end

                local mirrorObject, is_object = mstu:createPreviewElement(element, type, pos)
                local z_rotated = false
                if mirrorObject and isElement(mirrorObject) then
                    
                    if is_object then
                        if element.model and mstu:isMirrorModelExcluded(axis_index, element) then
                            if axis == 'z' then
                                rotateElementAroundPivot(mirrorObject, pos, rot.x, rot.y*dir[3]+180, rot.z, type, dir)
                                z_rotated = true
                            end
                            engineApplyShaderToWorldTexture(mstu.previewShader, "*", mirrorObject)
                        else
                            engineApplyShaderToWorldTexture(mstu.mirror_shaders[axis], "*", mirrorObject)
                        end
                    end

                    mstu.parent_mirror_elements[mirrorObject] = element
                    mirrorObject:setDimension(dim)

                    if type ~= "vehicle" and type ~= "spawnpoint" then

                        if not z_rotated then
                            rotateElementAroundPivot(mirrorObject, pos, rot.x, rot.y*dir[3], rot.z, type, dir)
                        end

                    else

                        if axis == 'x' then
                            rotateElementAroundPivot(mirrorObject, pos, rot.x, rot.y*dir[3], rot.z, type, dir)
                        elseif axis == 'y' then
                            rotateElementAroundPivot(mirrorObject, pos, -rot.x, -rot.y*dir[3], rot.z+180, type, dir)
                        else
                            rotateElementAroundPivot(mirrorObject, pos, -rot.x+180, -rot.y*dir[3], rot.z+180, type, dir)
                        end

                    end

                    table.insert(mstu.mirror_preview_elements, mirrorObject)

                end
                
            end

        end

    end

end

function mstu:getSelectedElements()

    if mstu.selection:selectionExists() then
        return mstu.selection.data.elements
    else
        local selectedElement = exports.editor_main:getSelectedElement()
        if selectedElement and isElement(selectedElement) then
            return {[selectedElement] = selectedElement:getType()}
        else
            return false
        end
    end

end

function mstu:destroyMirrorPreview()

    if mstu.mirror_preview_elements then
        for k, element in pairs(mstu.mirror_preview_elements) do
            if element and isElement(element) then
                element:destroy()
            end
        end

        mstu.mirror_preview_elements = nil
    end

end

function mstu:onMirrorClose()
    self.show_mirror_preview = nil
    mstu:destroyMirrorPreview()
    mstu.mirror_expand(false)
    guiSetVisible(self.mirror_window2, false)
end

function mstu.getMirrorDir(axis)

    if axis == "x" then
        return {1, 1,-1,-1}
    elseif axis == "y" then
        return {1,-1, 1,-1}
    else
        return {1,-1,-1, 1}
    end
    
end

function mstu:getAxis()
    if self.mirror_axis then
        return self.mirror_axis == 1 and 'x' or self.mirror_axis == 2 and 'y' or 'z'
    end
    return 'x'
end

function mstu:mirrorRadioSwitch(DX)

    if DX.ID == self.gui.mirror_elements.mirror_axis.ID then

        self.show_mirror_preview = Vector3(getWorldPositionFromScreen(50, true))
        self.mirror_axis = self.gui.mirror_elements.mirror_axis:getSelectedIndex()

        local axis = self:getAxis()
        if self.show_mirror_preview and tonumber(self.show_mirror_preview[axis]) then
            self.gui.mirror_elements.position.text = round(self.show_mirror_preview[axis], 3)
        else
            self.mirror_axis = nil
        end

        self.onMirrorAutoUpdate()

    elseif DX.ID == self.gui.mirror_elements.auto_update.ID then

        self.onMirrorAutoUpdate()

    elseif DX.ID == self.gui.mirror_sub_elements.collisions.ID then

        --on server only
        local index = self.gui.mirror_sub_elements.collisions:getSelectedIndex()
        mstu.mirror_setting["col"] = index
        if index == 1 then
            exports.editor_gui:outputMessage("Warning! Asymmetrical objects with mirror shader will have wrong collisions", 225, 225, 50, 5500)
        end

    elseif DX.ID == self.gui.mirror_sub_elements.filter.ID then

        local index = self.gui.mirror_sub_elements.filter:getSelectedIndex()
        mstu.mirror_setting["filter"] = index
        if index == 2 then
            exports.editor_gui:outputMessage("All objects will have shader effect with no exception", 225, 225, 50, 5500)
        end

    end

end

function mstu:mirrorOnRender()

    if self.show_mirror_preview and tonumber(self.mirror_axis) and not self.hide_surface then

        local axis = self:getAxis()
        local pos = Vector3(getWorldPositionFromScreen(50, true))
        pos[axis] = self.show_mirror_preview[axis]

        self:drawWall(pos, 100, self.mirror_axis, self.mirror_surface_color, self.mirror_bounding_color)

    end

    if tonumber(self.measure_state) then

        self.measure_pos = Vector3(getWorldPositionFromScreen(50, true))
        self:drawWall(self.measure_pos, 10, self.mirror_axis, self.measure_surface_color, self.measure_bounding_color)
        
        if self.measure_array and self.measure_array[1] then

            local pos = Vector3(self.measure_pos.x, self.measure_pos.y, self.measure_pos.z)
            local axis = self:getAxis()
            pos[axis] = self.measure_array[1][axis]
            
            self:drawWall(pos, 10, self.mirror_axis, self.measure_surface_color, self.measure_bounding_color)

        end
    end

    if self.mirror_update_delay and self.mirrorUpdateTick and getTickCount() - self.mirrorUpdateTick > 300 then
        self.onMirrorAutoUpdate()
    end

end

function mstu:drawWall(pos, size, axis, color1, color2)

    if axis == 1 then
        dxDrawMaterialLine3D(pos.x, pos.y, pos.z-size, pos.x, pos.y, pos.z+size, self.selection.texture, size*2, color1, pos.x+size*2, pos.y, pos.z)
        dxDrawLine3D(pos.x, pos.y-size, pos.z+size, pos.x, pos.y+size, pos.z+size, color2, 10)
        dxDrawLine3D(pos.x, pos.y-size, pos.z-size, pos.x, pos.y+size, pos.z-size, color2, 10)
        dxDrawLine3D(pos.x, pos.y+size, pos.z-size, pos.x, pos.y+size, pos.z+size, color2, 10)
        dxDrawLine3D(pos.x, pos.y-size, pos.z-size, pos.x, pos.y-size, pos.z+size, color2, 10)
    elseif axis == 2 then
        dxDrawMaterialLine3D(pos.x, pos.y, pos.z-size, pos.x, pos.y, pos.z+size, self.selection.texture, size*2, color1, pos.x, pos.y+size*2, pos.z)
        dxDrawLine3D(pos.x-size, pos.y, pos.z+size, pos.x+size, pos.y, pos.z+size, color2, 10)
        dxDrawLine3D(pos.x-size, pos.y, pos.z-size, pos.x+size, pos.y, pos.z-size, color2, 10)
        dxDrawLine3D(pos.x+size, pos.y, pos.z-size, pos.x+size, pos.y, pos.z+size, color2, 10)
        dxDrawLine3D(pos.x-size, pos.y, pos.z-size, pos.x-size, pos.y, pos.z+size, color2, 10)
     else
        dxDrawMaterialLine3D(pos.x-size, pos.y, pos.z, pos.x+size, pos.y, pos.z, self.selection.texture, size*2, color1, pos.x, pos.y, pos.z+size*2)
        dxDrawLine3D(pos.x+size, pos.y-size, pos.z, pos.x+size, pos.y+size, pos.z, color2, 10)
        dxDrawLine3D(pos.x-size, pos.y-size, pos.z, pos.x-size, pos.y+size, pos.z, color2, 10)
        dxDrawLine3D(pos.x-size, pos.y+size, pos.z, pos.x+size, pos.y+size, pos.z, color2, 10)
        dxDrawLine3D(pos.x-size, pos.y-size, pos.z, pos.x+size, pos.y-size, pos.z, color2, 10)
    end

end

function mstu.mirror_update()

    if tonumber(mstu.mirror_axis) then
        local axis = mstu:getAxis()
        mstu.mirror_preview(axis, mstu.getMirrorDir(axis))
    end

end

function mstu.mirrorEditChange(editbox)

    if editbox.ID == mstu.gui.mirror_elements.position.ID then
        mstu.show_mirror_preview[mstu:getAxis()] = mstu.gui.mirror_elements.position.text
        mstu.onMirrorAutoUpdate()
    end

end

function mstu.mirror_apply(mapName, editScript)

    if not mapName then

        mapName = guiGetText(mstu.mirror_combobox)
        if mapName == "" then
            return
        end

        if guiCheckBoxGetSelected(mstu.mirror_checkbox1) then
            mstu.mirror_mapName = mapName
        end

    end
    
    mstu.mirror_update()
    if #mstu.mirror_preview_elements == 0 then
        return exports.editor_gui:outputMessage("No elements to be mirrored", 225, 225, 50, 3500)
    end

    local axis = mstu:getAxis()
    local data_array = {}
    local axis_index = mstu.gui.mirror_elements.mirror_axis:getSelectedIndex()

    for k, element in pairs(mstu.mirror_preview_elements) do

        local parent = mstu.parent_mirror_elements[element]
        if isElement(element) and parent and isElement(parent) then

            local px,py,pz = getElementPosition(element)
            local rx,ry,rz = getElementRotation(element)

            table.insert(data_array, {parent, px,py,pz, rx,ry,rz, parent:getType(), mstu:isMirrorModelExcluded(axis_index, parent)})

        end
        
    end

    local drawDist = false

    if guiCheckBoxGetSelected(mstu.mirror_checkbox3) then
        drawDist = tonumber(guiGetText(mstu.mirror_editDist))
    end

    do
        mstu.mirror_close_apply()
        triggerServerEvent("onSelectionMirrorCreate", localPlayer, data_array, mstu:getAxis():upper(), mapName, mstu.mirror_setting["col"] == 1, editScript, guiCheckBoxGetSelected(mstu.mirror_checkbox2), drawDist, guiCheckBoxGetSelected(mstu.mirror_checkbox4))
        exports.editor_gui:outputMessage("Mirror created", 50, 225, 50, 3500)
    end
    
end

function mstu:isMirrorModelExcluded(axis, element)

    if mstu.mirror_setting["filter"] ~= 1 then
        return false
    end

    if element and tostring(element.type) == "object" and self.mirror_exclude_array then
        local model = tostring(element.model)
        if self.mirror_exclude_array[1][model] or self.mirror_exclude_array[axis+1][model] then
            return true
        end
    end

    return false
end

function mstu.mirrorOpenApplyWindow()

    if not mstu:getSelectedElements() then
        return exports.editor_gui:outputMessage("Select element/s first", 225, 50, 50, 3500)
    end

    if mstu.mirror_mapName then
        return mstu.mirror_apply(mstu.mirror_mapName)
    end

    triggerServerEvent("onServerMapsGet", localPlayer, "mirror")
    local state = not guiGetVisible(mstu.mirror_window)
    guiSetVisible(mstu.mirror_window, state)
    guiSetVisible(mstu.mirror_combobox, state)
end

function mstu.mirror_close_apply()
    guiSetVisible(mstu.mirror_window, false)
    guiSetVisible(mstu.mirror_combobox, false)
end

function mstu.onMirrorCreate(id, axis)

    mstu:destroyMirrorPreview()
    local dim = localPlayer:getDimension()
    for k, object in pairs(getElementsByType("object", getResourceRootElement(getResourceFromName("editor_main")))) do
        if object:getDimension() == dim then
            local id = tostring(object:getID())
            if string.find(id, "Mirror"..axis) then
                engineApplyShaderToWorldTexture(mstu.mirror_normal_shaders[axis:lower()], "*", object)
            end
        end
    end

end

function mstu.updateMirrorMapList(maps)

    table.sort(maps, function(a,b) return a[1]<b[1] end)
    guiComboBoxClear(mstu.mirror_combobox)

    for k, data in pairs(maps) do
        guiComboBoxAddItem(mstu.mirror_combobox, data[1])
    end

    for k, data in pairs(maps) do
        guiSetText(mstu.mirror_combobox, data[1])
        break
    end

end

function mstu.display_mirror_surface()

    mstu.hide_surface = not mstu.hide_surface
    if mstu.hide_surface then
        mstu.gui.mirror_elements.eye.color = {155,155,155,255}
    else
        mstu.gui.mirror_elements.eye.color = {70,70,155,255}
    end

end

function mstu.measure_dist()

    mstu.measure_state = 1
    mstu.gui.mirror_elements.measure.color = {155,70,70,255}
    mstu.measure_array = {}
    exports.editor_gui:outputMessage("Select first position", 50, 225, 50, 3500)

end

function mstu:measureOnKey()
    
    if not self.measure_pos or self.measure_done then
        return
    end

    self.measure_state = self.measure_state + 1

    table.insert(self.measure_array, self.measure_pos)

    self.measure_surface_color = tocolor(0,0,155,100)
    self.measure_bounding_color = tocolor(0,0,155,155)
    setTimer(function()
        self.measure_surface_color = self.measure_surface_color_default
        self.measure_bounding_color = self.measure_bounding_color_default
        if self.measure_done then
            self.measure_done = nil
            self.measure_state = nil
        end
    end, 100, 1)
    
    if self.measure_state == 2 then

        exports.editor_gui:outputMessage("Select second position", 50, 225, 50, 3500)
        
    elseif self.measure_state == 3 then

        local axis = self:getAxis()
        exports.editor_gui:outputMessage("DISTANCE: "..round(math.abs(self.measure_array[2][axis]-self.measure_array[1][axis]),3).." M", 50, 225, 50, 6000)
        mstu.gui.mirror_elements.measure.color = {155,155,155,255}

        self.measure_done = true
    end

end

function mstu.onMirrorAutoUpdate()

    if mstu.gui.mirror_elements.auto_update:getSelectedIndex() == 1 then

        if not mstu.mirrorUpdateTick or (getTickCount() - mstu.mirrorUpdateTick > 300) then
            mstu.mirror_update()
            mstu.mirror_update_delay = nil
        else
            mstu.mirror_update_delay = true 
        end

        mstu.mirrorUpdateTick = getTickCount()
    end

end

function mstu.mirrorResetSurfacePosition()
    mstu:mirrorRadioSwitch(mstu.gui.mirror_elements.mirror_axis)
end

function mstu.addMirrorEffect()
    
    local elements = mstu:getSelectedElements()
    if elements then

        if mstu.selection:selectionExists() then
            mstu.selection:destroyGroup()
        end

        local axis = mstu:getAxis()
        local shader = mstu.mirror_normal_shaders[axis]
        if not shader then
            return
        end

        for element, type in pairs(elements) do

            if type == "object" then
                if not string.find(tostring(element.id), "_Mirror.") then
                    engineApplyShaderToWorldTexture(shader, "*", element)
                    mstu.mirrorNormalShader[element] = shader
                    triggerServerEvent("setElementEditorID", root, element, tostring(element.id).."_Mirror"..axis:upper(), false)
                end

            end

        end

    else
        return exports.editor_gui:outputMessage("Select element/s first", 225, 50, 50, 3500)
    end
    
    exports.editor_gui:outputMessage("Shader effect applied", 50, 225, 50, 3500)

end

function mstu.removeMirrorEffect()

    local elements = mstu:getSelectedElements()
    if elements then

        if mstu.selection:selectionExists() then
            mstu.selection:destroyGroup()
        end
        
        for element, type in pairs(elements) do
            if type == "object" then

                if mstu.mirrorNormalShader[element] then
                    engineRemoveShaderFromWorldTexture(mstu.mirrorNormalShader[element], "*", element)
                    mstu.mirrorNormalShader[element] = nil
                end

                if string.find(tostring(element.id), "_Mirror.") then
                    local id = string.gsub(element.id, "_Mirror.", '')
                    triggerServerEvent("setElementEditorID", root, element, id, true)
                end

            end

        end

    else
        return exports.editor_gui:outputMessage("Select element/s first", 225, 50, 50, 3500)
    end

    exports.editor_gui:outputMessage("Shader effect removed", 50, 225, 50, 3500)

end

function mstu.showEditList()

    guiSetVisible(mstu.mirror_window2, not guiGetVisible(mstu.mirror_window2))

    if mstu.mirror_radio_selected and mstu.mirror_exclude_array then
        local id = mstu.mirror_radio_id[mstu.mirror_radio_selected]
        mstu.updateMirrorMemo(id)
    end

end

function mstu.mirror_expand(state)

    if type(state)~="boolean" then
        state = nil
    end

    if mstu.gui.enableDxWindow(mstu.gui.mirror_sub_elements, state) then
        mstu.gui.mirror_elements.expand.buttonColor = {125,125,125}
        mstu.gui.mirror_elements.expand.borderColor = {55,55,55}
        mstu.gui.mirror_elements.title.posX = sx-sy*0.22 + sy*0.015-sy*0.221
    else
        mstu.gui.mirror_elements.expand.buttonColor = {15,125,15}
        mstu.gui.mirror_elements.expand.borderColor = {5,50,5}
        mstu.gui.mirror_elements.title.posX = sx-sy*0.22 + sy*0.015
    end

end

function mstu:saveExceptionList()

    if self.mirror_radio_selected and mstu.mirror_radio_id[self.mirror_radio_selected] then

        local models = guiGetText(self.mirror_memo)
        local model_array = {}
        if models ~= "" then
            for model in string.gmatch(models, '([^,]+)') do
                if tonumber(model) then
                    model_array[tostring(model):gsub("\n",'')] = true
                end
            end
        end

        local id = self.mirror_radio_id[self.mirror_radio_selected]
        if id then
            self.mirror_exclude_array[id] = model_array
            triggerServerEvent("saveMirrorExcludeList", localPlayer, id, model_array)
            exports.editor_gui:outputMessage("List updated", 50, 225, 50, 3500)
        end

    end

end

function mstu:updateMirrorExcludeList(list_array)
    self.mirror_exclude_array = list_array
end

function mstu.updateMemoList()

    mstu.mirror_radio_selected = source
    if mstu.mirror_exclude_array then
        local id = mstu.mirror_radio_id[source]
        mstu.updateMirrorMemo(id)
    end

end

function mstu.enableEditDist()

    if guiCheckBoxGetSelected(mstu.mirror_checkbox3) then
        guiSetEnabled(mstu.mirror_editDist, true)
        guiSetAlpha(mstu.mirror_editDist, 1)
    else
        guiSetEnabled(mstu.mirror_editDist, false)
        guiSetAlpha(mstu.mirror_editDist, 0.5)
        guiCheckBoxSetSelected(mstu.mirror_checkbox4, false)
    end

end

function mstu.checkDistanceToAll()

    if guiCheckBoxGetSelected(source) then
        guiCheckBoxSetSelected(mstu.mirror_checkbox3, true)
        mstu.enableEditDist()
    end

end

function mstu.updateMirrorMemo(id)

    if id then

        if mstu.mirror_exclude_array[id] then

            local text = ""
            for model in pairs(mstu.mirror_exclude_array[id]) do
                text = text..model..", "
            end

            if string.len(text) > 2 then
                text = string.sub(text, 1, string.len(text)-2)
            end

            guiSetText(mstu.mirror_memo, text)

            return true

        else

            guiSetText(mstu.mirror_memo, "")

        end

    end

end