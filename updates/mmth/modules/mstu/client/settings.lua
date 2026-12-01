--Visit: thecrewgaming.com
--copyright by Krzysztof


-----------------------------------

function mstu.gui:startSettings()
    
    local keyTable = { "mouse1", "mouse2", "mouse3", "mouse4", "mouse5", "mouse_wheel_up", "mouse_wheel_down", "arrow_l", "arrow_u",
    "arrow_r", "arrow_d", "0", "1", "2", "3", "4", "5", "6", "7", "8", "9", "a", "b", "c", "d", "e", "f", "g", "h", "i", "j", "k",
    "l", "m", "n", "o", "p", "q", "r", "s", "t", "u", "v", "w", "x", "y", "z", "num_0", "num_1", "num_2", "num_3", "num_4", "num_5",
    "num_6", "num_7", "num_8", "num_9", "num_mul", "num_add", "num_sep", "num_sub", "num_div", "num_dec", "num_enter", "F1", "F2", "F3", "F4", "F5",
    "F6", "F7", "F8", "F9", "F10", "F11", "F12", "escape", "backspace", "tab", "lalt", "ralt", "enter", "space", "pgup", "pgdn", "end", "home",
    "insert", "delete", "lshift", "rshift", "lctrl", "rctrl", "[", "]", "pause", "capslock", "scroll", ";", ",", "-", ".", "/", "#", "\\", "=" }

    mstu.keyArray = {}
	for k, key in pairs(keyTable) do
        mstu.keyArray[key] = true
    end

    mstu.settings_array = {
        [1] = {"radio", "Show bounding box",                    1, default=1}, 
        [2] = {"radio", "Show pivot",                           2, default=1}, 
        [3] = {"color", "2D selection rectangle color",         1, default={0,200,0}}, 
        [4] = {"color", "3D selection box color",               2, default={255,122,55}}, 
        [5] = {"color", "Group element color",                  4, default={0,1.0,0,1}, rgb01=true},
        [6] = {"color", "Selected element color",               3, default={1,0,0,1}, rgb01=true}, 
        [7] = {"radio", "Crossing",                             3, default=1}, 
        [8] = {"radio", "Assign IDs for groups",                4, default=1},
        [9] = {"edit", "Maximum undo actions",                  1, default=20}, 
        [10] = {"edit", "Minimum elements for large group",     2, default=2000}, 
        [11] = {"edit", "2D visual select refresh time (ms)",   3, default=300}, 
        [12] = {"edit", "3D visual select refresh time (ms)",   4, default=300}, 
        [13] = {"key", "Show hud",                              2, default="b"}, 
        [14] = {"key", "Open properties",                       3, default="F3"}, 
        [15] = {"key", "Enable / disable selecting",            4, default="g"}, 
        [16] = {"key", "Cancel / destroy group",                5, default="x"}, 
        [17] = {"key", "Clone group",                           6, default="c"}, 
        [18] = {"key", "Delete group",                          7, default="delete"},
    }
    
    mstu.other_settings = {
        [19] = "lctrl", -- hudKey1
        [20] = "on",    -- sound
        [22] = 2,       -- lock_axis
        [23] = "q",     -- raytrace_ke
        [24] = "r",     -- lock_key
        [25] = 1,       -- raytrace
        [26] = 1,       -- theme
        [27] = 0        -- rotation normal spped
    }

    mstu.setSettingsToDefault()

    --get editor controls for move/rotate
    
    mstu.movement_controls = { -- this array is going to be replaced
        ["move_right"] = {},
        ["move_left"] = {},
        ["move_forward"] = {},
        ["move_backward"] = {},
        ["move_upwards"] = {},
        ["move_downwards"] = {},
    }

    addEvent("onClientMSTUsettingsGet", true)
    addEventHandler("onClientMSTUsettingsGet", root, mstu.settings_get)
    triggerServerEvent("getMSTUsettings", localPlayer)
    
end

function mstu.isMovementControlPressed(cmd)

    if mstu.movement_controls[cmd] then
        for key in pairs(mstu.movement_controls[cmd]) do
            if getKeyState(key) then
                
                return true
            end
        end
    end

    return false
