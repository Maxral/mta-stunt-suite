--Visit: thecrewgaming.com
--copyright by Krzysztof


-----------------------------------

mstu.selection = {}
mstu.selection.__index = mstu.selection

function mstu.selection:start()

	self.mode = -1
	self.data = {}
	self.data.elements = {}
	self.data.temp_elements = {}
	self.marker_alpha = {}
	self:initShaders()
	self.pivot_offset = Vector3()

	self:setMode(3)
	self.texture = dxCreateTexture("data/images/material.png", "dxt5", true, "clamp")
	self.circle_tex = dxCreateTexture("data/images/circle.png", "dxt5", true, "clamp")
	self.button_size = 15

	--init selection filters
	mstu.closeWandFilter()
	mstu.closeFilter()

	--3d box variables
	self.bounding_color = tocolor(255,0,0,255)
	self.box_line_width = 0.2
	self.rec_alpha = 75

	self.button_edges = {
		[1] = {1,2,3},
		[2] = {4,2,3},
		[3] = {1,5,3},
		[4] = {1,2,6},
		[5] = {4,5,6},
		[6] = {1,5,6},
		[7] = {4,2,6},
		[8] = {4,5,3},
	}

end

function mstu.selection:initShaders()

	self:createSelectShaders(true)
	self.solid_shader_elements = {}
	self.temp_solid_shader_elements = {}
	self.temp_select_color = {0.2, 0.2, 1, 1}
	
end

function mstu.selection:createSelectShaders(state)

	if state then
		
		self.solid_shader = dxCreateShader("data/shaders/color.fx")		
		self.temp_solid_shader = dxCreateShader("data/shaders/color.fx")	
	
		if self.solid_shader and self.temp_solid_shader then
	
			self.selection_mirror_shader = {
				[self.solid_shader] = {
					x = dxCreateShader("data/shaders/mirror.fx"),
					y = dxCreateShader("data/shaders/mirror.fx"),
					z = dxCreateShader("data/shaders/mirror.fx")
				},
				[self.temp_solid_shader] = {
					x = dxCreateShader("data/shaders/mirror.fx"),
					y = dxCreateShader("data/shaders/mirror.fx"),
					z = dxCreateShader("data/shaders/mirror.fx")
				},
			}
	
			for axis, shader in pairs(self.selection_mirror_shader[self.solid_shader]) do
				dxSetShaderValue(shader, "mirror"..axis:upper(), true)
				dxSetShaderValue(self.selection_mirror_shader[self.temp_solid_shader][axis], "mirror"..axis:upper(), true)
			end
			
		else
			self.selection_mirror_shader = {}
			exports.editor_gui:outputMessage("Failed to load shaders", 225, 50, 50, 3500)
		end

	else

		if isElement(self.solid_shader) then
			self.solid_shader:destroy()		
			self.temp_solid_shader:destroy()	
		end

		for axis, shader in pairs(self.selection_mirror_shader[self.solid_shader]) do
			if isElement(shader) then
				shader:destroy()
				self.selection_mirror_shader[self.temp_solid_shader][axis]:destroy()
			end
		end

	end

end

function mstu.selection:onEditorSelect()
	
	if localPlayer:getData("controlsBlocked") then
		return cancelEvent()
	end

	self:onAutoPreviewElementUpdate(true)

	if self.clone_mirror and getTickCount() - self.clone_mirror[1] < 500 then
		triggerServerEvent("setElementEditorID", root, source, tostring(source.id).."_Mirror"..self.clone_mirror[3])
		local shader = mstu.mirror_normal_shaders[self.clone_mirror[3]:lower()]
		if shader then
			engineApplyShaderToWorldTexture(shader, "*", source)
			mstu.mirrorNormalShader[source] = shader
		end
		self.clone_mirror = nil
	end

	if self.enabled then

		local dim = localPlayer:getDimension()
		local element = source
		local parent = element:getParent()
		if parent and self.types_with_parent[parent:getType()] and parent:getDimension() == dim then
			element = parent
		end

		if self.mode == 1 then

			local element_type = tostring(element:getType())
			if isElement(element) and self.allowed_types[element_type] and not getKeyState("mouse1") then
				self:wand_select(element)
			end

		elseif self.mode == 3 then

			local element_type = tostring(element:getType())
			if isElement(element) and not getKeyState("mouse1") then

				--select
				if not self.data.elements[element] then

					self:select(element)
					exports.editor_gui:outputMessage("Selected", 50, 225, 50, 3500)

				else --unselect

					self:unselect(element)
					exports.editor_gui:outputMessage("Unelected", 50, 225, 50, 3500)

				end

			end
			
		end

		if self.mode > 0 and self.mode < 5 then
			self:dropEditorElement()
			return cancelEvent()
		end

	elseif self.get_position then

		mstu.pivot_get(source)
		self:selectGroup()
		return cancelEvent()

	elseif self.data.elements[source] then

		if not mstu.gui.properties_showing then

			if self.select_group_tick and getTickCount() - self.select_group_tick < 150 then
				mstu:openProperties()
			else
				self.select_group_tick = getTickCount()
			end

		end

		self:selectGroup()
		return cancelEvent()

	end

end

function mstu.selection:onEditorClone(element, axis)
	self.clone_mirror = {getTickCount(), element, axis}
end

function mstu.selection:onEditorDrop()
	self:onAutoPreviewElementUpdate(true)
end

--single element
function mstu.selection:select(element, temp)

	local element_type = element:getType()
	if not self.allowed_types[element_type] then
		return false
	end

	if temp then

		if not self.data.temp_elements[element] then
			self.data.temp_elements[element] = element_type
		end

		if getKeyState("lshift") and self.mode ~= 4 then
			self:removeSelectionShader(element)
		else
			if not self.data.elements[element] then
				self:applySelectionShader(element, self.temp_solid_shader, self.temp_select_color, element_type == "marker" or element_type == "ped")
			end
		end

		return true

	elseif not self.data.elements[element] then

		mstu.undo_redo:insertAction("select", {[element]=element_type})
		self.data.elements[element] = element_type
		self:applySelectionShader(element, self.solid_shader, mstu.SETTING[6], element_type == "marker" or element_type == "ped")
		return true

	end

	return false
end

function mstu.selection:isSelected(element)
	return self.data.elements[element] and true or false
end

--single element
function mstu.selection:unselect(element, temp)

	if temp and self.data.temp_elements[element] then

		self.data.temp_elements[element] = nil
		if not self.data.elements[element] then
			self:removeSelectionShader(element)
		else
			self:applySelectionShader(element, self.solid_shader, mstu.SETTING[6], self.data.temp_elements[element] == "marker")
		end

		return true

	elseif self.data.elements[element] then

		mstu.undo_redo:insertAction("unselect", {[element]=element:getType()})
		self.data.elements[element] = nil
		self:removeSelectionShader(element)
		return true

	end

	return false
end

function mstu.selection:approve_selection()

	local undo_array = {}
	if getKeyState("lshift") then

		for element in pairs(self.data.temp_elements) do

			if self.data.elements[element] and isElement(element) then
				undo_array[element] = self.data.elements[element]
				self:removeSelectionShader(element)
			end

			self.data.elements[element] = nil
			self.data.temp_elements[element] = nil
		end

	else

		for element, element_type in pairs(self.data.temp_elements) do
			if isElement(element) then
				undo_array[element] = element_type
				self.data.elements[element] = element_type
				self:applySelectionShader(element, self.solid_shader, mstu.SETTING[6], element_type == "marker" or element_type == "ped")
			end

			self.data.temp_elements[element] = nil
		end

	end

	for k in pairs(undo_array) do
		mstu.undo_redo:insertAction(getKeyState("lshift") and "unselect" or "select", undo_array)
		break
	end

	self:onAutoPreviewElementUpdate(true)
	self.data.temp_elements = {}

