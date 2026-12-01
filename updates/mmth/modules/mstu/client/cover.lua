--Visit: thecrewgaming.com
--copyright by Krzysztof


-----------------------------------

function mstu.gui:startCover()

    mstu.cover_line_color = tocolor(255,255,255,255)
    mstu.cover_text_color = tocolor(255,125,50,255)
    
    mstu.coverObjects = {}
    mstu.coverRotationPreSet = {
        [1] = {0,270,0},
        [2] = {0,90,0},
        [3] = {90,0,0},
        [4] = {90.001,180.001,0},
        [5] = {180,0,0}
    }

    self.row_name = {"front", "back", "left", "right", "bottom"}
    self.index_from_row_name = {}
    for k, name in pairs(self.row_name) do
        self.index_from_row_name[name] = k
    end

    local dist = 20
    self.row_pos = {{100-dist,100,1000}, {100+dist,100,1000}, {100,100-dist,1000}, {100,100+dist,1000}, {100,100,1000-dist}}
    
    self.cover_settings = {
        button = {},
        window = {},
        label = {},
        combobox = {}
    }

    self.cover_settings.window[1] = guiCreateWindow(sx/2-196, sy/2-193, 392, 386, "Cover settings", false)
    guiWindowSetSizable(self.cover_settings.window[1], false)
    guiSetVisible(self.cover_settings.window[1], false)

    self.cover_settings.label[1] = guiCreateLabel(12, 30, 146, 22, "Set default cover model", false, self.cover_settings.window[1])
    self.cover_settings.label[2] = guiCreateLabel(12, 86, 71, 21, "side:", false, self.cover_settings.window[1])
    self.cover_settings.label[3] = guiCreateLabel(12, 60, 71, 21, "model:", false, self.cover_settings.window[1])
    self.cover_settings.label[4] = guiCreateLabel(12, 112, 104, 20, "new cover model:", false, self.cover_settings.window[1])
    self.cover_settings.combobox[1] = guiCreateComboBox(138, 83, 122, 200, "", false, self.cover_settings.window[1])
    self.cover_settings.combobox[2] = guiCreateComboBox(138, 57, 122, 130, "", false, self.cover_settings.window[1])
    self.cover_settings.combobox[3] = guiCreateComboBox(138, 109, 122, 200, "", false, self.cover_settings.window[1])
    self.cover_settings.button[1] = guiCreateButton(292, 83, 90, 25, "Apply", false, self.cover_settings.window[1])
    self.cover_settings.label[5] = guiCreateLabel(12, 155, 146, 22, "Remove cover setting", false, self.cover_settings.window[1])
    self.cover_settings.button[2] = guiCreateButton(9, 352, 65, 20, "Ok", false, self.cover_settings.window[1])
    self.cover_settings.label[6] = guiCreateLabel(0, 324, 389, 18, "_______________________________________________________________________", false, self.cover_settings.window[1])
    self.cover_settings.label[7] = guiCreateLabel(12, 211, 71, 21, "side:", false, self.cover_settings.window[1])
    self.cover_settings.label[8] = guiCreateLabel(12, 185, 104, 20, "model:", false, self.cover_settings.window[1])
    self.cover_settings.label[9] = guiCreateLabel(12, 237, 104, 20, "cover model:", false, self.cover_settings.window[1])
    self.cover_settings.combobox[4] = guiCreateComboBox(138, 208, 122, 200, "", false, self.cover_settings.window[1])
    self.cover_settings.combobox[5] = guiCreateComboBox(138, 182, 122, 130, "", false, self.cover_settings.window[1])
    self.cover_settings.combobox[6] = guiCreateComboBox(138, 234, 122, 200, "", false, self.cover_settings.window[1])
    self.cover_settings.button[3] = guiCreateButton(292, 208, 90, 25, "Remove", false, self.cover_settings.window[1])    

    for l, name in ipairs(self.row_name) do
        guiComboBoxAddItem(self.cover_settings.combobox[1], name)
        guiComboBoxAddItem(self.cover_settings.combobox[4], name)
    end
    guiComboBoxAddItem(self.cover_settings.combobox[1], "all")
    guiComboBoxAddItem(self.cover_settings.combobox[4], "all")
    guiSetText(self.cover_settings.combobox[1], "all")
    guiSetText(self.cover_settings.combobox[4], "all")


    addEventHandler("onClientGUIClick", self.cover_settings.button[1], mstu.coverApplySetting, false)
    addEventHandler("onClientGUIClick", self.cover_settings.button[2], mstu.coverCloseSettings, false)
    addEventHandler("onClientGUIClick", self.cover_settings.button[3], mstu.coverRemoveSetting, false)
    addEvent("onClientCoverDataGet", true)
    addEventHandler("onClientCoverDataGet", root, mstu.getCoverData)
    addEvent("onClientCoverComboboxUpdate", true)
    addEventHandler("onClientCoverComboboxUpdate", root, mstu.doUpdateCoverComboboxes)
    addEvent("onClientCoverRefresh", true)
    addEventHandler("onClientCoverRefresh", root, mstu.cover_refresh)

