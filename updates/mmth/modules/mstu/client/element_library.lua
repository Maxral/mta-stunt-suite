--Visit: thecrewgaming.com
--copyright by Krzysztof


-----------------------------------

function mstu.gui:startLibrary()

    self.lib_window = {
        edit = {},
        button = {},
        window = {},
        label = {},
        combobox = {}
    }

    self.lib_window.window[1] = guiCreateWindow(sx/2-203, sy/2-93, 406, 186, "Save group", false)
    self.lib_window.label[1] = guiCreateLabel(26, 30, 100, 21, "Name:", false, self.lib_window.window[1])
    self.lib_window.label[2] = guiCreateLabel(26, 56, 100, 21, "Category:", false, self.lib_window.window[1])
    self.lib_window.label[3] = guiCreateLabel(26, 82, 100, 21, "Elements:", false, self.lib_window.window[1])
    self.lib_window.combobox[1] = guiCreateComboBox(sx/2-203+126, sy/2-93+56, 141, sy/4, "", false)
    self.lib_window.label[4] = guiCreateLabel(283, 58, 19, 21, "/", false, self.lib_window.window[1])
    self.lib_window.edit[1] = guiCreateEdit(302, 56, 81, 23, "", false, self.lib_window.window[1])
    self.lib_window.button[1] = guiCreateButton(99, 142, 98, 24, "Save", false, self.lib_window.window[1])
    self.lib_window.button[2] = guiCreateButton(214, 142, 98, 24, "Cancel", false, self.lib_window.window[1])
    self.lib_window.label[5] = guiCreateLabel(126, 82, 100, 21, "69", false, self.lib_window.window[1])
    self.lib_window.edit[2] = guiCreateEdit(126, 28, 141, 23, "", false, self.lib_window.window[1])

    self.library_categories = {["deathmatch"]=true, ["oldschool"]=true, ["decoration"]=true, ["track"]=true, ["other"]=true}

    self.lib_window.window[2] = guiCreateWindow(sx/2-203, sy/2-93, 406, 186, "Import groups", false)
    self.lib_window.button[3] = guiCreateButton(100, 113+26, 101, 28, "Import", false, self.lib_window.window[2])
    self.lib_window.button[4] = guiCreateButton(219, 113+26, 101, 28, "Cancel", false, self.lib_window.window[2])
    self.lib_window.label[6] = guiCreateLabel(15, 35+26, 87, 17, "Map name:", false, self.lib_window.window[2])
    self.lib_window.combobox[2] = guiCreateComboBox(sx/2-203+116, sy/2-93+33+26, 275, sy/4, "", false)
    self.lib_window.label[7] = guiCreateLabel(15, 62+26, 83, 18, "Category:", false, self.lib_window.window[2])
    self.lib_window.combobox[3] = guiCreateComboBox(sx/2-203+116, sy/2-93+62+26, 149, sy/4, "", false)
    self.lib_window.label[8] = guiCreateLabel(275, 66+26, 24, 16, "OR", false, self.lib_window.window[2])
    self.lib_window.edit[3] = guiCreateEdit(304, 62+26, 88, 25, "", false, self.lib_window.window[2])
    self.lib_window.label[9] = guiCreateLabel(15, 34, 100, 21, "Name:", false, self.lib_window.window[2])
    self.lib_window.edit[4] = guiCreateEdit(116, 28, 275, 23, "", false, self.lib_window.window[2])

    for name in pairs(self.library_categories) do
        guiComboBoxAddItem(self.lib_window.combobox[2], name)
        guiComboBoxAddItem(self.lib_window.combobox[3], name)
    end
    guiSetText(self.lib_window.combobox[2], "other")
    guiSetText(self.lib_window.combobox[3], "other")

    self.lib_window.window[3] = guiCreateWindow(sx/2-206, sy/2-54, 412, 108, "Library", false)
    self.lib_window.label[9] = guiCreateLabel(27, 27, 357, 19, "Are you sure you want to remove all saved groups from library?", false, self.lib_window.window[3])
    self.lib_window.button[5] = guiCreateButton(110, 60, 88, 28, "Yes", false, self.lib_window.window[3])
    self.lib_window.button[6] = guiCreateButton(218, 60, 88, 28, "No", false, self.lib_window.window[3])    

    self.lib_window.window[4] = guiCreateWindow(sx/2-203, sy/2-80, 406, 160, "Remove group from map", false)
    self.lib_window.button[7] = guiCreateButton(100, 113, 101, 28, "Remove", false, self.lib_window.window[4])
    self.lib_window.button[8] = guiCreateButton(219, 113, 101, 28, "Cancel", false, self.lib_window.window[4])
    self.lib_window.label[10] = guiCreateLabel(15, 35, 87, 17, "Map name:", false, self.lib_window.window[4])
    self.lib_window.combobox[4] = guiCreateComboBox(sx/2-203+116, sy/2-80+33, 270, sy/4, "", false)
    
    for k=1,4 do
        guiSetVisible(self.lib_window.window[k], false)
        guiSetVisible(self.lib_window.combobox[k], false)
        guiSetProperty(self.lib_window.combobox[k], "AlwaysOnTop", "True")
        guiWindowSetMovable(self.lib_window.window[k], false)
        guiWindowSetSizable(self.lib_window.window[k], false)
    end

    mstu.race_pickup_model = {nitro = 2221, repair = 2222, vehiclechange = 2223}
    mstu.createElement = {
        object = function(data, offset)
            local object = Object(data.model,data.posX+offset.x,data.posY+offset.y,data.posZ+offset.z,data.rotX,data.rotY,data.rotZ)
            object:setDoubleSided(data.doublesided == "true" and true or false)
            object:setScale(data.scale)
            return object
        end,
        vehicle = function(data, offset)
            local vehicle = Vehicle (data.model,data.posX+offset.x,data.posY+offset.y,data.posZ+offset.z,data.rotX,data.rotY,data.rotZ)
            vehicle:setFrozen(true)
            return vehicle
        end,
        marker = function(data, offset)
            local r,g,b,a = getColorFromString(data.color)
            local marker = Marker(data.posX+offset.x,data.posY+offset.y,data.posZ+offset.z,data.type,data.size,r,g,b,a)
            return marker
        end,
        ped = function(data, offset)
            local ped = Ped(data.model,data.posX+offset.x,data.posY+offset.y,data.posZ+offset.z,data.rotZ)
            ped:setFrozen(true)
            return ped
        end,
        spawnpoint = function(data, offset)
            local vehicle = Vehicle(data.vehicle,data.posX+offset.x,data.posY+offset.y,data.posZ+offset.z,data.rotX,data.rotY,data.rotZ)
            vehicle:setFrozen(true)
            return vehicle
        end,
        racepickup = function(data, offset)
            local model = mstu.race_pickup_model[data.type] or 3000
            return Object(model,data.posX+offset.x,data.posY+offset.y,data.posZ+offset.z)
        end,
        checkpoint = function(data, offset)
            local r,g,b,a = getColorFromString(data.color)
            local marker = Marker(data.posX+offset.x,data.posY+offset.y,data.posZ+offset.z,data.type,data.size,r,g,b,a)
            return marker
        end
    }

    addEventHandler("onClientGUIClick", self.lib_window.button[1], mstu.libSave, false)
    addEventHandler("onClientGUIClick", self.lib_window.button[2], mstu.closeLibSave, false)
    addEventHandler("onClientGUIClick", self.lib_window.button[3], mstu.library_import, false)
    addEventHandler("onClientGUIClick", self.lib_window.button[4], mstu.closeLibImport, false)
    addEventHandler("onClientGUIClick", self.lib_window.button[5], mstu.library_clearLocalGroups, false)
    addEventHandler("onClientGUIClick", self.lib_window.button[6], mstu.closeLibAsk, false)
    addEventHandler("onClientGUIClick", self.lib_window.button[7], mstu.library_removeFromMap, false)
    addEventHandler("onClientGUIClick", self.lib_window.button[8], mstu.closeLibRemove, false)

    addEvent("onClientLibraryListUpdate", true)
    addEventHandler("onClientLibraryListUpdate", root, mstu.doUpdateLibraryList)
    addEvent("onClientLibraryAddItem", true)
    addEventHandler("onClientLibraryAddItem", root, mstu.addLibElement)
    addEvent("onClientLibraryAddMapItems", true)
    addEventHandler("onClientLibraryAddMapItems", root, mstu.addLibMapElements)
    addEventHandler("onBrowserSelectionChange", root, mstu.changePreviewElement)
    addEvent("onClientLibraryElementPreview", true)
    addEventHandler("onClientLibraryElementPreview", root, mstu.setPreviewGroup)
    addEvent("onClientMapsGetForLibrary", true)
    addEventHandler("onClientMapsGetForLibrary", root, mstu.library_updateComboboxes)