end

function mstu.settings()
    
    if mstu.gui.enableDxWindow(mstu.gui.settings_elements) then
        mstu.gui:closeSubWindows("settings")
        mstu.settings_setValues()
        mstu.blockEditor(true)
        triggerServerEvent("getMSTUsettings", localPlayer)
    else
        mstu.settings_close(true)
    end

end

function mstu.settings_close(resetOnly)

    if resetOnly ~= true then
        mstu.gui.enableDxWindow(mstu.gui.settings_elements, false)
    end

    colorPicker.closeSelect()
    mstu.settings_waitingButton = nil
    mstu.settings_waitingColorButton = nil
    mstu.SETTING[26] = mstu.theme
    mstu.blockEditor(false)
    
end

function mstu.settings_setValues(default)

    for k, data in pairs(mstu.settings_array) do

        local value = default and data.default or mstu.SETTING[k]
        if data[1] == "radio" then
            mstu.gui.settings_elements["radio"..data[3]]:setIndex(value)
        elseif data[1] == "color" then

            local color = {value[1], value[2], value[3]}
            if data.rgb01 then
                for k, c in pairs(color) do
                    color[k] = c*255
                end
            end

            mstu.gui.settings_elements["color"..data[3]].buttonColor = color
            mstu.gui.settings_elements["color"..data[3]].borderColor = color

        elseif data[1] == "edit" then
            mstu.gui.settings_elements["edit"..data[3]].text = value
        elseif data[1] == "key" then
            mstu.gui.settings_elements["key"..(data[3])].text = value
        end

    end
    
    mstu.gui.settings_elements.settings_key1.text = mstu.SETTING[19]
    mstu.gui.settings_elements.sound.imagePath = "data/images/sound_"..mstu.SETTING[20]..".png"
    mstu.gui.settings_elements.lock_axis:setIndex(tonumber(mstu.SETTING[22]) or 1)
    mstu.gui.settings_elements.raytrace_key.text = mstu.SETTING[23]
    mstu.gui.settings_elements.lock_key.text = mstu.SETTING[24]
    mstu.gui.settings_elements.raytrace:setIndex(tonumber(mstu.SETTING[25]) or 1)
    mstu.gui.settings_elements.theme:setIndex(tonumber(mstu.SETTING[26]) or 1)
    mstu.gui.settings_elements.rotation_edit.text = mstu.SETTING[27] or 0

end

function mstu.settings_get(settings, movement_controls)

    if movement_controls then

        for key, name in pairs(movement_controls) do
            mstu.movement_controls[key] = getBoundKeys(name)
        end

    end
    
    if type(settings) == "table" then

        for k, setting in pairs(mstu.settings_array) do

            local value = settings[k] or settings[tostring(k)]
            if value then

                if type(setting[1]) == "color" then
                    for k, val in pairs(value) do
                        value[k] = tonumber(val)
                    end
                elseif type(setting[1]) == "edit" or type(setting[1]) == "radio" then
                    value = tonumber(value)
                end

                mstu.SETTING[k] = value
            end

        end

    end

    for k=19,26 do
        mstu.SETTING[k] = settings[k] or settings[tostring(k)] or mstu.SETTING[k]
    end

    mstu:initTool()

end