end

function mstu.cover()
    
    if mstu.gui.enableDxWindow(mstu.gui.cover_elements) then
        mstu.cover_refresh()
        mstu.gui:closeSubWindows("cover")
    else
        mstu.onCoverClose()
    end

end

function mstu.cover_close()
    mstu.gui.enableDxWindow(mstu.gui.cover_elements, false)
    mstu.onCoverClose()
end

function mstu.onCoverClose()
    mstu.cover_destroyElements()
    mstu.coverClearGui()
end

function mstu.cover_open_save()

    mstu.save_enabled = true
    mstu.cover_show_lines = true
    mstu:showPreview(true)
    mstu.gui.enableDxWindow(mstu.gui.cover_elements_save, true)
    mstu.gui.enableDxWindow(mstu.gui.cover_elements, false)

    mstu.coverElement = Object(3458, 100,100,1000)
    mstu:setElementPropertiesForPreview(mstu.coverElement)
    mstu.gui.cover_object.model.text = 3458
    mstu.gui.cover_object.scale.text = 1
    mstu.previewBlockArea = {(sx-sy)/sx, (sy*0.75)/sy, 1, (sy*0.75+sy*0.235)/sy}

    mstu.gui.cover_object.doublesided:setIndex(2)
    mstu.gui.cover_object.collisions:setIndex(2)
    mstu.gui.cover_object.preview:setIndex(1)

    for k=1, 5 do
        mstu.gui.cover_edit_model[k][2]:setIndex(1)
        mstu.gui.cover_edit_model[k][1].text = "Type ID"
    end

    for k=1, 5 do
        for i=1, 3 do
            mstu.gui.cover_edit_id[k][i].text = 0
        end
    end

    for k=1, 5 do
        
        if not isElement(mstu.coverObjects[k]) then
            mstu.coverObjects[k] = Object(3000, 100,100,1000)
            mstu:setElementPropertiesForPreview(mstu.coverObjects[k])
        else
            mstu.coverObjects[k]:setScale(1)
            mstu.coverObjects[k]:setModel(3000)
            mstu.coverObjects[k]:setPosition(100,100,1000)
        end

        local rx,ry,rz = 0,0,0
        if mstu.coverRotationPreSet[k][1] ~= 0 then
            rx,ry,rz = rotateX(rx,ry,rz,mstu.coverRotationPreSet[k][1])
        elseif mstu.coverRotationPreSet[k][2] ~= 0 then
            rx,ry,rz = rotateY(rx,ry,rz,mstu.coverRotationPreSet[k][2])
        elseif mstu.coverRotationPreSet[k][3] ~= 0 then
            rx,ry,rz = rotateZ(rx,ry,rz,mstu.coverRotationPreSet[k][3])   
        end

        mstu.gui.cover_edit_id[k][4].text = mstu.coverRotationPreSet[k][1]
        mstu.gui.cover_edit_id[k][5].text = mstu.coverRotationPreSet[k][2]
        mstu.gui.cover_edit_id[k][6].text = mstu.coverRotationPreSet[k][3]

        mstu.coverObjects[k]:setRotation(Vector3(rx,ry,rz))

    end

    for k=1,5 do
        mstu.coverObjects[k]:setDimension(mstu.gui.cover_edit_model[k][2]:getSelectedIndex() == 2 and 218 or 202)
    end

end

function mstu.cover_save_close()

    mstu.save_enabled = false
    mstu.showPreview(false)
    mstu.gui.enableDxWindow(mstu.gui.cover_elements_save, false)
    mstu.gui.enableDxWindow(mstu.gui.cover_elements, true)
    mstu.previewBlockArea = nil

    if mstu.coverElement then
        mstu.coverElement:destroy()
        mstu.coverElement = nil
    end

    mstu.cover_model_data = nil
    mstu.cover_refresh()