end

function mstu.library()

    if mstu.gui.enableDxWindow(mstu.gui.library_elements) then
        mstu.lib_list = nil
        mstu.updateLibraryList()
        mstu.updateMaps()
        mstu.gui:closeSubWindows("library")
    else
        mstu.closeLibrarySubWindows()
    end
    
end

function mstu.library_close()

    local previewShowing = mstu.old_editor_set and true or false
    if previewShowing then    
        mstu.library_preview()
        mstu.library_close()
    else
        mstu.gui.enableDxWindow(mstu.gui.library_elements, false)
        
        for k=1,4 do
            guiSetVisible(mstu.gui.lib_window.window[k], false)
            guiSetVisible(mstu.gui.lib_window.combobox[k], false)
        end
    end

end

function mstu.library_save()

    mstu.closeLibrarySubWindows(1)
    if mstu.selection:groupExists() then
        guiSetVisible(mstu.gui.lib_window.window[1], true)
        guiSetVisible(mstu.gui.lib_window.combobox[1], true)
        guiSetText(mstu.gui.lib_window.edit[1], "")
        guiSetText(mstu.gui.lib_window.edit[2], "")
        guiSetText(mstu.gui.lib_window.label[5], tostring(tableLength(mstu.selection.data.elements)))
    else
        exports.editor_gui:outputMessage("Create a group first", 225, 225, 50, 3500)
    end

