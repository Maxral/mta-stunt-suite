--Visit: thecrewgaming.com
--copyright by Krzysztof


-----------------------------------

function round(number, decimals, method)
    decimals = decimals or 0
    local factor = 10 ^ decimals
    if (method == "ceil" or method == "floor") then return math[method](number * factor) / factor
    else return tonumber(("%."..decimals.."f"):format(number)) end
end

function dxDrawImage3D(x, y, z, width, height, src, rot, pix_x, pix_y, color, postGUI)
	
	local px, py = getScreenFromWorldPosition(x, y, z)
	if px == false then 
		return 
	end

	local camX, camY, camZ, tarX, tarY, tarZ = getCameraMatrix()
	local dx, dy, dz, dist = 0, nil, nil, nil
	dx = camX - x
	dy = camY - y
	dz = camZ - z
	dist = math.sqrt(dx*dx + dy*dy + dz*dz)
	width = width / (dist * 0.01)
	height = height / (dist * 0.01)
	px = px - width/2
    py = py - height/2
    
    do
        dxDrawImage(px, py, width, height, src, rot, pix_x, pix_y, color, postGUI)
    end

	return px, py, width, height
end

function getWorldPositionFromScreen(distFromCamera, center)

	local cx, cy, cz, lx, ly, lz = getCameraMatrix()
	local px,py
	if isCursorShowing() and not center then
		px, py = getCursorPosition()
		px, py = px*sx, py*sy
	else
		px, py = sx/2, sy/2
	end

	local tx, ty, tz = getWorldFromScreenPosition ( px, py, distFromCamera) --50 distance between a player and a world element
	if not tx then
		return false
	end

	local hit, wx, wy, wz = processLineOfSight (cx, cy, cz, tx, ty, tz)

	if hit then
		return wx, wy, wz
	end

	return tx, ty, tz
end

function getPositionFromElementOffset(element,offX,offY,offZ)
    local m = getElementMatrix ( element )  -- Get the matrix
    local x = offX * m[1][1] + offY * m[2][1] + offZ * m[3][1] + m[4][1]  -- Apply transform
    local y = offX * m[1][2] + offY * m[2][2] + offZ * m[3][2] + m[4][2]
    local z = offX * m[1][3] + offY * m[2][3] + offZ * m[3][3] + m[4][3]
    return Vector3(x, y, z)                               -- Return the transformed point
end

function getClosestElementByID(pos, id)

	local index = 0
	local closest_element = getElementByID(id, index)
	if not (closest_element and isElement(closest_element)) then
		return false
	end
	
	local pos2 = edfGetPosition(closest_element)
	local closest_pos = getDistanceBetweenPoints3D(pos.x,pos.y,pos.z, pos2.x,pos2.y,pos2.z)

	while index < 10 do

		index = index + 1
		local element = getElementByID(id, index)
		if element and isElement(element) then

			local pos2 = edfGetPosition(element)
			local closest_pos2 = getDistanceBetweenPoints3D(pos.x,pos.y,pos.z, pos2.x,pos2.y,pos2.z)
			if closest_pos2 < closest_pos then
				closest_pos = closest_pos2
				closest_element = element
			end

		else
			break
		end

	end

	return closest_element

end

function tableLength(array)

	local count = 0
	for _ in pairs(array) do 
		count = count + 1 
	end
	
	return count

end

function getIDinOrder(index)

	if not index then return false end
	if not idData then
		idData = {}
	end

	if not idData[index] then
		idData[index] = 0
	end

	idData[index] = idData[index] + 1

	return idData[index]

end

function getPointOnSphere(x,y,z, r, angleZ, angleY)

	local s = math.rad(angleZ)
	local t = math.rad(angleY)

	local dx = r * math.cos(s) * math.sin(t)
	local dy = r * math.sin(s) * math.sin(t)
	local dz = r * math.cos(t)

	return x+dx, y+dy, z+dz

end

function rotateX(rx, ry, rz, add)
	rx, ry, rz = convertRotationFromMTA(rx, ry, rz)
	rx = rx + add
	rx, ry, rz = convertRotationToMTA(rx, ry, rz)
	return rx, ry, rz
end

function rotateY(rx, ry, rz, add)
	return rx, ry + add, rz
end

function rotateZ(rx, ry, rz, add)
	ry = ry + 90
	rx, ry, rz = convertRotationFromMTA(rx, ry, rz)
	rx = rx - add
	rx, ry, rz = convertRotationToMTA(rx, ry, rz)
	ry = ry - 90
	return rx, ry, rz
end

function cos(deg)
	return math.cos(math.rad(deg))
end

function sin(deg)
	return math.sin(math.rad(deg))
end

-- XYZ euler rotation to YXZ euler rotation
function convertRotationToMTA(rx, ry, rz)
	rx, ry, rz = math.rad(rx), math.rad(ry), math.rad(rz)
	local sinX = math.sin(rx)
	local cosX = math.cos(rx)
	local sinY = math.sin(ry)
	local cosY = math.cos(ry)
	local sinZ = math.sin(rz)
	local cosZ = math.cos(rz)
	
	local newRx = math.asin(cosY * sinX)
	
	local newRy = math.atan2(sinY, cosX * cosY)
	
	local newRz = math.atan2(cosX * sinZ - cosZ * sinX * sinY,
		cosX * cosZ + sinX * sinY * sinZ)
	
	return math.deg(newRx), math.deg(newRy), math.deg(newRz)
end

-- YXZ rotation to XYZ rotation
function convertRotationFromMTA(rx, ry, rz)
	rx = math.rad(rx)
	ry = math.rad(ry)
	rz = math.rad(rz)
	
	local sinX = math.sin(rx)
	local cosX = math.cos(rx)
	local sinY = math.sin(ry)
	local cosY = math.cos(ry)
	local sinZ = math.sin(rz)
	local cosZ = math.cos(rz)
	
	return math.deg(math.atan2(sinX, cosX * cosY)), math.deg(math.asin(cosX * sinY)), math.deg(math.atan2(cosZ * sinX * sinY + cosY * sinZ,
		cosY * cosZ - sinX * sinY * sinZ))
end

function shallowCopy(orig)
    local orig_type = type(orig)
    local copy
    if orig_type == 'table' then
        copy = {}
        for orig_key, orig_value in pairs(orig) do
            copy[orig_key] = orig_value
        end
    else -- number, string, boolean, etc
        copy = orig
    end
    return copy
end

function deepCopy(orig)
    local orig_type = type(orig)
    local copy
    if orig_type == 'table' then
        copy = {}
        for orig_key, orig_value in next, orig, nil do
            copy[deepCopy(orig_key)] = deepCopy(orig_value)
        end
        setmetatable(copy, deepCopy(getmetatable(orig)))
    else -- number, string, boolean, etc
        copy = orig
    end
    return copy
end