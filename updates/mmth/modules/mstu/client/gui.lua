--Visit: thecrewgaming.com
--copyright by Krzysztof


-----------------------------------

mstu.gui = {}
mstu.gui.__index = mstu.gui

sx, sy = guiGetScreenSize()
margin = sy*0.015

function mstu.gui:start()
    
    defaultFont = dxCreateFont("data/font/font.otf", math.max(sy/115, 5.5), true)
    local font_scale = 2

    guiSetInputMode("no_binds_when_editing")

    self.detectors = {}
    self.active_detectors = {}

    self.restart_request = {
        button = {},
        window = {},
        label = {}
    }

    self.restart_request.window[1] = guiCreateWindow(sx/2-130, sy/2-72, 260, 144, "Multi selection tool Ultimate", false)
    guiWindowSetSizable(self.restart_request.window[1], false)
    guiSetVisible(self.restart_request.window[1], false)

    self.restart_request.label[1] = guiCreateLabel(36, 32, 206, 50, "Map editor needs to be RESTARTED \nto enable all MSTU's features. \nDo you agree to do it now?", false, self.restart_request.window[1])
    self.restart_request.button[1] = guiCreateButton(32, 92, 88, 35, "Yes, restart", false, self.restart_request.window[1])
    self.restart_request.button[2] = guiCreateButton(140, 92, 88, 35, "No", false, self.restart_request.window[1])    
    guiSetFont(self.restart_request.label[1], "default-bold-small")

    self.ask_selection = {
        button = {},
        window = {},
        label = {}
    }

    self.ask_selection.window[1] = guiCreateWindow(sx/2-194, sy/2-160, 388, 320, "Multi selection tool", false)
    guiWindowSetSizable(self.ask_selection.window[1], false)
    guiSetVisible(self.ask_selection.window[1], false)

    self.ask_selection.label[1] = guiCreateLabel(15, 28, 357, 47, "You selected many elements and its editing may cause lags. \nDo you want to create this group anyway?", false, self.ask_selection.window[1])
    guiSetFont(self.ask_selection.label[1], "default-bold-small")
    self.ask_selection.button[1] = guiCreateButton(10, 177, 369, 35, "Yes, but show only few elements while editing (recommended)*", false, self.ask_selection.window[1])
    self.ask_selection.button[2] = guiCreateButton(10, 132, 369, 35, "No", false, self.ask_selection.window[1])
    self.ask_selection.button[3] = guiCreateButton(10, 87, 369, 35, "Yes (recommended for covering only)", false, self.ask_selection.window[1])
    self.ask_selection.label[2] = guiCreateLabel(10, 230, 357, 80, "* You will be asked to select few elements you want to see.\nTry to avoid many rotation transformations (rotating around \ndifferent axes many times) otherwise final calculations\nwill take much time. Keep in mind that changing pivot position,\ncovering, cloning and duplicate options don't work in this case.", false, self.ask_selection.window[1])    

    addEventHandler("onClientGUIClick", self.ask_selection.button[1], function() mstu.selection.largeGroupCreate(mstu.selection) end, false)
    addEventHandler("onClientGUIClick", self.ask_selection.button[2], function() mstu.selection.destroyGroup(mstu.selection, false, false, true) end, false)
    addEventHandler("onClientGUIClick", self.ask_selection.button[3], function() mstu.disable_selecting(mstu, true) end, false)
    addEventHandler("onClientGUIClick", self.restart_request.button[1], mstu.restartEditor, false)
    addEventHandler("onClientGUIClick", self.restart_request.button[2], mstu.closeRequest, false)
    addEvent("onClientRestartRequest", true)
    addEventHandler("onClientRestartRequest", root, mstu.askForRestart)
    triggerServerEvent("onRequestCheck", localPlayer)
        
    self:startHelp()
    self:startLibrary()
    self:startCover()
    self:startProperties()
    self:create_interface()
    
    self.createGUIDetector("main", sx-sy*0.32, sy*0.26, sy*0.32, sy*0.448)
    self.createGUIDetector("library", sx-sy*0.65, sy*0.26, sy*0.32, sy*0.485)
    self.createGUIDetector("cover", sx-sy*0.55+sy*0.02, sy*0.75, sy*0.55-sy*0.02, sy*0.235)
    self.createGUIDetector("filter", sx-sy*0.32 - sy*0.17 - margin/2, sy*0.745-sy*0.4, sy*0.17, sy*0.4)
    self.createGUIDetector("wand", sx-sy*0.32 - sy*0.28 - margin/2, sy*0.745-sy*0.27, sy*0.28, sy*0.27)
    self.createGUIDetector("duplicate", sx-sy*0.32+sy*0.03, sy*0.75, sy*0.32+sy*0.03, sy*0.235)
    self.createGUIDetector("mirror", sx-sy*0.223, sy*0.75, sy*0.223, sy*0.235)
    self.createGUIDetector("sub_mirror", sx-sy*0.444, sy*0.75, sy*0.223, sy*0.235)

    addEventHandler("onEditboxContentChange", root, mstu.gui.onEditChange)
    addEventHandler("onButtonClick", root, mstu.makeClickSound)

end