end

function mstu.closeLibSave()
    guiSetVisible(mstu.gui.lib_window.window[1], false)
    guiSetVisible(mstu.gui.lib_window.combobox[1], false)
end

function mstu.closeLibImport()
    guiSetVisible(mstu.gui.lib_window.window[2], false)
    guiSetVisible(mstu.gui.lib_window.combobox[2], false)
    guiSetVisible(mstu.gui.lib_window.combobox[3], false)
end

function mstu.closeLibAsk()
    guiSetVisible(mstu.gui.lib_window.window[3], false)
    guiSetVisible(mstu.gui.lib_window.combobox[4], false)
end

function mstu.libSave()
    
    if mstu.selection:groupExists() then

        local group_name, group_category = mstu.getGroupInfo(mstu.gui.lib_window.edit[2], mstu.gui.lib_window.edit[1], mstu.gui.lib_window.combobox[1])
        if not (group_name and group_category) then
            return
        end

        local element_data = mstu.selection:getData(mstu.selection.data.elements)
        local count = #element_data
        if count > 1 then

            if not mstu.gui.library_categories[group_category] then
                mstu.gui.library_categories[group_category] = 1
                guiComboBoxAddItem(mstu.gui.lib_window.combobox[1], group_category)
                guiComboBoxAddItem(mstu.gui.lib_window.combobox[3], group_category)
            end

            do
                triggerServerEvent("onLibrarySave", localPlayer, group_name, group_category, element_data, {getElementPosition(attach.centre_object)}, count)
            end
        end

    else
        exports.editor_gui:outputMessage("Create a group first", 225, 225, 50, 3500)
    end

    guiSetVisible(mstu.gui.lib_window.window[1], false)
    guiSetVisible(mstu.gui.lib_window.combobox[1], false)

end

function mstu.updateLibraryList(skipCombobox)

    if not mstu.lib_list then
        triggerServerEvent("getLibraryList", localPlayer)
    else
        mstu.doUpdateLibraryList(mstu.lib_list, nil, skipCombobox)
    end
end

