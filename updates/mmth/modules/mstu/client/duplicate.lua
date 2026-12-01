function mstu.duplicate_element1()

    local self = mstu.selection

    self.duplicate1, self.duplicate_pivot1, count = self:getDuplicateArray()
    if self.duplicate1 and count then
        mstu.gui.duplicate_elements.duplicate1.text = "1. #00ff00Group A ("..count..")"
    else

        local element = exports.editor_main:getSelectedElement()
        if element and isElement(element) then

            local type = element:getType()
            if type and self.allowed_types[type] then

                local model = tonumber(element:getModel())

                self.duplicate1, self.duplicate_pivot1 = element, {element:getPosition(), element:getRotation(), "single"}

                local id = element:getID()
                local id_index1 = pregMatch(id, ".*\\((\\d+)\\)$", 0, 1)
                id_index1 = id_index1 and tonumber(id_index1[1])

                mstu.gui.duplicate_elements.duplicate1.text = "1. #00ff00"..((type == "object" and getObjectNameFromModel(model)) or type..(model and ":"..model or ""))
                if id_index1 then
                    mstu.gui.duplicate_elements.duplicate1.text = mstu.gui.duplicate_elements.duplicate1.text.." ("..id_index1..")"
                elseif string.find(id, "MSTU_") then
                    local this_index = pregMatch(id, ".*:.*:(\\d+):\\d+", 0, 1)
                    local last_index = pregMatch(id, ".*:\\d+:(\\d+)", 0, 1)
                    this_index, last_index = this_index[1], tonumber(last_index[1])
                    if this_index and last_index then
                        mstu.gui.duplicate_elements.duplicate1.text = mstu.gui.duplicate_elements.duplicate1.text.." ("..this_index..":"..last_index..")"
                    end
                end

            else
                return exports.editor_gui:outputMessage("This element type isn't supported", 225, 225, 50, 3500)
            end

        else
            mstu.gui.duplicate_elements.duplicate1.text = "1. Empty"
            self.duplicate1 = nil
            
            return exports.editor_gui:outputMessage("Firstly select element/s", 225, 225, 50, 3500)
        end

    end

    mstu:refreshDuplicatePreview()

end

function mstu.duplicate_element2()
    
    local self = mstu.selection
    
    self.duplicate2, self.duplicate_pivot2, count = self:getDuplicateArray()
    if self.duplicate2 and count then
        mstu.gui.duplicate_elements.duplicate2.text = "2. #00ff00Group B ("..count..")"
    else

        local element = exports.editor_main:getSelectedElement()
        if element and isElement(element) then

            local type = element:getType()
            if type and self.allowed_types[type] then

                local model = tonumber(element:getModel())

                self.duplicate2, self.duplicate_pivot2 = element, {element:getPosition(), element:getRotation(), "single"}

                local id = element:getID()
                local id_index1 = pregMatch(id, ".*\\((\\d+)\\)$", 0, 1)
                id_index1 = id_index1 and tonumber(id_index1[1])

                mstu.gui.duplicate_elements.duplicate2.text = "2. #00ff00"..((type == "object" and getObjectNameFromModel(model)) or type..(model and ":"..model or ""))
                if id_index1 then
                    mstu.gui.duplicate_elements.duplicate2.text = mstu.gui.duplicate_elements.duplicate2.text.." ("..id_index1..")"
                elseif string.find(id, "MSTU_") then
                    local this_index = pregMatch(id, ".*:.*:(\\d+):\\d+", 0, 1)
                    local last_index = pregMatch(id, ".*:\\d+:(\\d+)", 0, 1)
                    this_index, last_index = this_index[1], tonumber(last_index[1])
                    if this_index and last_index then
                        mstu.gui.duplicate_elements.duplicate2.text = mstu.gui.duplicate_elements.duplicate2.text.." ("..this_index..":"..last_index..")"
                    end
                end

            else
                return exports.editor_gui:outputMessage("This element type isn't supported", 225, 225, 50, 3500)
            end

        else
            mstu.gui.duplicate_elements.duplicate2.text = "1. Empty"
            self.duplicate2 = nil
            return exports.editor_gui:outputMessage("Firstly select element/s", 225, 225, 50, 3500)
        end

    end

    mstu:refreshDuplicatePreview()