--creates interface using DX lib
function mstu.gui:create_interface()

    -------
    --MAIN
    -------
    krzyLib.destroyGUI()

    local posY = -sy*0.105
    local posY2 = -sy*0.09
    self.main_elements = {

        --window
        krzyLib.dxRectangle.draw(sx-sy*0.32, sy*0.26, sy*0.32, sy*0.448, {0,0,0,255*0.8}),
        krzyLib.dxRectangle.draw(sx-sy*0.32, sy*0.23, sy*0.32, sy*0.03, mstu.theme_colors.c2[mstu.theme], false, false),
        krzyLib.dxText.draw("Multi selection tool ULTIMATE", sx-sy*0.32, sy*0.23, sy*0.32, sy*0.03, 1, defaultFont, mstu.theme_colors.c16[mstu.theme]),

        --selection options
        krzyLib.dxText.draw("Selection options", sx-sy*0.32 + margin, sy*0.255, sy*0.32, sy*0.05, 1, defaultFont, mstu.theme_colors.c10[mstu.theme], "left"),
        krzyLib.dxRectangle.draw(sx-sy*0.32 + margin, sy*0.29, sy*0.32 - margin*2, sy*0.1, {255,255,255,255*0.1}),
        krzyLib.dxLine.draw(sx-sy*0.32 + margin, sy*0.34 -1, sx - margin, sy*0.34 -1, {100,100,100,255}, 2),

        gui_selector = krzyLib.dxLine.draw(sx-sy*0.08 + margin -sy*0.222, sy*0.388, sx - margin -sx*0.125, sy*0.388, mstu.theme_colors.c5[mstu.theme], 2),

        undoButton = krzyLib.dxImageButton.draw("mstu.undo", "data/images/gui/undo.png", sx-sy*0.32+margin*1.25 + (sy*0.32 - margin*2 - 4*sy*0.05)/5, sy*0.29+margin/4, sy*0.05-margin/2, sy*0.05-margin/2, {255,255,0,255}),
        destroy = krzyLib.dxImageButton.draw("mstu.destroy", "data/images/gui/destroy.png", sx-sy*0.32+margin*1.25 + (sy*0.32 - margin*2 - 4*sy*0.05)/5*2 + sy*0.05, sy*0.29+margin/4, sy*0.05-margin/2, sy*0.05-margin/2, mstu.theme_colors.c13[mstu.theme]),
        clone = krzyLib.dxImageButton.draw("mstu.clone", "data/images/gui/clone.png", sx-sy*0.32+margin*1.25 + (sy*0.32 - margin*2 - 4*sy*0.05)/5*3 + sy*0.1, sy*0.29+margin/4, sy*0.05-margin/2, sy*0.05-margin/2, mstu.theme_colors.c13[mstu.theme]),
        redoButton = krzyLib.dxImageButton.draw("mstu.redo", "data/images/gui/redo.png", sx-sy*0.32+margin*1.25 + (sy*0.32 - margin*2 - 4*sy*0.05)/5*4 + sy*0.15, sy*0.29+margin/4, sy*0.05-margin/2, sy*0.05-margin/2, {0,255,0,255}),
        select1 = krzyLib.dxImageButton.draw("mstu.selection_wand", "data/images/gui/selection1.png", sx-sy*0.32+margin*1.25 + (sy*0.32 - margin*2 - 4*sy*0.05)/5, sy*0.34+margin/4, sy*0.05-margin/2, sy*0.05-margin/2, mstu.theme_colors.c13[mstu.theme]),
        select2 = krzyLib.dxImageButton.draw("mstu.selection_window", "data/images/gui/selection2.png", sx-sy*0.32+margin*1.25 + (sy*0.32 - margin*2 - 4*sy*0.05)/5*2 + sy*0.05, sy*0.34+margin/4, sy*0.05-margin/2, sy*0.05-margin/2, mstu.theme_colors.c13[mstu.theme]),
        select3 = krzyLib.dxImageButton.draw("mstu.selection_single", "data/images/gui/selection3.png", sx-sy*0.32+margin*1.25 + (sy*0.32 - margin*2 - 4*sy*0.05)/5*3 + sy*0.1, sy*0.34+margin/4, sy*0.05-margin/2, sy*0.05-margin/2, mstu.theme_colors.c13[mstu.theme]),
        select4 = krzyLib.dxImageButton.draw("mstu.selection_box", "data/images/gui/selection4.png", sx-sy*0.32+margin*1.25 + (sy*0.32 - margin*2 - 4*sy*0.05)/5*4 + sy*0.15, sy*0.34+margin/4, sy*0.05-margin/2, sy*0.05-margin/2, mstu.theme_colors.c13[mstu.theme]),

        --krzyLib.dxButton.draw("mstu.filter", "Filter", sx-margin-sy*0.16-margin, sy*0.4, sy*0.08, sy*0.028, 1, defaultFont, mstu.theme_colors.c9[mstu.theme], mstu.theme_colors.c5[mstu.theme], mstu.theme_colors.c6[mstu.theme]),
        krzyLib.dxButton.draw("mstu.filter", "Filter", sx-sy*0.32 + margin, sy*0.4, sy*0.11, sy*0.028, 1, defaultFont, mstu.theme_colors.c9[mstu.theme], mstu.theme_colors.c5[mstu.theme], mstu.theme_colors.c6[mstu.theme]),

        --pivot
        krzyLib.dxText.draw("Pivot position", sx-sy*0.32 + margin, sy*0.535+posY, sy*0.32, sy*0.05, 1, defaultFont, mstu.theme_colors.c10[mstu.theme], "left"),
        pivot_get = krzyLib.dxButton.draw("mstu.pivot_get", "Get", sx-sy*0.32 + margin, sy*0.57+posY, sy*0.08, sy*0.028, 1, defaultFont, mstu.theme_colors.c9[mstu.theme], mstu.theme_colors.c5[mstu.theme], mstu.theme_colors.c6[mstu.theme]),
        pivot_reset = krzyLib.dxButton.draw("mstu.pivot_reset", "Reset", sx-sy*0.32 + margin, sy*0.57+sy*0.035+posY, sy*0.08, sy*0.028, 1, defaultFont, mstu.theme_colors.c9[mstu.theme], mstu.theme_colors.c5[mstu.theme], mstu.theme_colors.c6[mstu.theme]),
        --krzyLib.dxRadioButton.draw(sx-margin - sy*0.17, sy*0.64, sy*0.17, sy*0.028, 1, defaultFont, {"Absolute", "Relative"}, mstu.theme_colors.c1[mstu.theme], mstu.theme_colors.c2[mstu.theme], mstu.theme_colors.c3[mstu.theme], mstu.theme_colors.c8[mstu.theme], mstu.theme_colors.c10[mstu.theme]),
        pivot_x = krzyLib.dxButton.draw("mstu.pivot_X", "X", sx-sy*0.114 - margin, sy*0.57+posY, sy*0.028, sy*0.028, 1, defaultFont, mstu.theme_colors.c9[mstu.theme], mstu.theme_colors.c7[mstu.theme], mstu.theme_colors.c7[mstu.theme]),
        pivot_y = krzyLib.dxButton.draw("mstu.pivot_Y", "Y", sx-sy*0.114 - margin, sy*0.605+posY, sy*0.028, sy*0.028, 1, defaultFont, mstu.theme_colors.c9[mstu.theme], mstu.theme_colors.c7[mstu.theme], mstu.theme_colors.c7[mstu.theme]),
        pivot_z = krzyLib.dxButton.draw("mstu.pivot_Z", "Z", sx-sy*0.114 - margin, sy*0.64+posY, sy*0.028, sy*0.028, 1, defaultFont, mstu.theme_colors.c9[mstu.theme], mstu.theme_colors.c7[mstu.theme], mstu.theme_colors.c7[mstu.theme]),
        edit_x = krzyLib.dxEditBox.draw(sx-sy*0.09 - margin, sy*0.57+posY, sy*0.08, sy*0.028, "0", 1, false, defaultFont, mstu.theme_colors.c2[mstu.theme], mstu.theme_colors.c4[mstu.theme], mstu.theme_colors.c8[mstu.theme], true),
        edit_y = krzyLib.dxEditBox.draw(sx-sy*0.09 - margin, sy*0.605+posY, sy*0.08, sy*0.028, "0", 1, false, defaultFont, mstu.theme_colors.c2[mstu.theme], mstu.theme_colors.c4[mstu.theme], mstu.theme_colors.c8[mstu.theme], true),
        edit_z = krzyLib.dxEditBox.draw(sx-sy*0.09 - margin, sy*0.64+posY, sy*0.08, sy*0.028, "0", 1, false, defaultFont, mstu.theme_colors.c2[mstu.theme], mstu.theme_colors.c4[mstu.theme], mstu.theme_colors.c8[mstu.theme], true),
        pivot_type = krzyLib.dxRadioButton.draw(sx-sy*0.32+margin, sy*0.57+sy*0.07+posY, sy*0.16, sy*0.028, 1, defaultFont, {"Relative", "Absolute"}, mstu.theme_colors.c1[mstu.theme], mstu.theme_colors.c2[mstu.theme], mstu.theme_colors.c3[mstu.theme], mstu.theme_colors.c8[mstu.theme], mstu.theme_colors.c10[mstu.theme]),
 
        --other buttons
        krzyLib.dxRectangle.draw(sx-sy*0.32 + margin, sy*0.68+posY2, sy*0.32 - margin*2, sy*0.1, {255,255,255,255*0.1}),
        krzyLib.dxLine.draw(sx-sy*0.32 + margin, sy*0.73+posY2, sx - margin, sy*0.73+posY2, {100,100,100,255}, 2),
        library = krzyLib.dxImageButton.draw("mstu.library", "data/images/gui/library.png", sx-sy*0.32+margin*1.25 + (sy*0.32 - margin*2 - 4*sy*0.05)/5, sy*0.68+margin/4+posY2, sy*0.05-margin/2, sy*0.05-margin/2, mstu.theme_colors.c13[mstu.theme]),
        cover = krzyLib.dxImageButton.draw("mstu.cover", "data/images/gui/cover.png", sx-sy*0.32+margin*1.25 + (sy*0.32 - margin*2 - 4*sy*0.05)/5*2 + sy*0.05, sy*0.68+margin/4+posY2, sy*0.05-margin/2, sy*0.05-margin/2, mstu.theme_colors.c13[mstu.theme]),
        settings = krzyLib.dxImageButton.draw("mstu.settings", "data/images/gui/settings.png", sx-sy*0.32+margin*1.25 + (sy*0.32 - margin*2 - 4*sy*0.05)/5*3 + sy*0.105, sy*0.68+margin/4+posY2, sy*0.05-margin/2, sy*0.05-margin/2, mstu.theme_colors.c13[mstu.theme]),
        duplicate = krzyLib.dxImageButton.draw("mstu.showDuplicate", "data/images/gui/duplicate.png", sx-sy*0.32+margin*1.25 + (sy*0.32 - margin*2 - 4*sy*0.05)/5*4 + sy*0.15, sy*0.68+margin/4+posY2, sy*0.05-margin/2, sy*0.05-margin/2, mstu.theme_colors.c13[mstu.theme]),
        mirror = krzyLib.dxImageButton.draw("mstu.showMirror", "data/images/gui/mirror.png", sx-sy*0.32+margin*1.25 + (sy*0.32 - margin*2 - 4*sy*0.05)/5, sy*0.68+margin/4+posY2+sy*0.05, sy*0.05-margin/2, sy*0.05-margin/2, mstu.theme_colors.c13[mstu.theme]),
        help = krzyLib.dxImageButton.draw("mstu.help", "data/images/gui/help.png", sx-sy*0.32+margin*1.25 + (sy*0.32 - margin*2 - 4*sy*0.05)/5*2 + sy*0.05, sy*0.68+margin/4+posY2+ sy*0.05, sy*0.05-margin/2, sy*0.05-margin/2, mstu.theme_colors.c13[mstu.theme])
    }

    self.wand_button = krzyLib.dxButton.draw("mstu.wand_filter", "Wand options", sx-sy*0.2 + margin, sy*0.4, sy*0.11, sy*0.028, 1, defaultFont, mstu.theme_colors.c9[mstu.theme], mstu.theme_colors.c5[mstu.theme], mstu.theme_colors.c6[mstu.theme])
    krzyLib.dxSetEnabled(self.wand_button, false)

    self.main_elements.select1.info = "Wand selection"
    self.main_elements.select2.info = "2D rectangle selection"
    self.main_elements.select3.info = "Single element selection"
    self.main_elements.select4.info = "3D box selection"
    self.main_elements.destroy.info = "Destroy group"
    self.main_elements.clone.info = "Clone group"
    self.main_elements.library.info = "Library"
    self.main_elements.cover.info = "Cover group"
    self.main_elements.settings.info = "Tool settings"
    self.main_elements.duplicate.info = "Duplicate group / single element"
    self.main_elements.mirror.info = "Mirror group"
    self.main_elements.help.info = "Tool info & help"
    self.main_elements.pivot_get.info = "Change pivot position"
    self.main_elements.pivot_reset.info = "Reset pivot position"
    
    table.insert(self.main_elements, krzyLib.valueChanger.draw(sx-sy*0.014 - margin, sy*0.57+posY, sy*0.014, sy*0.028, "data/images/gui/arrow.png", self.main_elements.edit_x, mstu.theme_colors.c9[mstu.theme], mstu.theme_colors.c4[mstu.theme], mstu.theme_colors.c2[mstu.theme], editorSettingsTable["normalElemMove"], editorSettingsTable["fastElemMove"], editorSettingsTable["slowElemMove"], self.main_elements.edit_x, mstu.gui.onEditChange))
    table.insert(self.main_elements, krzyLib.valueChanger.draw(sx-sy*0.014 - margin, sy*0.605+posY, sy*0.014, sy*0.028, "data/images/gui/arrow.png", self.main_elements.edit_y, mstu.theme_colors.c9[mstu.theme], mstu.theme_colors.c4[mstu.theme], mstu.theme_colors.c2[mstu.theme], editorSettingsTable["normalElemMove"], editorSettingsTable["fastElemMove"], editorSettingsTable["slowElemMove"], self.main_elements.edit_y, mstu.gui.onEditChange))
    table.insert(self.main_elements, krzyLib.valueChanger.draw(sx-sy*0.014 - margin, sy*0.64+posY, sy*0.014, sy*0.028, "data/images/gui/arrow.png", self.main_elements.edit_z, mstu.theme_colors.c9[mstu.theme], mstu.theme_colors.c4[mstu.theme], mstu.theme_colors.c2[mstu.theme], editorSettingsTable["normalElemMove"], editorSettingsTable["fastElemMove"], editorSettingsTable["slowElemMove"], self.main_elements.edit_z, mstu.gui.onEditChange))

    self.pivot_editboxes = {[mstu.gui.main_elements.edit_x.ID] = true, [mstu.gui.main_elements.edit_y.ID] = true, [mstu.gui.main_elements.edit_z.ID] = true}
    self.main_elements.gui_selector.default = self.main_elements.gui_selector.posX

    --filter
    self.filter_elements = {
        krzyLib.dxRectangle.draw(sx-sy*0.32 - sy*0.17 - margin/2, sy*0.745-sy*0.437, sy*0.17, sy*0.4, {0,0,0,255*0.8}),
        krzyLib.dxRectangle.draw(sx-sy*0.32 - sy*0.17 - margin/2, sy*0.745-sy*0.437, sy*0.17, sy*0.03, mstu.theme_colors.c2[mstu.theme], false, false),
        krzyLib.dxText.draw("Filter", sx-sy*0.32 - sy*0.17 - margin/2, sy*0.745-sy*0.437, sy*0.17, sy*0.03, 1, defaultFont, mstu.theme_colors.c16[mstu.theme]),
        krzyLib.dxLine.draw(sx-sy*0.32 - sy*0.17 + margin*0.5, sy*0.745-sy*0.04-sy*0.037, sx-sy*0.32 - sy*0.17 + margin*0.5+sy*0.17-margin*2, sy*0.745-sy*0.04-sy*0.037, mstu.theme_colors.c8[mstu.theme], 1),
        krzyLib.dxText.draw("Model IDs (separator - ',')", sx-sy*0.32 - sy*0.17 + margin*0.5, sy*0.745-sy*0.37-sy*0.037, sy*0.17, sy*0.03, 1, defaultFont, mstu.theme_colors.c10[mstu.theme], "left"),
        models = krzyLib.dxEditBox.draw(sx-sy*0.32 - sy*0.17 + margin*0.5, sy*0.745-sy*0.34-sy*0.037, sy*0.17-margin*2, sy*0.028, "", 1, false, defaultFont, mstu.theme_colors.c2[mstu.theme], mstu.theme_colors.c4[mstu.theme], mstu.theme_colors.c8[mstu.theme], true),
        filter_type = krzyLib.dxRadioButton.draw(sx-sy*0.32 - sy*0.17 + margin*0.5, sy*0.745-sy*0.31-sy*0.037, sy*0.17-margin*2, sy*0.028, 1, defaultFont, {"Include", "Exclude"}, mstu.theme_colors.c1[mstu.theme], mstu.theme_colors.c2[mstu.theme], mstu.theme_colors.c3[mstu.theme], mstu.theme_colors.c8[mstu.theme], mstu.theme_colors.c10[mstu.theme]),
        krzyLib.dxButton.draw("mstu.closeFilter", "Ok", sx-sy*0.32 - sy*0.17 + margin/2, sy*0.745-sy*0.03-sy*0.037, sy*0.056, sy*0.02, 1, defaultFont, mstu.theme_colors.c9[mstu.theme], mstu.theme_colors.c5[mstu.theme], mstu.theme_colors.c6[mstu.theme]),
    }

    local index = 1
    for type in pairs(mstu.selection.allowed_types) do
        table.insert(self.filter_elements, krzyLib.dxText.draw(type, sx-sy*0.32 - sy*0.17 + margin*0.5, sy*0.745-sy*0.3+sy*0.03*index-sy*0.037, sy*0.17-margin*2, sy*0.028, 1, defaultFont, mstu.theme_colors.c15[mstu.theme], "left"))
        self.filter_elements[type] = krzyLib.dxRadioButton.draw(sx-sy*0.32 - sy*0.05 - margin*1.5, sy*0.745-sy*0.3+sy*0.03*index-sy*0.037, sy*0.05, sy*0.028, 1, defaultFont, {"✓", "X"}, mstu.theme_colors.c1[mstu.theme], mstu.theme_colors.c2[mstu.theme], mstu.theme_colors.c3[mstu.theme], mstu.theme_colors.c8[mstu.theme], mstu.theme_colors.c10[mstu.theme])
 
        index = index+1
    end

    --wand filter
    self.wand_elements = {
        krzyLib.dxRectangle.draw(sx-sy*0.32 - sy*0.28 - margin/2, sy*0.745-sy*0.27-sy*0.037, sy*0.28, sy*0.27, {0,0,0,255*0.8}),
        krzyLib.dxRectangle.draw(sx-sy*0.32 - sy*0.28 - margin/2, sy*0.745-sy*0.27-sy*0.037, sy*0.28, sy*0.03, mstu.theme_colors.c2[mstu.theme], false, false),
        krzyLib.dxText.draw("Wand options", sx-sy*0.32 - sy*0.28 - margin/2, sy*0.745-sy*0.27-sy*0.037, sy*0.28, sy*0.03, 1, defaultFont, mstu.theme_colors.c16[mstu.theme]),
        nearby_detector = krzyLib.dxRadioButton.draw(sx-sy*0.32 - sy*0.28 + margin/2, sy*0.745-sy*0.12-sy*0.037, sy*0.28-margin*2, sy*0.028, 1, defaultFont, {"All elements", "Streamed in", "Within range"}, mstu.theme_colors.c1[mstu.theme], mstu.theme_colors.c2[mstu.theme], mstu.theme_colors.c3[mstu.theme], mstu.theme_colors.c8[mstu.theme], mstu.theme_colors.c10[mstu.theme]),
        range = krzyLib.dxEditBox.draw(sx-sy*0.32 - (sy*0.28-margin*2)/3 - margin*1.5, sy*0.745-sy*0.09-sy*0.037, (sy*0.28-margin*2)/3, sy*0.028, "50", 1, false, defaultFont, mstu.theme_colors.c2[mstu.theme], mstu.theme_colors.c4[mstu.theme], mstu.theme_colors.c8[mstu.theme], true),
        krzyLib.dxText.draw("range", sx-sy*0.32 - (sy*0.28-margin*2)/3*1.8 - margin*1.5, sy*0.745-sy*0.09-sy*0.037, (sy*0.28-margin*2)/3, sy*0.028, 1, defaultFont),
        krzyLib.dxLine.draw(sx-sy*0.32 - sy*0.28 + margin/2, sy*0.745-sy*0.04-sy*0.037, sx-sy*0.32 - sy*0.28 - margin*1.5 + sy*0.28, sy*0.745-sy*0.04-sy*0.037, mstu.theme_colors.c8[mstu.theme], 1),
        krzyLib.dxButton.draw("mstu.closeWandFilter", "Ok", sx-sy*0.32 - sy*0.28 + margin/2, sy*0.745-sy*0.03-sy*0.037, sy*0.056, sy*0.02, 1, defaultFont, mstu.theme_colors.c9[mstu.theme], mstu.theme_colors.c5[mstu.theme], mstu.theme_colors.c6[mstu.theme]),
    }
    
    mstu.gui.wand_elements.nearby_detector:setIndex(2)

    self.wand_options = {"Group detector","Loops detector","Nearby model detector"}
    for k, option in pairs(self.wand_options) do
        table.insert(self.wand_elements, krzyLib.dxText.draw(option, sx-sy*0.32 - sy*0.28 + margin/2, sy*0.745-sy*0.255+sy*0.03*k-sy*0.037, sy*0.17-margin*2, sy*0.028, 1, defaultFont, mstu.theme_colors.c15[mstu.theme], "left"))
        self.wand_elements[option] = krzyLib.dxRadioButton.draw(sx-sy*0.32 - margin*1.5 - sy*0.05, sy*0.745-sy*0.255+sy*0.03*k-sy*0.037, sy*0.05, sy*0.028, 1, defaultFont, {"✓", "X"}, mstu.theme_colors.c1[mstu.theme], mstu.theme_colors.c2[mstu.theme], mstu.theme_colors.c3[mstu.theme], mstu.theme_colors.c8[mstu.theme], mstu.theme_colors.c10[mstu.theme])
    end

    self.wand_elements["Nearby model detector"]:setIndex(2)

    -------
    --COVER
    -------

    local posY = sy*0.01
    local globalPosX = sy*0.02
    local width = sy*0.05
    local posX = {-sy*0.16, -sy*0.43, -sy*0.1, -sy*0.064, sy*0.023, sy*0.1}

    self.cover_elements = {
        krzyLib.dxRectangle.draw(sx-sy*0.55+globalPosX, sy*0.75, sy*0.55-globalPosX, sy*0.235, {0,0,0,255*0.8}),
        krzyLib.dxText.draw("Cover", sx-sy*0.54 + margin + globalPosX, sy*0.745, sy*0.32, sy*0.05, 1, defaultFont, mstu.theme_colors.c16[mstu.theme], "left"),
        krzyLib.dxButton.draw("mstu.cover_close", "X", sx-sy*0.055 + margin, sy*0.758, sy*0.022, sy*0.022, 1, defaultFont, mstu.theme_colors.c9[mstu.theme], {155,15,15}, {100,5,5}),

        setToAllEdit = krzyLib.dxEditBox.draw(posX[4] + sx-sy*0.32 + margin + globalPosX, posY + sy*0.8+0.03*sy*(-1), sy*0.08, sy*0.028, "model", 1, false, defaultFont, mstu.theme_colors.c5[mstu.theme], mstu.theme_colors.c4[mstu.theme], mstu.theme_colors.c8[mstu.theme], true),
        krzyLib.dxButton.draw("mstu.coverSetModelToAll", "Set", posX[5] + sx-sy*0.32 + margin + globalPosX, posY + sy*0.8+0.03*sy*(-1), sy*0.056, sy*0.028, 1, defaultFont, mstu.theme_colors.c9[mstu.theme], mstu.theme_colors.c5[mstu.theme], mstu.theme_colors.c6[mstu.theme]),
        krzyLib.dxButton.draw("mstu.coverOpenSettings", "Change settings", sx-sy*0.17 - margin, posY + sy*0.8+0.03*sy*2, sy*0.17, sy*0.028, 1, defaultFont, mstu.theme_colors.c9[mstu.theme], mstu.theme_colors.c5[mstu.theme], mstu.theme_colors.c6[mstu.theme]),
        krzyLib.dxButton.draw("mstu.cover_open_save", "Create new setting", sx-sy*0.17 - margin, posY + sy*0.8+0.03*sy, sy*0.17, sy*0.028, 1, defaultFont, mstu.theme_colors.c9[mstu.theme], mstu.theme_colors.c5[mstu.theme], mstu.theme_colors.c6[mstu.theme]),
        krzyLib.dxButton.draw("mstu.createCover", "Create", sx-sy*0.17 - margin, posY + sy*0.8+0.03*sy*4, sy*0.17, sy*0.028, 1, defaultFont, mstu.theme_colors.c9[mstu.theme], {15,150,15}, {5,100,5}),
        refreshRadio = krzyLib.dxRadioButton.draw(sx-sy*0.08 - margin, posY + sy*0.8, sy*0.08, sy*0.028, 1, defaultFont, {"On", "Off"}, mstu.theme_colors.c1[mstu.theme], mstu.theme_colors.c2[mstu.theme], mstu.theme_colors.c3[mstu.theme], mstu.theme_colors.c8[mstu.theme], mstu.theme_colors.c10[mstu.theme]),
        krzyLib.dxButton.draw("mstu.cover_refresh_objects", "Update", sx-sy*0.17 - margin, posY + sy*0.8+0.03*sy*3, sy*0.17, sy*0.028, 1, defaultFont, mstu.theme_colors.c9[mstu.theme], {170,170,0}, {100,100,5}),
        krzyLib.dxImage.draw(sx-sy*0.13, posY + sy*0.802, sy*0.022, sy*0.022, "data/images/gui/preview.png", {155,155,155,255})
    }
    
    for k=1, 5 do
        table.insert(self.cover_elements, krzyLib.dxText.draw(self.row_name[k], posX[1] + globalPosX + sx-sy*0.32 + margin, posY + sy*0.8+0.03*sy*(k-1), sy*0.08, sy*0.028, 1, defaultFont, mstu.theme_colors.c15[mstu.theme], "left"))
        self.cover_elements["coverEnabled"..k] = krzyLib.dxRadioButton.draw(posX[2] + globalPosX + sx-sy*0.11 + margin, posY + sy*0.8+0.03*sy*(k-1), width, sy*0.028, 1, defaultFont, {"✓", "X"}, mstu.theme_colors.c1[mstu.theme], mstu.theme_colors.c2[mstu.theme], mstu.theme_colors.c3[mstu.theme], mstu.theme_colors.c8[mstu.theme], mstu.theme_colors.c10[mstu.theme])
        table.insert(self.cover_elements, krzyLib.dxButton.draw("mstu.changeCoverModelL"..k, "<", posX[3] + globalPosX + sx-sy*0.32 + margin, posY + sy*0.8+0.03*sy*(k-1), sy*0.028, sy*0.028, 1, defaultFont, mstu.theme_colors.c9[mstu.theme], mstu.theme_colors.c5[mstu.theme], mstu.theme_colors.c6[mstu.theme]))
        self.cover_elements["coverModel"..k] = krzyLib.dxEditBox.draw(posX[4] + globalPosX + sx-sy*0.32 + margin, posY + sy*0.8+0.03*sy*(k-1), sy*0.08, sy*0.028, "", 1, false, defaultFont, mstu.theme_colors.c5[mstu.theme], mstu.theme_colors.c4[mstu.theme], mstu.theme_colors.c8[mstu.theme], true)
        table.insert(self.cover_elements, krzyLib.dxButton.draw("mstu.changeCoverModelR"..k, ">", posX[5] + globalPosX + sx-sy*0.32 + margin, posY + sy*0.8+0.03*sy*(k-1), sy*0.028, sy*0.028, 1, defaultFont, mstu.theme_colors.c9[mstu.theme], mstu.theme_colors.c5[mstu.theme], mstu.theme_colors.c6[mstu.theme]))
    end

    local posX = -sy*0.49
    local width = sy*0.05
    local posY = sy*0.005
    local posY2=0
    self.cover_elements_save = {}
    self.cover_edit_id = {}
    self.cover_edit_model = {}

    table.insert(self.cover_elements_save, krzyLib.dxRectangle.draw(sx-sy, sy*0.75, sy, sy*0.235, {0,0,0,255*0.8}))
    table.insert(self.cover_elements_save, krzyLib.dxButton.draw("mstu.cover_save_close", "X", sx-sy*0.055 + margin, sy*0.758, sy*0.022, sy*0.022, 1, defaultFont, mstu.theme_colors.c9[mstu.theme], {155,15,15}, {100,5,5}))
    table.insert(self.cover_elements_save, krzyLib.dxText.draw("Cover", sx-sy + margin, sy*0.745, sy*0.32, sy*0.05, 1, defaultFont, mstu.theme_colors.c15[mstu.theme], "left"))
    local headers = {"posX", "posY", "posZ", "rotX", "rotY", "rotZ"}
    for i=0,4 do
        posY2 = sy*0.03*i
        for k=0, 5 do
            local posX1 = sy*0.09*k
            if i==0 then
                table.insert(self.cover_elements_save, krzyLib.dxText.draw(headers[k+1], posX1+posX + sx-sy*0.32 + margin*1.5, sy*0.77+posY-sy*0.006, sy*0.32, sy*0.05, 1, defaultFont, mstu.theme_colors.c10[mstu.theme], "left"))
                if k~=5 then
                    local radio = krzyLib.dxRadioButton.draw(sx-sy + margin*1.5, posY + sy*0.8+sy*0.03*k, width, sy*0.028, 1, defaultFont, {"✓", "X"}, mstu.theme_colors.c1[mstu.theme], mstu.theme_colors.c2[mstu.theme], mstu.theme_colors.c3[mstu.theme], mstu.theme_colors.c8[mstu.theme], mstu.theme_colors.c10[mstu.theme])
                    local edit = krzyLib.dxEditBox.draw(sx-sy*0.896 + margin*1.5, posY + sy*0.8+sy*0.03*k, sy*0.07, sy*0.028, "Type ID", 1, false, defaultFont, mstu.theme_colors.c5[mstu.theme], mstu.theme_colors.c4[mstu.theme], mstu.theme_colors.c8[mstu.theme], true)
                    table.insert(self.cover_elements_save, radio)
                    table.insert(self.cover_elements_save, krzyLib.dxText.draw(self.row_name[k+1], sx-sy*0.945 + margin*1.5, posY + sy*0.8+sy*0.03*k, sy*0.08, sy*0.028, 1, defaultFont, mstu.theme_colors.c15[mstu.theme], "left"))
                    table.insert(self.cover_elements_save, edit)
                    table.insert(self.cover_edit_model, {edit, radio})
                end
            end
   
            local edit = krzyLib.dxEditBox.draw(posX1+posX + sx-sy*0.32 + margin, posY + sy*0.8+posY2, sy*0.069, sy*0.028, "0", 1, false, defaultFont, mstu.theme_colors.c5[mstu.theme], mstu.theme_colors.c4[mstu.theme], mstu.theme_colors.c8[mstu.theme], true)
            table.insert(self.cover_elements_save, edit)

            if not self.cover_edit_id[i+1] then
                self.cover_edit_id[i+1] = {}
            end
            self.cover_edit_id[i+1][k+1] = edit

            table.insert(self.cover_elements_save, krzyLib.valueChanger.draw(posX1+posX + sx-sy*0.253 + margin, posY + sy*0.8+posY2, sy*0.014, sy*0.028, "data/images/gui/arrow.png", edit, mstu.theme_colors.c9[mstu.theme], mstu.theme_colors.c4[mstu.theme], mstu.theme_colors.c2[mstu.theme], editorSettingsTable["normalElemMove"], editorSettingsTable["fastElemMove"], editorSettingsTable["slowElemMove"], i+1, mstu.valueChangerUpdatePos))

        end
    end

    self.cover_object = {
        model = krzyLib.dxEditBox.draw(sx-sy*0.12 + margin, posY + sy*0.8, sy*0.08, sy*0.028, "", 1, false, defaultFont, mstu.theme_colors.c5[mstu.theme], mstu.theme_colors.c4[mstu.theme], mstu.theme_colors.c8[mstu.theme], true),
        scale = krzyLib.dxEditBox.draw(sx-sy*0.12 + margin, posY + sy*0.83, sy*0.07, sy*0.028, "1", 1, false, defaultFont, mstu.theme_colors.c5[mstu.theme], mstu.theme_colors.c4[mstu.theme], mstu.theme_colors.c8[mstu.theme], true),
        doublesided = krzyLib.dxRadioButton.draw(sx-width-sy*0.04 + margin, posY + sy*0.86, width, sy*0.028, 1, defaultFont, {"✓", "X"}, mstu.theme_colors.c1[mstu.theme], mstu.theme_colors.c2[mstu.theme], mstu.theme_colors.c3[mstu.theme], mstu.theme_colors.c8[mstu.theme], mstu.theme_colors.c10[mstu.theme]),
        collisions = krzyLib.dxRadioButton.draw(sx-width-sy*0.04 + margin, posY + sy*0.89, width, sy*0.028, 1, defaultFont, {"✓", "X"}, mstu.theme_colors.c1[mstu.theme], mstu.theme_colors.c2[mstu.theme], mstu.theme_colors.c3[mstu.theme], mstu.theme_colors.c8[mstu.theme], mstu.theme_colors.c10[mstu.theme]),
        dayNight = krzyLib.dxRadioButton.draw(sx-sy*0.2 + margin, sy*0.758, sy*0.13, sy*0.022, 1, defaultFont, {"Default", "Day", "Night"}, mstu.theme_colors.c1[mstu.theme], mstu.theme_colors.c2[mstu.theme], mstu.theme_colors.c3[mstu.theme], mstu.theme_colors.c8[mstu.theme], mstu.theme_colors.c10[mstu.theme]),
        preview = krzyLib.dxRadioButton.draw(sx-sy*0.27 + margin, sy*0.758, width, sy*0.022, 1, defaultFont, {"✓", "X"}, mstu.theme_colors.c1[mstu.theme], mstu.theme_colors.c2[mstu.theme], mstu.theme_colors.c3[mstu.theme], mstu.theme_colors.c8[mstu.theme], mstu.theme_colors.c10[mstu.theme])
    }

    table.insert(self.cover_elements_save, self.cover_object.dayNight)

    table.insert(self.cover_elements_save, krzyLib.valueChanger.draw(sx-sy*0.054 + margin, posY + sy*0.83, sy*0.014, sy*0.028, "data/images/gui/arrow.png", self.cover_object.scale, mstu.theme_colors.c9[mstu.theme], mstu.theme_colors.c4[mstu.theme], mstu.theme_colors.c2[mstu.theme], editorSettingsTable["normalElemMove"]/3, editorSettingsTable["fastElemMove"]/3, editorSettingsTable["slowElemMove"]/3, true, mstu.coverUpdateScale))

    table.insert(self.cover_elements_save, krzyLib.dxText.draw("Covered model", sx-sy*0.22 + margin, posY + sy*0.8, sy*0.12, sy*0.028, 1, defaultFont, mstu.theme_colors.c15[mstu.theme], "left"))
    table.insert(self.cover_elements_save, self.cover_object.model)

    table.insert(self.cover_elements_save, krzyLib.dxText.draw("Scale", sx-sy*0.22 + margin, posY + sy*0.83, sy*0.12, sy*0.028, 1, defaultFont, mstu.theme_colors.c15[mstu.theme], "left"))
    table.insert(self.cover_elements_save, self.cover_object.scale)

    table.insert(self.cover_elements_save, krzyLib.dxText.draw("Doublesided", sx-sy*0.22 + margin, posY + sy*0.86, sy*0.12, sy*0.028, 1, defaultFont, mstu.theme_colors.c15[mstu.theme], "left"))
    table.insert(self.cover_elements_save, self.cover_object.doublesided)
    
    table.insert(self.cover_elements_save, krzyLib.dxText.draw("Collisions", sx-sy*0.22 + margin, posY + sy*0.89, sy*0.12, sy*0.028, 1, defaultFont, mstu.theme_colors.c15[mstu.theme], "left"))
    table.insert(self.cover_elements_save, self.cover_object.collisions)
 
    table.insert(self.cover_elements_save, krzyLib.dxText.draw("model", posX + sx-sy*0.4 + margin*1.5, sy*0.77+posY-sy*0.006, sy*0.32, sy*0.05, 1, defaultFont, mstu.theme_colors.c10[mstu.theme], "left"))
    table.insert(self.cover_elements_save, krzyLib.dxButton.draw("mstu.cover_save", "Save", sx-sy*0.12 + margin, posY + sy*0.92, sy*0.08, sy*0.028, 1, defaultFont,  mstu.theme_colors.c9[mstu.theme], {15,150,15}, {5,100,5}))
    --table.insert(self.cover_elements_save, krzyLib.dxButton.draw("mstu.cover_save_close", "Back", sx-sy*0.12+margin, posY + sy*0.92, sy*0.08, sy*0.028, 1, defaultFont, mstu.theme_colors.c9[mstu.theme], mstu.theme_colors.c5[mstu.theme], mstu.theme_colors.c6[mstu.theme]))
    table.insert(self.cover_elements_save, krzyLib.dxImage.draw(sx-sy*0.295 + margin, sy*0.76, sy*0.016, sy*0.016, "data/images/gui/preview.png", {155,155,155,255}))
    table.insert(self.cover_elements_save, self.cover_object.preview)
    
    do
        local posY2=0
        for i=0,4 do
            posY2 = sy*0.03*i
            table.insert(self.cover_elements_save, krzyLib.dxButton.draw("mstu.cover_c"..(i+1), "C", sx-sy*0.27 + margin, posY2 + sy*0.8+posY, sy*0.028, sy*0.028, 1, defaultFont, mstu.theme_colors.c9[mstu.theme], mstu.theme_colors.c5[mstu.theme], mstu.theme_colors.c6[mstu.theme]))
        end
    end

    ----------
    --settings
    ----------

    local gap = sy*0.045
    local column = sy*0.3
    local posX = sy*0.43
    local posX2 = sy*0.2
    local posY = -sy*0.185

    self.settings_elements = {
        krzyLib.dxRectangle.draw(sx/2-sy*0.48, sy*0.26, sy*0.96, sy*0.485, {0,0,0,255*0.8}),
        krzyLib.dxRectangle.draw(sx/2-sy*0.48, sy*0.23, sy*0.96, sy*0.03, mstu.theme_colors.c2[mstu.theme], false, false),
        krzyLib.dxRectangle.draw(sx/2-posX+column*2-margin, sy/2+posY-margin, sy*0.285, sy*0.374, {255,255,255,255*0.1}),
        krzyLib.dxRectangle.draw(sx/2-posX-margin, sy/2+posY-margin, sy*0.581, sy*0.374, {255,255,255,255*0.1}),
        krzyLib.dxText.draw("Settings", sx/2-sy*0.4, sy*0.23, sy*0.8, sy*0.03, 1, defaultFont, mstu.theme_colors.c16[mstu.theme]),
        krzyLib.dxButton.draw("mstu.settings_close", "X", sx/2+sy*0.453, sy*0.234, sy*0.022, sy*0.022, 1, defaultFont, mstu.theme_colors.c9[mstu.theme], {155,15,15}, {100,5,5}),
        settings_key1 = krzyLib.dxButton.draw("mstu.settings_key1", "", sx/2-posX+column*2+posX2-sy*0.07, sy/2+posY, sy*0.05, sy*0.028, 1, defaultFont, mstu.theme_colors.c9[mstu.theme], mstu.theme_colors.c5[mstu.theme], mstu.theme_colors.c6[mstu.theme]),
        krzyLib.dxText.draw("+", sx/2-posX+column*2+posX2-sy*0.013, sy/2+posY, sy*0.05, sy*0.028, 1, defaultFont, mstu.theme_colors.c13[mstu.theme], "left", "center"),
        
        krzyLib.dxText.draw("SETTINGS", sx/2-posX, sy/2+posY+gap*(-1), sy*0.8, sy*0.028, 1, defaultFont, mstu.theme_colors.c13[mstu.theme], "left", "center"),
        krzyLib.dxText.draw("CONTROLS", sx/2-posX+column*2, sy/2+posY+gap*(-1), sy*0.8, sy*0.028, 1, defaultFont, mstu.theme_colors.c13[mstu.theme], "left", "center"),
        krzyLib.dxButton.draw("mstu.settings_saveAndClose", "Save and close", sx/2-sy*0.1-sy*0.085, sy*0.7, sy*0.11, sy*0.028, 1, defaultFont, mstu.theme_colors.c9[mstu.theme], mstu.theme_colors.c5[mstu.theme], mstu.theme_colors.c6[mstu.theme]),
        krzyLib.dxButton.draw("mstu.setSettingsToDefaultAndUpdate", "Default settings", sx/2+sy*0.03-sy*0.085, sy*0.7, sy*0.11, sy*0.028, 1, defaultFont, mstu.theme_colors.c9[mstu.theme], mstu.theme_colors.c5[mstu.theme], mstu.theme_colors.c6[mstu.theme]),
        krzyLib.dxButton.draw("mstu.settings_close", "Cancel", sx/2+sy*0.16-sy*0.085, sy*0.7, sy*0.11, sy*0.028, 1, defaultFont, mstu.theme_colors.c9[mstu.theme], mstu.theme_colors.c5[mstu.theme], mstu.theme_colors.c6[mstu.theme]),
        sound = krzyLib.dxImageButton.draw("mstu.settings_switchSound", "data/images/sound_on.png", sx/2+sy*0.49-sy*0.085, sy*0.7, sy*0.04-margin/2, sy*0.04-margin/2, {255,255,255,255}),

        --1.1
        krzyLib.dxText.draw("Raytrace for 2D selection", sx/2-posX+column*0, sy/2+posY+gap*6, sy*0.8, sy*0.028, 1, defaultFont, mstu.theme_colors.c10[mstu.theme], "left", "center"),
        krzyLib.dxText.draw("Theme", sx/2-posX+column*1, sy/2+posY+gap*6, sy*0.8, sy*0.028, 1, defaultFont, mstu.theme_colors.c10[mstu.theme], "left", "center"),
        krzyLib.dxText.draw("Rotation normal speed (0 - default)", sx/2-posX+column*1, sy/2+posY+gap*7, sy*0.8, sy*0.028, 1, defaultFont, mstu.theme_colors.c10[mstu.theme], "left", "center"),
        rotation_edit = krzyLib.dxEditBox.draw(sx/2-posX+column+posX2, sy/2+posY+gap*7, sy*0.05, sy*0.028, "", 1, false, defaultFont, mstu.theme_colors.c2[mstu.theme], mstu.theme_colors.c4[mstu.theme], mstu.theme_colors.c8[mstu.theme], true),
        krzyLib.dxText.draw("Toggle 2D raytrace", sx/2-posX+column*2, sy/2+posY+gap*6, sy*0.8, sy*0.028, 1, defaultFont, mstu.theme_colors.c10[mstu.theme], "left", "center"),
        krzyLib.dxText.draw("Lock axis", sx/2-posX+column*0, sy/2+posY+gap*7, sy*0.8, sy*0.028, 1, defaultFont, mstu.theme_colors.c10[mstu.theme], "left", "center"),
        krzyLib.dxText.draw("Toggle lock axis", sx/2-posX+column*2, sy/2+posY+gap*7, sy*0.8, sy*0.028, 1, defaultFont, mstu.theme_colors.c10[mstu.theme], "left", "center"),
        lock_key = krzyLib.dxButton.draw("mstu.settings_key8", "", sx/2-posX+column*2+posX2, sy/2+posY+gap*6, sy*0.05, sy*0.028, 1, defaultFont, mstu.theme_colors.c9[mstu.theme], mstu.theme_colors.c5[mstu.theme], mstu.theme_colors.c6[mstu.theme]),
        raytrace_key = krzyLib.dxButton.draw("mstu.settings_key9", "", sx/2-posX+column*2+posX2, sy/2+posY+gap*7, sy*0.05, sy*0.028, 1, defaultFont, mstu.theme_colors.c9[mstu.theme], mstu.theme_colors.c5[mstu.theme], mstu.theme_colors.c6[mstu.theme]),
        lock_axis = krzyLib.dxRadioButton.draw(sx/2-posX+column*0+posX2, sy/2+posY+gap*7, sy*0.05, sy*0.028, 1, defaultFont, {"✓", "X"}, mstu.theme_colors.c1[mstu.theme], mstu.theme_colors.c2[mstu.theme], mstu.theme_colors.c3[mstu.theme], mstu.theme_colors.c8[mstu.theme], mstu.theme_colors.c10[mstu.theme]),
        raytrace = krzyLib.dxRadioButton.draw(sx/2-posX+column*0+posX2, sy/2+posY+gap*6, sy*0.05, sy*0.028, 1, defaultFont, {"✓", "X"}, mstu.theme_colors.c1[mstu.theme], mstu.theme_colors.c2[mstu.theme], mstu.theme_colors.c3[mstu.theme], mstu.theme_colors.c8[mstu.theme], mstu.theme_colors.c10[mstu.theme]),
        theme = krzyLib.dxRadioButton.draw(sx/2-posX+column*1+posX2-sy*0.15, sy/2+posY+gap*6, sy*0.2, sy*0.028, 1, defaultFont, {"Orange","Green","White","Blue"}, mstu.theme_colors.c1[mstu.theme], mstu.theme_colors.c2[mstu.theme], mstu.theme_colors.c3[mstu.theme], mstu.theme_colors.c8[mstu.theme], mstu.theme_colors.c10[mstu.theme])

    }

    for k, data in pairs(mstu.settings_array) do

        local column_num = math.floor((k-1) / 6)

        table.insert(self.settings_elements, krzyLib.dxText.draw(data[2], sx/2-posX+column*column_num, sy/2+posY+gap*((k-1)%6), sy*0.8, sy*0.028, 1, defaultFont, mstu.theme_colors.c10[mstu.theme], "left", "center"))
        
        if data[1] == "radio" then
            self.settings_elements["radio"..data[3]] = krzyLib.dxRadioButton.draw(sx/2-posX+column*column_num+posX2, sy/2+posY+gap*((k-1)%6), sy*0.05, sy*0.028, 1, defaultFont, {"✓", "X"}, mstu.theme_colors.c1[mstu.theme], mstu.theme_colors.c2[mstu.theme], mstu.theme_colors.c3[mstu.theme], mstu.theme_colors.c8[mstu.theme], mstu.theme_colors.c10[mstu.theme])
        elseif data[1] == "color" then
            self.settings_elements["color"..data[3]] = krzyLib.dxButton.draw("mstu.settings_color"..data[3], "", sx/2-posX+column*column_num+posX2, sy/2+posY+gap*((k-1)%6), sy*0.05, sy*0.028, 1, defaultFont, mstu.theme_colors.c9[mstu.theme], mstu.theme_colors.c5[mstu.theme], mstu.theme_colors.c6[mstu.theme])
        elseif data[1] == "edit" then
            self.settings_elements["edit"..data[3]] = krzyLib.dxEditBox.draw(sx/2-posX+column*column_num+posX2, sy/2+posY+gap*((k-1)%6), sy*0.05, sy*0.028, "", 1, false, defaultFont, mstu.theme_colors.c2[mstu.theme], mstu.theme_colors.c4[mstu.theme], mstu.theme_colors.c8[mstu.theme], true)
        elseif data[1] == "key" then
            self.settings_elements["key"..(data[3])] = krzyLib.dxButton.draw("mstu.settings_key"..(data[3]), "", sx/2-posX+column*column_num+posX2, sy/2+posY+gap*((k-1)%6), sy*0.05, sy*0.028, 1, defaultFont, mstu.theme_colors.c9[mstu.theme], mstu.theme_colors.c5[mstu.theme], mstu.theme_colors.c6[mstu.theme])
        end

    end

    ---------
    --library
    ---------

    local margin = sy*0.015
   
    self.library_elements = {
        krzyLib.dxRectangle.draw(sx-sy*0.65, sy*0.23, sy*0.32, sy*0.03, mstu.theme_colors.c2[mstu.theme], false, false),
        krzyLib.dxText.draw("Library", sx-sy*0.65, sy*0.23, sy*0.32, sy*0.03, 1, defaultFont, mstu.theme_colors.c16[mstu.theme]),
        krzyLib.dxRectangle.draw(sx-sy*0.65, sy*0.26, sy*0.32, sy*0.448, {0,0,0,255*0.8}),
        browser = krzyLib.dxBrowser.draw(sx-sy*0.65 + margin, sy*0.32, sy*0.32 - margin*2, 210, {"Name", "Elements"}, {10, 220}, 1, defaultFont, mstu.theme_colors.c2[mstu.theme], mstu.theme_colors.c4[mstu.theme], mstu.theme_colors.c3[mstu.theme], mstu.theme_colors.c11[mstu.theme], mstu.theme_colors.c12[mstu.theme], mstu.theme_colors.c14[mstu.theme]),
        krzyLib.dxImageButton.draw("mstu.library_search", "data/images/gui/search.png", sx-sy*0.39 + margin, sy*0.28, sy*0.03, sy*0.03, {155,155,155,255}),
        edit = krzyLib.dxEditBox.draw(sx-sy*0.65 + margin, sy*0.28, sy*0.25, sy*0.028, "", 1, false, defaultFont, mstu.theme_colors.c2[mstu.theme], mstu.theme_colors.c4[mstu.theme], mstu.theme_colors.c8[mstu.theme], true),
        filter = krzyLib.dxRadioButton.draw(sx-sy*0.65 + margin, sy*0.53, sy*0.12, sy*0.028, 1, defaultFont, {"Global", "Local"}, mstu.theme_colors.c1[mstu.theme], mstu.theme_colors.c2[mstu.theme], mstu.theme_colors.c3[mstu.theme], mstu.theme_colors.c8[mstu.theme], mstu.theme_colors.c10[mstu.theme]),
        krzyLib.dxImageButton.draw("mstu.library_remove", "data/images/gui/delete.png", sx-sy*0.39 + margin, sy*0.53, sy*0.028, sy*0.028, {200,55,55,255}),
        krzyLib.dxImageButton.draw("mstu.library_preview", "data/images/gui/preview.png", sx-sy*0.43 + margin, sy*0.53, sy*0.028, sy*0.028, {155,155,155,255}),
        krzyLib.dxImageButton.draw("mstu.library_load", "data/images/gui/open.png", sx-sy*0.47 + margin, sy*0.53, sy*0.028, sy*0.028, {55,200,55,255}),
        krzyLib.dxImageButton.draw("mstu.library_save", "data/images/gui/save.png", sx-sy*0.51 + margin, sy*0.53, sy*0.028, sy*0.028, {88,88,200,255}),
        krzyLib.dxButton.draw("mstu.showLibrary_import", "Import from map", sx-sy*0.59, sy*0.6-sy*0.0185, sy*0.2, sy*0.028, 1, defaultFont, mstu.theme_colors.c9[mstu.theme], mstu.theme_colors.c5[mstu.theme], mstu.theme_colors.c6[mstu.theme]),
        krzyLib.dxButton.draw("mstu.library_remove_from_map", "Remove from map",  sx-sy*0.59, sy*0.64-sy*0.0185, sy*0.2, sy*0.028, 1, defaultFont, mstu.theme_colors.c9[mstu.theme], mstu.theme_colors.c5[mstu.theme], mstu.theme_colors.c6[mstu.theme]),
        krzyLib.dxButton.draw("mstu.library_clear", "Clear local library",  sx-sy*0.59, sy*0.68-sy*0.0185, sy*0.2, sy*0.028, 1, defaultFont, mstu.theme_colors.c9[mstu.theme], mstu.theme_colors.c5[mstu.theme], mstu.theme_colors.c6[mstu.theme]),
        krzyLib.dxButton.draw("mstu.library_close", "X", sx-sy*0.36, sy*0.234, sy*0.022, sy*0.022, 1, defaultFont, mstu.theme_colors.c9[mstu.theme], {155,15,15}, {100,5,5})
    }

    -----------
    --duplicate
    -----------

    local posY = sy*0.35
    local posX = sy*0.03
    self.duplicate_elements = {
        krzyLib.dxRectangle.draw(sx-sy*0.32+posX, sy*0.75, sy*0.32+posX, sy*0.235, {0,0,0,255*0.8}),
        krzyLib.dxButton.draw("mstu.duplicate_close", "X", sx-sy*0.055 + margin, sy*0.758, sy*0.022, sy*0.022, 1, defaultFont, mstu.theme_colors.c9[mstu.theme], {155,15,15}, {100,5,5}),
        krzyLib.dxText.draw("Duplicate", sx-sy*0.32 + margin+posX, sy*0.745, sy*0.32, sy*0.05, 1, defaultFont, mstu.theme_colors.c16[mstu.theme], "left"),
        krzyLib.dxRectangle.draw(sx-sy*0.32 + margin+posX, sy*0.455+posY, sy*0.32-posX - margin*2, sy*0.05, {255,255,255,255*0.1}),
        krzyLib.dxLine.draw(sx-sy*0.32 + margin+posX, sy*0.455 +sy*0.025 -1+posY, sx + margin - margin*2+posX -posX, sy*0.455 +sy*0.025 -1+posY, {100,100,100,255}, 2),
        krzyLib.dxButton.draw("mstu.duplicate_element1", "Get", sx-sy*0.32 + margin+posX, sy*0.455+posY, sy*0.08, sy*0.025, 1, defaultFont, mstu.theme_colors.c9[mstu.theme], mstu.theme_colors.c5[mstu.theme], mstu.theme_colors.c6[mstu.theme]),
        krzyLib.dxButton.draw("mstu.duplicate_element2", "Get", sx-sy*0.32 + margin+posX, sy*0.455+sy*0.025+posY, sy*0.08, sy*0.025, 1, defaultFont, mstu.theme_colors.c9[mstu.theme], mstu.theme_colors.c5[mstu.theme], mstu.theme_colors.c6[mstu.theme]),
        duplicate1 = krzyLib.dxText.draw("1. Empty", sx-sy*0.32 + margin*2 + sy*0.08+posX, sy*0.455+posY, sy*0.32 - margin*2, sy*0.025, 1, defaultFont, mstu.theme_colors.c15[mstu.theme], "left"),
        duplicate2 = krzyLib.dxText.draw("2. Empty", sx-sy*0.32 + margin*2 + sy*0.08+posX, sy*0.455+posY, sy*0.32 - margin*2, sy*0.075, 1, defaultFont, mstu.theme_colors.c15[mstu.theme], "left"),
        krzyLib.dxText.draw("Count", sx-sy*0.32 + margin+posX, sy*0.55+posY, sy*0.08, sy*0.028, 1, defaultFont, mstu.theme_colors.c13[mstu.theme], "center"),
        copies = krzyLib.dxEditBox.draw(sx-margin - sy*0.21+posX, sy*0.55+posY, sy*0.08, sy*0.028, "", 1, false, defaultFont, mstu.theme_colors.c2[mstu.theme], mstu.theme_colors.c4[mstu.theme], mstu.theme_colors.c8[mstu.theme], true),
        duplicate_type = krzyLib.dxRadioButton.draw(sx-sy*0.32+margin+posX, sy*0.515+posY, sy*0.16, sy*0.028, 1, defaultFont, {"Classic", "Between"}, mstu.theme_colors.c1[mstu.theme], mstu.theme_colors.c2[mstu.theme], mstu.theme_colors.c3[mstu.theme], mstu.theme_colors.c8[mstu.theme], mstu.theme_colors.c10[mstu.theme]),
        duplicate = krzyLib.dxButton.draw("mstu.duplicate", "Duplicate", sx-sy*0.32 + margin+posX, sy*0.585+posY, sy*0.16, sy*0.028, 1, defaultFont, mstu.theme_colors.c9[mstu.theme], {15,150,15}, {5,100,5}),
        eye = krzyLib.dxImageButton.draw("mstu.displayDuplicatePreview", "data/images/gui/preview.png", sx-sy*0.145+margin+posX, sy*0.55+posY, sy*0.028, sy*0.028, {70,70,155,255}),
        krzyLib.dxText.draw("Linear", sx-sy*0.145+margin+posX, sy*0.515+posY, sy*0.16, sy*0.028, 1, defaultFont, mstu.theme_colors.c15[mstu.theme], "left"),
        linear = krzyLib.dxRadioButton.draw(sx-sy*0.045-margin, sy*0.515+posY, sy*0.045, sy*0.028, 1, defaultFont, {"✓", "X"}, mstu.theme_colors.c1[mstu.theme], mstu.theme_colors.c2[mstu.theme], mstu.theme_colors.c3[mstu.theme], mstu.theme_colors.c8[mstu.theme], mstu.theme_colors.c10[mstu.theme]),
    }

    self.duplicate_elements.linear:setIndex(2)

    --------
    --mirror
    --------

    self.mirror_sub_elements = {
        krzyLib.dxRectangle.draw(sx-sy*0.444, sy*0.75, sy*0.223, sy*0.235, {0,0,0,255*0.8}),
        krzyLib.dxText.draw("Force collisions enabled", sx-sy*0.22 + margin-sy*0.221, sy*0.455+posY, sy*0.22 - margin*2, sy*0.025, 1, defaultFont, mstu.theme_colors.c13[mstu.theme], "left"),
        collisions = krzyLib.dxRadioButton.draw(sx - margin-sy*0.045-sy*0.221, sy*0.455+posY, sy*0.045, sy*0.028, 1, defaultFont, {"✓", "X"}, mstu.theme_colors.c1[mstu.theme], mstu.theme_colors.c2[mstu.theme], mstu.theme_colors.c3[mstu.theme], mstu.theme_colors.c8[mstu.theme], mstu.theme_colors.c10[mstu.theme]),
        krzyLib.dxText.draw("Model filter", sx-sy*0.22 + margin-sy*0.221, sy*0.455+posY+sy*0.033, sy*0.22 - margin*2, sy*0.025, 1, defaultFont, mstu.theme_colors.c13[mstu.theme], "left"),
        filter = krzyLib.dxRadioButton.draw(sx - margin-sy*0.123-sy*0.221+sy*0.06-sy*0.045, sy*0.455+posY+sy*0.033, sy*0.045, sy*0.028, 1, defaultFont, {"✓", "X"}, mstu.theme_colors.c1[mstu.theme], mstu.theme_colors.c2[mstu.theme], mstu.theme_colors.c3[mstu.theme], mstu.theme_colors.c8[mstu.theme], mstu.theme_colors.c10[mstu.theme]),
        krzyLib.dxButton.draw("mstu.showEditList", "Edit list", sx - margin-sy*0.06-sy*0.221, sy*0.455+posY+sy*0.033, sy*0.06, sy*0.028, 1, defaultFont, mstu.theme_colors.c9[mstu.theme], mstu.theme_colors.c5[mstu.theme], mstu.theme_colors.c6[mstu.theme]),
        krzyLib.dxButton.draw("mstu.addMirrorEffect", "Apply", sx - margin-sy*0.06-sy*0.221, sy*0.455+posY+sy*0.066, sy*0.06, sy*0.028, 1, defaultFont, mstu.theme_colors.c9[mstu.theme], {15,150,15}, {5,100,5}),
        krzyLib.dxButton.draw("mstu.removeMirrorEffect", "Remove", sx - margin-sy*0.06-sy*0.221, sy*0.455+posY+sy*0.099, sy*0.06, sy*0.028, 1, defaultFont, mstu.theme_colors.c9[mstu.theme], {150,15,15}, {100,5,5}),
        krzyLib.dxText.draw("Object shader", sx-sy*0.22 + margin-sy*0.221, sy*0.455+posY+sy*0.066, sy*0.22 - margin*2, sy*0.025, 1, defaultFont, mstu.theme_colors.c13[mstu.theme], "left"),
    }

    self.mirror_sub_elements.collisions:setIndex(2)

    self.mirror_elements = {
        krzyLib.dxRectangle.draw(sx-sy*0.223, sy*0.75, sy*0.223, sy*0.235, {0,0,0,255*0.8}),
        krzyLib.dxButton.draw("mstu.mirror_close", "X", sx-sy*0.055 + margin, sy*0.758, sy*0.022, sy*0.022, 1, defaultFont, mstu.theme_colors.c9[mstu.theme], {155,15,15}, {100,5,5}),
        title = krzyLib.dxText.draw("Mirror", sx-sy*0.22 + margin, sy*0.745, sy*0.22, sy*0.05, 1, defaultFont, mstu.theme_colors.c16[mstu.theme], "left"),
        krzyLib.dxText.draw("Axis", sx-sy*0.22 + margin, sy*0.455+posY, sy*0.22 - margin*2, sy*0.025, 1, defaultFont, mstu.theme_colors.c13[mstu.theme], "left"),
        mirror_axis = krzyLib.dxRadioButton.draw(sx - margin-sy*0.1, sy*0.455+posY, sy*0.1, sy*0.028, 1, defaultFont, {"X", "Y", "Z"}, mstu.theme_colors.c1[mstu.theme], mstu.theme_colors.c2[mstu.theme], mstu.theme_colors.c3[mstu.theme], mstu.theme_colors.c8[mstu.theme], mstu.theme_colors.c10[mstu.theme]),
        krzyLib.dxText.draw("Position", sx-sy*0.22 + margin, sy*0.455+posY+sy*0.033, sy*0.22 - margin*2, sy*0.025, 1, defaultFont, mstu.theme_colors.c13[mstu.theme], "left"),
        position = krzyLib.dxEditBox.draw(sx - margin-sy*0.1, sy*0.455+posY+sy*0.033, sy*0.1-sy*0.014, sy*0.028, "", 1, false, defaultFont, mstu.theme_colors.c2[mstu.theme], mstu.theme_colors.c4[mstu.theme], mstu.theme_colors.c8[mstu.theme], true),
        krzyLib.dxButton.draw("mstu.mirror_update", "Update", sx - margin-sy*0.05, sy*0.455+posY+sy*0.099, sy*0.05, sy*0.028, 1, defaultFont, mstu.theme_colors.c9[mstu.theme], {170,170,0}, {100,100,5}),
        krzyLib.dxText.draw("Auto preview", sx-sy*0.22 + margin, sy*0.455+posY+sy*0.099, sy*0.22 - margin*2, sy*0.025, 1, defaultFont, mstu.theme_colors.c13[mstu.theme], "left"),
        krzyLib.dxButton.draw("mstu.mirrorOpenApplyWindow", "Apply", sx - margin-sy*0.1, sy*0.455+posY+sy*0.132, sy*0.1, sy*0.028, 1, defaultFont, mstu.theme_colors.c9[mstu.theme], {15,150,15}, {5,100,5}),
        auto_update = krzyLib.dxRadioButton.draw(sx - margin-sy*0.1, sy*0.455+posY+sy*0.099, sy*0.045, sy*0.028, 1, defaultFont, {"✓", "X"}, mstu.theme_colors.c1[mstu.theme], mstu.theme_colors.c2[mstu.theme], mstu.theme_colors.c3[mstu.theme], mstu.theme_colors.c8[mstu.theme], mstu.theme_colors.c10[mstu.theme]),
        eye = krzyLib.dxImageButton.draw("mstu.display_mirror_surface", "data/images/gui/preview.png", sx - margin-sy*0.03, sy*0.455+posY+sy*0.066, sy*0.026, sy*0.026, {70,70,155,255}),
        measure = krzyLib.dxImageButton.draw("mstu.measure_dist", "data/images/gui/measure.png", sx - margin-sy*0.065, sy*0.455+posY+sy*0.066, sy*0.026, sy*0.026, {155,155,155,255}),
        krzyLib.dxImageButton.draw("mstu.mirrorResetSurfacePosition", "data/images/gui/reset.png", sx - margin-sy*0.1, sy*0.455+posY+sy*0.066, sy*0.026, sy*0.026, {155,15,15,255}),
        expand = krzyLib.dxButton.draw("mstu.mirror_expand", "+", sx-sy*0.085 + margin, sy*0.758, sy*0.022, sy*0.022, 1, defaultFont, mstu.theme_colors.c9[mstu.theme], {15,125,15}, {5,50,5})
    }

    table.insert(self.mirror_elements, krzyLib.valueChanger.draw(sx - margin-sy*0.014, sy*0.455+posY+sy*0.033, sy*0.014, sy*0.028, "data/images/gui/arrow.png", self.mirror_elements.position, mstu.theme_colors.c9[mstu.theme], mstu.theme_colors.c4[mstu.theme], mstu.theme_colors.c2[mstu.theme], editorSettingsTable["normalElemMove"], editorSettingsTable["fastElemMove"], editorSettingsTable["slowElemMove"], self.mirror_elements.position, mstu.gui.onEditChange))

    ------
    --help
    ------

    local offset = 0.13*sy
    local offset0 = -0.01*sy
    self.help_elements = {
        krzyLib.dxRectangle.draw(sx/2-sy*0.4, sy/2-sy*0.2, sy*0.8, sy*0.48, {0,0,0,255*0.8}),
        krzyLib.dxRectangle.draw(sx/2-sy*0.4, sy/2-sy*0.2, sy*0.8, sy*0.03, mstu.theme_colors.c2[mstu.theme], false, false),
        krzyLib.dxText.draw("Help", sx/2-sy*0.4, sy/2-sy*0.2, sy*0.8, sy*0.03, 1, defaultFont, mstu.theme_colors.c16[mstu.theme]),
        krzyLib.dxButton.draw("mstu.help", "X", sx/2+sy*0.373, sy/2-sy*0.196, sy*0.022, sy*0.022, 1, defaultFont, mstu.theme_colors.c9[mstu.theme], {155,15,15}, {100,5,5}),
        krzyLib.dxText.draw("Also visit us:", sx/2-sy*0.14, sy*0.61, sy*0.8, sy*0.1, 1, defaultFont, mstu.theme_colors.c10[mstu.theme], "left"),
        krzyLib.dxRectangle.draw(offset0+sx/2-sy*0.055+sy*0.035-sy*0.023, sy*0.668, sy*0.095, sy*0.08, {255,255,255,255*0.1}),
        krzyLib.dxImage.draw(offset0+sx/2-sy*0.05+sy*0.037-sy*0.02, sy*0.675, sy*0.03, sy*0.03, "data/images/tc.png"),
        krzyLib.dxText.draw("FORUM", offset0+sx/2-sy*0.01+sy*0.033-sy*0.02, sy*0.675, sy*0.8, sy*0.03, 1, defaultFont, mstu.theme_colors.c10[mstu.theme], "left"),
        krzyLib.dxButton.draw("mstu.get_link1", "Get link", offset0+sx/2-sy*0.03, sy*0.715, sy*0.07, sy*0.022, 1, defaultFont, mstu.theme_colors.c9[mstu.theme], mstu.theme_colors.c5[mstu.theme], mstu.theme_colors.c6[mstu.theme]),
        krzyLib.dxRectangle.draw(offset0+sx/2-sy*0.055+sy*0.035-sy*0.023+offset, sy*0.668, sy*0.095, sy*0.08, {255,255,255,255*0.1}),
        krzyLib.dxImage.draw(offset0+sx/2-sy*0.05+sy*0.033-sy*0.02+offset, sy*0.675, sy*0.03, sy*0.03, "data/images/yt.png"),
        krzyLib.dxText.draw("YOUTUBE", offset0+sx/2-sy*0.01+sy*0.027-sy*0.02+offset, sy*0.675, sy*0.8, sy*0.03, 1, defaultFont, mstu.theme_colors.c10[mstu.theme], "left"),
        krzyLib.dxButton.draw("mstu.get_link2", "Get link", offset0+sx/2-sy*0.03+offset, sy*0.715, sy*0.07, sy*0.022, 1, defaultFont, mstu.theme_colors.c9[mstu.theme], mstu.theme_colors.c5[mstu.theme], mstu.theme_colors.c6[mstu.theme]),
        krzyLib.dxRectangle.draw(offset0+sx/2-sy*0.055+sy*0.035-sy*0.023+offset*2, sy*0.668, sy*0.095, sy*0.08, {255,255,255,255*0.1}),
        krzyLib.dxImage.draw(offset0+sx/2-sy*0.05+sy*0.033-sy*0.02+offset*2, sy*0.675, sy*0.03, sy*0.03, "data/images/discord.png"),
        krzyLib.dxText.draw("DISCORD", offset0+sx/2-sy*0.01+sy*0.027-sy*0.02+offset*2, sy*0.675, sy*0.8, sy*0.03, 1, defaultFont, mstu.theme_colors.c10[mstu.theme], "left"),
        krzyLib.dxButton.draw("mstu.get_link3", "Get link", offset0+sx/2-sy*0.03+offset*2, sy*0.715, sy*0.07, sy*0.022, 1, defaultFont, mstu.theme_colors.c9[mstu.theme], mstu.theme_colors.c5[mstu.theme], mstu.theme_colors.c6[mstu.theme]),
        krzyLib.dxText.draw(self.description, sx/2-sy*0.37, sy/2-sy*0.05, sy*0.8, sy*0.48, 1, defaultFont, mstu.theme_colors.c8[mstu.theme], "left", "top"),
        krzyLib.dxImage.draw(sx/2-sy*0.37, sy/2-sy*0.2, sy*0.2, sy*0.2, "data/images/logo.png", {255,255,255,255}),
        krzyLib.dxButton.draw("mstu.open_text_tut", "Useful tips", offset0+sx/2-sy*0.35, sy*0.67, sy*0.15, sy*0.02, 1, defaultFont, mstu.theme_colors.c9[mstu.theme], mstu.theme_colors.c5[mstu.theme], mstu.theme_colors.c6[mstu.theme]),
        krzyLib.dxButton.draw("mstu.get_full_tutorial", "Get link to full tutorial", offset0+sx/2-sy*0.35, sy*0.695, sy*0.15, sy*0.02, 1, defaultFont, mstu.theme_colors.c9[mstu.theme], mstu.theme_colors.c5[mstu.theme], mstu.theme_colors.c6[mstu.theme]),
        krzyLib.dxButton.draw("mstu.get_donatte", "Get link to donate", offset0+sx/2-sy*0.35, sy*0.72, sy*0.15, sy*0.02, 1, defaultFont, mstu.theme_colors.c9[mstu.theme], mstu.theme_colors.c5[mstu.theme], mstu.theme_colors.c6[mstu.theme])
    }

    self.sub_help_elements = {
        krzyLib.dxRectangle.draw(sx/2-sy*0.4, sy/2-sy*0.2, sy*0.8, sy*0.48, {0,0,0,255*0.8}),
        krzyLib.dxRectangle.draw(sx/2-sy*0.4, sy/2-sy*0.2, sy*0.8, sy*0.03, mstu.theme_colors.c2[mstu.theme], false, false),
        krzyLib.dxText.draw("Help", sx/2-sy*0.4, sy/2-sy*0.2, sy*0.8, sy*0.03, 1, defaultFont, mstu.theme_colors.c16[mstu.theme]),
        krzyLib.dxButton.draw("mstu.sub_help", "X", sx/2+sy*0.373, sy/2-sy*0.196, sy*0.022, sy*0.022, 1, defaultFont, mstu.theme_colors.c9[mstu.theme], {155,15,15}, {100,5,5}),
        krzyLib.dxText.draw(self.description2, sx/2-sy*0.37, sy/2-sy*0.12, sy*0.8, sy*0.48, 1, defaultFont, mstu.theme_colors.c15[mstu.theme], "left", "top")
    }

    self.gui_groups = {
        ["main"] = self.main_elements, 
        ["library"] = self.library_elements, 
        ["settings"] = self.settings_elements, 
        ["cover"] = self.cover_elements, 
        ["cover_save"] = self.cover_elements_save, 
        ["help"] = self.help_elements,
        ["filter"] = self.filter_elements,
        ["wand"] = self.wand_elements,
        ["sub_help"] = self.sub_help_elements,
        ["duplicate"] = self.duplicate_elements,
        ["mirror"] = self.mirror_elements,
        ["sub_mirror"] = self.mirror_sub_elements
    }

    for k, gui_group in pairs(self.gui_groups) do 
        for k, element in pairs(gui_group) do 
            krzyLib.dxSetEnabled(element, false)
        end
    end

    for index, gui_detector in pairs(self.detectors) do
        if gui_detector and self.gui_groups[index] then
            self.detectors[self.gui_groups[index]] = gui_detector
        end
    end