end

function mstu.selection:onAutoPreviewElementUpdate(delay)

	if krzyLib.dxGetEnabled(mstu.gui.cover_elements[1]) then
		if delay then
			setTimer(mstu.cover_refresh, 50, 1)
		else
			mstu.cover_refresh()
		end
	end

	if mstu.show_mirror_preview then
		if delay then
			setTimer(mstu.onMirrorAutoUpdate, 50, 1)
		else
			mstu.onMirrorAutoUpdate()
		end
	end

end

function mstu.selection:wand_select(element)

	local select_action = getKeyState("lshift") and self.unselect or self.select
	local dim = localPlayer:getDimension()

	--detect MSTU group
	local id = element:getID()
	if id and self.group_detector and self:wandDetectMSTUGroup(id, dim, select_action) then
		return
	end

	--select element selected by editor
	local unselect = getKeyState("lshift")
	local s_action = unselect and "Unselected" or "Selected"
	local msg_color = unselect and {155,0,0, 3500} or {0,155,0, 3500}
	local select_action = unselect and self.unselect or self.select
	local result = select_action(self, element)

	if result then
		exports.editor_gui:outputMessage(s_action, unpack(msg_color))
	end

	if not result and not unselect then
		self:unselect(element)
		return exports.editor_gui:outputMessage("Unelected", 50, 225, 50, 3500)
	end

	--detect generated objects by amt, netools etc
	if self.loops_detector and (not self.nearby_detector or getKeyState("lctrl")) then

		local count = 0
		if self.previous_wand_element and isElement(self.previous_wand_element) then
			count = self:wandDetectByID(self.previous_wand_element, element) + self:wandDetectByID(self.previous_wand_element, element, true)	
			if count > 0 then
				self.previous_wand_element = false
				local plural = count > 0 and 's' or ''
				exports.editor_gui:outputMessage(s_action.." "..count.." element"..plural, unpack(msg_color))
			end
		end

	elseif self.nearby_detector then

		local pos = edfGetPosition(element)
		local type = element:getType()

		if mstu.selection.types_with_no_model[type] then --select nearby elements with the same type

			for k, elem in pairs(getElementsByType(type, getResourceRootElement(getResourceFromName("editor_main")), self.nearby_range == true or false)) do
				local pos2 = edfGetPosition(elem)
				if not tonumber(self.nearby_range) or (pos-pos2):getLength() < self.nearby_range then 
					select_action(self, elem)
				end
			end

		else --select nearby elements with the same id and type

			local model = element:getModel()	
			for k, elem in pairs(getElementsByType(type, getResourceRootElement(getResourceFromName("editor_main")), self.nearby_range == true or false)) do
				local pos2 = edfGetPosition(elem)
				if elem:getModel() == model and (not tonumber(self.nearby_range) or (pos-pos2):getLength() < self.nearby_range) then 
					select_action(self, elem)
				end
			end

		end

	end

	self.previous_wand_element = element

end

function mstu.selection:wandDetectMSTUGroup(id, dim, select_action, other_action)

	if string.find(id, "MSTU_") then

		local group_index = pregMatch(id, ".*:(.*):\\d+:\\d+", 0, 1)
		local last_index = pregMatch(id, ".*:\\d+:(\\d+)", 0, 1)
		group_index, last_index = group_index[1], tonumber(last_index[1])

		if group_index and last_index then

			local element_array = {}
			self:updateProgressBar(0, last_index*tableLength(self.allowed_types))
			self:setProgressBarTitle("Selecting...")
			localPlayer:setData("controlsBlocked", true)

			self.wandCoroutine = coroutine.create(function(group_index, last_index, dim, select_action)

				local tick = getTickCount()
				local cCount = 0
				for i=1, last_index do

					for element_type in pairs(self.allowed_types) do

						local element = getElementByID(element_type..":"..group_index..":"..i..":"..last_index)
						if element and isElement(element) and (not dim or element:getDimension() == dim) then

							local parent = element:getParent()
							if parent and self.types_with_parent[parent:getType()] then
								element = parent
							end

							if select_action then
								select_action(self, element)
							else
								element_array[element] = element:getType()
							end

						end

						cCount = cCount + 1
						if getTickCount() - tick > 300 then
							self:updateProgressBar(cCount)
							setTimer(function() coroutine.resume(self.wandCoroutine, group_index, last_index, dim, select_action) end, 50, 1)
							coroutine.yield()
							tick = getTickCount()
						end

					end

				end

				self:updateProgressBar(false)
				localPlayer:setData("controlsBlocked", false)

				if other_action then
					other_action(element_array)
				end

			end)

			coroutine.resume(self.wandCoroutine, group_index, last_index, dim, select_action)

			self.previous_wand_element = false
			return true

		end
		
	end

	return false
end

function mstu.selection:wandDetectByID(elem1, elem2, reverse)

	local select_action = getKeyState("lshift") and self.unselect or self.select
	local elem1 = reverse and elem2 or elem1
	local elem2 = reverse and elem1 or elem2

	local count, last_elem = 0, nil
	local id = elem1:getID()
	local id_index1 = pregMatch(id, ".*\\((\\d+)\\)$", 0, 1)
	local id_no_index1 = pregMatch(id, "(.*)\\(\\d+\\)$", 0, 1)
	id_index1 = id_index1 and tonumber(id_index1[1])
	id_no_index1 = id_no_index1 and id_no_index1[1]

	local id2 = elem2:getID()
	local id_index2 = pregMatch(id2, ".*\\((\\d+)\\)$", 0, 1)
	local id_no_index2 = pregMatch(id2, "(.*)\\(\\d+\\)$", 0, 1)
	id_index2 = id_index2 and tonumber(id_index2[1])
	id_no_index2 = id_no_index2 and id_no_index2[1]

	if id_index1 and id_no_index1 and id_index2 and id_no_index2 and id_no_index1 == id_no_index2 and id_index1~=id_index2 then

		local id_jump = reverse and id_index1-id_index2 or id_index2-id_index1
		local model1 = elem1:getModel()
		local model2 = elem2:getModel()
		local index = id_index1
		local dist = {}
		local pos1 = edfGetPosition(elem1)
		local closest_pos = edfGetPosition(elem1)

		for i=1,3 do

			local element1 = getClosestElementByID(closest_pos, id_no_index1.."("..index..")")
			local element2 = getClosestElementByID(closest_pos, id_no_index1.."("..(index+id_jump)..")")
			
			if element1 and element2 then

				local pos1 = edfGetPosition(element1)
				local pos2 = edfGetPosition(element2)
				dist[i] = getDistanceBetweenPoints3D(pos1.x, pos1.y, pos1.z, pos2.x, pos2.y, pos2.z)
				closest_pos = pos1

			end

			index = index + id_jump

		end

		if tonumber(dist[1]) and tonumber(dist[2]) and tonumber(dist[3]) and dist[1]-dist[2] < 0.2 and math.abs(dist[2]-dist[3]) < 0.2 and math.abs(dist[1]-dist[2]) < 0.2 then

			local index = id_index1
			local previous_element = elem2
			local next_element = getClosestElementByID(edfGetPosition(previous_element), id_no_index1.."("..(index+id_jump)..")") --get element with ID-1 > 0 or 2
	
			while next_element and isElement(next_element) do

				local pos1 = edfGetPosition(previous_element)
				local pos2 = edfGetPosition(next_element)
				if getDistanceBetweenPoints3D(pos1.x, pos1.y, pos1.z, pos2.x, pos2.y, pos2.z) - dist[1] < 0.2 then
					select_action(self, next_element)
					count = count+1
				else
					break
				end

				index = index+id_jump
				previous_element = next_element
				next_element = getClosestElementByID(pos1, id_no_index1.."("..index..")")

			end

		end

	end

	return count
