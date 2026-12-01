--Visit: thecrewgaming.com
--copyright by Krzysztof


-----------------------------------
attach = {}
attach.__index = attach

function attach:start()

    self.centre_object = Object(3000,0,0,0)
    self.centre_object:setDimension(69)

    self.pivot_object = Object(3000,0,0,0)
    self.pivot_object:setDimension(69)

    self.blip = Blip(0,0,0, 0, 2, 255, 255, 0, 255)
    self.blip:setDimension(69)

end

function attach:create(objects)

    if type(objects) ~= "table" then
        return false
    end

    local data = {}
    do
        data = setmetatable(data,{ __index = attach })
    end

    data.objects = objects
    data:updateBoundingBox()

    self.blip:setDimension(localPlayer:getDimension())
    self.blip:setPosition(data.pivot+mstu.selection.pivot_offset)

    return data
end

function attach:createClone(objects, attachment)

    if not attachment then
        return self:create()
    end

    attachment.objects = objects

    return attachment
end

function attach:rotate(x,y,z)

    if (x==0 and y==0 and z==0) or not self.pivot then
        return
    end

    local pivot = self.pivot + mstu.selection.pivot_offset
    for element,type in pairs(self.objects) do
        if isElement(element) then
            if mstu.selection.rotatable_types[type] then
                rotateElementAroundPivot(element, pivot, x,y,z, type)
            else
                moveElementAroundPivot(element, pivot, x,y,z)
            end
        end
    end

    rotateElementAroundPivot(self.centre_object, pivot, x,y,z)
    rotateElementAroundPivot(self.pivot_object, pivot, x,y,z)
    mstu.undo_redo:onPosChange()

end

function attach:move(x,y,z)

    local vector = x
    if x and not y then

        for element, type in pairs(self.objects) do

            if isElement(element) then

                local pos = edfGetPosition(element) + vector
                do
                    element:setPosition(pos)
                end
                
            end

        end

    elseif self.pivot then

        vector = Vector3(x,y,z) - self.pivot

        for element in pairs(self.objects) do

            if isElement(element) then

                local pos = edfGetPosition(element) + vector
                do
                    element:setPosition(pos)
                end

            end

        end

    end

    self.centre_object:setPosition(self.centre_object:getPosition() + vector)
    self.pivot_object:setPosition(self.pivot_object:getPosition() + vector)
    self.pivot = self.pivot + vector
    self.blip:setPosition(self.pivot)
    mstu.undo_redo:onPosChange()
    
end

function attach:updateBoundingBox()

    self.pivot, self.dimension = self:getPivotPositionCentreToObject(self.objects)
    self.radius = (self.dimension.x+self.dimension.y+self.dimension.z)/3
    self.ePos = Vector3( self.dimension.x/2, self.dimension.y/2, self.dimension.z/2)
    self.sPos = Vector3(-self.dimension.x/2,-self.dimension.y/2,-self.dimension.z/2)

    self.centre_object:setRotation(0,0,0)
    self.centre_object:setPosition(self.pivot)

    self.pivot_object:setRotation(0,0,0)
    self.pivot_object:setPosition(self.pivot+mstu.selection.pivot_offset)

    return self
end

--returns Vector3 centre_position, Vector3 bounding_dimensions
function attach:getPivotPositionCentreToObject(objects)

    local objects = objects or self.objects
    local min,max = {}, {}

    for element, type in pairs(objects) do

        if isElement(element) then

            local corner1, corner2, corner3, corner4, corner5, corner6, corner7, corner8 = getElementCorners(element, type)

            min.x = math.min(min.x or corner1.x, corner1.x, corner2.x, corner3.x, corner4.x, corner5.x, corner6.x, corner7.x, corner8.x)
            min.y = math.min(min.y or corner1.y, corner1.y, corner2.y, corner3.y, corner4.y, corner5.y, corner6.y, corner7.y, corner8.y)
            min.z = math.min(min.z or corner1.z, corner1.z, corner2.z, corner3.z, corner4.z, corner5.z, corner6.z, corner7.z, corner8.z)
            max.x = math.max(max.x or corner1.x, corner1.x, corner2.x, corner3.x, corner4.x, corner5.x, corner6.x, corner7.x, corner8.x)
            max.y = math.max(max.y or corner1.y, corner1.y, corner2.y, corner3.y, corner4.y, corner5.y, corner6.y, corner7.y, corner8.y)
            max.z = math.max(max.z or corner1.z, corner1.z, corner2.z, corner3.z, corner4.z, corner5.z, corner6.z, corner7.z, corner8.z)

        end
        
    end

	if tonumber(min.x) and tonumber(max.x) then

		local centre_pos = Vector3((max.x+min.x)/2, (max.y+min.y)/2, (max.z+min.z)/2)
		local dimensions = Vector3(max.x-min.x, max.y-min.y, max.z-min.z)

		return centre_pos, dimensions

	end

	return false

end

function getElementCorners(element, type)

    if type and mstu.selection.types_with_parent[type] then

        local children = element:getChildren()
        if type == "spawnpoint" then

            if children and children[1] then
                for k, child in pairs(children) do
                    local type = child:getType()
                    if type == "vehicle" then
                        element = child
                        break
                    end
                end
            end

        elseif type == "racepickup" then

            if children and children[1] then
                for k, child in pairs(children) do
                    local type = child:getType()
                    if type == "object" then
                        local model = child:getModel()
                        if model == mstu.race_pickup_model.nitro or model == mstu.race_pickup_model.repair or model == mstu.race_pickup_model.vehiclechange then
                            element = child
                            break
                        end
                    end
                end
            end

        end

    end

    local matrix = type and mstu.selection.types_with_parent[type] and Matrix(edfGetPosition(element), edfGetRotation(element)) or element:getMatrix()
    local ax,ay,az, bx,by,bz = getElementBoundingBox(element)

    local corner1 = matrix:transformPosition(Vector3(ax,ay,az))
    local corner2 = matrix:transformPosition(Vector3(ax,by,az))
    local corner3 = matrix:transformPosition(Vector3(bx,ay,az))
    local corner4 = matrix:transformPosition(Vector3(bx,by,az))
    local corner5 = matrix:transformPosition(Vector3(ax,ay,bz))
    local corner6 = matrix:transformPosition(Vector3(ax,by,bz))
    local corner7 = matrix:transformPosition(Vector3(bx,ay,bz))
    local corner8 = matrix:transformPosition(Vector3(bx,by,bz))

    return corner1, corner2, corner3, corner4, corner5, corner6, corner7, corner8
end