end

function mstu.gui:onRender()

    local hover = krzyLib:getHoverButton()
    if hover and hover.info then
        dxDrawText(hover.info, sx-sy*0.32, sy*0.2, sx-sy*0.32+sy*0.32, sy*0.23, tocolor(255,255,255,255), 1, "clear", "center", "center", false, false, false ) 
    end     

end


function mstu.filter()

    if mstu.gui.enableDxWindow(mstu.gui.filter_elements) then
        mstu.gui:closeSubWindows("filter")
    else
        mstu.closeFilter()
    end

end

function mstu.closeFilter()
    
    mstu.selection.model_restriction = {}
    local models = mstu.gui.filter_elements.models.text
    if models ~= "" then
        for model in string.gmatch(models, '([^,]+)') do
            local model = tonumber(model)
            if model then
                mstu.selection.model_restriction[model] = true
            end
        end
    end

    if tableLength(mstu.selection.model_restriction) == 0 then
        mstu.selection.model_restriction = nil
    else
        mstu.selection.model_restriction.type = mstu.gui.filter_elements.filter_type:getSelected()
    end

    mstu.selection.type_restriction = {}

    local count = 0
    for type in pairs(mstu.selection.allowed_types) do
        mstu.selection.type_restriction[type] = mstu.gui.filter_elements[type]:getSelectedIndex() == 1 and true or nil
        count = count + 1
    end

    local len = tableLength(mstu.selection.type_restriction)
    if len == 0 or len == count then
        mstu.selection.type_restriction = nil
    end

    mstu.gui.enableDxWindow(mstu.gui.filter_elements, false)

