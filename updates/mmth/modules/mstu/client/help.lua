--Visit: thecrewgaming.com
--copyright by Krzysztof


-----------------------------------

function mstu.gui:startHelp()

    mstu.tut_id = "QBTPbJoLwf0"
    self.browser_size = {{sx/2-sy*0.14, sy/2-sy*0.25/1.778, sy*0.5, sy*0.5/1.778}, {0,0,sx,sy}}
    self.description = [[#ffffff
    [00:00 - 00:50] #AAAAAA Tool show off #ffffff
    [01:00 - 01:12] #AAAAAA Basic controls #ffffff
    [01:05 - 03:33] #AAAAAA Selection options #ffffff
    [03:34 - 05:00] #AAAAAA Filter #ffffff
    [05:01 - 05:20] #AAAAAA Large group selection #ffffff
    [05:30 - 06:04] #AAAAAA Pivot #ffffff
    [06:05 - 07:40] #AAAAAA Duplicate #ffffff
    [07:41 - 10:24] #AAAAAA Element library #ffffff
    [10:25 - 16:00] #AAAAAA Cover elements #ffffff
    [16:01 - 18:24] #AAAAAA Element properties #ffffff
    [18:25 - 20:15] #AAAAAA Settings #999999

    (press twice on the video
    to watch on full screen)]]

    self.description2 = [[
    •   You can’t delete groups in library created by someone else (only manually in xml)
    •   You should save map before creating large groups
    •   You should be aware of slow drawing distance when you use cover or duplicate tools
    •   Filter works for all selection tools except wand
    •   In case you select various elements, cover tool detects dominating model to be covered
    •   In case you select various element types and use properties, tool detects dominating element type
    •   When you start selecting you can switch between 4 selection modes and group won’t get destroyed
    •   If you want to select only few elements it’s faster to hold G, select elements and release G 
        so group will be created immediately
    •   cover default settings and overall tool settings are stored in following location - 
        MTA/server/mods/deathmatch/databases/global/mstu_database.db 
        so if you don’t want to lose them after reinstalling MTA, make a backup
    •   Library and cover compositions are stored in tool’s folder in xml files. You can edit them manually and for example 
        add someone’s library. I encourage you to make such libraries and share them with others by sending library.xml or cover.xml 
        files. In case you don’t know how to join 2 libraries let me know, but I think people without scripting knowledge
        are capable of doing it.
    •   What you can undo / redo:
        - select / unselect element
        - delete / destroy / create / clone group
        - change position / rotation
        - set property
        - duplicate
        - create group from library
        - create cover group (not setting)]]
        
    addEventHandler("onClientClick", root, mstu.browserOnClick)
    addEventHandler("onClientCursorMove" , root , mstu.onCursorMove)
    addEventHandler("onClientBrowserCreated", resourceRoot, mstu.onBrowserCreate)
    addEventHandler("onClientDoubleClick", root, mstu.onMyMouseDoubleClick)

end

function mstu.open_text_tut()
    mstu.help()
    mstu.gui.enableDxWindow(mstu.gui.sub_help_elements)
end

function mstu.sub_help()
    mstu.help()
    mstu.gui.enableDxWindow(mstu.gui.sub_help_elements, false)
end

function mstu.help()

    if mstu.gui.enableDxWindow(mstu.gui.help_elements) then

        mstu.gui:closeSubWindows("help")
        
        setTimer(function()
            mstu.browser = createBrowser(mstu.gui.browser_size[1][3], mstu.gui.browser_size[1][4], false, false)
            mstu.browserState = 1
            mstu.blockEditor(true)
        end, 50, 1)

    else

        if isElement(mstu.browser) then
            mstu.browser:destroy()
        end
        mstu.showHelp = nil
        mstu.blockEditor(false)

    end

end