end

function mstu.valueChangerUpdatePos(k)
    mstu:cover_updatePos(k)
end

function mstu:coverOnRender()

    if self.coverElement then

        if self.cover_show_lines then

            for k=1,5 do

                local x,y,z = unpack(self.gui.row_pos[k])
                local px,py,pz = getElementPosition(localPlayer) 
                local distance = getDistanceBetweenPoints3D ( x,y,z,px,py,pz ) 
                if distance <= 300 then 
                    local sx,sy = getScreenFromWorldPosition ( x, y, z+0.95, 0.06 ) 
                    if sx then
                        local scale = 1/(0.3 * (distance / 150)) 
                        do
                            dxDrawText(self.gui.row_name[k], sx, sy - 30, sx, sy + 30, mstu.cover_text_color, math.min ( 0.4*(150/distance)*1.4,4), "bankgothic", "center", "center", false, false, false ) 
                            dxDrawLine3D(100,100,1000, x,y,z, self.cover_line_color, 5.0)
                        end
                    end
                end 

            end

        end

    end

end

function mstu.coverUpdateScale(scale)

    local scale = tonumber(mstu.gui.cover_object.scale.text)
    if scale and mstu.coverObjects then
        for k, element in pairs(mstu.coverObjects) do
            element:setScale(scale)
        end
    end

end

function mstu:cover_updatePos(k)

    local px,py,pz = tonumber(self.gui.cover_edit_id[k][1].text), tonumber(self.gui.cover_edit_id[k][2].text), tonumber(self.gui.cover_edit_id[k][3].text) 
    local rx,ry,rz = tonumber(self.gui.cover_edit_id[k][4].text), tonumber(self.gui.cover_edit_id[k][5].text), tonumber(self.gui.cover_edit_id[k][6].text)

    if px and py and pz then
        mstu.coverObjects[k]:setPosition(100+px,100+py,1000+pz)
    end

    if rx and ry and rz then

        local rot_x,rot_y,rot_z = 0,0,0
        if rx ~= 0 then
            rot_x,rot_y,rot_z = rotateX(rot_x,rot_y,rot_z,rx)
        end
        if ry ~= 0 then
            rot_x,rot_y,rot_z = rotateY(rot_x,rot_y,rot_z,ry)
        end
        if rz ~= 0 then
            rot_x,rot_y,rot_z = rotateZ(rot_x,rot_y,rot_z,rz)
        end

        do
            mstu.coverObjects[k]:setRotation(rot_x,rot_y,rot_z)
        end

    end

end

function mstu.cover_c1(k)
    mstu.cover_c(1)
end

function mstu.cover_c2(k)
    mstu.cover_c(2)
end

function mstu.cover_c3(k)
    mstu.cover_c(3)
end

function mstu.cover_c4(k)
    mstu.cover_c(4)
end

function mstu.cover_c5(k)
    mstu.cover_c(5)
end

function mstu.cover_c(k)

    for i=1,6 do
        mstu.gui.cover_edit_id[k][i].text = 0
    end

end

function mstu.coverEditChange(editbox)

    if mstu.save_enabled then

        if editbox.ID == mstu.gui.cover_object.model.ID then

            local model = mstu.coverSetModel(mstu.coverElement, mstu.gui.cover_object.model)
            if model then
                mstu.libPreview.currentRadius = math.min(mstu.libPreview.currentRadius, engineGetModelLODDistance(model))
            end

            return

        elseif editbox.ID == mstu.gui.cover_object.scale.ID then

            mstu.coverUpdateScale()

            return
        end
        
        for k=1, 5 do
            
            if editbox.ID == mstu.gui.cover_edit_model[k][1].ID then
                    
                mstu.coverSetModel(mstu.coverObjects[k], mstu.gui.cover_edit_model[k][1])
                return

            end

        end

        for k=1,5 do
            for i=1,6 do
                if editbox.ID == mstu.gui.cover_edit_id[k][i].ID then
                    return mstu:cover_updatePos(k)
                end
            end
        end

    end
        
end

function mstu.coverSetModel(element, editbox)

    local model = tonumber(editbox.text)
    if model and getObjectNameFromModel(model) and isElement(element) then
        element:setModel(model)
        return model
    end

    return false
