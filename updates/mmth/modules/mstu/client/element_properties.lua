--Visit: thecrewgaming.com
--copyright by Krzysztof


-----------------------------------

function mstu.gui:startProperties()
    
    --ELEMENT PROPERTIES
    self.properties = {
        checkbox = {},
        label = {},
        button = {},
        window = {},
        edit = {}
    }

    self.properties.window[1] = guiCreateWindow(50, 100, 264, 447, "GROUP PROPERTIES", false)
    guiWindowSetSizable(self.properties.window[1], false)
    --guiSetVisible(self.properties.window[1], false)

    self.properties.label[1] = guiCreateLabel(10, 27, 59, 23, "type", false, self.properties.window[1])
    self.properties.label[2] = guiCreateLabel(10, 123-46, 59, 23, "position", false, self.properties.window[1])
    self.properties.label[3] = guiCreateLabel(10, 189-46, 59, 23, "rotation", false, self.properties.window[1])
    self.properties.label[4] = guiCreateLabel(65, 102-46, 22, 23, "x:", false, self.properties.window[1])
    self.properties.label[5] = guiCreateLabel(65, 125-46, 22, 23, "y:", false, self.properties.window[1])
    self.properties.label[6] = guiCreateLabel(65, 148-46, 22, 23, "z:", false, self.properties.window[1])
    self.properties.label[7] = guiCreateLabel(65, 176-46, 22, 23, "x:", false, self.properties.window[1])
    self.properties.label[8] = guiCreateLabel(65, 199-46, 22, 23, "y:", false, self.properties.window[1])
    self.properties.label[9] = guiCreateLabel(65, 222-46, 22, 23, "z:", false, self.properties.window[1])
    self.properties.label[10] = guiCreateLabel(10, 390, 244, 23, "____________________________________________", false, self.properties.window[1])
    self.properties.label[11] = guiCreateLabel(70, 27, 200, 23, "MSTU group", false, self.properties.window[1])
    self.properties.edit[1] = guiCreateEdit(80, 172, 170, 23, "0", false, self.properties.window[1])
    self.properties.edit[2] = guiCreateEdit(80, 172-23, 170, 23, "0", false, self.properties.window[1])
    self.properties.edit[3] = guiCreateEdit(80, 172-46, 170, 23, "0", false, self.properties.window[1])
    self.properties.edit[4] = guiCreateEdit(80, 172-3-69, 170, 23, "0", false, self.properties.window[1])
    self.properties.edit[5] = guiCreateEdit(80, 172-3-92, 170, 23, "0", false, self.properties.window[1])
    self.properties.edit[6] = guiCreateEdit(80, 172-3-115, 170, 23, "0", false, self.properties.window[1])

    self.properties.button[1] = guiCreateButton(10, 415, 55, 21, "Ok", false, self.properties.window[1])
    self.properties.checkbox[1] = guiCreateCheckBox(10, 210-46, 55, 23, "lock", false, false, self.properties.window[1])

    self.properties.label[12] = guiCreateLabel(10, 202, 59, 23, "interior", false, self.properties.window[1])
    self.properties.label[13] = guiCreateLabel(10, 202+23, 59, 23, "dimension", false, self.properties.window[1])
    self.properties.edit[7] = guiCreateEdit(80, 198, 100, 23, "0", false, self.properties.window[1])
    self.properties.edit[8] = guiCreateEdit(80, 198+23, 100, 23, "0", false, self.properties.window[1])
       
    local update_button = {}
    update_button[1] = guiCreateButton(195, 198, 55, 21, "Update", false, self.properties.window[1])
    update_button[2] = guiCreateButton(195, 198+24, 55, 21, "Update", false, self.properties.window[1])
    update_button[1]:setParent(self.properties.edit[7])
    update_button[2]:setParent(self.properties.edit[8])
    update_button[1]:setData("property", "interior", false)
    update_button[2]:setData("property", "dimension", false)

    self.special_properties = {
        object = {
            {name="model", type="edit", get=getElementModel},
            {name="alpha", type="edit", get=getElementAlpha},
            {name="doublesided", type="check", get=isElementDoubleSided},
            {name="scale", type="edit", get=getObjectScale},
            {name="collisions", type="check", get=isElementCollisionsEnabled}
        },
        vehicle = {
            {name="model", type="edit", get=getElementModel},
            {name="alpha", type="edit", get=getElementAlpha}
        },
        marker = {
            {name="type", type="dropdown", options={"checkpoint", "ring", "corona"}, get=getMarkerType},
            {name="size", type="edit", get=getMarkerSize},
            {name="color", type="color", get=getMarkerColor}
        },
        ped = {
            {name="model", type="edit", get=getElementModel},
            {name="frozen", type="check", get=isElementFrozen}
        },
        checkpoint = {
            {name="type", type="dropdown", options={"checkpoint", "ring", "corona"}, get=getMarkerType},
            {name="type", type="edit"},
            {name="size", type="edit"},
            {name="color", type="color"},
            {name="vehicle", type="edit"}
        },
        racepickup = {
            {name="type", type="dropdown", options={"nitro", "repair", "vehiclechange"}},
            {name="respawn", type="edit"},
            {name="vehicle", type="edit"}
        },
        spawnpoint = {
            {name="vehicle", type="edit"}
        }
    }

    local index = 3
    local startY = 224
    for type, data in pairs(self.special_properties) do

        for k, property in pairs(data) do

            update_button[index] = guiCreateButton(195, startY+k*23+1, 55, 21, "Update", false, self.properties.window[1])

            self.special_properties[type][k].gui = {}
            self.special_properties[type][k].gui[3] = update_button[index]

            self.special_properties[type][k].gui[1] = guiCreateLabel(10, startY+3+k*23, 59, 23, property.name, false, self.properties.window[1])
            if property.type == "edit" then
                self.special_properties[type][k].gui[2] = guiCreateEdit(80, startY+k*23, 100, 23, "0", false, self.properties.window[1])
                update_button[index]:setParent(self.special_properties[type][k].gui[2])
            elseif property.type == "color" then

                self.special_properties[type][k].gui[2] = guiCreateButton(135, startY+5+k*23, 55, 19, "Pick", false, self.properties.window[1])
                self.special_properties[type][k].gui[4] =  guiCreateStaticImage(80, startY+4+k*23, 50, 19, "data/images/material.png", false, self.properties.window[1]) 
                update_button[index]:setPosition(195, startY+k*23+5, false)
                update_button[index]:setParent(self.special_properties[type][k].gui[2])
                addEventHandler("onClientGUIClick", self.special_properties[type][k].gui[2], colorPicker.openSelect, false)

            elseif property.type == "check" then

                self.special_properties[type][k].gui[2] = guiCreateCheckBox(80, startY+k*23, 100, 23, "", true, false, self.properties.window[1])
                update_button[index]:setParent(self.special_properties[type][k].gui[2])

            elseif property.type == "dropdown" then

                self.special_properties[type][k].gui[2] = guiCreateComboBox(80, startY+k*23, 100, 80, "Type", false, self.properties.window[1])
                for l, name in ipairs(property.options) do
                    guiComboBoxAddItem(self.special_properties[type][k].gui[2], name)
                end
                update_button[index]:setParent(self.special_properties[type][k].gui[2])

            else
                error("Failed to create unkown special property, got: "..tostring(property.type)..", type: "..type)
            end

            self.special_properties[type][k].gui[3] = update_button[index]
            update_button[index]:setData("property", {property.type, self.special_properties[type][k]}, false)
            index = index + 1

            for k, guiElement in pairs(self.special_properties[type][k].gui) do
                guiSetVisible(guiElement, false)
            end

        end

    end

    for k, button in pairs(update_button) do
        addEventHandler("onClientGUIClick", button, mstu.updateProperty, false)
    end
    
    guiSetVisible(self.properties.window[1], false)
    addEventHandler("onClientGUIClick", self.properties.button[1], function(...) mstu.closeProperties(mstu, ...) end, false)
    addEventHandler("onClientGUIChanged", self.properties.edit[1], mstu.updateRot, false)
    addEventHandler("onClientGUIChanged", self.properties.edit[2], mstu.updateRot, false)
    addEventHandler("onClientGUIChanged", self.properties.edit[3], mstu.updateRot, false)
    addEventHandler("onClientGUIChanged", self.properties.edit[4], mstu.updatePos, false)
    addEventHandler("onClientGUIChanged", self.properties.edit[5], mstu.updatePos, false)
    addEventHandler("onClientGUIChanged", self.properties.edit[6], mstu.updatePos, false)