end

function mstu.selection:selectGroup()

	if self:groupExists() then
		self.mode = 0
		self:dropEditorElement()
		self:setShaderColor(self.solid_shader, unpack(mstu.SETTING[5]))
		attach.blip:setDimension(localPlayer:getDimension())
	end

end

function mstu.selection:setShaderColor(shader, r,g,b)

	dxSetShaderValue(shader, "COLORIZE", r,g,b)
	if self.selection_mirror_shader[shader] then
		for axis, ashader in pairs(self.selection_mirror_shader[shader]) do
			dxSetShaderValue(ashader, "COLORIZE", r,g,b)
		end
	end

end

function mstu.selection:unselectGroup()

	if self:groupExists() then
		self.mode = -1
		self.unselect_tick = getTickCount()
		self:setShaderColor(self.solid_shader, 1,1,1)
		attach.blip:setDimension(69)
		self.unselect_tick = getTickCount()
	end

end

function mstu.selection:dropEditorElement()

	local selectedElement = exports.editor_main:getSelectedElement()
	if selectedElement and isElement(selectedElement) then
		exports.editor_main:dropElement()
	end

end

function mstu.selection:applySelectionShader(element, shader, color, alpha)

	if shader and isElement(element) and color then

		if self.solid_shader_elements[element] then

			if self.solid_shader_elements[element] == shader then
				return
			end
			self:removeSelectionShader(element)
		end

		local children = element:getChildren()
		local applied = false
		if children and children[1] then
			for k, child in pairs(children) do
				if self.allowed_types[child:getType()] then
					applied = true
					engineApplyShaderToWorldTexture(shader, "*", child)
				end
			end
		end

		if not applied then
			if alpha then
				self:applyAlpha(element)
			else

				local mirror = mstu:assignMirrorEffect(element, self.selection_mirror_shader[shader])
				if mirror then
					if mstu.mirrorNormalShader[element] then
						engineRemoveShaderFromWorldTexture(mstu.mirrorNormalShader[element], "*", element)
					end
					shader = mirror
				else
					engineApplyShaderToWorldTexture(shader, "*", element)
				end

			end
		end

		mstu.selection:setShaderColor(shader, unpack(color))
		self.solid_shader_elements[element] = shader

	end

end

function mstu.selection:applyAlpha(element)

	if element and isElement(element) then

		local a = element:getAlpha()
		if self.marker_alpha[element] then
			element:setAlpha(self.marker_alpha[element])
			self.marker_alpha[element] = nil

			return
		end

		self.marker_alpha[element] = a
		if a > 100 then
			a = a * 0.5
		end

		do
			element:setAlpha(a)
		end

	end

end

function mstu.selection:removeSelectionShader(element)

	if self.solid_shader_elements[element] then

		if isElement(element) then

			local children = element:getChildren()
			local removed = false
			if children and children[1] then
				for k, child in pairs(children) do
					if self.allowed_types[child:getType()] then
						removed = true
						engineRemoveShaderFromWorldTexture(self.solid_shader_elements[element], "*", child)
					end
				end
			end

			if not removed then
				if self.marker_alpha[element] then
					self:applyAlpha(element)
				else
					local shader = mstu:assignMirrorEffect(element, mstu.mirror_normal_shaders)
					if shader then
						mstu.mirrorNormalShader[element] = shader
					end
					engineRemoveShaderFromWorldTexture(self.solid_shader_elements[element], "*", element)
				end
			end

		end

		self.solid_shader_elements[element] = nil

	end

end

function mstu.selection:draw_action(state)

	if self.mode == 2 and isCursorShowing() then
	
		if state then
			local cx,cy, x,y,z = getCursorPosition()
			self.draw_2d = {cx*sx, cy*sy, tick=getTickCount()}
		elseif self.draw_2d then
			self:update_2d_selection(nil,nil,false)
			self:approve_selection()
			self.draw_2d = nil
		end

	elseif self.mode == 4 and not (self.draw_3d and self.draw_3d[1] == 2) then
		
		self.draw_3d = state and {1,getTickCount()} or {2,getTickCount()}

	end

	self.action = state

end

function mstu.selection:onPreRender()

	if isMTAWindowActive() then
		return
	end

	if self.mode == 0 and self:groupExists() then
		
		local left,right,forward,backward,upwards,downwards = mstu.isMovementControlPressed("move_left"), mstu.isMovementControlPressed("move_right"), mstu.isMovementControlPressed("move_forward"), mstu.isMovementControlPressed("move_backward"), mstu.isMovementControlPressed("move_upwards"), mstu.isMovementControlPressed("move_downwards")
		if left or right or forward or backward or upwards or downwards then

			local rotate = getKeyState("lctrl")
			local movement_type = rotate and "ElemRotate" or "ElemMove"
			local speed
			if getKeyState("lshift") then
				speed = editorSettingsTable["fast"..movement_type]
			elseif getKeyState("lalt") then
				speed = editorSettingsTable["slow"..movement_type]
			else
				local normalSpeed = tonumber(mstu.SETTING[27])
				if movement_type == "ElemRotate" and normalSpeed and normalSpeed ~= 0 then
					speed = mstu.SETTING[27]
				else
					speed = editorSettingsTable["normal"..movement_type]
				end
			end

			if not ((left and right) or (forward and backward) or (upwards and downwards)) then
					
				if movement_type == "ElemMove" then

					local crotX, crotY, crotZ = getElementRotation(getCamera())
					local cx,cy,cz,lx,ly,lz = getCameraMatrix()
					local offset = Vector2(lx-cx, ly-cy)
					local rot = left and 90 or -90
					offset = offset / offset:getLength() * speed

					if left or right then

						local offset = Vector2(offset.x, offset.y)
						if (mstu.axis_lock_state and mstu.axis_lock_state == 1) or (not mstu.axis_lock_state and mstu.SETTING[22] == 1) then

							local dir = rot > 0 and -1 or 1	
							do
								offset.x, offset.y = offset.x >= offset.y and offset:getLength()*(offset.x > 0 and 1 or -1)*dir or 0, offset.y > offset.x and offset:getLength()*(offset.y > 0 and 1 or -1)*dir or 0
							end
							
							if crotZ >= 315 or crotZ <= 45 then
								offset = Vector2(offset.y, offset.x)
							elseif (crotZ >= 90 and crotZ <= 135) or (crotZ > 180 and crotZ < 225) then
								offset = -offset
							elseif crotZ > 225 and crotZ < 315 then
								offset = -Vector2(offset.y, offset.x)
							end

						else
							theta = math.rad(rot)
							cs = math.cos(theta)
							sn = math.sin(theta)
	
							offset = Vector2(offset.x * cs - offset.y * sn, offset.x * sn + offset.y * cs)
						end

						mstu.attachment:move(Vector3(offset.x,offset.y,0))

					end

					if (mstu.axis_lock_state and mstu.axis_lock_state == 1) or (not mstu.axis_lock_state and mstu.SETTING[22] == 1) then

						do
							offset.x, offset.y = offset.x >= offset.y and offset:getLength()*(offset.x < 0 and -1 or 1) or 0, offset.y > offset.x and offset:getLength()*(offset.y < 0 and -1 or 1) or 0
						end

						if (crotZ > 180 and crotZ < 225) or (crotZ > 45 and crotZ < 90) then
							offset = -Vector2(offset.y, offset.x)
						elseif crotZ > 90 and crotZ < 180 then
							offset = Vector2(offset.y, offset.x)
						end

					end

					if forward then
						mstu.attachment:move(Vector3(offset.x,offset.y,0))
					elseif backward then
						mstu.attachment:move(Vector3(-offset.x,-offset.y,0))
					end

					if upwards then
						mstu.attachment:move(Vector3(0,0,speed))
					elseif downwards then
						mstu.attachment:move(Vector3(0,0,-speed))
					end

				else

					local offset = Vector3()

					if upwards then
						offset.x = speed
					elseif downwards then
						offset.x = -speed
					end

					if forward then
						offset.y = speed
					elseif backward then
						offset.y = -speed
					end
					
					if left then
						offset.z = speed
					elseif right then
						offset.z = -speed
					end

					do
						mstu.attachment:rotate(offset.x, offset.y, offset.z)
					end

					if mstu.attachment.saved_transforms then

						local key = (offset.x==0 and 1 or 2) + (offset.y==0 and 10 or 20) + (offset.z==0 and 40 or 65)
						if key == mstu.attachment.last_transform and false then
							local k = #mstu.attachment.saved_transforms
							mstu.attachment.saved_transforms[k] = {mstu.attachment.saved_transforms[k][1]+offset.x, mstu.attachment.saved_transforms[k][2]+offset.y, mstu.attachment.saved_transforms[k][3]+offset.z}
						else
							---@type any
							local att = mstu.attachment -- mesma tabela (anotação só para o diagnóstico)
							att.last_transform = key
							table.insert(mstu.attachment.saved_transforms, {offset.x, offset.y, offset.z})
						end

					end

				end

			end

		end

	end