function mstu.onBrowserCreate()

    if source == mstu.browser then
        loadBrowserURL(source, "http://www.youtube.com/embed/"..mstu.tut_id.."?rel=0&iv_load_policy=3&fs=0&disablekb=1")
        mstu.showHelp = getTickCount()
    end

end

function mstu:onHelpRender()

    if self.showHelp and getTickCount() - self.showHelp > 100 then
        dxDrawImage(mstu.gui.browser_size[self.browserState][1], mstu.gui.browser_size[self.browserState][2], mstu.gui.browser_size[self.browserState][3], mstu.gui.browser_size[self.browserState][4], self.browser, 0, 0, 0, tocolor(255,255,255,255), true)
    end

end

function mstu.browserOnClick(button, state)

    if not (mstu.showHelp and mstu.browser) then 
        return 
    end

    if state == "down" then
        injectBrowserMouseDown(mstu.browser, button)
    else
        injectBrowserMouseUp(mstu.browser, button)
    end
    
end

function mstu.onCursorMove(relativeX , relativeY , absoluteX , absoluteY) 

    if not (mstu.showHelp and mstu.browser) then 
        return 
    end

    local offsetX, offsetY = mstu.browserState == 1 and mstu.gui.browser_size[1][1] or 0, mstu.browserState == 1 and mstu.gui.browser_size[1][2] or 0
    injectBrowserMouseMove(mstu.browser , absoluteX - offsetX, absoluteY - offsetY) 
    
end 

function mstu.onMyMouseDoubleClick(button, absoluteX, absoluteY, worldX, worldY,  worldZ, clickedWorld)

	if mstu.showHelp and button == "left" and (mstu.browserState == 2 or (absoluteX > mstu.gui.browser_size[1][1] and absoluteX < mstu.gui.browser_size[1][1]+mstu.gui.browser_size[1][3] and absoluteY > mstu.gui.browser_size[1][2] and absoluteY < mstu.gui.browser_size[1][2]+mstu.gui.browser_size[1][4])) then 
        mstu.changeBrowserSizeState()
    end
    
end

function mstu.changeBrowserSizeState()
    mstu.browserState = mstu.browserState == 1 and 2 or 1
    resizeBrowser(mstu.browser, mstu.gui.browser_size[mstu.browserState][3], mstu.gui.browser_size[mstu.browserState][4])
end


--[[
sec = 0
function asd()
sec=sec+5

loadBrowserURL(mstu.browser, "http://www.youtube.com/embed/DAJYk1jOhzk?start="..sec.."&autoplay=1&rel=0&iv_load_policy=3&fs=0&disablekb=1")
end bindKey( "n", "down", asd)

MTA/server/mods/deathmatch/databases/global/mstu_database.db"

        [01:05 - 01:21] #AAAAAA 1 by 1 #ffffff
        [01:22 - 01:33] #AAAAAA 2D selection #ffffff
        [01:34 - 02:02] #AAAAAA 3D selection #ffffff
        [02:03 - 03:33] #AAAAAA Wand & options #ffffff
]]

function mstu.get_link1()
    setClipboard("thecrewgaming.com")
    exports.editor_gui:outputMessage("Copied link succesfully", 50, 225, 50, 3500)
end

function mstu.get_link2()
    setClipboard("https://www.youtube.com/user/2kristof2")
    exports.editor_gui:outputMessage("Copied link succesfully", 50, 225, 50, 3500)
end

function mstu.get_link3()
    setClipboard("https://discordapp.com/invite/C4TRxr8")
    exports.editor_gui:outputMessage("Copied link succesfully", 50, 225, 50, 3500)
end

function mstu.get_full_tutorial()
    setClipboard("https://kr1s96.github.io/mstu/tutorial")
    exports.editor_gui:outputMessage("Copied link succesfully", 50, 225, 50, 3500)
end

function mstu.get_donatte()
    setClipboard("https://www.buymeacoffee.com/CrazyStuff")
    exports.editor_gui:outputMessage("Copied link succesfully", 50, 225, 50, 3500)
end