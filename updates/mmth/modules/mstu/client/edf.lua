
-- basic types list
local basicTypes = {
    "object","vehicle","marker","colshape","ped"
}

-- basic types lookup table
local isBasic = {}
for k, theType in ipairs(basicTypes) do
    isBasic[theType] = true
end

function edfGetHandle( edfElement )
    return getElementData(edfElement, "edf:handle") or false
end

--Returns an element's position, or its posX/Y/Z element data, or false
function edfGetPosition(element)

	if element then
		local pos
		if isBasic[getElementType(element)] then
			pos = element:getPosition()
		else
			local handle = edfGetHandle(element)
			if handle then
				pos = handle:getPosition()
			else
				pos = Vector3()
				pos.x = tonumber(getElementData(element,"posX"))
				pos.y = tonumber(getElementData(element,"posY"))
				pos.z = tonumber(getElementData(element,"posZ"))
			end
		end
		
		if pos  then
			return pos
		end
	end

	return false
end

--Returns an element's rotation, or its rotX/Y/Z element data, or false
function edfGetRotation(element, rot_type)
	local etype = getElementType(element)
	local rx, ry, rz
	if etype == "object" or etype == "vehicle" or etype == "player" or etype == "ped" then
		return element:getRotation(rot_type)
	else
		local handle = edfGetHandle(element)
		if handle then
			return handle:getRotation(rot_type, rot_type)
		else
			rx = tonumber(getElementData(element,"rotX"))
			ry = tonumber(getElementData(element,"rotY"))
			rz = tonumber(getElementData(element,"rotZ"))
		end
	end
	
	if rx and ry and rz then
		return Vector3(rx, ry, rz)
	else
		return false
	end
end

--Returns an element's rotation, or its rotX/Y/Z element data, or 0,0,0
function edfGetElementRotation(element, rot_type)
	local etype = getElementType(element)
	local rx, ry, rz
	if etype == "object" or etype == "vehicle" or etype == "player" or etype == "ped" then
		rx, ry, rz = getElementRotation(element, rot_type)
	else
		local handle = edfGetHandle(element)
		if handle then
			return getElementRotation(handle, rot_type)
		else
			rx = tonumber(getElementData(element,"rotX"))
			ry = tonumber(getElementData(element,"rotY"))
			rz = tonumber(getElementData(element,"rotZ"))
		end
	end
	
	if rx and ry and rz then
		return rx, ry, rz
	else
		return false
	end
end

--Returns an element's position, or its posX/Y/Z element data, or 0,0,0
function edfGetElementPosition(element)
	local px, py, pz

	if isBasic[getElementType(element)] then
		px, py, pz = getElementPosition(element)
	else
		local handle = edfGetHandle(element)
		if handle then
			return getElementPosition(handle)
		else
			px = tonumber(getElementData(element,"posX"))
			py = tonumber(getElementData(element,"posY"))
			pz = tonumber(getElementData(element,"posZ"))
		end
	end
	
	if px and py and pz then
		return px, py, pz
	else
		return false
	end
end