end

function mstu.selection:draw_boundingBox()

	if self.mode == 0 and isElement(attach.centre_object) and mstu.attachment then

		if mstu.SETTING[2] == 1 and mstu.attachment.radius then

			local matrix = attach.pivot_object:getMatrix()
			local pos = matrix:getPosition()

			local pos_x = matrix:transformPosition(Vector3(mstu.attachment.radius*0.6,0,0))
			local pos_y = matrix:transformPosition(Vector3(0,mstu.attachment.radius*0.6,0))
			local pos_z = matrix:transformPosition(Vector3(0,0,mstu.attachment.radius*0.6))
				
			--draw xyz axes
			do
				dxDrawLine3D(pos.x,pos.y,pos.z, pos_x.x,pos_x.y,pos_x.z, tocolor(255,0,0,255), 3, true)
				dxDrawLine3D(pos.x,pos.y,pos.z, pos_y.x,pos_y.y,pos_y.z, tocolor(0,255,0,255), 3, true)
				dxDrawLine3D(pos.x,pos.y,pos.z, pos_z.x,pos_z.y,pos_z.z, tocolor(0,0,255,255), 3, true)
			end

		end

		if mstu.SETTING[1] == 1 and mstu.attachment.sPos and mstu.attachment.ePos then
		
			local matrix = attach.centre_object:getMatrix()
			local m1 = matrix:transformPosition(Vector3( mstu.attachment.sPos.x, mstu.attachment.sPos.y, mstu.attachment.sPos.z))
			local m2 = matrix:transformPosition(Vector3(-mstu.attachment.sPos.x, mstu.attachment.sPos.y, mstu.attachment.sPos.z))
			local m3 = matrix:transformPosition(Vector3( mstu.attachment.sPos.x,-mstu.attachment.sPos.y, mstu.attachment.sPos.z))
			local m4 = matrix:transformPosition(Vector3(-mstu.attachment.sPos.x,-mstu.attachment.sPos.y, mstu.attachment.sPos.z))

			local m5 = matrix:transformPosition(Vector3(-mstu.attachment.ePos.x,-mstu.attachment.ePos.y, mstu.attachment.ePos.z))
			local m6 = matrix:transformPosition(Vector3( mstu.attachment.ePos.x,-mstu.attachment.ePos.y, mstu.attachment.ePos.z))
			local m7 = matrix:transformPosition(Vector3(-mstu.attachment.ePos.x, mstu.attachment.ePos.y, mstu.attachment.ePos.z))
			local m8 = matrix:transformPosition(Vector3( mstu.attachment.ePos.x, mstu.attachment.ePos.y, mstu.attachment.ePos.z))

			--draw bounding box
			do
				dxDrawLine3D(m1.x, m1.y, m1.z, m2.x, m2.y, m2.z, self.bounding_color, 3)
				dxDrawLine3D(m1.x, m1.y, m1.z, m5.x, m5.y, m5.z, self.bounding_color, 3)
				dxDrawLine3D(m1.x, m1.y, m1.z, m3.x, m3.y, m3.z, self.bounding_color, 3)
				dxDrawLine3D(m2.x, m2.y, m2.z, m4.x, m4.y, m4.z, self.bounding_color, 3)
				dxDrawLine3D(m2.x, m2.y, m2.z, m6.x, m6.y, m6.z, self.bounding_color, 3)
				dxDrawLine3D(m4.x, m4.y, m4.z, m8.x, m8.y, m8.z, self.bounding_color, 3)
				dxDrawLine3D(m4.x, m4.y, m4.z, m3.x, m3.y, m3.z, self.bounding_color, 3)
				dxDrawLine3D(m7.x, m7.y, m7.z, m3.x, m3.y, m3.z, self.bounding_color, 3)
				dxDrawLine3D(m7.x, m7.y, m7.z, m5.x, m5.y, m5.z, self.bounding_color, 3)
				dxDrawLine3D(m7.x, m7.y, m7.z, m8.x, m8.y, m8.z, self.bounding_color, 3)
				dxDrawLine3D(m6.x, m6.y, m6.z, m8.x, m8.y, m8.z, self.bounding_color, 3)
				dxDrawLine3D(m6.x, m6.y, m6.z, m5.x, m5.y, m5.z, self.bounding_color, 3)	
			end

		end

	end

end

function mstu.selection:draw_selection2D()

	if self.draw_2d and self.enabled and getKeyState("mouse1") and isCursorShowing() then

		local x,y = getCursorPosition()
		x,y = x*sx, y*sy
		local width, height = x - self.draw_2d[1], y - self.draw_2d[2]

		dxDrawRectangle(self.draw_2d[1], self.draw_2d[2], width, height, tocolor(mstu.SETTING[3][1], mstu.SETTING[3][2], mstu.SETTING[3][3], self.rec_alpha))

		dxDrawLine(self.draw_2d[1], self.draw_2d[2],self.draw_2d[1]+width, self.draw_2d[2],tocolor(255,255,255,255), 1.0)
		dxDrawLine(self.draw_2d[1], self.draw_2d[2],self.draw_2d[1], self.draw_2d[2]+height,tocolor(255,255,255,255), 1.0)
		dxDrawLine(self.draw_2d[1], self.draw_2d[2]+height,self.draw_2d[1]+width, self.draw_2d[2]+height,tocolor(255,255,255,255), 1.0)
		dxDrawLine(self.draw_2d[1]+width, self.draw_2d[2],self.draw_2d[1]+width, self.draw_2d[2]+height,tocolor(255,255,255,255), 1.0)

		if getTickCount() - self.draw_2d.tick > mstu.SETTING[11] then
			self:update_2d_selection(x,y)
			self.draw_2d.tick = getTickCount()
		end

	end