end

function mstu:openProperties()

    self.cursor_state = isCursorShowing()
    if not self.cursor_state then
        exports.editor_main:showCursor(true)
    end

    local type = self.selection:getDominatingType()
    if type then
        
        for element, elem_type in pairs(self.selection.data.elements) do

            local parent = element:getParent()
            if type == elem_type and not (parent and self.selection.types_with_parent[parent:getType()]) then
                mstu.gui.open_properties(type, element)
                break
            end

        end

        exports.editor_main:toggleEditorKeys()
        
    end
    
end

function mstu:closeProperties()

    if not self.cursor_state then
        exports.editor_main:showCursor(false)
    end

    self.gui.properties_showing = false
    for type, data in pairs(self.gui.special_properties) do
        for k, property in pairs(data) do
            for k, guiElement in pairs(property.gui) do
                guiSetVisible(guiElement, false)
            end
        end
    end

    guiSetVisible(self.gui.properties.window[1], false)
    colorPicker.closeSelect()

    exports.editor_main:toggleEditorKeys(true)
    
end

function mstu.updateProperty()

    local guiElement = source:getParent()
    local property = source:getData("property")
    if mstu.selection:groupExists() and mstu.gui.properties_showing and guiElement and isElement(guiElement) and property then

        local value, updateObject
        if type(property) == "table" then --special property

            local type = property[1]
            local prop = property[2]
            if type == "edit" or type == "dropdown" then
                value = type == "edit" and tonumber(guiGetText(guiElement)) or tostring(guiGetText(guiElement))
            elseif type == "check" then
                value = guiCheckBoxGetSelected(prop.gui[2])
                updateObject = true
            elseif type == "color" then

                value = '#'..rgbToHex(colorPicker.value)
                if value then
                    for element, type in pairs(mstu.selection.data.elements) do
                        if isElement(element) and type == mstu.gui.properties_showing and type == "marker" then
                            mstu.selection.marker_alpha[element] = nil
                        end
                    end
                end

            end

            property = prop.name

        else --interior/dimension

            value = tonumber(guiGetText(guiElement))

        end

        if value ~= nil then

            local old_property = {}
            for element, type in pairs(mstu.selection.data.elements) do
                if isElement(element) and type == mstu.gui.properties_showing then
                    old_property[element] = exports.edf:edfGetElementProperty(element, property)
                    exports.edf:edfSetElementProperty(element, property, value)
                end
            end

            if property == "doublesided" then
                for element, type in pairs(mstu.selection.data.elements) do
                    if isElement(element) and type == mstu.gui.properties_showing then
                        element:setDoubleSided(value)
                    end
                end
            end

            if property == "model" then
                mstu.attachment:updateBoundingBox()
            end
            
            mstu.undo_redo:insertAction("set_property", {old_property, property, value})
            

            if mstu.selection.data.hidden_group then

                if not mstu.selection.data.properties_to_be_updated then
                    mstu.selection.data.properties_to_be_updated = {}
                end
                mstu.selection.data.properties_to_be_updated[property] = value

            end
        end

    end