end

function mstu.wand_filter()

    if mstu.gui.enableDxWindow(mstu.gui.wand_elements) then
        mstu.gui:closeSubWindows("wand")
    else
        mstu.closeWandFilter()
    end

end

function mstu.closeWandFilter()
    
    mstu.selection.group_detector =  mstu.gui.wand_elements[mstu.gui.wand_options[1]]:getSelectedIndex() == 1 and true or false
    mstu.selection.loops_detector =  mstu.gui.wand_elements[mstu.gui.wand_options[2]]:getSelectedIndex() == 1 and true or false    
    mstu.selection.nearby_detector =  mstu.gui.wand_elements[mstu.gui.wand_options[3]]:getSelectedIndex() == 1 and true or false

    local index = mstu.gui.wand_elements.nearby_detector:getSelectedIndex()
    mstu.selection.nearby_range = (index==2 and true) or (index==3 and (tonumber(mstu.gui.wand_elements.range.text) or true)) or false

    mstu.gui.enableDxWindow(mstu.gui.wand_elements, false)

end

function mstu.selection_wand()
    mstu.selection:setMode(1)
end

function mstu.selection_window()
    mstu.selection:setMode(2)
end

function mstu.selection_single()
    mstu.selection:setMode(3)
end

function mstu.selection_box()
    mstu.selection:setMode(4)