end

function mstu:coverShowHide(DX)

    if self.save_enabled then

        for k=1, 5 do
            if DX.ID == self.gui.cover_edit_model[k][2].ID and self.coverObjects[k] then
                self.coverObjects[k]:setDimension(self.gui.cover_edit_model[k][2]:getSelectedIndex() == 2 and 218 or 202)
                return
            end
        end

        if DX.ID == mstu.gui.cover_object.doublesided.ID then
            for k=1, 5 do
                self.coverObjects[k]:setDoubleSided(mstu.gui.cover_object.doublesided:getSelectedIndex() == 1 and true or false)
            end
        elseif DX.ID == mstu.gui.cover_object.preview.ID then
            self.cover_show_lines = mstu.gui.cover_object.preview:getSelectedIndex() == 1 and true or false
        elseif  DX.ID == mstu.gui.cover_object.dayNight.ID and mstu.old_editor_set then

            if mstu.gui.cover_object.dayNight:getSelectedIndex() == 1 then
                setTime(mstu.old_editor_set.time[1], mstu.old_editor_set.time[2])
                setWeather(mstu.old_editor_set.weather)
            elseif mstu.gui.cover_object.dayNight:getSelectedIndex() == 2 then
                setTime(12,0)
                setWeather(0)
            else
                setTime(5,0)
                setWeather(17)
            end

        end

    elseif krzyLib.dxGetEnabled(mstu.gui.cover_elements[1]) then

        if DX.ID == self.gui.cover_elements.refreshRadio.ID then

            local state = self.gui.cover_elements.refreshRadio:getSelectedIndex() == 1 and true or false
            for k=1, 5 do
                mstu.enableSidePreview(k, state)
            end

            return
        end

        for k=1, 5 do
            if DX.ID == self.gui.cover_elements["coverEnabled"..k].ID then
                mstu.enableSidePreview(k, self.gui.cover_elements["coverEnabled"..k]:getSelectedIndex() == 1)
                return
            end
        end

    end

end

function mstu.cover_save()

    local data_array = {}

    for k=1, 5 do

        if mstu.gui.cover_edit_model[k][2]:getSelectedIndex() == 1 then

            local model = tonumber(mstu.gui.cover_edit_model[k][1].text)
            if model and getObjectNameFromModel(model) then

                data_array[k] = {}

                for i=1, 6 do
                    data_array[k][i] = mstu.gui.cover_edit_id[k][i].text
                end

                data_array[k].model = model

            end
            
        end

    end

    data_array.model = mstu.gui.cover_object.model.text
    data_array.scale = mstu.gui.cover_object.scale.text
    data_array.doublesided = mstu.gui.cover_object.doublesided:getSelectedIndex() == 1 and true or false
    data_array.collisions = mstu.gui.cover_object.collisions:getSelectedIndex() == 1 and true or false

    do
        triggerServerEvent("onCoverSave", localPlayer, data_array)
        mstu.cover_save_close()
        exports.editor_gui:outputMessage("Valid models have been saved", 50, 225, 50, 3500)
    end

end

function mstu.cover_refresh()

    if mstu.gui.cover_elements.refreshRadio:getSelectedIndex() == 1 then
        
        if mstu.selection:selectionExists() then

            if not mstu.selection.dominating_model then
                mstu.selection.dominating_model = mstu.selection:getDominatingModel()
            end

        else

            local selectedElement = exports.editor_main:getSelectedElement()
            if selectedElement and isElement(selectedElement) and selectedElement:getType() == "object" then
                mstu.selection.dominating_model = selectedElement:getModel()
            else
                mstu.selection.dominating_model = nil
            end

        end

        if mstu.selection.dominating_model then
            triggerServerEvent("getCoverData", localPlayer, mstu.selection.dominating_model)
            return true
        else
            return mstu.cover_destroyElements()
        end

    end
    
    return false
end

function mstu.getCoverData(data, data_default)

    mstu.cover_model_data = data
    mstu.cover_model_data_default = data_default
    mstu.cover_model_data_index = {}

    for side, data in pairs(mstu.cover_model_data) do

        local count = 1
        mstu.cover_model_data_index[side] = {}
        for id, element_data in pairs(data) do
            mstu.cover_model_data_index[side][count] = string.sub(id, 3)
            mstu.cover_model_data_index[side][id] = count
            count = count + 1
        end

    end

    local selectedElement = exports.editor_main:getSelectedElement()
    if mstu.selection:selectionExists() or (selectedElement and isElement(selectedElement) and selectedElement:getType() == "object") then
        mstu.setEditsToDefault(true)
        mstu.cover_refresh_objects()
    else
        return mstu.cover_destroyElements()
    end