end

function mstu.propertiesUpdateColor(type)

    local type = type or mstu.gui.properties_showing
    if type then

        if not mstu.gui.special_properties[type] then
            return
        end

        if colorPicker.value then
            for k, property in pairs(mstu.gui.special_properties[type]) do
                if property.type == "color" then
                    local hex = rgbToHex({colorPicker.value[4], colorPicker.value[1], colorPicker.value[2], colorPicker.value[3]})
                    guiSetProperty(property.gui[4], "ImageColours", "tl:"..hex.." tr:"..hex.." bl:"..hex.." br:"..hex)
                end
            end
        end

    elseif mstu.properties_colorHandler then

        removeEventHandler("onClientRender", root, mstu.propertiesUpdateColor)
        mstu.properties_colorHandler = nil

    end

end

function mstu.gui.open_properties(type, element)

    if mstu.gui.properties_showing then
        return
    end

    guiSetVisible(mstu.gui.properties.window[1], true)
    addEventHandler("onClientRender", root, mstu.propertiesUpdateColor)
    mstu.properties_colorHandler = true

    for k, property in pairs(mstu.gui.special_properties[type]) do

        for k, guiElement in pairs(property.gui) do
            guiSetVisible(guiElement, true)
        end

        if property.type == "edit" or property.type == "dropdown" then
            guiSetText(property.gui[2], exports.edf:edfGetElementProperty(element, tostring(property.name)) or (property.get and property.get(element)) or "0")   
        elseif property.type == "check" then
            guiCheckBoxSetSelected(property.gui[2], exports.edf:edfGetElementProperty(element, property.name) == "true")
        elseif property.type == "color" then
            local color = exports.edf:edfGetElementProperty(element, property.name)
            colorPicker.value = color
            mstu.propertiesUpdateColor(type)
        end

    end

    guiSetText(mstu.gui.properties.label[11], "MSTU group ("..type.." properties)")

    local pos = {}
    pos[1],pos[2],pos[3] = mstu.attachment.pivot.x, mstu.attachment.pivot.y, mstu.attachment.pivot.z
    pos[4],pos[5],pos[6] = edfGetElementRotation(attach.centre_object)

    for k=1,6 do
        guiSetText(mstu.gui.properties.edit[k], tostring(pos[7-k]))
    end

    local dim = tostring(element:getDimension())
    guiSetText(mstu.gui.properties.edit[7], tostring(element:getInterior()))
    guiSetText(mstu.gui.properties.edit[8], dim=="200" and "0" or dim)
    mstu.gui.properties_showing = type
    mstu.property_rot = nil