end

function mstu.destroy()
    if mstu.selection:selectionExists() or mstu.selection.enabled then
        mstu.selection:destroyGroup()
        exports.editor_gui:outputMessage("Group destroyed", 50, 225, 50, 3500)
    end
end

function mstu.clone()
    local result = mstu.selection:clone()
    if result then
        exports.editor_gui:outputMessage("Group cloned", 50, 225, 50, 3500)
    end
end

function mstu.pivot_get(element)

    if element and isElement(element) then

        if mstu.selection:groupExists() and mstu.attachment and mstu.attachment.pivot then

            if not mstu.pivotCheckLargeGroup() then

                local pos = element:getPosition() - (mstu.gui.main_elements.pivot_type:getSelectedIndex() == 1 and mstu.attachment.pivot or Vector3())
                mstu.gui.main_elements.edit_x.text = tostring(round(pos.x, 3))
                mstu.gui.main_elements.edit_y.text = tostring(round(pos.y, 3))
                mstu.gui.main_elements.edit_z.text = tostring(round(pos.z, 3))
                mstu.gui.onEditChange(mstu.gui.main_elements.edit_z)

            end

        else

            exports.editor_gui:outputMessage("Create a group first", 225, 225, 50, 3500)

        end

        mstu.selection.get_position = nil

    else

        if not mstu.selection:groupExists() then
            return exports.editor_gui:outputMessage("Create a group first", 225, 225, 50, 3500)
        else
            exports.editor_gui:outputMessage("Select an element (press RMB to cancel)", 50, 225, 50, 3500)
        end

        mstu.selection.get_position = 0

    end