function mstu.doUpdateLibraryList(list, serial, skipCombobox)

    if not krzyLib.dxGetEnabled(mstu.gui.library_elements[1]) then
        return
    end

    local filter = mstu.gui.library_elements.filter:getSelected()
    mstu.gui.library_elements.browser:removeAllElements()
    mstu.lib_list_names = {}

    if serial then
        mstu.serial = serial
    end

    if not mstu.serial then
        return
    end

    for k, data in pairs(list) do

        if data.name and data.elements and (filter == "Global" or mstu.serial == data.serial) then
            mstu.gui.library_elements.browser:addElement(data.name, data.elements)
        end

        if not skipCombobox then
            mstu.gui.library_categories[data.category] = 0
        end

        mstu.lib_list_names[data.name] = true

    end

    if not skipCombobox then

        guiComboBoxClear(mstu.gui.lib_window.combobox[1])
        guiComboBoxClear(mstu.gui.lib_window.combobox[3])

        for category, state in pairs(mstu.gui.library_categories) do

            if state == 1 then
                mstu.gui.library_categories[category] = nil --remove category because it isn't used in any group anymore and it isn't default category
            else
                mstu.gui.library_categories[category] = mstu.gui.library_categories[category] == true and mstu.gui.library_categories[category] or 1
                guiComboBoxAddItem(mstu.gui.lib_window.combobox[1], category)
                guiComboBoxAddItem(mstu.gui.lib_window.combobox[3], category)
            end

        end

        for category, state in pairs(mstu.gui.library_categories) do

            guiSetText(mstu.gui.lib_window.combobox[1], category)
            guiSetText(mstu.gui.lib_window.combobox[3], category)    

            break
        end

    end

    mstu.lib_list = list

    if serial then
        mstu.serial = serial
    end

end

function mstu.addLibElement(element)

    mstu.gui.library_elements.browser:addElement(element.name, element.elements)
    if mstu.lib_list and mstu.lib_list_names then
        table.insert(mstu.lib_list, element)
        mstu.lib_list_names[element.name] = true
    end

end

function mstu.addLibMapElements(elements)

    for k, element in pairs(elements) do
        mstu.addLibElement(element)
    end

end

function mstu.library_load()

    local name = mstu.gui.library_elements.browser:getChosenName()
    if name then

        if mstu.old_editor_set then
            mstu.library_preview(false)
        end

        triggerServerEvent("loadLibraryGroup", localPlayer, name, {getWorldPositionFromScreen(50, true)})
    end

end

function mstu.library_preview()

    local state = not mstu.old_editor_set and true or false
    mstu:showPreview(state)

    if state then

        mstu.changePreviewElement(mstu.gui.library_elements.browser)

        for k, element in pairs(mstu.gui.library_elements) do
            element.posX = element.posX + sy*0.33
        end

    else

        if mstu.preview_elements then

            for k, element in pairs(mstu.preview_elements) do
                if isElement(element) then
                    element:destroy()
                end
            end

            mstu.preview_elements = nil

        end
        
        for k, element in pairs(mstu.gui.library_elements) do
            element.posX = element.posX - sy*0.33
        end

    end

end

function mstu.setPreviewGroup(elements, pivot)

    local pivot = pivot
    if not (pivot[1] and pivot[2] and pivot[3]) then

        local min,max = {}, {}
        for k, data in pairs(elements) do
    
            local pos = {data.posX, data.posY, data.posZ}
            min.x = math.min(min.x or pos[1], pos[1])
            min.y = math.min(min.y or pos[2], pos[2])
            min.z = math.min(min.z or pos[3], pos[3])
            max.x = math.max(max.x or pos[1], pos[1])
            max.y = math.max(max.y or pos[2], pos[2])
            max.z = math.max(max.z or pos[3], pos[3])
    
        end
    
        pivot = {(max.x+min.x)/2, (max.y+min.y)/2, (max.z+min.z)/2}

    end

    local offset = Vector3(mstu.libPreview.target.x-pivot[1], mstu.libPreview.target.y-pivot[2], mstu.libPreview.target.z-pivot[3])

    mstu.preview_elements = mstu.preview_elements or {}

    if mstu.preview_elements[1] then

        for k, element in pairs(mstu.preview_elements) do
            element:destroy()
        end

        mstu.preview_elements = {}

    end

    for k, data in pairs(elements) do

        local element = mstu.createElement[data.element_type](data, offset)
        if element and isElement(element) then
            mstu:setElementPropertiesForPreview(element)
        end

        table.insert(mstu.preview_elements, element)

    end

