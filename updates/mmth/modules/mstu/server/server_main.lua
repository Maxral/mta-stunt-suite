--Visit: thecrewgaming.com
--copyright by Krzysztof


-----------------------------------

mstu = {}
mstu.__index = mstu

local working_dimension = getResourceState(getResourceFromName("editor_main")) == "running" and exports.editor_main:getWorkingDimension() or 200

function mstu.getSettings()

	if not mstu.control_names then

		mstu.control_names = {}

		local control_names = {
			["move_right"] = "element_move_right",
			["move_left"] = "element_move_left",
			["move_forward"] = "element_move_forward",
			["move_backward"] = "element_move_backward",
			["move_upwards"] = "element_move_upwards",
			["move_downwards"] = "element_move_downwards"
		}

		local file = readFile(":editor_main/client/controls.lua")
		if not file then
			outputDebugString("[MSTU] Failed to load editor control settings!", 1)
		end

		for key, control_name in pairs(control_names) do
			local result = pregMatch(file, control_name..".*friendlyName.*=.*\"(.*)\"", 0, 1)
			if result and result[1] then
				mstu.control_names[key] = result[1]
			end
		end
	
	end

	local settings = mstu.database:get("MSTU_settings", source:getSerial()) or {}
	if settings then
		triggerClientEvent(source, "onClientMSTUsettingsGet", source, settings, mstu.control_names)
	end

	mstu.assignID = settings and (settings[8] or settings["8"]) or 1
end

addEvent("getMSTUsettings", true)
addEventHandler("getMSTUsettings", root, mstu.getSettings)

function mstu.setSettings(settings)
	mstu.database:set("MSTU_settings", source:getSerial(), settings)
	mstu.assignID = settings[8] or 1
end

addEvent("setMSTUsettings", true)
addEventHandler("setMSTUsettings", root, mstu.setSettings)

function mstu.updateSelectionPosition(element_array, count, clone, skipID)

	local group_id = getRealTime().timestamp
	local clone_array = {}
	local orig_array = {}

	for k, data in pairs(element_array) do

		if data[1] and isElement(data[1]) then

			exports.edf:edfSetElementPosition(data[1], data[2], data[3], data[4])
			exports.edf:edfSetElementRotation(data[1], data[5], data[6], data[7])

			local element_type = tostring(data[8])
			if not skipID then
				local newID = element_type..":MSTU_"..group_id..":"..k..":"..count
				if not (data[1].type == "object" and string.find(data[1]:getID(), "Mirror")) then
					exports.edf:edfSetElementProperty(data[1], "id", newID)
					setElementID(data[1], newID)
				end
			end

			if clone and element_type ~= "checkpoint" then
				local newElement = exports.edf:edfCloneElement(data[1], true)
				if newElement.type == "object" and string.find(data[1].id, "Mirror") then
					local newID = element_type..":MSTU_"..group_id..tostring(string.sub(data[1].id, string.find(data[1].id, "Mirror.")))..":"..k..":"..count
					exports.edf:edfSetElementProperty(data[1], "id", newID)
					setElementID(newElement, newID)
				end
				table.insert(clone_array, newElement)
			end

			orig_array[data[1]] = data[1]:getType()

		end

	end

	if clone then
		triggerClientEvent(source, "onClientCloneSelect", source, clone_array, group_id)
		mstu.addUndoRedoAction("clone", orig_array)
	end

	source:setData("controlsBlocked", false)

end

addEvent("onSelectionPositionUpdate", true)
addEventHandler("onSelectionPositionUpdate", root, mstu.updateSelectionPosition)

function mstu.setNewID(element, id, enableCol)

	exports.edf:edfSetElementProperty(element, "id", id)
	setElementID(element, id)

	if type(enableCol) == "boolean" then
		exports.edf:edfSetElementProperty(element, "collisions", enableCol)
		exports.edf:edfSetElementProperty(element, "doublesided", not enableCol)
		element:setDoubleSided(not enableCol)
	end

end

addEvent("setElementEditorID", true)
addEventHandler("setElementEditorID", root, mstu.setNewID)

function mstu.destroyElements(element_array)

	for element in pairs(element_array) do
		if element and isElement(element) then
			triggerEvent("onElementDestroy_undoredo",element)
		end
	end

end

addEvent("onElementDelete",true)
addEventHandler("onElementDelete", root, mstu.destroyElements)