end

function mstu.pivot_reset(pivot)

    local pivot = tostring(pivot)
    if pivot ~= 'x' and pivot ~= 'y' and pivot ~= 'z' then
        pivot = nil
    end

    local absolute = mstu.selection:groupExists() and mstu.gui.main_elements.pivot_type:getSelectedIndex() == 2

    if not pivot or pivot == 'x' then
        mstu.gui.main_elements.edit_x:setText(absolute and round(mstu.attachment.pivot.x, 4) or "0")
    end

    if not pivot or pivot == 'y' then
        mstu.gui.main_elements.edit_y:setText(absolute and round(mstu.attachment.pivot.y, 4) or "0")
    end

    if not pivot or pivot == 'z' then
        mstu.gui.main_elements.edit_z:setText(absolute and round(mstu.attachment.pivot.z, 4) or "0")
    end

    mstu.gui.onEditChange(mstu.gui.main_elements.edit_z)

end

function mstu.pivot_X()
    mstu.pivot_reset('x')
end

function mstu.pivot_Y()
    mstu.pivot_reset('y')
end

function mstu.pivot_Z()
    mstu.pivot_reset('z')
end

function mstu:pivotType(DX)

    if DX.ID == self.gui.main_elements.pivot_type.ID then

        if self.selection:groupExists() then

            local x = tonumber(mstu.gui.main_elements.edit_x.text)
            local y = tonumber(mstu.gui.main_elements.edit_y.text)
            local z = tonumber(mstu.gui.main_elements.edit_z.text)
            
            if x and y and z then

                if self.gui.main_elements.pivot_type:getSelectedIndex() == 1 then
                    mstu.gui.main_elements.edit_x.text = round(x - mstu.attachment.pivot.x, 4)
                    mstu.gui.main_elements.edit_y.text = round(y - mstu.attachment.pivot.y, 4)
                    mstu.gui.main_elements.edit_z.text = round(z - mstu.attachment.pivot.z, 4)
                else
                    mstu.gui.main_elements.edit_x.text = round(x + mstu.attachment.pivot.x, 4)
                    mstu.gui.main_elements.edit_y.text = round(y + mstu.attachment.pivot.y, 4)
                    mstu.gui.main_elements.edit_z.text = round(z + mstu.attachment.pivot.z, 4)
                end

            end

        end

        self.gui.onEditChange(mstu.gui.main_elements.edit_z)
    end