function mstu.settings_saveAndClose(update)

    local settings = {}
    for k, data in pairs(mstu.settings_array) do

        if data[1] == "radio" then

            settings[k] = mstu.gui.settings_elements["radio"..data[3]]:getSelectedIndex()

        elseif data[1] == "color" then

            local color = mstu.gui.settings_elements["color"..data[3]].buttonColor
            if data.rgb01 then
                for k, c in pairs(color) do
                    color[k] = round(c/255, 2)
                end
            end

            settings[k] = color

        elseif data[1] == "edit" then

            local value = tonumber(mstu.gui.settings_elements["edit"..data[3]].text)
            if value then
                settings[k] = value
            end

        elseif data[1] == "key" then

            local keyName = mstu.gui.settings_elements["key"..(data[3])].text
            if mstu.keyArray[keyName] then
                settings[k] = keyName
            end

        end

    end
    
    settings[19] = mstu.gui.settings_elements.settings_key1.text
    settings[20] = mstu.gui.settings_elements.sound.imagePath == "data/images/sound_on.png" and "on" or "off"
    settings[22] =  mstu.gui.settings_elements.lock_axis:getSelectedIndex()

    local keyName = mstu.gui.settings_elements.raytrace_key.text
    if mstu.keyArray[keyName] then
        settings[23] = keyName
    end
    local keyName = mstu.gui.settings_elements.lock_key.text
    if mstu.keyArray[keyName] then
        settings[24] = keyName
    end
    
    if mstu.SETTING[22] and mstu.SETTING[22] ~= mstu.gui.settings_elements.lock_axis:getSelectedIndex() then
        mstu.axis_lock_state = nil
    end

    if mstu.SETTING[25] and mstu.SETTING[25] ~= mstu.gui.settings_elements.raytrace:getSelectedIndex() then
        mstu.raytrace_state = nil
    end

    settings[25] =  mstu.gui.settings_elements.raytrace:getSelectedIndex()
    settings[26] =  mstu.gui.settings_elements.theme:getSelectedIndex()
    settings[27] =  mstu.gui.settings_elements.rotation_edit.text
    
    mstu.SETTING = settings

    if update ~= false then
        triggerServerEvent("setMSTUsettings", localPlayer, settings)
    end

    mstu.settings_close()

end

function mstu.setSettingsToDefaultAndUpdate()
    mstu.setSettingsToDefault()
    mstu.settings_setValues(true)
    mstu:settingsThemeSwitch(mstu.gui.settings_elements.theme)

end

function mstu.setSettingsToDefault()

    mstu.SETTING = {}
    for k, data in pairs(mstu.settings_array) do
        mstu.SETTING[k] = data.default
    end
    
    for k=19,27 do
        mstu.SETTING[k] = mstu.other_settings[k]
    end

end

function mstu.settings_switchSound(button)
    button.imagePath = button.imagePath == "data/images/sound_on.png" and "data/images/sound_off.png" or "data/images/sound_on.png"
end

function mstu.settings_key1(button)
    button.text = "[  ]"
    mstu.settings_waitingButton = button
end

function mstu.settings_key2(button)
    mstu.settings_key1(button)
end

function mstu.settings_key3(button)
    mstu.settings_key1(button)
end

function mstu.settings_key4(button)
    mstu.settings_key1(button)
end

function mstu.settings_key5(button)
    mstu.settings_key1(button)
end

function mstu.settings_key6(button)
    mstu.settings_key1(button)
end

function mstu.settings_key7(button)
    mstu.settings_key1(button)
end

function mstu.settings_key8(button)
    mstu.settings_key1(button)
end

function mstu.settings_key9(button)
    mstu.settings_key1(button)
end

function mstu.settings_color1(button)
    colorPicker.openSelect()
    mstu.settings_waitingColorButton = button
end

function mstu.settings_color2(button)
    mstu.settings_color1(button)
end

function mstu.settings_color3(button)
    mstu.settings_color1(button)
end

function mstu.settings_color4(button)
    mstu.setttings_color1(button)
end

function mstu.settingsUpdateColor()
    
    if mstu.settings_waitingColorButton then

        if colorPicker.value then
            mstu.settings_waitingColorButton.buttonColor = colorPicker.value
            mstu.settings_waitingColorButton.borderColor = colorPicker.value
        end

        mstu.settings_waitingColorButton = nil

    end
    
end

function mstu:settingsThemeSwitch(DX)

    if DX.ID == self.gui.settings_elements.theme.ID then

        if self.theme == self.gui.settings_elements.theme:getSelectedIndex() then
            return
        end
        self.theme = self.gui.settings_elements.theme:getSelectedIndex()
        
        self.settings_saveAndClose(false)
        self.settings_close()
        self.gui:create_interface()
        self.anim_state = 1
        self:showHud()
        self.settings()
        self.settings_setValues()
        mstu.SETTING[26] = self.theme

    end

end