end

function mstu.coverSetModelToAll()

    local model = tonumber(mstu.gui.cover_elements.setToAllEdit.text)
    if model then
        for k=1, 5 do
            mstu.gui.cover_elements["coverModel"..k].text = model 
        end
    else
        mstu.setEditsToDefault()
    end
    
end

function mstu.setEditsToDefault(clear)

    if type(mstu.cover_model_data_default) == "table" then
        for k=1, 5 do

            local key = tostring(k)
            local model = mstu.cover_model_data_default[k] or mstu.cover_model_data_default[key]
            if model then
                mstu.gui.cover_elements["coverModel"..key].text = model or mstu.gui.cover_elements["coverModel"..key].text
            elseif clear then
                mstu.gui.cover_elements["coverModel"..key].text = ""
            end
            
        end
    end

end

function mstu.cover_refresh_objects()

    if mstu.gui.cover_elements.refreshRadio:getSelectedIndex() == 1 and mstu.cover_model_data and mstu.selection.dominating_model then

        mstu.cover_destroyElements()
        mstu.previewElements = {}

        local dim = localPlayer:getDimension()
        local selectedElement = exports.editor_main:getSelectedElement()
        local elementArray = (mstu.selection:selectionExists() and mstu.selection.data.elements) or (selectedElement and selectedElement:getType() == "object" and {[selectedElement]="object"})
        if not elementArray then
            return
        end

        for k=1, 5 do

            local side_name = mstu.gui.row_name[k]
            local data = mstu.cover_model_data[side_name]
            local model = tonumber(mstu.gui.cover_elements["coverModel"..k].text)
            local modelStr = "id"..tostring(mstu.gui.cover_elements["coverModel"..k].text)

            if model and data and data[modelStr] and mstu.gui.cover_elements["coverEnabled"..k]:getSelectedIndex() == 1 then

                local collisions_state = data[modelStr].collisions == "true" and true or false
                local doublesided_state = data[modelStr].doublesided == "true" and true or false
                local scale = tonumber(data[modelStr].scale) or 1
                local pos = Vector3(tonumber(data[modelStr].posX), tonumber(data[modelStr].posY), tonumber(data[modelStr].posZ))
                local rx0,ry0,rz0 = tonumber(data[modelStr].rotX), tonumber(data[modelStr].rotY), tonumber(data[modelStr].rotZ)

                if pos then

                    mstu.previewElements[side_name] = {}

                    for element, type in pairs(elementArray) do

                        if type == "object" and element:getModel() == mstu.selection.dominating_model then

                            local matrix = element:getMatrix()
                            local tPos = matrix:transformPosition(pos)

                            local rx,ry,rz = edfGetElementRotation(element)
                            if rx0 and rx0 ~= 0 then
                                rx,ry,rz = rotateX(rx,ry,rz,rx0)
                            end
                            if ry0 and ry0 ~= 0 then
                                rx,ry,rz = rotateY(rx,ry,rz,ry0)
                            end
                            if rz0 and rz0 ~= 0 then
                                rx,ry,rz = rotateZ(rx,ry,rz,rz0)   
                            end

                            local object = Object(model, tPos, Vector3(rx,ry,rz))
                            object:setScale(scale)
                            object:setAlpha(150)
                            object:setDimension(dim)
                            object:setCollisionsEnabled(collisions_state)
                            object:setDoubleSided(doublesided_state)
                            table.insert(mstu.previewElements[side_name], object)

                        end

                    end

                end

            end

        end

    else
        mstu.cover_destroyElements()
    end
    
end

function mstu.cover_destroyElements()

    if mstu.previewElements then

        for k, side in pairs(mstu.previewElements) do
            if type(side) == "table" then
                for k, element in pairs(side) do
                    if isElement(element) then
                        element:destroy()
                    end
                end
            end
        end

    end

    mstu.previewElements = nil

end

function mstu.changeCoverModelL1()
    mstu.setNextIndex(1, -1)
end

function mstu.changeCoverModelL2()
    mstu.setNextIndex(2, -1)