end

function mstu.gui.onEditChange(editbox)

    if mstu.gui.pivot_editboxes[editbox.ID] then

        if not mstu.pivotCheckLargeGroup() then

            local x = tonumber(mstu.gui.main_elements.edit_x.text)
            local y = tonumber(mstu.gui.main_elements.edit_y.text)
            local z = tonumber(mstu.gui.main_elements.edit_z.text)
            mstu.selection.pivot_offset = Vector3(x,y,z)

            if mstu.selection:groupExists() then

                if mstu.gui.main_elements.pivot_type:getSelectedIndex() == 1 then
                    attach.pivot_object:setPosition(mstu.attachment.pivot+mstu.selection.pivot_offset)
                else
                    mstu.selection.pivot_offset = mstu.selection.pivot_offset-mstu.attachment.pivot
                    attach.pivot_object:setPosition(Vector3(x,y,z))
                end

            end

        end

    end

    if mstu.save_enabled then
        mstu.coverEditChange(editbox)
    end

    if mstu.show_mirror_preview then
        mstu.mirrorEditChange(editbox)
    end
    
    if krzyLib.dxGetEnabled(mstu.gui.duplicate_elements[1]) then
        mstu.duplicateEditChange(editbox)
    end

end

function mstu.pivotCheckLargeGroup()

    if mstu.selection.data.hidden_group then

        if not mstu.pivot_message_tick or getTickCount() - mstu.pivot_message_tick > 3500 then
            exports.editor_gui:outputMessage("You can't edit pivot in large groups", 225, 50, 50, 3500)
            mstu.pivot_message_tick = getTickCount()            
        end

        return true
    end
    
    return false