end

function mstu.selection:update_2d_selection(x,y, streamed)

	local x,y = x,y
	if not (x and y) then
		x,y = getCursorPosition()
		x,y = x*sx, y*sy
	end

	local min_edge_x, max_edge_x = math.min(self.draw_2d[1], x), math.max(self.draw_2d[1], x)
	local min_edge_y, max_edge_y = math.min(self.draw_2d[2], y), math.max(self.draw_2d[2], y)

	for element in pairs(self.data.temp_elements) do
		self:unselect(element, true)
	end
	
	self.data.temp_elements = {}

	local pos1 = localPlayer:getPosition()
	local streamedIn
	if type(streamed)=="boolean" then
		streamedIn = streamed
	else
		streamedIn = true
	end

	if not (max_edge_x - min_edge_x < 3 and max_edge_y - min_edge_y < 3) then
		self:loopSelect(false, streamedIn, self.select_2d, min_edge_x, max_edge_x, min_edge_y, max_edge_y, pos1)
	end

end

function mstu.selection:select_2d(element, min_edge_x, max_edge_x, min_edge_y, max_edge_y, pos1, pos2, child)
	
	local pos = pos2 or edfGetPosition(element)
	local screenX, screenY = getScreenFromWorldPosition(pos.x, pos.y, pos.z)
	local elem_type = element:getType()

	if not pos2 then

		local model = element:getModel()
		local dist = model and engineGetModelLODDistance(model) or 250
		if getDistanceBetweenPoints3D(pos1.x, pos1.y, pos1.z, pos.x, pos.y, pos.z) > dist*1.85 then
			return false
		end

	end

	if screenX and screenY and screenX > min_edge_x and screenX < max_edge_x and screenY > min_edge_y and screenY < max_edge_y then

		local pos2 = pos2 or pos
		if (mstu.raytrace_state and mstu.raytrace_state == 2) or (not mstu.raytrace_state and mstu.SETTING[25] == 2) then
			self:select(element, true)
			return true
		elseif mstu.selection.types_with_parent[elem_type] then

			local hit,x,y,z, hitElement = processLineOfSight(pos1.x, pos1.y, pos1.z, pos2.x, pos2.y, pos2.z)
			if not hitElement or hitElement == element or hitElement:getParent() == element then
				self:select(element, true)
				return true
			end

		elseif isLineOfSightClear(pos1.x, pos1.y, pos1.z, pos2.x, pos2.y, pos2.z, true,true,true,true,false,false,false, child or element) then
			self:select(element, true)
			return true
		end

	end

	if not pos2 then

		if mstu.SETTING[7] == 1 and not skip and not self.types_with_parent[elem_type] then

			local corners = {}
			corners[1], corners[2], corners[3], corners[4], corners[5], corners[6], corners[7], corners[8] = getElementCorners(element)

			for k, corner in pairs(corners) do
				if corner and mstu.selection:select_2d(element, min_edge_x, max_edge_x, min_edge_y, max_edge_y, pos1, corner) then
					return true
				end
			end
	
			return false
		end

	end

	return false
end

function mstu.selection:draw_box3D()

	if self.mode == 4 and self.enabled and not (self.draw_3d and self.draw_3d[1] and self.draw_3d[1] == 2) then

		local x, y, z = getWorldPositionFromScreen(50)
	
		--draw cursor pos
		do
			dxDrawLine3D(x-1, y, z, x+1, y, z, tocolor(255,0,0,255), 3, false)
			dxDrawLine3D(x, y-1, z, x, y+1, z, tocolor(255,0,0,255), 3, false)
			dxDrawLine3D(x, y, z-1, x, y, z+1, tocolor(255,0,0,255), 3, false)
		end

	end

	if type(self.draw_3d) == "table" then

		if self.draw_3d[1] == 1 then

			if not self.point then
				self.point = {}
				self.point[1], self.point[2], self.point[3] = getWorldPositionFromScreen(50)
			end

			self.point[4], self.point[5], self.point[6] = getWorldPositionFromScreen(50)
			
		elseif self.point then

			local pos = localPlayer:getPosition()
			local px,py = getCursorPosition()
			if px then
				px, py = px*sx, py*sy
			else
				px, py = sx/2, sy/2
			end

			for k, edge in pairs(self.button_edges) do

				local dist_to_button = getDistanceBetweenPoints3D(pos.x, pos.y, pos.z, self.point[edge[1]], self.point[edge[2]], self.point[edge[3]])
				if (not self.hover or self.hover[1] == k) and dist_to_button < 300 then

					local color = self.hover and tocolor(math.max(mstu.SETTING[4][1]-65, 0), math.max(mstu.SETTING[4][2]-65, 0), math.max(mstu.SETTING[4][3]-65, 0), 255) or tocolor(math.max(mstu.SETTING[4][1]-25, 0), math.max(mstu.SETTING[4][2]-25, 0), math.max(mstu.SETTING[4][3]-25, 0), 255)
					local x, y, width, height = dxDrawImage3D(self.point[edge[1]], self.point[edge[2]], self.point[edge[3]], self.button_size, self.button_size, self.circle_tex, 0,0,0, color)
					local pressed = getKeyState("mouse1")

					if pressed and self.hover then

						self.point[edge[1]], self.point[edge[2]], self.point[edge[3]] = getWorldPositionFromScreen(self.hover[2])
						self.update = true
					
					elseif not self.hover and pressed and x and width and getDistanceBetweenPoints2D(x, y, px, py) < width*0.9 then

						self.hover = {k, dist_to_button}
						break

					elseif not pressed then

						self.hover = nil

					end

				end

			end

		end

		if (self.draw_3d[1] == 1 or self.update) and getTickCount() - self.draw_3d[2] > mstu.SETTING[12] then
			self:update_3d_selection()
		end

		if self.point and self.point[3] and self.point[6] then

			local box_color = tocolor(mstu.SETTING[4][1], mstu.SETTING[4][2], mstu.SETTING[4][3], 255)
			do
				dxDrawMaterialLine3D(self.point[1], self.point[2], self.point[3], self.point[4], self.point[2], self.point[3], self.texture, self.box_line_width, box_color)
				dxDrawMaterialLine3D(self.point[1], self.point[2], self.point[3], self.point[1], self.point[5], self.point[3], self.texture, self.box_line_width, box_color)
				dxDrawMaterialLine3D(self.point[1], self.point[2], self.point[3], self.point[1], self.point[2], self.point[6], self.texture, self.box_line_width, box_color)
				dxDrawMaterialLine3D(self.point[1], self.point[2], self.point[6], self.point[4], self.point[2], self.point[6], self.texture, self.box_line_width, box_color)
				dxDrawMaterialLine3D(self.point[1], self.point[2], self.point[6], self.point[1], self.point[5], self.point[6], self.texture, self.box_line_width, box_color)
				dxDrawMaterialLine3D(self.point[4], self.point[2], self.point[3], self.point[4], self.point[5], self.point[3], self.texture, self.box_line_width, box_color)
				dxDrawMaterialLine3D(self.point[4], self.point[2], self.point[3], self.point[4], self.point[2], self.point[6], self.texture, self.box_line_width, box_color)
				dxDrawMaterialLine3D(self.point[1], self.point[5], self.point[3], self.point[4], self.point[5], self.point[3], self.texture, self.box_line_width, box_color)
				dxDrawMaterialLine3D(self.point[1], self.point[5], self.point[3], self.point[1], self.point[5], self.point[6], self.texture, self.box_line_width, box_color)
				dxDrawMaterialLine3D(self.point[4], self.point[2], self.point[6], self.point[4], self.point[5], self.point[6], self.texture, self.box_line_width, box_color)
				dxDrawMaterialLine3D(self.point[1], self.point[5], self.point[6], self.point[4], self.point[5], self.point[6], self.texture, self.box_line_width, box_color)
				dxDrawMaterialLine3D(self.point[4], self.point[5], self.point[3], self.point[4], self.point[5], self.point[6], self.texture, self.box_line_width, box_color)
			end

			local h, rz, ry, rx, ht = (self.point[6]+self.point[3])/2, math.abs(self.point[6]-self.point[3]), (self.point[2]+self.point[5])/2, (self.point[1]+self.point[4])/2, math.abs(self.point[4]-self.point[1])
			local solid_color = tocolor(mstu.SETTING[4][1], mstu.SETTING[4][2], mstu.SETTING[4][3], self.rec_alpha)
			do
				dxDrawMaterialLine3D(self.point[1], self.point[2], h, self.point[1], self.point[5], h, self.texture, rz, solid_color, self.point[4], ry, h)
				dxDrawMaterialLine3D(self.point[4], self.point[2], h, self.point[4], self.point[5], h, self.texture, rz, solid_color, self.point[1], ry, h)
				dxDrawMaterialLine3D(self.point[1], self.point[2], h, self.point[4], self.point[2], h, self.texture, rz, solid_color, rz, self.point[5], h)
				dxDrawMaterialLine3D(self.point[1], self.point[5], h, self.point[4], self.point[5], h, self.texture, rz, solid_color, self.point[4], ry, h)
				dxDrawMaterialLine3D(rx, self.point[2], self.point[6], rx, self.point[5], self.point[6], self.texture, ht, solid_color, rx, ry, self.point[3])
				dxDrawMaterialLine3D(rx, self.point[2], self.point[3], rx, self.point[5], self.point[3], self.texture, ht, solid_color, rx, ry, self.point[6])
			end

		end		

	end

