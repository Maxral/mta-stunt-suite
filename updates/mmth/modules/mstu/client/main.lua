--Visit: thecrewgaming.com
--copyright by Krzysztof


-----------------------------------

mstu = {}
mstu.__index = mstu

function mstu.start()
    
    mstu.theme_colors = {
        c1 =  {[1] = {100,50,7,255},     [2] = {25,50,7,255},        [3] = {155,155,155,255},       [4] = {25,7,50,255}},
        c2 =  {[1] = {200,100,15,255},   [2] = {50,100,15,255},      [3] = {255,255,255,255},       [4] = {50,15,100,255}},
        c3 =  {[1] = {80,40,5,255},      [2] = {20,40,5,255},        [3] = {122,122,122,255},       [4] = {20,5,40,255}},
        c4 =  {[1] = {135,66,10,255},    [2] = {33,67,5,255},        [3] = {188,188,188,255},       [4] = {33,5,67,255}},
        c5 =  {[1] = {200,100,15},       [2] = {50,100,7},           [3] = {222,222,222},           [4] = {50,7,100}},
        c6 =  {[1] = {100,50,5},         [2] = {25,50,5},            [3] = {155,155,155},           [4] = {25,5,50}},
        c7 =  {[1] = {135,66,10},        [2] = {33,67,5},            [3] = {177,177,177},           [4] = {33,5,67}},
        c8 =  {[1] = {255,255,255,255},  [2] = {255,255,255,255},    [3] = {0,0,0,255},             [4] = {255,255,255,255}},
        c9 =  {[1] = {255,255,255},      [2] = {255,255,255},        [3] = {0,0,0},                 [4] = {255,255,255}},
        c10 = {[1] = {200,200,200,255},  [2] = {200,200,200,255},    [3] = {200,200,200,255},       [4] = {200,200,200,255}},
        c11 = {[1] = {255,188,88,255},   [2] = {94,122,44,255},      [3] = {244,244,244,255},       [4] = {94,44,122,255}},
        c12 = {[1] = {100,50,0,210},     [2] = {25,50,0,210},        [3] = {155,155,155,255},       [4] = {25,0,50}},
        c13 = {[1] = {255,255,255,255},  [2] = {255,255,255,255},    [3] = {255,255,255,255},       [4] = {255,255,255,255}},
        c14 = {[1] = {255,255,255,255},  [2] = {255,255,255,255},    [3] = {0,0,0,255},             [4] = {255,255,255,255}},
        c15 = {[1] = {255,255,255,255},  [2] = {255,255,255,255},    [3] = {255,255,255,255},       [4] = {255,255,255,255}},
        c16 = {[1] = {255,255,255,255},  [2] = {255,255,255,255},    [3] = {50,50,50,255},          [4] = {255,255,255,255}},
    }

    mstu.gui:startSettings()
    loadXMLSettings()
    
    mstu.selection.allowed_types = {["object"] = "editor_main", ["vehicle"] = "editor_main", ["marker"] = "editor_main", ["ped"] = "editor_main", ["checkpoint"] = "race", ["racepickup"] = "race",  ["spawnpoint"] = "race"}
	mstu.selection.rotatable_types = {["object"] = true, ["vehicle"] = true, ["ped"] = true, ["spawnpoint"] = true}
	mstu.selection.types_with_parent = {["checkpoint"] = true, ["racepickup"] = true,  ["spawnpoint"] = true}
    mstu.selection.types_with_no_model = {["checkpoint"] = true, ["racepickup"] = true,  ["spawnpoint"] = true, ["marker"] = true}

end

addEventHandler("onClientResourceStart", resourceRoot, mstu.start)