end

function mstu.updateRot() 

    if not mstu.attachment or not mstu.gui.properties_showing then
        return
    end

    local x,y,z = tonumber(guiGetText(mstu.gui.properties.edit[3])), tonumber(guiGetText(mstu.gui.properties.edit[2])), tonumber(guiGetText(mstu.gui.properties.edit[1]))

    if not (x and y and z) then
        return
    end

    local rx,ry,rz
    if not mstu.property_rot then
        local rot = attach.pivot_object:getRotation()
        rx,ry,rz = x-rot.z, y-rot.y, z-rot.z
    else
        rx,ry,rz = x-mstu.property_rot[1], y-mstu.property_rot[2], z-mstu.property_rot[3]
    end

    if guiCheckBoxGetSelected(mstu.gui.properties.checkbox[1]) then

        for element, type in pairs(mstu.attachment.objects) do
            local rot = element:getRotation()
            element:setRotation(rot.x+rx, rot.y+ry, rot.z+rz)
        end

    else

        mstu.attachment:rotate(rx,ry,rz)

    end

    mstu.property_rot = {x,y,z}

end

function mstu.updatePos() 
    
    if not mstu.attachment or not mstu.gui.properties_showing then
        return
    end

    local x,y,z = tonumber(guiGetText(mstu.gui.properties.edit[6])), tonumber(guiGetText(mstu.gui.properties.edit[5])), tonumber(guiGetText(mstu.gui.properties.edit[4]))

    if not (x and y and z) then
        return
    end

    do
        mstu.attachment:move(x,y,z)
    end

end