end

function mstu.selection:update_3d_selection(streamed)

	if type(self.point) == "table" and tonumber(self.point[1]) and tonumber(self.point[6]) then

		local point = {}
		point[1] = math.min(self.point[1], self.point[4])
		point[2] = math.min(self.point[2], self.point[5])
		point[3] = math.min(self.point[3], self.point[6])
		point[4] = math.max(self.point[1], self.point[4])
		point[5] = math.max(self.point[2], self.point[5])
		point[6] = math.max(self.point[3], self.point[6])

		for element in pairs(self.data.temp_elements) do
			self:unselect(element, true)
		end

		local radius = getDistanceBetweenPoints3D(point[1], point[2], point[3], point[4], point[5], point[6])/2
		local centre_pos = Vector3(point[1], point[2], point[3]) + Vector3(point[4]-point[1], point[5]-point[2], point[6]-point[3])/2
		local streamedIn
		if type(streamed)=="boolean" and radius > 25 then
			streamedIn = streamed
		else
			streamedIn = true
		end

		do
			self:loopSelect(false, streamedIn, self.select_3d, point, radius, centre_pos)
		end

	end
	
	if self.draw_3 and self.draw_3[2] then
		self.draw_3d[2] = getTickCount()
	end

	self.update = nil

end

function mstu.selection:select_3d(element, point, radius, centre_pos, pos2)

	local pos = pos2 or edfGetPosition(element)
	if pos.x > point[1] and pos.x < point[4] and pos.y > point[2] and pos.y < point[5] and pos.z > point[3] and pos.z < point[6] then

		self:select(element, true)
		return true

	elseif not pos2 then

		if mstu.SETTING[7] == 1 and not self.types_with_parent[element:getType()] then

			if getDistanceBetweenPoints3D(centre_pos.x, centre_pos.y, centre_pos.z, pos.x, pos.y, pos.z) > radius+200 then
				return false
			end
			
			local corners = {}
			corners[1], corners[2], corners[3], corners[4], corners[5], corners[6], corners[7], corners[8] = getElementCorners(element)

			for k, corner in pairs(corners) do
				if corner and mstu.selection:select_3d(element, point, false, false, corner) then
					return true
				end
			end
	
			return false
		end

	end

	return false
end

function mstu.selection:loopSelect(useCoroutine, streamed, fn, ...)

	if useCoroutine then

		localPlayer:setData("controlsBlocked", true)

		local total = 0
		for element_type in pairs(self.allowed_types) do
			if not self.type_restriction or self.type_restriction[element_type] and not (self.model_restriction and self.types_with_no_model[element_type]) then
				total = total + #getElementsByType(element_type, getResourceRootElement(getResourceFromName("editor_main")), streamed)
			end
		end
	
		self:updateProgressBar(0, total)
		self:setProgressBarTitle("Selecting...")

	end

	self.loopSelectCoroutine = coroutine.create(function(useCoroutine, streamed, fn, args)

		local dim = localPlayer:getDimension()
		local tick = getTickCount()
		local cCount = 0

		for element_type in pairs(self.allowed_types) do

			if not self.type_restriction or self.type_restriction[element_type] and not (self.model_restriction and self.types_with_no_model[element_type]) then

				for k, element in pairs(getElementsByType(element_type, getResourceRootElement(getResourceFromName("editor_main")), streamed)) do

					if streamed or element:getDimension() == dim then

						local model
						local parent = element:getParent()
						if parent and self.types_with_parent[parent:getType()] then
							element = nil
						elseif self.types_with_parent[element_type] and (not self.type_restriction or self.type_restriction[element_type]) then

							if self.model_restriction then

								if element_type == "spawnpoint" then
									model = tonumber(exports.edf:edfGetElementProperty(element, "vehicle"))
								elseif element_type == "racepickup" then
									local type = exports.edf:edfGetElementProperty(element, "type")
									model = (type == "nitro" and mstu.race_pickup_model.nitro) or (type == "repair" and mstu.race_pickup_model.repair) or (type == "vehiclechange" and mstu.race_pickup_model.vehiclechange)
								end

							end

						end

						if element and isElement(element) then	

							model = self.model_restriction and (model or element:getModel())

							if not self.model_restriction or (model and self.model_restriction.type == "Include" and self.model_restriction[model]) or (self.model_restriction.type == "Exclude" and not self.model_restriction[model]) then
								fn(self, element, unpack(args))
							end
						end

					end

					if useCoroutine then

						cCount = cCount + 1
						if getTickCount() - tick > 10 then
							self:updateProgressBar(cCount)
							setTimer(function() coroutine.resume(self.loopSelectCoroutine, useCoroutine, streamed, fn, args) end, 50, 1)
							coroutine.yield()
							tick = getTickCount()
						end

					end

				end

			end

		end
		
		if useCoroutine then
			self:updateProgressBar(false)
			localPlayer:setData("controlsBlocked", false)
		end

	end)
	coroutine.resume(self.loopSelectCoroutine, useCoroutine, streamed, fn, {...})