end

function mstu.changeCoverModelL3()
    mstu.setNextIndex(3, -1)
end

function mstu.changeCoverModelL4()
    mstu.setNextIndex(4, -1)
end

function mstu.changeCoverModelL5()
    mstu.setNextIndex(5, -1)
end

function mstu.changeCoverModelR1()
    mstu.setNextIndex(1, 1)
end

function mstu.changeCoverModelR2()
    mstu.setNextIndex(2, 1)
end

function mstu.changeCoverModelR3()
    mstu.setNextIndex(3, 1)
end

function mstu.changeCoverModelR4()
    mstu.setNextIndex(4, 1)
end

function mstu.changeCoverModelR5()
    mstu.setNextIndex(5, 1)
end

function mstu.setNextIndex(k, dir)

    local k = tonumber(k)
    local dir = tonumber(dir)
    if mstu.cover_model_data and mstu.cover_model_data_default and k and dir then

        if not mstu.coverEditIndex then
            mstu.coverEditIndex = {}
        end
        
        local row_name = mstu.gui.row_name[k]
        if not mstu.coverEditIndex[k] and mstu.cover_model_data[row_name] then
            for id, data in pairs(mstu.cover_model_data[row_name]) do

                if mstu.gui.cover_elements["coverModel"..k] and id == tostring(mstu.gui.cover_elements["coverModel"..k].text) then
                    mstu.coverEditIndex[k] = mstu.cover_model_data_index[row_name][id]
                    break
                end
            end
        end

        if not mstu.coverEditIndex[k] then
            mstu.coverEditIndex[k] = 1
        end

        if tonumber(mstu.coverEditIndex[k]) and mstu.cover_model_data_index[row_name] and mstu.cover_model_data_index[row_name][mstu.coverEditIndex[k]] then
            
            mstu.coverEditIndex[k] = (mstu.coverEditIndex[k] + dir)
            if mstu.coverEditIndex[k] > (#mstu.cover_model_data_index[row_name]) then
                mstu.coverEditIndex[k] = 1
            elseif mstu.coverEditIndex[k] <= 0 then
                mstu.coverEditIndex[k] = #mstu.cover_model_data_index[row_name]
            end

            if mstu.cover_model_data_index[row_name][mstu.coverEditIndex[k]] then
                mstu.gui.cover_elements["coverModel"..k].text = mstu.cover_model_data_index[row_name][mstu.coverEditIndex[k]]
            end

        end

    end
 
end

function mstu.enableSidePreview(k, state)

    if mstu.previewElements and mstu.previewElements[mstu.gui.row_name[k]] then

        local dim = state and localPlayer:getDimension() or 218
        for k, element in pairs(mstu.previewElements[mstu.gui.row_name[k]]) do
            if isElement(element) then
                element:setDimension(dim)
            end
        end

    end

end

function mstu.createCover()

    if mstu.previewElements then
        
        local group_id = getRealTime().timestamp
        local count = 0

        for side, data in pairs(mstu.previewElements) do
            for k, element in pairs(data) do
                if isElement(element) then
                    count = count+1
                end
            end
        end

        if count < 2 then
            return exports.editor_gui:outputMessage("Not enough elements", 225, 225, 50, 3500)
        end
        
        local index = 1
        local data_array = {}
        for side, data in pairs(mstu.previewElements) do

            if mstu.gui.cover_elements["coverEnabled"..mstu.gui.index_from_row_name[side]]:getSelectedIndex() == 1 then

                for k, element in pairs(data) do

                    if isElement(element) then

                        local position = {getElementPosition(element)}
                        local rotation = {getElementRotation(element)}
                        local properties = {
                            model = element:getModel(),
                            id = mstu.SETTING[8] == 1 and "object:MSTU_"..group_id..":"..index..":"..count or nil,
                            scale = element:getScale(),
                            doublesided = element:isDoubleSided(),
                            collisions = element:getCollisionsEnabled(),
                            posX = position[1],
                            posY = position[2],
                            posZ = position[3],
                            rotX = rotation[1],
                            rotY = rotation[2],
                            rotZ = rotation[3],
                            position = position,
                            rotation = rotation
                        }

                        table.insert(data_array, {"object", mstu.selection.allowed_types["object"], properties})

                        index = index + 1
                    end

                end

            end

        end
    
        do
            triggerServerEvent("createEditorElement", localPlayer, data_array, "editor_main")
            mstu.undo_redo:insertAction("create", "object:MSTU_"..group_id..":1:"..count)
            mstu.cover_destroyElements()
        end

        exports.editor_gui:outputMessage("Cover elements created", 50, 225, 50, 3500)

    else

        exports.editor_gui:outputMessage("There is nothing to be created", 225, 225, 50, 3500)

    end

end

function mstu.coverOpenSettings()
    mstu.updateCoverComboboxes()
    guiSetVisible(mstu.gui.cover_settings.window[1], not guiGetVisible(mstu.gui.cover_settings.window[1]))
end

function mstu.updateCoverComboboxes()
    triggerServerEvent("onCoverComboboxUpdate", localPlayer)
end

function mstu.doUpdateCoverComboboxes(data)
    
    guiComboBoxClear(mstu.gui.cover_settings.combobox[2])
    guiComboBoxClear(mstu.gui.cover_settings.combobox[3])
    guiComboBoxClear(mstu.gui.cover_settings.combobox[5])
    guiComboBoxClear(mstu.gui.cover_settings.combobox[6])

    for mainModel, models in pairs(data) do

        guiComboBoxAddItem(mstu.gui.cover_settings.combobox[2], mainModel)
        guiComboBoxAddItem(mstu.gui.cover_settings.combobox[5], mainModel)

        for k, model in pairs(models) do
            guiComboBoxAddItem(mstu.gui.cover_settings.combobox[3], model)
            guiComboBoxAddItem(mstu.gui.cover_settings.combobox[6], model)
        end

    end

    guiComboBoxAddItem(mstu.gui.cover_settings.combobox[2], "all")
    guiComboBoxAddItem(mstu.gui.cover_settings.combobox[3], "empty")
    guiComboBoxAddItem(mstu.gui.cover_settings.combobox[5], "all")
    guiComboBoxAddItem(mstu.gui.cover_settings.combobox[6], "all")

    guiSetText(mstu.gui.cover_settings.combobox[2], "Pick model")
    guiSetText(mstu.gui.cover_settings.combobox[3], "Pick model")
    guiSetText(mstu.gui.cover_settings.combobox[5], "Pick model")
    guiSetText(mstu.gui.cover_settings.combobox[6], "Pick model")

end

function mstu.coverCloseSettings()
    guiSetVisible(mstu.gui.cover_settings.window[1], false)
    mstu.cover_model_data = nil
    mstu.cover_refresh()
end

function mstu.coverApplySetting()

    if mstu.coverSettingsDoAction(0) then
        exports.editor_gui:outputMessage("Setting changed", 50, 225, 50, 3500)
    end

end

function mstu.coverRemoveSetting()

    if mstu.coverSettingsDoAction(3) then

        if guiComboBoxGetItemCount(mstu.gui.cover_settings.combobox[5]) < 500 and guiComboBoxGetItemCount(mstu.gui.cover_settings.combobox[6]) < 500 then
            mstu.updateCoverComboboxes()
        end

        exports.editor_gui:outputMessage("Setting removed", 50, 225, 50, 3500)
    end

end

function mstu.coverSettingsDoAction(k)

    local side = guiGetText(mstu.gui.cover_settings.combobox[k+1])
    local model = guiGetText(mstu.gui.cover_settings.combobox[k+2])
    local cover_model = guiGetText(mstu.gui.cover_settings.combobox[k+3])

    if (tonumber(model) or model == "all") and (tonumber(cover_model) or cover_model == "all" or (k==0 and cover_model == "empty")) then

        local eventName
        if k == 0 then
            eventName = "changeDefaultCoverSetting"
        else
            eventName = "removeCoverSetting"
        end

        triggerServerEvent(eventName, localPlayer, side, model, cover_model)


        return true
    end    

    exports.editor_gui:outputMessage("Choose model", 225, 225, 50, 3500)

    return false
end

function mstu.coverClearGui()

    mstu.selection.dominating_model = nil
    mstu.cover_model_data = nil
    mstu.cover_model_data_default = nil
    mstu.cover_model_data_index = nil
    mstu.coverEditIndex = nil

    mstu.gui.cover_elements.setToAllEdit.text = "model"

    for k=1, 5 do
        mstu.gui.cover_elements["coverEnabled"..k]:setIndex(1)
        mstu.gui.cover_elements["coverModel"..k].text = ""
    end

end