-- (server) o client tem outro mstu.duplicate em client/duplicate.lua: ambientes separados, sem conflito real
---@diagnostic disable-next-line: duplicate-set-field
function mstu.duplicate(element_array, action_name, axis, mirrorCol)

	local group_id = getRealTime().timestamp
	local count = tostring(#element_array)
	local clone_array = {}
	local mirrored_array = {}

	for k, data in pairs(element_array) do

		if data[1] and isElement(data[1]) then

			local newElement = exports.edf:edfCloneElement(data[1], true)
			exports.edf:edfSetElementPosition(newElement, data[2], data[3], data[4])
			exports.edf:edfSetElementRotation(newElement, data[5], data[6], data[7])

			local element_type = tostring(data[8])
			local newID
			if (action_name == "mirror" or (data[1].id and string.find(tostring(data[1].id), "Mirror"))) and element_type == "object" then

				if action_name == "mirror" then
					if not data[9] then
						newID = element_type..":MSTU_"..group_id.."_Mirror"..axis..":"..k..":"..count
						exports.edf:edfSetElementProperty(newElement, "doublesided", true)
						exports.edf:edfSetElementProperty(newElement, "collisions", mirrorCol or false)
						newElement:setDoubleSided(true)
					else
						newID = element_type..":MSTU_"..group_id..":"..k..":"..count
					end
				else
					newID = element_type..":MSTU_"..group_id..tostring(string.sub(data[1].id, string.find(data[1].id, "Mirror.")))..":"..k..":"..count
					table.insert(mirrored_array, newElement)
				end

			else
				newID = element_type..":MSTU_"..group_id..":"..k..":"..count
			end

			exports.edf:edfSetElementProperty(newElement, "id", newID)
			setElementID(newElement, newID)
			clone_array[newElement] = newElement:getType()

			local children = newElement:getChildren()
			if children and children[2] and children[2]:getType() == "vehicle" then
				triggerClientEvent("doSetVehicleStatic", children[2])
				children[2]:setPosition(edfGetPosition(newElement))
			elseif element_type == "vehicle" then
				triggerClientEvent("doSetVehicleStatic", newElement)
			end

		end

	end

	if #mirrored_array > 1 then
		triggerClientEvent("updateMirroredObjects", root, mirrored_array)
	end

	mstu.addUndoRedoAction(action_name, clone_array)

	return group_id
end

addEvent("onSelectionDuplicate",true)
addEventHandler("onSelectionDuplicate", root, mstu.duplicate)

function mstu.createMirror(element_array, axis, mapName, mirrorCol, updateScript, fixStreamingIn, drawDist, applyDistToAll)

	local id = mstu.duplicate(element_array, "mirror", axis, mirrorCol)
	triggerClientEvent("onMirrorCreate", resourceRoot, id, axis)

	local xml = xmlLoadFile(':'..mapName.."/meta.xml")
	if not xml then
		return print("Failed to open meta")
	end

	if not fileExists(':'..mapName.."/mstu/shaders/mirror.fx")  then

		fileCopy("data/shaders/mirror_orig.fx", ':'..mapName.."/mstu/shaders/mirror.fx")
		local xmlExport = xmlCreateChild(xml, "file")
		xmlNodeSetAttribute(xmlExport, "src", "mstu/shaders/mirror.fx")
		xmlSaveFile(xml)

	end

	if not fileExists(':'..mapName.."/mstu/shaders/mta-helper.fx")  then

		fileCopy("data/shaders/mta-helper.fx", ':'..mapName.."/mstu/shaders/mta-helper.fx")
		local xmlExport = xmlCreateChild(xml, "file")
		xmlNodeSetAttribute(xmlExport, "src", "mstu/shaders/mta-helper.fx")
		xmlSaveFile(xml)

	end

	if updateScript then

		local file = fileCreate(':'..mapName.."/mstu/mirror.lua")
		local script = [[
local mirror = {}

function mirror.onStart()

	mirror.mirrored = {}
	mirror.mirror_shaders = {
		X = dxCreateShader("mstu/shaders/mirror.fx"),
		Y = dxCreateShader("mstu/shaders/mirror.fx"),
		Z = dxCreateShader("mstu/shaders/mirror.fx")
	}

	for axis, shader in pairs(mirror.mirror_shaders) do
		dxSetShaderValue(shader, "mirror"..axis, true)
	end

	for k, object in pairs(getElementsByType("object")) do
		if isElement(object) then
			local id = getElementID(object)
			if id and string.find(id, "Mirror") then
				for axis, shader in pairs(mirror.mirror_shaders) do
					if string.find(id, "Mirror"..axis) then
						engineApplyShaderToWorldTexture(shader, "*", object)
						mirror.mirrored[object] = true
					end
				end
			end
		end
	end

@setLODdistance

end

addEventHandler("onClientResourceStart", resourceRoot, mirror.onStart)
		]]

		if fixStreamingIn then

			if drawDist then

				if not applyDistToAll then

					script = script:gsub("@setLODdistance", 
[[
	mirror.lowDist = {}
	mirror.scale = {}
	mirror.state = {}
	
	for k, object in pairs(getElementsByType("object")) do
		local model = getElementModel(object)
		if model and mirror.mirrored[object] then
			engineSetModelLODDistance(model, @distance) 
			mirror.lowDist[object] = @distance
			mirror.scale[object] = getObjectScale(object)
			mirror.state[object] = 0
		end
	end
]])

				else

					script = script:gsub("@setLODdistance", 
[[
	mirror.lowDist = {}
	mirror.scale = {}
	mirror.state = {}
	
	for k, object in pairs(getElementsByType("object")) do
		local model = getElementModel(object)
		engineSetModelLODDistance(model, @distance) 
		if model and mirror.mirrored[object] then
			mirror.lowDist[object] = @distance
			mirror.scale[object] = getObjectScale(object)
			mirror.state[object] = 0
		end
	end
]])

				end

			else

				script = script:gsub("@setLODdistance", 
[[
	mirror.lowDist = {}
	mirror.scale = {}
	mirror.state = {}

	for k, object in pairs(getElementsByType("object")) do
		local model = getElementModel(object)
		if model and mirror.mirrored[object] then
			mirror.lowDist[object] = engineGetModelLODDistance(model)
			mirror.scale[object] = getObjectScale(object)
			mirror.state[object] = 0
		end
	end
]])

			end

			script = script..[[

function mirror.onRender()

	local px,py,pz = getElementPosition(localPlayer)
	for k, object in pairs(getElementsByType("object",true)) do
		if object and tonumber(mirror.lowDist[object]) then
			local px2,py2,pz2 = getElementPosition(object)
			if getDistanceBetweenPoints3D(px,py,pz, px2,py2,pz2) < mirror.lowDist[object]-10 and mirror.state[object] then
				if mirror.state[object] ~= 1 then
					setObjectScale(object, mirror.scale[object])
					mirror.state[object] = 1
				end
			elseif mirror.state[object] ~= 2 then
				setObjectScale(object, 0)
				mirror.state[object] = 2
			end
		end
	end

end

addEventHandler("onClientRender", root, mirror.onRender)
		]]

		else

			if drawDist then
			
				if not applyDistToAll then

					script = script:gsub("@setLODdistance", 
[[				
	for k, object in pairs(getElementsByType("object")) do
		local model = getElementModel(object)
		if model and mirror.mirrored[object] then
			engineSetModelLODDistance(model, @distance)
		end
	end
]])
				else

					script = script:gsub("@setLODdistance", 
[[				
	for k, object in pairs(getElementsByType("object")) do
		local model = getElementModel(object)
		if model then
			engineSetModelLODDistance(model, @distance)
		end
	end
]])

				end

			else

				script = script:gsub("@setLODdistance", "")

			end

		end

		script = script:gsub("@distance", tonumber(drawDist) or 300)

		fileWrite(file, script)
		fileClose(file)

		local xmlExport = xmlCreateChild(xml, "script")
		xmlNodeSetAttribute(xmlExport, "src", "mstu/mirror.lua")
		xmlNodeSetAttribute(xmlExport, "type", "client")
		xmlSaveFile(xml)

	end

	xmlUnloadFile(xml)
	
end

addEvent("onSelectionMirrorCreate",true)
addEventHandler("onSelectionMirrorCreate", root, mstu.createMirror)

function onStart(res)

	mstu.allowed_types = {["object"] = "editor_main", ["vehicle"] = "editor_main", ["marker"] = "editor_main", ["ped"] = "editor_main", ["checkpoint"] = "race", ["racepickup"] = "race",  ["spawnpoint"] = "race"}
	mstu.database = xiDatabase()

	mstu.editor_res_names = {"edf", "editor", "editor_gui", "editor_main", "freecam", "move_cursor", "move_freecam", "move_keyboard", "msgbox", "tooltip"}
	mstu.undo_array = {}

	mstu.definitions = ""
	local resNames = {}
	for type, res_name in pairs(mstu.allowed_types) do
		if not resNames[res_name] then
			mstu.definitions = mstu.definitions..res_name..","
			resNames[res_name] = true
		end
	end
	mstu.definitions = string.sub(mstu.definitions, 1, string.len(mstu.definitions)-1)

	local editor = getResourceFromName("editor_main")
	if not (editor and getResourceState(editor) == "running") then

		outputChatBox("Stopping resource - start map editor first")
		stopResource(res)

		return print("Map editor isn't running - few MSTU features might not work")
	end

	local res_name = "resource."..(getResourceName(getThisResource()) or "mstu")

	if not isObjectInACLGroup(res_name, aclGetGroup("Admin")) then

		local admin = getRandomAdmin()
		if not admin then
			return
		end
	
		do
			triggerEvent( "aAdmin", admin, "acladd", "object", "Admin", res_name)
		end

		if isObjectInACLGroup(res_name, aclGetGroup("Admin")) then -- resource.mmth
			print("Admin rights added to resource")
		else
			return print("Failed to add admin rights")
		end

	end

end

addEventHandler("onResourceStart", resourceRoot, onStart)

function mstu.onRequestCheck()

	local valid = mstu.checkEditorResources()
	if valid then
		mstu.requestRestart()
	end

end

addEvent("onRequestCheck", true)
addEventHandler("onRequestCheck", root, mstu.onRequestCheck)

function mstu.requestRestart(skip_ask)

	local meta = readFile(":editor_main/meta.xml")
	if meta then

		if not (string.find(meta, "createElementAttributesForSaving") and fileExists(":editor_main/client/mstu_addon.lua") and fileExists(":editor_main/server/mstu_addon.lua") and string.find(meta, "client/mstu_addon") and string.find(meta, "server/mstu_addon")) then

			if skip_ask == true then
				return true
			else
				triggerClientEvent(source, "onClientRestartRequest", resourceRoot)
			end

		end

	else
		error("Files are missing in editor main, check these files: server/createdestroy.lua, meta.xml")
	end

	print("MSTU loaded")

	return false
end

function mstu.checkEditorResources(skip_ask)

	if mstu.editor_res_names then

		for k, res_name in pairs(mstu.editor_res_names) do

			local editor_res = getResourceFromName(res_name)
			if not editor_res then

				outputDebugString("[MSTU] Editor file is missing: "..editor_res, 1, 255, 0,0)

			elseif isResourceArchived(editor_res) then

				if not skip_ask then
					triggerClientEvent(source, "onClientRestartRequest", resourceRoot)
				end

				return false
			end

		end

	end

	return true
end
    
function mstu.extractEditorResources()

	if not mstu.editor_res_names then
		return
	end

	local valid = mstu.checkEditorResources(true)
	if not valid then
			
		local editor_res = getResourceFromName("editor")
		if editor_res and getResourceState(editor_res) == "running" then

			stopResource(editor_res)

			setTimer(function()

				for k, res_name in pairs(mstu.editor_res_names) do

					local editor_res = getResourceFromName(res_name)
					if editor_res and isResourceArchived(editor_res) then

						local new_res_tmp = copyResource(editor_res, res_name.."_", "[editor]")
						if new_res_tmp then
							
							 --copy files which are outside meta.xml
							if res_name == "edf" then
								fileCopy(":edf/edf.edf", "edf.edf")
							elseif res_name == "editor_main" then
								fileCopy(":editor_main/editor_main.edf", "editor_main.edf")
								fileCopy(":editor_main/settings.xml", "settings.xml")
								fileCopy(":editor_main/client/mapEditorScriptingExtension_c.lua", "mapEditorScriptingExtension_c.lua")
								fileCopy(":editor_main/server/mapEditorScriptingExtension_s.lua", "mapEditorScriptingExtension_s.lua")
							end
							------

							deleteResource(editor_res)
							copyResource(new_res_tmp, res_name, "[editor]")
							deleteResource(new_res_tmp)

							if res_name == "edf" then
								fileCopy("edf.edf", ":edf/edf.edf")
								fileDelete("edf.edf")
							elseif res_name == "editor_main" then
								fileCopy("editor_main.edf", ":editor_main/editor_main.edf")
								fileCopy("settings.xml", ":editor_main/settings.xml")
								fileCopy("mapEditorScriptingExtension_c.lua", ":editor_main/client/mapEditorScriptingExtension_c.lua")
								fileCopy("mapEditorScriptingExtension_s.lua", ":editor_main/server/mapEditorScriptingExtension_s.lua")
								fileDelete("editor_main.edf")
								fileDelete("settings.xml")
								fileDelete("mapEditorScriptingExtension_c.lua")
								fileDelete("mapEditorScriptingExtension_s.lua")
							end

						end

					end

				end

				setTimer(function()

					if mstu.requestRestart(true) then
						mstu.addModification()
					else
				
						local editor_res = getResourceFromName("editor")
						if editor_res then
							startResource(editor_res, true)
						end
				
					end

				end, 1000, 1)

			end, 1000, 1)

		end

	elseif mstu.requestRestart(true) then
		mstu.addModification()
	end

end

function mstu.addModification()

	if mstu.optionAdded then
		return
	end

	local xml = xmlLoadFile(":editor_main/meta.xml")
	if not xml then
		return print("Failed to open editor meta")
	end

	local meta = readFile(":editor_main/meta.xml")
	if not (meta and string.find(meta, "createElementAttributesForSaving")) then

		local xmlExport = xmlCreateChild(xml, "export")

		xmlNodeSetAttribute(xmlExport, "function", "createElementAttributesForSaving")
		xmlNodeSetAttribute(xmlExport, "type", "server")
		xmlSaveFile(xml)
		print("Added save option to editor")

	end

	if not (meta and string.find(meta, "client/mstu_addon")) then

		local xmlExport = xmlCreateChild(xml, "script")

		xmlNodeSetAttribute(xmlExport, "src", "client/mstu_addon.lua")
		xmlNodeSetAttribute(xmlExport, "type", "client")
		xmlSaveFile(xml)
		print("Added select option to editor")

	end

	if not (meta and string.find(meta, "server/mstu_addon")) then

		local xmlExport = xmlCreateChild(xml, "script")

		xmlNodeSetAttribute(xmlExport, "src", "server/mstu_addon.lua")
		xmlNodeSetAttribute(xmlExport, "type", "server")
		xmlSaveFile(xml)
		print("Added create option to editor")

	end

	if not fileExists(":editor_main/client/mstu_addon.lua") then

		local file = fileCreate(":editor_main/client/mstu_addon.lua")
		if file then

			local script = [[
__selectElement = selectElement

function selectElement(...)
	
	if selecting_blocked then

		local args = {...}
		if args[1] and isElement(args[1]) then
			return triggerEvent("onSelectionCancel", args[1])
		end

		return
	end

	return __selectElement(...)
end

function blockSelecting(state)
	selecting_blocked = state
end

addEvent("onSelectionCancel", true)
addEvent("onClientEditorBlockSelecting", true)
addEventHandler("onClientEditorBlockSelecting", root, blockSelecting)]]

			fileWrite(file, script)
			fileClose(file)

		end

	end

	if not fileExists(":editor_main/server/mstu_addon.lua") then

		local file = fileCreate(":editor_main/server/mstu_addon.lua")
		if file then

			--[[this function makes creating editor elements easier
			@elements -- array of elements to be created 
					{[1] = elementType, [2] = resourceName (for example for basic elements it is "editor_main", for race "race"), [3] - element parameters}
			@definitions optional --string of definitions ',' is separator
			]]

			local script = [[
addEvent("createEditorElement", true)
addEventHandler("createEditorElement", root,
	function (elements, definitions)

		if definitions then

			local usedDefinitions = tostring(definitions)
			if usedDefinitions then
				local newEDF = allEDF
				-- define all EDFs as available
				for _, definition in ipairs(newEDF.addedEDF) do
					table.insert(newEDF.availEDF, definition)
				end
				
				newEDF.addedEDF = split(usedDefinitions, 44) -- The map specifies a set of EDF to load
				table.subtract(newEDF.availEDF, newEDF.addedEDF) -- Remove the added EDFs from the available
				reloadEDFDefinitions(newEDF,true) -- Un/Load the neccessary definitions
			end

		end

		local total = #elements
		triggerClientEvent(root, "saveLoadProgressBar", root, 0, total)
		createEditorElements = coroutine.create(doCreateEditorElements)
		coroutine.resume(createEditorElements, source, elements, total, {})

	end
)	

function doCreateEditorElements(creator, elements, total, element_array)

	local tick = getTickCount()
	for k, data in pairs(elements) do

		local elementType, resourceName, parameters = data[1], data[2], data[3]

		parameters = parameters or {}
		
		if elementType and creator and getElementType(creator) == "player" and resourceName then
				
			local creatorResource = getResourceFromName(resourceName)
			local edfElement = edf.edfCreateElement(
				elementType,
				creator,
				creatorResource,
				parameters,
				true
			)
			
			if edfElement then
				setupNewElement(edfElement, creatorResource, source, false, shortcut)
				if parameters.id then
					setElementID(edfElement, parameters.id )
					setElementData(edfElement, "id", parameters.id )
					setElementData(edfElement, "me:ID", parameters.id )
				end
			end
			
			if elementType == "object" then
				
				if parameters.doublesided then
					edf.edfSetElementProperty(edfElement, "doublesided", parameters.doublesided)
				end
				if parameters.collisions then
					edf.edfSetElementProperty(edfElement, "collisions", parameters.collisions)
				end
				if parameters.breakable then
					edf.edfSetElementProperty(edfElement, "breakable", parameters.breakable)
				end		
				if parameters.scale then
					edf.edfSetElementProperty(edfElement, "scale", parameters.scale)
				end		

			elseif elementType == "vehicle" then

				if parameters.paintjob then
					edf.edfSetElementProperty(edfElement, "paintjob", parameters.paintjob)
				end
				if parameters.color then
					edf.edfSetElementProperty(edfElement, "color", parameters.color)
				end

			end

			element_array[edfElement] = elementType

			if getTickCount() - tick > 500 then

				triggerClientEvent(root, "saveLoadProgressBar", root, k, total)
				setTimer(function() coroutine.resume(createEditorElements, creator, elements, total, element_array) end, 50, 1)
				coroutine.yield()
				tick = getTickCount()

			elseif k == total then
				triggerClientEvent(root, "saveLoadProgressBar", root, false)
				triggerEvent("onEditorElementsCreated", root, creator, element_array)
			end

		else

			outputDebugString("Failed to create element got elementType: "..inspect(elementType).." creator: "..inspect(creator).." creatorResource:"..inspect(resourceName), 1, 255, 0,0)

		end

	end

end

addEvent("onEditorElementsCreated", true)]]

			fileWrite(file, script)
			fileClose(file)

		end
		
	end

	xmlUnloadFile(xml)

	local editor = getResourceFromName("editor")
	if editor then

		if getResourceState(editor) == "running" then
			restartResource(editor, true)
		else
			startResource(editor, true)
		end

	else
		error("Couldn't find editor resource")
	end

	mstu.optionAdded = true

end

addEvent("addModificationToEditor", true)
addEventHandler("addModificationToEditor", root, mstu.extractEditorResources)

function readFile(path)

    local file = fileOpen(path, true)
    if not file then
        return false
	end
	
    local count = fileGetSize(file)
    local data = fileRead(file, count)
	fileClose(file)
	
	return data
end

function getRandomAdmin()

	for k, player in pairs(getElementsByType("player")) do

		local accName = getAccountName(getPlayerAccount(player))
		if accName and isObjectInACLGroup("user."..accName, aclGetGroup("Admin")) then 
			return player
		end

	end

	return false
end

function mstu.addGroupToLibrary(group_name, group_category, element_array, pivot, count, mapPath, mapName)

	local xml = xmlLoadFile(":"..getResourceName(getThisResource()).."/library.xml") or xmlCreateFile("library.xml", "library")
	if xml then

		local group = xmlCreateChild(xml, "group")
		xmlNodeSetAttribute(group, "serial", source:getSerial())
		xmlNodeSetAttribute(group, "category", group_category)
		xmlNodeSetAttribute(group, "elements", tostring(count))
		xmlNodeSetAttribute(group, "name", group_name)
		xmlNodeSetAttribute(group, "pivot_x", pivot[1])
		xmlNodeSetAttribute(group, "pivot_y", pivot[2])
		xmlNodeSetAttribute(group, "pivot_z", pivot[3])

		if mapPath then
			xmlNodeSetAttribute(group, "mapPath", mapPath)
		end

		if mapName then
			xmlNodeSetAttribute(group, "mapName", mapName)
		end
		
		local index = 0
		for k, data in pairs(element_array) do

			if data[1] and isElement(data[1]) then
				data[1]:setData("element_type", nil, false)
				data[1]:setData("id", nil, false)
				exports.edf:edfSetElementPosition(data[1], data[2], data[3], data[4])
				exports.edf:edfSetElementRotation(data[1], data[5], data[6], data[7])
				local node = exports.editor_main:createElementAttributesForSaving(group, data[1])
				if node then
					xmlNodeSetAttribute(node, "element_type", nil)     
					xmlNodeSetAttribute(node, "id", nil)
				end

			end
		end

		do
			triggerClientEvent("onClientLibraryAddItem", source, xmlNodeGetAttributes(group))
		end

		xmlSaveFile(xml)
		xmlUnloadFile(xml)
		
	end

end

addEvent("onLibrarySave", true)
addEventHandler("onLibrarySave", root, mstu.addGroupToLibrary)

function mstu.getLibrary()

	local xml = xmlLoadFile(":"..getResourceName(getThisResource()).."/library.xml") 
	if xml then

		local list = {}
		local children = xml:getChildren()
		for k, child in pairs(children) do
			table.insert(list, child:getAttributes())
		end

		do
			triggerClientEvent(source, "onClientLibraryListUpdate", source, list, source:getSerial())
		end

		xmlUnloadFile(xml)
	end

end

addEvent("getLibraryList", true)
addEventHandler("getLibraryList", root, mstu.getLibrary)

function mstu.loadLibraryGroup(name, position)

	local xml = xmlLoadFile(":"..getResourceName(getThisResource()).."/library.xml") 
	if xml then

		local children = xml:getChildren()
		local group
		for k, child in pairs(children) do
			if tostring(child:getAttribute("name")) == name then
				group = child
				break
			end
		end

		if not group then
			return xmlUnloadFile(xml)
		end

		local children = group:getChildren()
		if children then

			local element_data = {}
			local min,max = {}, {}

			for k, child in pairs(children) do
				
				local data = child:getAttributes()
				local type = child:getName()
				data.posX, data.posY, data.posZ = tonumber(data.posX) or 0, tonumber(data.posY) or 0, tonumber(data.posZ) or 0

				table.insert(element_data, {type, mstu.allowed_types[type], data})
				
				min.x = math.min(min.x or data.posX, data.posX)
				min.y = math.min(min.y or data.posY, data.posY)
				min.z = math.min(min.z or data.posZ, data.posZ)
				max.x = math.max(max.x or data.posX, data.posX)
				max.y = math.max(max.y or data.posY, data.posY)
				max.z = math.max(max.z or data.posZ, data.posZ)

			end

			local pivot = {(max.x+min.x)/2, (max.y+min.y)/2, (max.z+min.z)/2}
			local offset = {position[1]-pivot[1], position[2]-pivot[2], position[3]-pivot[3]}
			local group_id = getRealTime().timestamp
			local count = tostring(group:getAttributes().elements)

			for k, data in pairs(element_data) do
				data[3].position = {data[3].posX, data[3].posY, data[3].posZ}
				data[3].rotation = {data[3].rotX, data[3].rotY, data[3].rotZ}
				data[3].scale = tonumber(data[3].scale )
				data[3].id = mstu.assignID == 1 and data[1]..":MSTU_"..group_id..":"..k..":"..count or nil
				data[3].posX = data[3].position[1]+offset[1]
				data[3].posY = data[3].position[2]+offset[2]
				data[3].posZ = data[3].position[3]+offset[3]
				data[3].position = {data[3].posX, data[3].posY, data[3].posZ}
			end

			do
				triggerEvent("createEditorElement", source, element_data, mstu.definitions)
			end
			
		end

		xmlUnloadFile(xml)
	end

end

addEvent("loadLibraryGroup", true)
addEventHandler("loadLibraryGroup", root, mstu.loadLibraryGroup)

function mstu.getPreviewElement(name)

	local xml = xmlLoadFile(":"..getResourceName(getThisResource()).."/library.xml") 
	if xml then

		local children = xml:getChildren()
		local group
		for k, child in pairs(children) do
			if tostring(child:getAttribute("name")) == name then
				group = child
				break
			end
		end

		if not group then
			return xmlUnloadFile(xml)
		end

		local element_data = {}
		local children = group:getChildren()
		if children then

			for k, child in pairs(children) do
				local data = child:getAttributes()
				data.element_type = child:getName()
				table.insert(element_data, data)
			end
			
			do
				triggerClientEvent(source, "onClientLibraryElementPreview", source, element_data, {group:getAttribute("pivot_x"), group:getAttribute("pivot_y"), group:getAttribute("pivot_z")})
			end

		end

		xmlUnloadFile(xml)
	end

end

addEvent("onElementPreview", true)
addEventHandler("onElementPreview", root, mstu.getPreviewElement)

function mstu.removeLibraryGroup(names)

	local xml = xmlLoadFile(":"..getResourceName(getThisResource()).."/library.xml") 
	if xml then

		local children = xml:getChildren()
		local group
		for k, name in pairs(names) do
			for k, child in pairs(children) do
				if tostring(child:getAttribute("name")) == name then
					child:destroy()
					children[k] = nil
					break
				end
			end
		end

		xmlSaveFile(xml)
		xmlUnloadFile(xml)

	end

end

addEvent("removeLibraryGroup", true)
addEventHandler("removeLibraryGroup", root, mstu.removeLibraryGroup)

function mstu.getAllResources(update)

	local resource_array = {}
	for i,resource in pairs(getResources()) do		
		local name = getResourceName(resource)	
		if name and getResourceInfo(resource,"type") == "map" then		
			table.insert(resource_array, {name, getResourceInfo(resource,"name") or false})
		end
	end

	if update == "lib" then
		triggerClientEvent(source, "onClientMapsGetForLibrary", source, resource_array)
	elseif update == "mirror" then
		triggerClientEvent(source, "onClientMapsGetForMirror", source, resource_array)
	end

end

addEvent("onServerMapsGet", true)
addEventHandler("onServerMapsGet", root, mstu.getAllResources)

function mstu.importFromMap(name, res_name, category, map_name)

	local xml = xmlLoadFile(":"..getResourceName(getThisResource()).."/library.xml") or xmlCreateFile("library.xml", "library")
	local meta = xmlLoadFile(":"..res_name.."/meta.xml")
	if xml and meta then

		local mapNode = xmlFindChild(meta, "map", 0)
		if not mapNode then
			xmlUnloadFile(xml)
			return xmlUnloadFile(meta)
		end

		local mapPath = xmlNodeGetAttribute(mapNode, "src")     
		if not mapPath then
			xmlUnloadFile(xml)
			return xmlUnloadFile(meta)
		end

		local map = xmlLoadFile(":"..res_name.."/"..mapPath)
		if not map then
			xmlUnloadFile(xml)
			return xmlUnloadFile(meta)
		end

		local groups, groupNum = {}, 0
		for k, elementNode in pairs(map:getChildren()) do

			local id = xmlNodeGetAttribute(elementNode, "id")
			if string.find(id, "MSTU_") then

				local group_index = pregMatch(id, ".*:(.*):\\d+:\\d+", 0, 1)
				if group_index[1] then

					if not groups[group_index[1]] then
						groups[group_index[1]] = {}
						groupNum = groupNum + 1
					end

					table.insert(groups[group_index[1]], elementNode)

				end

			end

		end

		local num = 0
		local element_list = {}
		if groupNum > 0 then

			local serial = source:getSerial()
			for id, group in pairs(groups) do

				local groupNode = xmlCreateChild(xml, "group")
				xmlNodeSetAttribute(groupNode, "serial", source:getSerial())
				xmlNodeSetAttribute(groupNode, "category", category)
				xmlNodeSetAttribute(groupNode, "elements", #group)
				xmlNodeSetAttribute(groupNode, "name", num == 0 and name or name..num)
				xmlNodeSetAttribute(groupNode, "mapPath", res_name)
				if map_name then
					xmlNodeSetAttribute(groupNode, "mapName", map_name)
				end

				num = num + 1

				for k, node in pairs(group) do
					local attributes = node:getAttributes()
					local groupNodeElement = xmlCreateChild(groupNode, node:getName())
					for attribute, name in pairs(attributes) do
						xmlNodeSetAttribute(groupNodeElement, attribute, name)
					end
				end

				table.insert(element_list, groupNode:getAttributes())

			end

			do
				triggerClientEvent(source, "onClientLibraryAddMapItems", source, element_list)
			end

		end

		xmlSaveFile(xml)
		xmlUnloadFile(xml)
		xmlUnloadFile(map)

	end

end

addEvent("addLibraryGroups", true)
addEventHandler("addLibraryGroups", root, mstu.importFromMap)

local sides = {"front", "back", "left", "right", "bottom"}

function mstu.saveCover(data)

	local xml = xmlLoadFile(":"..getResourceName(getThisResource()).."/cover.xml") or xmlCreateFile("cover.xml", "cover")
	if xml and tonumber(data.model) then

		local serial = source:getSerial()

		data.model = "id"..tostring(data.model)
		local modelNode = xmlFindChild(xml, data.model, 0) or xmlCreateChild(xml, data.model)
		local default_array = mstu.database:get(data.model, serial) or {}

		for k=1, 5 do

			if data[k] then

				local sideNode = xmlFindChild(modelNode, sides[k], 0) or xmlCreateChild(modelNode, sides[k])
				local sideSubNode = xmlFindChild(sideNode, "id"..tostring(data[k].model), 0) or xmlCreateChild(sideNode, "id"..tostring(data[k].model))
				xmlNodeSetAttribute(sideSubNode, "posX", data[k][1])
				xmlNodeSetAttribute(sideSubNode, "posY", data[k][2])
				xmlNodeSetAttribute(sideSubNode, "posZ", data[k][3])
				xmlNodeSetAttribute(sideSubNode, "rotX", data[k][4])
				xmlNodeSetAttribute(sideSubNode, "rotY", data[k][5])
				xmlNodeSetAttribute(sideSubNode, "rotZ", data[k][6])
				xmlNodeSetAttribute(sideSubNode, "scale", tostring(data.scale))
				xmlNodeSetAttribute(sideSubNode, "collisions", tostring(data.collisions))
				xmlNodeSetAttribute(sideSubNode, "doublesided", tostring(data.doublesided))
				default_array[k] = data[k].model
				
			end

			do
				mstu.database:set(data.model, serial, default_array)
			end

		end

		xmlSaveFile(xml)
		xmlUnloadFile(xml)

	end

end

addEvent("onCoverSave", true)
addEventHandler("onCoverSave", root, mstu.saveCover)

function mstu.getCoverModel(model)

	local xml = xmlLoadFile(":"..getResourceName(getThisResource()).."/cover.xml", true)
	if xml and tonumber(model) then

		model = "id"..tostring(model)

		local modelNode = xmlFindChild(xml, model, 0)
		if modelNode then

			local data_array = {}
			for k, name in pairs(sides) do

				data_array[name] = {}
				local modelNodeSideChild = xmlFindChild(modelNode, name, 0)
			
				if modelNodeSideChild then
					for k, child in pairs(modelNodeSideChild:getChildren()) do
						data_array[name][child:getName()] = child:getAttributes()
					end
				end

			end

			local data_default = mstu.database:get(model, source:getSerial())

			do
				triggerClientEvent(source, "onClientCoverDataGet", source, data_array, data_default)
			end

		end

		xmlUnloadFile(xml)
	
	end

end

addEvent("getCoverData", true)
addEventHandler("getCoverData", root, mstu.getCoverModel)

function mstu.removeCoverSetting(side, model, coverModel, massiveRemove)

	local xml = xmlLoadFile(":"..getResourceName(getThisResource()).."/cover.xml")
	local model = tostring(model)
	if xml then

		local serial = source:getSerial()

		if model == "all" then

			local nodes = xml:getChildren()
			if side ~= "all" or coverModel ~= "all" then

				for k, node in pairs(nodes) do
					mstu.removeCoverSetting(side, string.sub(node:getName(), 3), coverModel, true)
				end

			else
				
				for k, node in pairs(nodes) do

					local name = node:getName()
					local old_value = mstu.database:get(name, serial)
					if old_value then
						mstu.database:set(name, serial, nil)
					end

					node:destroy()

				end

			end

		else

			model = "id"..model
			local modelNode = xmlFindChild(xml, model, 0)
			if modelNode then

				for k, aside in pairs(sides) do

					if aside == side or side == "all" then

						local sideNode = xmlFindChild(modelNode, aside, 0)
						if sideNode then

							if coverModel == "all" then

								sideNode:destroy()

								if mstu.database:get(model, serial) then
									mstu.database:set(model, serial, nil)
								end
					
							else

								local children = sideNode:getChildren()
								for k, child in pairs(children) do

									if string.sub(child:getName(), 3) == coverModel then

										child:destroy()

										if mstu.database:get(model, serial) then

											local default_array = mstu.database:get(model, serial) or {}
											for k, a_side in pairs(sides) do
		
												if a_side ~= side then
													local sideNode = xmlFindChild(modelNode, a_side, 0)
													if sideNode then
														default_array[k] = string.sub(sideNode:getName(), 3)
													end

													mstu.database:set(model, serial, default_array)

												end
												
											end
		
										end

										break
									end

								end

							end

						end

					end

				end

			end

		end

		xmlSaveFile(xml)
		xmlUnloadFile(xml)

	end

end

addEvent("removeCoverSetting", true)
addEventHandler("removeCoverSetting", root, mstu.removeCoverSetting)

function mstu.trimXmlTags(string)
	
	local lines = split(string,"\n")
	table.remove(lines,1)
	table.remove(lines,#lines)
	local string = table.concat(lines,"\n")
	return string:gsub("\n", "")
end

function mstu.changeDefaultCoverSetting(side, model, coverModel, massiveSet)

	local serial = source:getSerial()
	local model = "id"..tostring(model)
	if model == "idall" then

		local xml = xmlLoadFile(":"..getResourceName(getThisResource()).."/cover.xml")
		if xml then

			local nodes = xml:getChildren()
			for k, node in pairs(nodes) do
				mstu.changeDefaultCoverSetting(side, string.sub(node:getName(), 3), coverModel, true)
			end

		end

		return
	end

	local default_array = side ~= "all" and mstu.database:get(model, serial) or {}
	for k, aside in pairs(sides) do

		if aside == side or side == "all" then
			default_array[k] = coverModel ~= "empty" and coverModel or nil
		end

	end

	do
		mstu.database:set(model, serial, default_array)
	end

end

addEvent("changeDefaultCoverSetting", true)
addEventHandler("changeDefaultCoverSetting", root, mstu.changeDefaultCoverSetting)

local properties_onCreate = {"breakable", "doublesided", "collisions"}
function mstu.onElementCreate(element)

	local ID = source and isElement(source) and source:getData("ID")
	if ID then

		exports.edf:edfSetElementProperty(source, "id", ID)
		setElementID(source, ID)
		source:setData("ID", nil)

		for k, property in pairs(properties_onCreate) do

			local value = source:getData(property)
			if value then
				exports.edf:edfSetElementProperty(source, property, value)
			end

		end

	end

end

addEvent("onElementCreate", true)
addEventHandler("onElementCreate", root, mstu.onElementCreate)

function mstu.onCoverComboUpdate()

    local xml = xmlLoadFile(":"..getResourceName(getThisResource()).."/cover.xml")
    if xml then

		local modelNode = xml:getChildren()
		local data_array = {}
		local models = {}
        for k, node in pairs(modelNode) do

			local mainModel = string.sub(node:getName(), 3)
			data_array[mainModel] = {}

            local nodeSides = node:getChildren()
            for k, nodeSide in pairs(nodeSides) do

                local nodeChildren = nodeSide:getChildren()
                for k, nodeChild in pairs(nodeChildren) do

                    local model = string.sub(nodeChild:getName(), 3)
                    if not models[model] then
						models[model] = true
						table.insert(data_array[mainModel], model)
                    end

                end

            end

		end
		
		triggerClientEvent(source, "onClientCoverComboboxUpdate", source, data_array)

        xmlUnloadFile(xml)
	end
	
end

addEvent("onCoverComboboxUpdate", true)
addEventHandler("onCoverComboboxUpdate", root, mstu.onCoverComboUpdate)

function mstu.onDataChange(key, oldValue, newValue)

	if key=="alpha" and (source:getType() == "object" or source:getType() == "vehicle") then
		source:setAlpha(tonumber(newValue))
	end

end

addEventHandler("onElementDataChange",root,mstu.onDataChange)

function mstu.undoRedoDelete(action, element_array)

	if tonumber(element_array) then
		element_array = mstu.undo_array[source:getSerial()][element_array]
	end

	if type(element_array) ~= "table" then
		return
	end

	if action == "undo" then
		mstu.undoRedoCreate(element_array)
	else
		mstu.undoRedoDestroy(element_array)
	end

end

addEvent("onUndoRedoDelete", true)
addEventHandler("onUndoRedoDelete", root, mstu.undoRedoDelete)

function mstu.undoRedoDestroy(element_array)

	for element in pairs(element_array) do
		if element and isElement(element) and element:getDimension() == working_dimension then
			exports.edf:edfSetElementDimension(element, working_dimension+1)
			triggerEvent("onElementDestroy", element)
			triggerClientEvent(root, "onClientElementDestroyed", element)
		end
	end

end

function mstu.undoRedoCreate(element_array)

	for element in pairs(element_array) do
		if (element and isElement(element)) and element:getDimension() == working_dimension+1 then
			exports.edf:edfSetElementDimension(element, working_dimension)
			triggerEvent("onElementCreate", element)
			triggerClientEvent(root, "onClientElementCreate", element)
		end
	end

end

function mstu.addUndoRedoAction(action_name, data, player)

	local source = source:getType() == "player" and source or player
	if not source then
		return
	end

	local serial = source:getSerial()
	local id = getRealTime().timestamp
	if not mstu.undo_array[serial] then
		mstu.undo_array[serial] = {}
	end

	do
		mstu.undo_array[serial][id] = data
		triggerClientEvent(source, "addUndoRedoAction", source, action_name, id)
	end

end

function mstu.onQuit()
	mstu.undo_array[source:getSerial()] = nil
end

addEventHandler("onPlayerQuit", root, mstu.onQuit)

function mstu.onEditorElementsCreated(creator, element_array)
	mstu.addUndoRedoAction("create", element_array, creator)
end

addEvent("onEditorElementsCreated", true)
addEventHandler("onEditorElementsCreated", root, mstu.onEditorElementsCreated)


function mstu.onEditorClone(element)

	if source.type == "object" and string.find(tostring(source.id), "Mirror") then

		local axis = pregMatch(source.id, "Mirror(.)", 0, 1)
		if axis and axis[1] then
			triggerClientEvent("onEditorClone", root, source, axis[1])
		end
		
	end

end

addEvent("doCloneElement", true)
addEventHandler("doCloneElement", root, mstu.onEditorClone, true, "low-999")

function mstu.loadMirrorExcludeList(element)
	triggerClientEvent(source, "clientLoadMirrorExcludeList", resourceRoot, mstu.database:get("MSTU_mirrorExcludeList", source:getSerial()) or {{},{},{},{}})
end

addEvent("loadMirrorExcludeList", true)
addEventHandler("loadMirrorExcludeList", root, mstu.loadMirrorExcludeList)

function mstu.saveMirrorExcludeList(radioID, exclude_array)

	local p_exclude_array = mstu.database:get("MSTU_mirrorExcludeList", source:getSerial()) or {{},{},{},{}}
	p_exclude_array[radioID] = exclude_array
	mstu.database:set("MSTU_mirrorExcludeList", source:getSerial(), p_exclude_array)

end

addEvent("saveMirrorExcludeList", true)
addEventHandler("saveMirrorExcludeList", root, mstu.saveMirrorExcludeList)


fileDelete ( ":editor_main" )