end

function mstu.showDuplicate()
    
    if mstu.gui.enableDxWindow(mstu.gui.duplicate_elements) then
        mstu.gui:closeSubWindows("duplicate")
    end

end

function mstu.duplicate_close()
    mstu.gui.enableDxWindow(mstu.gui.duplicate_elements, false)
    mstu:destroyDuplicatePreviewElements()
end

function mstu.duplicate()
    mstu.selection:duplicate()
end

function mstu.selection:getDuplicateArray()

    if not self:selectionExists() then
        return false
    end

    local duplicate_array = {}
    local count = 0
    for element, type in pairs(self.data.elements) do
        if element and isElement(element) then
            duplicate_array[element] = type
			count = count + 1
		end
    end

    if count < 2 then
        return false
    end   
	
	local pivot = {mstu.attachment and mstu.attachment.pivot and mstu.attachment.pivot+(mstu.selection.pivot_offset or Vector3()) or attach:getPivotPositionCentreToObject(self.data.elements), attach.centre_object:getRotation()}
    self:destroyGroup()

    return duplicate_array, pivot, count
end

function mstu.selection:duplicate()

    if mstu:refreshDuplicatePreview(true) == false then
        return
    end

    if #mstu.duplicate_preview_elements == 0 then
        return exports.editor_gui:outputMessage("No elements to be duplicated", 225, 225, 50, 3500)
    end

    local data_array = {}
    for k, element in pairs(mstu.duplicate_preview_elements) do

        local parent = element and mstu.duplicate_parent_elements[element]
        if isElement(element) and parent and isElement(parent) then

            local px,py,pz = getElementPosition(element)
            local rx,ry,rz = getElementRotation(element)

            table.insert(data_array, {parent, px,py,pz, rx,ry,rz, parent:getType()})
            
        end

    end

    do
        mstu:destroyDuplicatePreviewElements()
        triggerServerEvent("onSelectionDuplicate", localPlayer, data_array, "duplicate")
        exports.editor_gui:outputMessage("Elements duplicated", 50, 225, 50, 3500)
    end
    
end

function mstu.selection:getDuplicateData()

    if self.duplicate1 and self.duplicate2 and self.duplicate_pivot1 and self.duplicate_pivot2 then

        local copies = tonumber(mstu.gui.duplicate_elements.copies.text)
        if not copies or copies < 1 then
            return 1
        end
        copies = math.ceil(copies)

        if self.duplicate_pivot1[3] and self.duplicate_pivot1[3] == "single" and isElement(self.duplicate1) then
            self.duplicate_pivot1 = {edfGetPosition(self.duplicate1), edfGetRotation(self.duplicate1), "single"}
        end

        if self.duplicate_pivot2[3] and self.duplicate_pivot2[3] == "single" and isElement(self.duplicate2) then
            self.duplicate_pivot2 = {edfGetPosition(self.duplicate2), edfGetRotation(self.duplicate2), "single"}
        end  

        local duplicate_type = mstu.gui.duplicate_elements.duplicate_type:getSelectedIndex()
        local pos_offset, rot_offset
        if duplicate_type == 1 then
            pos_offset = (self.duplicate_pivot2[1] - self.duplicate_pivot1[1]) * 2
            rot_offset = mstu.gui.duplicate_elements.linear:getSelectedIndex() == 1 and Vector3() or (self.duplicate_pivot2[2] - self.duplicate_pivot1[2]) * 2
        else
            pos_offset = (self.duplicate_pivot2[1] - self.duplicate_pivot1[1]) / (copies+1)
            rot_offset = mstu.gui.duplicate_elements.linear:getSelectedIndex() == 1 and Vector3() or (self.duplicate_pivot2[2] - self.duplicate_pivot1[2]) / (copies+1)
        end

        return {self:getData(self.duplicate1), self:getData(self.duplicate2), self.duplicate_pivot1[1], self.duplicate_pivot2[1]}, pos_offset, rot_offset, duplicate_type, copies
    else

        return 2

    end

end

function mstu.duplicateEditChange(DX)

    if DX.ID == mstu.gui.duplicate_elements.copies.ID then
        mstu:refreshDuplicatePreview()
    end