function mstu:initTool()

    if mstu.init then
        return
    end
    
    mstu.init = true
    mstu.theme = mstu.SETTING[26] or 1

    self.gui:start()
    self.selection:start()
    attach:start()
    self.undo_redo:start()
    self:mirror_start()

    addEventHandler("onClientKey", root, function(...) self.onKey(self, ...) end, true, "high")
    addEventHandler("onClientRender", root, function() self.onRender(self) end, true,"high")
    addEventHandler("onClientPreRender", root, function() self.selection.onPreRender(self.selection) end)
	addEvent("onSelectionCancel", true)
    addEventHandler("onSelectionCancel", root, function() self.selection.onEditorSelect(self.selection) end)
    addEvent("onClientElementSelect", true)
    addEventHandler("onClientElementSelect", root, function() self.selection.onEditorSelect(self.selection) end)
    addEvent("onEditorClone", true)
    addEventHandler("onEditorClone", root, function(...) self.selection.onEditorClone(self.selection,...) end)
    addEvent("onClientElementDrop", true)
    addEventHandler("onClientElementDrop", root, function(...) self.selection.onEditorDrop(self.selection,...) end)
    addEventHandler("onClientGUIClick", root, function(...) self.onGUIClick(self, ...) end)
    addEvent("onClientCloneSelect", true)
    addEventHandler("onClientCloneSelect", root, function(...) self.selection.selectClonedGroup(self.selection, ...) end)
    addEventHandler("onRadioButtonOptionChange", root, function(...) self.onRadioUpdate(self, ...) end)
    addEventHandler("onColorPickerClose", root, self.onPickerClose)
    addCommandHandler("mstu", function() self.showHud(self) end)

    mstu.displayWelcomeMessage()

end

function mstu:onRadioUpdate(radio)
    self:libraryFilter(radio)
    self:coverShowHide(radio)
    self:pivotType(radio)
    self:settingsThemeSwitch(radio)
    self:mirrorRadioSwitch(radio)
    self:duplicateTypeSwitch(radio)
end

function mstu.onStop()
    
    if mstu.old_editor_set then
        mstu.library_preview()
    else
        exports.editor_main:toggleEditorKeys(true)
        exports.editor_main:toggleEditorKeys(true)
    end

    if mstu.selection:selectionExists() then
        mstu.selection:destroyGroup()
    end

    mstu.blockEditor(false)

end

addEventHandler("onClientResourceStop", resourceRoot, mstu.onStop)

--[[Selection modes:
-1 - unselected
0  - selected
1  - selection wand
2  - selection window
3  - selection single
4  - selection box
]]