end

function mstu.selection:getDominatingType()

	if self:groupExists() then

		local array = {}
		for element, type in pairs(self.data.elements) do
			array[type] = array[type] and array[type] + 1 or 1
		end

		local max_value, dominating_type = -1, nil
		for type, value in pairs(array) do
			if value > max_value then
				dominating_type = type
				max_value = value
			end
		end

		return dominating_type
	end

	return false
end

function mstu.selection:getDominatingModel()

    if self:selectionExists() then

        local model_array = {}
        for element, type in pairs(self.data.elements) do
            if type == "object" and isElement(element) then
                local model = element:getModel()
                model_array[model] = model_array[model] and model_array[model] + 1 or 1
            end
        end

        local top, top_model = -1, nil
        for model, count in pairs(model_array) do
            if top < count then
                top = count
                top_model = model
            end
        end

        return top ~= -1 and top_model or false
    end

    return false
end

function mstu.selection:groupExists()
	return mstu.attachment and true or false
end

function mstu.selection:selectionExists()

	for element in pairs(self.data.elements) do
		if element and isElement(element) then
			return true
		end
	end

	return false
end

function mstu.selection:createGroup(clone, ignoreLargeGroup)
	
	if self.draw_3d then
        self:update_3d_selection(false)
        self:approve_selection()
        self.draw_3d = nil
        self.point = nil
    end

    local count = tableLength(self.data.elements)

	if count > 1 then

		if not self.data.hidden_group and not ignoreLargeGroup and count > mstu.SETTING[10] then
			guiSetVisible(mstu.gui.ask_selection.window[1], true)
			return "ask"
		elseif guiGetVisible(mstu.gui.ask_selection.window[1]) then
			guiSetVisible(mstu.gui.ask_selection.window[1], false)
		end

		if clone then
			mstu.attachment = attach:createClone(clone[1], clone[2]) --{[1] = objects, [2] = attach_properties}
		else
			mstu.attachment = attach:create(self.data.elements)
			mstu.pivot_reset()
		end

        self:selectGroup()

		self.enabled = false
		self.created = true
		self.mode = 0

		self:onAutoPreviewElementUpdate()
		
		if self.waitingForPreviewSelection and self.data.hidden_group then

			---@type any
			local att = mstu.attachment -- mesma tabela (anotação só para o diagnóstico)
			att.saved_transforms = {}
			att.last_transform = -1
			att.start_pivot = att.pivot

			for element in pairs(self.data.hidden_group) do
				if isElement(element) and not self.data.elements[element] then
					element:setDimension(209)
				end
			end

			self.waitingForPreviewSelection = nil

		end

		self.data.start_pos = self:getSavePos()
		mstu.undo_redo:insertAction("create_group", {shallowCopy(self.data.elements), shallowCopy(self.data.hidden_group)})

	else

		return false
		
    end

	return count
end

function mstu.selection:largeGroupCreate()

	self.data.hidden_group = {}
	for element, type in pairs(self.data.elements) do
		if isElement(element) then
			self.data.hidden_group[element] = type
		end
	end

	guiSetVisible(mstu.gui.ask_selection.window[1], false)
	self:destroyGroup(false, false, true)
	self.waitingForPreviewSelection = true
	exports.editor_gui:outputMessage("Group created, now select elements you want to see (at least 2!) or press "..mstu.SETTING[16]:upper().." to cancel", 50, 225, 50, 7500)
	mstu:enable_selecting(true)

end

function mstu.selection:destroyGroup(clone, skip_update, skip_largeGroup, skip_undo)

	--destroying shader is much faster than removing shader 1 by 1 from elements in loop
	self:createSelectShaders(false)
	self:createSelectShaders(true)

	for element, type in pairs(self.data.elements) do
		if self.marker_alpha[element] then
			self:applyAlpha(element)
		end
		local shader = mstu:assignMirrorEffect(element, mstu.mirror_normal_shaders)
		if shader then
			mstu.mirrorNormalShader[element] = shader
		end
	end

	local elements, count = self:getPosData(self.data.elements)
	if not skip_update and count > 1 and self.created then

		if not skip_largeGroup and self.data.hidden_group then
			self:joinLargeGroupToSelection(self.data.elements)
		end

		do
			triggerServerEvent("onSelectionPositionUpdate", localPlayer, elements, count, clone, getKeyState("lctrl"))
		end

		if not clone and not skip_undo then
			mstu.undo_redo:insertAction("destroy_group", {self.data.elements, self.data.hidden_group})
		end

	end

	self.solid_shader_elements = {}
	self.data.elements = {}
	self.data.temp_elements = {}
	self.data.properties_to_be_updated = nil
	self.marker_alpha = {}
	self.mode = -1
	self.waitingForPreviewSelection = nil
	self:reset_vars()

	if guiGetVisible(mstu.gui.ask_selection.window[1]) then
		guiSetVisible(mstu.gui.ask_selection.window[1], false)
	end

	if not clone then 
		mstu.pivot_reset()
		mstu.attachment = nil
		if not skip_largeGroup then
			self.data.hidden_group = nil
		end
	end
	attach.blip:setDimension(69)

	if mstu.gui.properties_showing then
		mstu:closeProperties()
	end

	self:onAutoPreviewElementUpdate()
	triggerEvent("onClientEditorBlockSelecting", root, false)

end

function mstu.selection:updateProgressBar(current, total)

	if not current then
		self.drawProgress = nil
		return
	elseif not self.drawProgress then
		self.drawProgress = getTickCount()
	end

	if total then
		self.progressBarTotal = total
	end

	self.progressbarProgress = math.min(current/self.progressBarTotal, 1)
	self.predictedProgress = math.floor((getTickCount()-self.drawProgress)/math.max(0.00001, self.progressbarProgress)/1000)

end

function mstu.selection:setProgressBarTitle(title)
	self.progressbarTitle = title
end

function mstu.selection:draw_progressBar()

	if self.drawProgress then

		local margin = sy*0.003
		dxDrawRectangle(sx/2-sy*0.25, sy*0.9, sy*0.5, sy*0.028, tocolor(100,50,5,255))
		dxDrawRectangle(sx/2-sy*0.25+margin, sy*0.9+margin, sy*0.5-margin*2, sy*0.028-margin*2, tocolor(200,100,15,255))
		dxDrawRectangle(sx/2-sy*0.25+margin, sy*0.9+margin, (sy*0.5-margin*2) * self.progressbarProgress, sy*0.028-margin*2, tocolor(255,185,75,255))
		dxDrawText(self.progressbarTitle or "", sx/2-sy*0.25, sy*0.94, sx/2-sy*0.25+sy*0.5, sy*0.8+sy*0.028, tocolor(255,255,255,255), 1, "bankgothic", "center", "center", false, false, false) 
		dxDrawText("(Time left: "..self.predictedProgress.." seconds)", sx/2-sy*0.25, sy*1.07, sx/2-sy*0.25+sy*0.5, sy*0.8+sy*0.028, tocolor(255,255,255,255), 0.7, "bankgothic", "center", "center", false, false, false) 

	elseif self.updateNotification then

		dxDrawText("Just a second...", sx/2-sy*0.25, sy*0.94, sx/2-sy*0.25+sy*0.5, sy*0.8+sy*0.028, tocolor(255,255,255,255), 1, "bankgothic", "center", "center", false, false, false) 
		if getTickCount() - self.updateNotification > 300 then

			if localPlayer:getData("controlsBlocked") then
				self.updateNotification = getTickCount()
			else
				self.updateNotification = nil
			end
			
		end

	end