end

function mstu:refreshDuplicatePreview(force)

    if mstu.hide_duplicate_preview and force ~= true then
        return false
    end
        
    local duplicate, pos_offset0, rot_offset0, duplicate_type, copies = self.selection:getDuplicateData()
    if duplicate and pos_offset0 and rot_offset0 then

        local dim = localPlayer:getDimension()

        self:destroyDuplicatePreviewElements()
        self.duplicate_preview_elements = {}
        self.duplicate_parent_elements = {}
        
        for k=1, copies do

            local data_array, pos_offset, rot_offset = mstu:getDuplicateParams(duplicate_type, duplicate, pos_offset0, rot_offset0, k, copies)

            for l, data in pairs(data_array) do

                if isElement(data[1]) then

                    local pos = edfGetPosition(data[1]) + pos_offset
                    local rot = edfGetRotation(data[1])

                    local preview_element = self:createPreviewElement(data[1], data[8], pos)
                    if preview_element and isElement(preview_element) then
                        preview_element:setDimension(dim)
                        preview_element:setRotation(rot)
                        self.duplicate_parent_elements[preview_element] = data[1]

                        local axis = pregMatch(data[1].id, "Mirror(.)", 0, 1)
                        if data[8] == "object" and data[1].id and string.find(data[1].id, "Mirror.") then
                            local axis = pregMatch(data[1].id, "Mirror(.)", 0, 1)
                            if axis and axis[1] then
                                local axis = axis[1]:lower()
                                if mstu.mirror_shaders[axis] then
                                    engineApplyShaderToWorldTexture(mstu.mirror_shaders[axis], "*", preview_element)
                                end
                            end
                        else
                            engineApplyShaderToWorldTexture(self.previewShader, "*", preview_element)
                        end

                        if self.selection.rotatable_types[data[8]] then
                            rotateElementAroundPivot(preview_element, duplicate[(k+1)%2+3], rot_offset.x,rot_offset.y,rot_offset.z, data[8])
                        else
                            moveElementAroundPivot(preview_element, duplicate[(k+1)%2+3], rot_offset.x,rot_offset.y,rot_offset.z)
                        end

                        table.insert(self.duplicate_preview_elements, preview_element)
                    end

                end

            end
            
        end

    elseif force == true then

        if tonumber(duplicate) then
            if duplicate == 1 then
                exports.editor_gui:outputMessage("Specify number of copies", 225, 225, 50, 3500)
            elseif duplicate == 2 then
                exports.editor_gui:outputMessage("Pick 2 groups to be duplicated", 225, 225, 50, 3500)
            end
        end

        return false
    end

end

function mstu:getDuplicateParams(duplicate_type, duplicate, pos_offset0, rot_offset0, k, copies)

    if duplicate_type%2 == 1 then

        local off = (k%2 == 0 and k or k+1)/2

        return duplicate[(k+1)%2+1], pos_offset0 * off, rot_offset0 * off
    else

        local off = k

        if k%2 == 1 then
            return duplicate[(k+2)%2+1], pos_offset0 * off - (duplicate[4]-duplicate[3]), rot_offset0 * off - rot_offset0*(copies+1)
        else
            return duplicate[(k+2)%2+1], pos_offset0 * off, rot_offset0 * off
        end

    end
    
end

function mstu:destroyDuplicatePreviewElements()

    if self.duplicate_preview_elements then
        for k, element in pairs(self.duplicate_preview_elements) do
            if isElement(element) then
                element:destroy()
            end
        end
    end

end

function mstu:duplicateTypeSwitch(DX)

    if DX.ID == self.gui.duplicate_elements.duplicate_type.ID or DX.ID == self.gui.duplicate_elements.linear.ID then
        self:refreshDuplicatePreview()
    end

end

function mstu.displayDuplicatePreview()

    mstu.hide_duplicate_preview = not mstu.hide_duplicate_preview
    if mstu.hide_duplicate_preview then
        mstu.gui.duplicate_elements.eye.color = {155,155,155,255}
        mstu:destroyDuplicatePreviewElements()
    else
        mstu.gui.duplicate_elements.eye.color = {70,70,155,255}
        mstu:refreshDuplicatePreview()
    end

end