end

function mstu.askForRestart()

    if not isCursorShowing() then
        exports.editor_main:showCursor(true)
    end

    guiSetVisible(mstu.gui.restart_request.window[1], true)
end

function mstu.closeRequest()
    guiSetVisible(mstu.gui.restart_request.window[1], false)
end

function mstu.restartEditor()
    exports.editor_gui:outputMessage("Wait few seconds and do not close MSTU tool", 50, 225, 50, 5000)
    triggerServerEvent("addModificationToEditor", localPlayer)
    mstu.closeRequest()
end

function mstu.gui.createGUIDetector(index,x,y,width,height,enabled)

    local gui_detector = guiCreateWindow(x,y,width,height, "", false)
    guiWindowSetMovable(gui_detector, false)
    guiWindowSetSizable(gui_detector, false)
    guiSetAlpha(gui_detector, 0)
    guiMoveToBack(gui_detector)

    if not enabled then
        guiSetVisible(gui_detector, false)
    end

    if mstu.gui.gui_groups[index] then
        mstu.gui.detectors[mstu.gui.gui_groups[index]] = gui_detector
        mstu.gui.detectors[index] = gui_detector
    end

    return gui_detector
end

function isCursorOnGuiElements()

    local x,y = getCursorPosition()
    if not (x and y) then
        return
    end

    x,y = x*sx,y*sy

    for k, element in pairs(mstu.gui.active_detectors) do

        if guiGetVisible(element) then
                
            local px,py = guiGetPosition(element, false)
            local sizeX, sizeY = guiGetSize(element, false)
            if px < x and py < y and px + sizeX > x and py + sizeY > y then
                return true
            end

        end

    end

    return false
end

function mstu.gui.enableDxWindow(element_array, state)

    if state == nil then
        state = not krzyLib.dxGetEnabled(element_array[1])
    end

    if not element_array[1] or state == krzyLib.dxGetEnabled(element_array[1]) then
        return false
    end

    for k, element in pairs(element_array) do 
        krzyLib.dxSetEnabled(element, state)
    end

    local detector = mstu.gui.detectors[element_array]
    if detector then
        guiSetVisible(detector, state)
        mstu.gui.active_detectors[detector] = state and detector or nil
    end

    return state
end

function mstu.gui:closeSubWindows(skipWindow)

    for name, gui_group in pairs(self.gui_groups) do 

        if name ~= skipWindow and name ~= "main" then
            
            if krzyLib.dxGetEnabled(gui_group[1]) then

                if name == "cover" then
                    mstu.onCoverClose()
                elseif name == "help" then
                    mstu.help()
                elseif name == "mirror" then
                    mstu:onMirrorClose()
                elseif name == "duplicate" then
                    mstu:destroyDuplicatePreviewElements()
                elseif name == "library" then
                    mstu.closeLibrarySubWindows()
                elseif name == "settings" then
                    mstu.settings_close()
                end

            end

            mstu.gui.enableDxWindow(gui_group, false)

        end

    end

end

function mstu.makeClickSound()
    if mstu.SETTING[20] == "on" then
        playSound("data/sounds/click.mp3")
    end
end