function mstu:onKey(key,state)

    if mstu.settings_waitingButton and state then
        mstu.settings_waitingButton.text = key
        mstu.settings_waitingButton = nil
    end

    if isMTAWindowActive() or localPlayer:getData("controlsBlocked") or krzyLib.isTyping() or isPedInVehicle(localPlayer) then
		return
    end

    if self.gui.properties_showing or self:onPreviewKey(key, state) or mstu.isGuiVisible() then

        if self.old_editor_set then
            if key=="mouse1" then
                if state then
                    if mstu.previewBlockArea then
                        local cursorX, cursorY = getCursorPosition()
                        mstu.notInArea = mstu.previewBlockArea[1]<cursorX and mstu.previewBlockArea[2]<cursorY and mstu.previewBlockArea[3]>cursorX and mstu.previewBlockArea[4]>cursorY
                    end
                else
                    mstu.notInArea = nil
                end
            end
        end

        return cancelEvent()
    end

    if not state and (key=="mouse1" or key=="space") then
        if self.selection.mode == 0 then
            self.selection:unselectGroup()
        end
    end

    if self.selection.enabled then

        if key == "mouse1" and (self.selection.mode == 2 or self.selection.mode == 4) then 

            local guiClicked
            if self.anim_state == 0 and isCursorShowing() then
                local DX = self.gui.main_elements[1]
                local cursorX, cursorY = getCursorPosition()
                cursorX, cursorY = cursorX * sx, cursorY * sy
                guiClicked = cursorX > DX.posX and cursorX < DX.posX + DX.width and cursorY > DX.posY and cursorY < DX.posY + DX.height
            end

            if not guiClicked or not state then
                self.selection:draw_action(state)
            end

        elseif state and key == "a" and getKeyState("lctrl") then
            self.selection:loopSelect(true, false, getKeyState("lshift") and self.selection.unselect or self.selection.select, self.select)
        end

    end

    if key=="mouse1" then

        if not state then
            
            if self.selection.get_position then
                self.selection.get_position = self.selection.get_position + 1
                if self.selection.get_position > 2 then
                    self.selection.get_position = nil
                end
            end
            
            if self.selection.unselect_tick and getTickCount()-self.selection.unselect_tick < 10 and isCursorOnGuiElements() then
                self.selection:selectGroup()
            end

            if type(self.selection.draw_3d) == "table" then
                self.selection:update_3d_selection(false)
            end

        else
            
            if tonumber(self.measure_state) then
                self:measureOnKey()
            end

        end

    elseif key == "mouse2" then
        
        if self.selection.get_position then
            self.selection.get_position = nil
            exports.editor_gui:outputMessage("Action cancelled", 50, 225, 50, 3500)
        end

    end

    if state then

        if key == mstu.SETTING[15] then
        
            if self.selection.enabled then
                self:disable_selecting()
            else
                self:enable_selecting()
            end

        end

    else

        if self.selection.enabled and self.selection.draw_2d then
            for button in pairs(getBoundKeys("Toggle Cursor")) do
                if button == key then
                    self.selection:approve_selection()
                end
            end 
        end

        if key == mstu.SETTING[15] and self.selection.enabled and tonumber(self.selection.count) and self.selection.count ~= tableLength(self.selection.data.elements) then
            self:disable_selecting()
        elseif key == mstu.SETTING[16] then
            self.destroy()
        elseif key == mstu.SETTING[17] then
            self.clone()
        elseif key == mstu.SETTING[18] then
            self.selection:delete()
        elseif key == mstu.SETTING[23] then
            mstu.axis_lock_state = mstu.axis_lock_state and (mstu.axis_lock_state % 2 + 1) or (mstu.SETTING[22] % 2 + 1)
            exports.editor_gui:outputMessage("Axis lock "..(mstu.axis_lock_state == 1 and "enabled" or "disabled"), 50, 225, 50, 3500)
        elseif key == mstu.SETTING[24] then
            mstu.raytrace_state = mstu.raytrace_state and (mstu.raytrace_state % 2 + 1) or (mstu.SETTING[25] % 2 + 1)
            exports.editor_gui:outputMessage("Raytrace "..(mstu.raytrace_state == 1 and "enabled" or "disabled"), 50, 225, 50, 3500)
        end

        if key == mstu.SETTING[13] and getKeyState(mstu.SETTING[19]) then

            if not isCursorShowing() then
                self.anim_state = 1
            end
            self:showHud()

        elseif key == mstu.SETTING[14] and self.selection.mode == 0 then

            self:openProperties()

        elseif key == 'f' and mstu.showHelp then

            self.changeBrowserSizeState()

        end

    end

    if self.undo_redo.block_action and getTickCount() - self.undo_redo.block_action > 50 then
        self.undo_redo.block_action = false
    end

end

function mstu:enable_selecting(ignoreLargeGroup)

    triggerEvent("onClientEditorBlockSelecting", root, true)
    self.selection.mode = self.selection.gui_mode or 3
    self.selection:setShaderColor(self.selection.solid_shader, unpack(mstu.SETTING[6]))

    local add_new
    for elem in pairs(self.selection.data.elements) do
        if isElement(elem) then
            add_new = true
            break
        end
    end

    if not ignoreLargeGroup and self.selection.data.hidden_group then
        self.selection:destroyGroup()
        exports.editor_gui:outputMessage("Group destroyed", 50, 225, 50, 3500)
        return
    end

    if add_new then
       
        local elements, count = self.selection:getPosData(self.selection.data.elements)
        do
			triggerServerEvent("onSelectionPositionUpdate", localPlayer, elements, count, false, true)
        end
        
        exports.editor_gui:outputMessage("Add more elements to selection...", 50, 225, 50, 3500)
    else
        exports.editor_gui:outputMessage("Select elements...", 50, 225, 50, 3500)
    end
    
    self.selection.count = tableLength(self.selection.data.elements)
    self.selection.enabled = true
    mstu.attachment = false

    self.selection:onAutoPreviewElementUpdate()

end