end

function mstu.selection:joinLargeGroupToSelection(element_array)

	if not (mstu.attachment.saved_transforms and mstu.attachment.start_pivot) then
		return error("Failed updating hidden elements of the group")
	end

	localPlayer:setData("controlsBlocked", true)

	local fixed_hidden_group = {}
	local count = 0
	for element, type in pairs(self.data.hidden_group) do
		if isElement(element) and not element_array[element] then
			fixed_hidden_group[element] = type
			count = count + 1
		end
	end

	local totalIterations = #mstu.attachment.saved_transforms*count
	self:updateProgressBar(0, totalIterations)
	self:setProgressBarTitle("Updating...")

	---@type any
	local attachment = attach:create(fixed_hidden_group)
	attachment.pivot = mstu.attachment.start_pivot
	attachment.end_pivot = mstu.attachment.pivot
	attachment.saved_transforms = mstu.attachment.saved_transforms

	self.updateHiddenGroupCoroutine = coroutine.create(function(attachment)
			
		local tick = getTickCount()
		local cCount = 0
		for k, transform in pairs(attachment.saved_transforms) do

			local pivot = attachment.pivot + mstu.selection.pivot_offset
			for element,type in pairs(attachment.objects) do

				cCount = cCount + 1
				if isElement(element) then
					if mstu.selection.rotatable_types[type] then
						rotateElementAroundPivot(element, pivot, transform[1], transform[2], transform[3], type)
					else
						moveElementAroundPivot(element, pivot, transform[1], transform[2], transform[3])
					end
				end

				if getTickCount() - tick > 300 then
					self:updateProgressBar(cCount)
					setTimer(function() coroutine.resume(self.updateHiddenGroupCoroutine, attachment) end, 50, 1)
					coroutine.yield()
					tick = getTickCount()
				end

			end
		
			rotateElementAroundPivot(attachment.centre_object, pivot, transform[1], transform[2], transform[3])
			rotateElementAroundPivot(attachment.pivot_object, pivot, transform[1], transform[2], transform[3])

		end

		attachment:move(attachment.end_pivot-attachment.pivot)
		
		local elements = {}
		for element, type in pairs(fixed_hidden_group) do
			local px,py,pz = edfGetElementPosition(element)
			local rx,ry,rz = edfGetElementRotation(element)
			table.insert(elements, {element, px,py,pz, rx,ry,rz, type})
		end

		if self.data.properties_to_be_updated then
			self:updateProgressBar(0, tableLength(attachment.objects)*tableLength(self.data.properties_to_be_updated))
		end
		
		cCount = 0
		local dim = localPlayer:getDimension()
		for element in pairs(attachment.objects) do

			if self.data.properties_to_be_updated then
				
				for property, value in pairs(self.data.properties_to_be_updated) do

					cCount = cCount + 1
					exports.edf:edfSetElementProperty(element, property, value)

					if getTickCount() - tick > 300 then
						self:updateProgressBar(cCount)
						setTimer(function() coroutine.resume(self.updateHiddenGroupCoroutine, attachment) end, 50, 1)
						coroutine.yield()
						tick = getTickCount()
					end

				end

			end

			element:setDimension(dim)

		end

		self:updateProgressBar(false)
		self.updateNotification = getTickCount()

		do
			triggerServerEvent("onSelectionPositionUpdate", localPlayer, elements, count, false, getKeyState("lctrl"))
		end

		self.data.properties_to_be_updated = nil

	end)

	coroutine.resume(self.updateHiddenGroupCoroutine, attachment)

end

function mstu.selection:reset_vars()

	self.enabled = false
	self.action = nil
	self.point = nil
	self.created = nil
	self.previous_wand_element = nil
	self.draw_2d = nil
	self.draw_3d = nil
	self.get_position = nil
	self.count = nil

end

function mstu.selection:delete()

	if self:groupExists() and self.mode == 0 then
		triggerServerEvent("onElementDelete", localPlayer, self.data.elements)
		mstu.undo_redo:insertAction("delete", {self.data.elements, self.data.hidden_group})
		self:destroyGroup(false, false, false, true)
		exports.editor_gui:outputMessage("Group deleted", 50, 225, 50, 3500)
		return true
	end

	return false

end

function mstu.selection:clone()

	if self:groupExists() and self.mode == 0 then
		self:destroyGroup(true)
		return true
	end

	return false
end

function mstu.selection:selectClonedGroup(element_array, group_id)

	for k, element in pairs(element_array) do
		
		self:select(element)

		local children = element:getChildren()
		if children and children[2] and children[2]:getType() == "vehicle" then
			triggerEvent("doSetVehicleStatic", children[2])
			children[2]:setPosition(edfGetPosition(element))
		end
		
	end

	local count = self:createGroup({self.data.elements, mstu.attachment})
	if tonumber(count) then
		exports.editor_gui:outputMessage("Group cloned ("..count.." elements)", 50, 225, 50, 3500)
	end
	
end

function mstu.selection:setMode(mode)

	self.gui_mode = mode
	self.mode = mode
	mstu.gui.main_elements.gui_selector.posX = mstu.gui.main_elements.gui_selector.default + sy*0.067 * (mode-1)
	mstu.gui.main_elements.gui_selector.endX = mstu.gui.main_elements.gui_selector.default +sy*0.05 + sy*0.067 * (mode-1)
	krzyLib.dxSetEnabled(mstu.gui.wand_button, mode==1)

	if self.enabled then

		self:unselectGroup()
		self:approve_selection()
		self:reset_vars()
		mstu:enable_selecting(true)

	end

end

function mstu.selection:getData(element_array)

	if type(element_array) == "table" then

		local elements = {}
		for element, type in pairs(element_array) do
			if isElement(element) then
				local x,y,z = edfGetElementPosition(element)
				local rx,ry,rz = edfGetElementRotation(element)
				table.insert(elements, {element, x,y,z, rx,ry,rz, type})
			end
		end

		return elements

	elseif element_array and isElement(element_array) then

		local type = element_array:getType()
		if type then
			return self:getData({[element_array]=type})
		end

	end

	return false
end

function mstu.selection:getPosData(element_array)

	local elements, count = {}, 0
	for element, type in pairs(element_array) do

		if isElement(element) then
			local x,y,z = edfGetElementPosition(element)
			local rx,ry,rz = edfGetElementRotation(element)
			table.insert(elements, {element, x,y,z, rx,ry,rz, type})

			count = count + 1
		end

	end

	return elements, count
end

function mstu.selection:getSavePos()

	if self:groupExists() then

		local data_array = {}
		for element in pairs(self.data.elements) do

			local pos = edfGetPosition(element)
			local rot = edfGetRotation(element)
			do
				data_array[element] = {pos.x,pos.y,pos.z, rot.x,rot.y,rot.z}
			end
		
		end

		local pos1 = edfGetPosition(attach.centre_object)
		local rot1 = edfGetRotation(attach.centre_object)
		local pos2 = edfGetPosition(attach.pivot_object)
		local rot2 = edfGetRotation(attach.pivot_object)

		return {data_array, {pos1.x,pos1.y,pos1.z, rot1.x,rot1.y,rot1.z}, {pos2.x,pos2.y,pos2.z, rot2.x,rot2.y,rot2.z}}
	end

	return {}
end