end

function mstu.changePreviewElement(DX)
    
    if mstu.old_editor_set and DX.ID == mstu.gui.library_elements.browser.ID then

        local name = mstu.gui.library_elements.browser:getChosenName()
        if name then

            local count = tonumber(mstu.gui.library_elements.browser:getChosenName(2))
            if count then
                mstu.libPreview.currentRadius = count < 10 and 50 or count < 30 and 100 or count < 50 and 150 or count < 100 and 200 or count < 200 and 250 or 300
            end

            do
                triggerServerEvent("onElementPreview", localPlayer, name)
            end

        end

    end

end

function mstu.library_search()
    
    local phrase = mstu.gui.library_elements.edit:getText()
    local filter = mstu.gui.library_elements.filter:getSelected()
    if phrase == "" then
        mstu.updateLibraryList(true)
    elseif mstu.lib_list and mstu.serial then

        mstu.gui.library_elements.browser:removeAllElements()

        for k, data in pairs(mstu.lib_list) do
    
            if filter == "Global" or mstu.serial == data.serial then
                for l, name in pairs(data) do
                    if string.find(name, phrase) then
                        mstu.gui.library_elements.browser:addElement(data.name, data.elements)
                        break
                    end
                end
            end
    
        end

    end

end

function mstu.showLibrary_import()
    mstu.closeLibrarySubWindows(2)
    guiSetVisible(mstu.gui.lib_window.window[2], true)
    guiSetVisible(mstu.gui.lib_window.combobox[2], true)
    guiSetVisible(mstu.gui.lib_window.combobox[3], true)
    guiSetText(mstu.gui.lib_window.edit[3], "")
    guiSetText(mstu.gui.lib_window.edit[4], "")
    mstu.updateMaps()
end

function mstu.library_clear()
    mstu.closeLibrarySubWindows(3)
    guiSetVisible(mstu.gui.lib_window.window[3], true)
    guiSetVisible(mstu.gui.lib_window.combobox[4], true)
end

function mstu.library_remove()

    if not (mstu.lib_list and mstu.serial) then
        return
    end

    local name = mstu.gui.library_elements.browser:getChosenName()
    if not name then
        return
    end

    for k, data in pairs(mstu.lib_list) do

        if data.name == name then
            
            if mstu.serial == data.serial then
                triggerServerEvent("removeLibraryGroup", localPlayer, {name})
                mstu.library_removeElementFromBrowser(name)
                mstu.doUpdateLibraryList(mstu.lib_list)
            else
                exports.editor_gui:outputMessage("You can't remove someone's group", 225, 225, 50, 3500)
            end

            break
        end

    end

end

function mstu.library_removeElementFromBrowser(name, update)

    if mstu.lib_list and krzyLib.dxGetEnabled(mstu.gui.library_elements[1]) then
        
        if mstu.gui.library_elements.browser.chosen and mstu.gui.library_elements.browser.chosen >= #mstu.gui.library_elements.browser.elements then
            mstu.gui.library_elements.browser:setChosenIndex(math.max(mstu.gui.library_elements.browser.chosen-1, 1))
        end


        if mstu.lib_list_names[name] then
            mstu.lib_list_names[name] = nil
        end

        for k, data in pairs(mstu.lib_list) do
            if data.name == name then
                mstu.lib_list[k] = nil
                break
            end
        end

    end

end

function mstu.library_remove_from_map()
    mstu.closeLibrarySubWindows(4)
    guiSetVisible(mstu.gui.lib_window.window[4], true)
    guiSetVisible(mstu.gui.lib_window.combobox[4], true)
    mstu.updateMaps()
end

function mstu.closeLibRemove()
    guiSetVisible(mstu.gui.lib_window.window[4], false)
    guiSetVisible(mstu.gui.lib_window.combobox[4], false)
end