function mstu:disable_selecting(ignoreLargeGroup)

    if self.selection.data.temp_elements and self.selection.action then
        self.selection:approve_selection()
        self.selection:reset_vars()
    end

    self.selection.count = nil

    local count = self.selection:createGroup(false, ignoreLargeGroup)
    if tonumber(count) then
        exports.editor_gui:outputMessage("Group created ("..count.." elements)", 50, 225, 50, 3500)
    elseif not count then
        self.selection:destroyGroup()
        exports.editor_gui:outputMessage("Selection must contain at least 2 elements (selection cancelled)", 225, 225, 50, 4000)
    end

    self.selection.enabled = false
    triggerEvent("onClientEditorBlockSelecting", root, false)

end

function mstu:onGUIClick(key, state, x, y)

    if key == "left" then

        local guiType = source:getType()
        --if guiType == "gui-staticimage" and self.selection.mode > 0 and y > sy/2 then
           -- self.selection:destroyGroup() --create group in case an editor option like object browser is clicked
        if guiType == "gui-window" and self.selection.mode == -1 and self.selection.unselect_tick and getTickCount() - self.selection.unselect_tick < 30 then
            self.selection:selectGroup()
        end

    end

end

function mstu:showHud(skip_sub_windows)

    if not self.anim_state then
        self.anim_state = 1
    end

    self.anim_state = (self.anim_state + 1) % 2
    self.anim_tick = getTickCount()

    if self.anim_state == 0 then

        for k, element in pairs(self.gui.main_elements) do 
            if not element.default_posX then
                element.default_posX = element.posX
                element.posX = element.default_posX + sy*0.32
                if element.type == "line" then
                    element.default_endX = element.endX
                    element.endX = element.default_endX + sy*0.32
                end
            end
        end

        mstu.gui.enableDxWindow(self.gui.main_elements, true)
        
    else

        --update selector line default pos since its position changes dynamically
        self.gui.main_elements.gui_selector.default_posX = self.gui.main_elements.gui_selector.posX
        self.gui.main_elements.gui_selector.posX = self.gui.main_elements.gui_selector.default_posX + sy*0.32
        if self.gui.main_elements.gui_selector.type == "line" then
            self.gui.main_elements.gui_selector.default_endX = self.gui.main_elements.gui_selector.endX
            self.gui.main_elements.gui_selector.endX = self.gui.main_elements.gui_selector.default_endX + sy*0.32
        end
        self.gui.wand_button.default_posX = self.gui.wand_button.posX
        self.gui.wand_button.posX = self.gui.wand_button.default_posX + sy*0.32
        

        if not skip_sub_windows then
            mstu.gui:closeSubWindows()
        end

    end

end

function mstu:onRender()

    if self.anim_tick then

        self.anim_current_state = self.anim_current_state and animTo(self.anim_current_state, self.anim_state, 0.08) or (self.anim_state + 1) % 2

        for k, element in pairs(self.gui.main_elements) do
            if element.posX and element.default_posX then
                element.posX = element.default_posX + self.anim_current_state * sy*0.32
                if element.type == "line" then
                    element.endX = element.default_endX + self.anim_current_state * sy*0.32
                end
            end
        end

        if self.gui.wand_button.posX and self.gui.wand_button.default_posX then
            self.gui.wand_button.posX = self.gui.wand_button.default_posX + self.anim_current_state * sy*0.32
        end
        
        if self.anim_current_state == self.anim_state then

            if self.anim_current_state == 1 then
                mstu.gui.enableDxWindow(self.gui.main_elements, false)
            end

            self.anim_tick = nil
        end

    end

    self.selection:draw_boundingBox()
    self.selection:draw_selection2D()
    self.selection:draw_box3D()
    self.selection:draw_progressBar()
    self.undo_redo:undoRedoOnRender()
    self.gui:onRender()
    self:previewOnRender()
    self:coverOnRender()
    self:onHelpRender()
    self:mirrorOnRender()

end

function mstu.onPickerClose()
    
    mstu.propertiesUpdateColor()
    mstu.settingsUpdateColor()

end

function mstu.blockEditor(state)

    if type(mstu.blocked) == "boolean" and mstu.blocked == state then
        return
    end

    mstu.blocked = state
    exports.editor_gui:setGUIShowing(not state)
    exports.editor_main:toggleEditorKeys(not state)
    localPlayer:setData("controlsBlocked", state)
    triggerEvent("onClientEditorBlockSelecting", root, state)

end