function mstu.library_clearLocalGroups()

    if not (mstu.lib_list and mstu.serial) then
        return
    end

    local elements = {}
    for k, data in pairs(mstu.lib_list) do
   
        if mstu.serial == data.serial then
            table.insert(elements, data.name)
            mstu.library_removeElementFromBrowser(data.name)
        end

    end

    if elements[1] then
        triggerServerEvent("removeLibraryGroup", localPlayer, elements)
        mstu.doUpdateLibraryList(mstu.lib_list)
    end

    guiSetVisible(mstu.gui.lib_window.window[3], false)
    guiSetVisible(mstu.gui.lib_window.combobox[4], false)

end

function mstu.library_import()

    local group_name, group_category = mstu.getGroupInfo(mstu.gui.lib_window.edit[4], mstu.gui.lib_window.edit[3], mstu.gui.lib_window.combobox[3])
    if group_name and group_category then
        local res_name = guiGetText(mstu.gui.lib_window.combobox[2])
        triggerServerEvent("addLibraryGroups", localPlayer, group_name, res_name, group_category, mstu.maps[res_name])
    end

end

function mstu.getGroupInfo(edit1, edit2, combo)

    local group_name = guiGetText(edit1)
    if group_name == "" then
        return exports.editor_gui:outputMessage("Type group name", 225, 225, 50, 3500)
    elseif mstu.lib_list_names and mstu.lib_list_names[group_name] then
        return exports.editor_gui:outputMessage("There is already a group with this name", 225, 225, 50, 3500)
    end

    local group_category = guiGetText(edit2)
    if group_category == "" then
        group_category = guiGetText(combo)
    end

    return group_name, group_category
end

function mstu:libraryFilter(DX)

    if DX.ID == self.gui.library_elements.filter.ID then
        self.gui.library_elements.browser:setChosenIndex(1)
        self.library_search()
    end

end

function mstu.library_removeFromMap()

    if not (mstu.lib_list and mstu.serial and mstu.maps) then
        return
    end

    local map_name = guiGetText(mstu.gui.lib_window.combobox[4])
    local elements = {}
    for k, data in pairs(mstu.lib_list) do
   
        if mstu.serial == data.serial and (map_name == data.mapPath or (data.mapName and tostring(mstu.maps[map_name]) == tostring(data.mapName))) then
            table.insert(elements, data.name)
            mstu.library_removeElementFromBrowser(data.name)
        end

    end

    if elements[1] then
        triggerServerEvent("removeLibraryGroup", localPlayer, elements)
        mstu.doUpdateLibraryList(mstu.lib_list)
    else
        exports.editor_gui:outputMessage("There is nothing to be removed", 225, 225, 50, 3500)
    end

end

function mstu.updateMaps()
    if not mstu.libRemove_tick or getTickCount() - mstu.libRemove_tick > 300000 then
        triggerServerEvent("onServerMapsGet", localPlayer, "lib")
    end
end

--maps[resource_name] = map_name or true
function mstu.library_updateComboboxes(maps)

    table.sort(maps, function(a,b) return a[1]<b[1] end)
    guiComboBoxClear(mstu.gui.lib_window.combobox[2])
    guiComboBoxClear(mstu.gui.lib_window.combobox[4])

    mstu.maps = {}
    for k, data in pairs(maps) do
        mstu.maps[data[1]] = data[2]
        guiComboBoxAddItem(mstu.gui.lib_window.combobox[2], data[1])
        guiComboBoxAddItem(mstu.gui.lib_window.combobox[4], data[1])
    end

    for k, data in pairs(maps) do
        guiSetText(mstu.gui.lib_window.combobox[2], data[1])
        guiSetText(mstu.gui.lib_window.combobox[4], data[1])
        break
    end

    mstu.libRemove_tick = getTickCount()

end

function mstu.isGuiVisible()

    for k=1, 4 do
        if guiGetVisible(mstu.gui.lib_window.window[k]) then
            return true
        end
    end

    return false
end

function mstu.closeLibrarySubWindows(skip_index)

    for k=1, 4 do
        if not tonumber(skip_index) or skip_index ~= k then
            guiSetVisible(mstu.gui.lib_window.window[k], false)
        end
        guiSetVisible(mstu.gui.lib_window.combobox[k], false)
    end

end