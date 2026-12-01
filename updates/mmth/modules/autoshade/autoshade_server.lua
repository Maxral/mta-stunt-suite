-- Feel free to edit the resource, just don't forget to include credits :)

edf = exports.edf

autoShade = {}
autoShade.shades = {}

function getShadeCount()
	obj_i = 0
	for q,w in pairs(getElementsByType"object") do
		if getElementModel(w) == 3458 or getElementModel(w) == 8558 then -- IDs will be messed up, but at least unique... Well, most of them. lol
			obj_i = obj_i + 1
		end
	end
	return obj_i
end

function addShades(element,sides,elemid)
	if client then
		if element then
			if isElement(element) then
				if autoShade.shades[element] then
					for q,w in pairs(autoShade.shades[element]) do
						if w then
							if isElement(w) then
								destroyElement(w)
							end
						end
					end
				end
				-- LEFT
				autoShade.shades[element] = {}
				if sides["bal"] then
					autoShade.shades[element][1] = edf:edfCloneElement(element)
					local elementMatrix = element.matrix
					local viktorVektor = Vector3(0,1.0427426099777,-1.0366859436)
					local positionVector = elementMatrix.transformPosition(elementMatrix,viktorVektor)
					local shadeX,shadeY,shadeZ	= positionVector.x, positionVector.y, positionVector.z
					local shadeRX,shadeRY,shadeRZ = getElementRotation(element)
					local shadeRX,shadeRY,shadeRZ = rotateX(shadeRX,shadeRY,shadeRZ,270)
					edf:edfSetElementProperty(autoShade.shades[element][1],"model",elemid)
					edf:edfSetElementPosition(autoShade.shades[element][1], shadeX, shadeY, shadeZ)
					edf:edfSetElementRotation(autoShade.shades[element][1], shadeRX,shadeRY,shadeRZ)
					edf:edfSetElementProperty(autoShade.shades[element][1],"id","GXET: Shade (" .. getShadeCount() .. ")")
					setElementID(autoShade.shades[element][1],"GXET: Shade (" .. getShadeCount() .. ")")
				end
				-- RIGHT
				if sides["jobb"] then
					autoShade.shades[element][2] = edf:edfCloneElement(element)
					local elementMatrix = element.matrix
					local viktorVektor = Vector3(0,-1.0276000499725, -1.042857170105)
					local positionVector = elementMatrix.transformPosition(elementMatrix,viktorVektor)
					local shadeX,shadeY,shadeZ	= positionVector.x, positionVector.y, positionVector.z
					local shadeRX,shadeRY,shadeRZ = getElementRotation(element)
					local shadeRX,shadeRY,shadeRZ = rotateX(shadeRX,shadeRY,shadeRZ,90)
					edf:edfSetElementProperty(autoShade.shades[element][2],"model",elemid)
					edf:edfSetElementPosition(autoShade.shades[element][2], shadeX, shadeY, shadeZ)
					edf:edfSetElementRotation(autoShade.shades[element][2], shadeRX,shadeRY,shadeRZ)
					edf:edfSetElementProperty(autoShade.shades[element][2],"id","GXET: Shade (" .. getShadeCount() .. ")")
					setElementID(autoShade.shades[element][2],"GXET: Shade (" .. getShadeCount() .. ")")
				end
				-- BOTTOM
				if sides["alul"] then
					autoShade.shades[element][3] = edf:edfCloneElement(element)
					local elementMatrix = element.matrix
					local viktorVektor = Vector3(0,0.009341829456389, -2.0765142440796)
					local positionVector = elementMatrix.transformPosition(elementMatrix,viktorVektor)
					local shadeX,shadeY,shadeZ	= positionVector.x, positionVector.y, positionVector.z
					local shadeRX,shadeRY,shadeRZ = getElementRotation(element)
					local shadeRX,shadeRY,shadeRZ = rotateX(shadeRX,shadeRY,shadeRZ,180)
					edf:edfSetElementProperty(autoShade.shades[element][3],"model",elemid)
					edf:edfSetElementPosition(autoShade.shades[element][3], shadeX, shadeY, shadeZ)
					edf:edfSetElementRotation(autoShade.shades[element][3], shadeRX,shadeRY,shadeRZ)
					edf:edfSetElementProperty(autoShade.shades[element][3],"id","GXET: Shade (" .. getShadeCount() .. ")")
					setElementID(autoShade.shades[element][3],"GXET: Shade (" .. getShadeCount() .. ")")
				end
				-- BACK
				if sides["hatul"] then
					autoShade.shades[element][4] = edf:edfCloneElement(element)
					local elementMatrix = element.matrix
					local viktorVektor = Vector3(-18.671627044678,0.0048828125,-18.67325592041)
					local positionVector = elementMatrix.transformPosition(elementMatrix,viktorVektor)
					local shadeX,shadeY,shadeZ	= positionVector.x, positionVector.y, positionVector.z
					local shadeRX,shadeRY,shadeRZ = getElementRotation(element)
					local shadeRX,shadeRY,shadeRZ = rotateY(shadeRX,shadeRY,shadeRZ,270)
					edf:edfSetElementProperty(autoShade.shades[element][4],"model",elemid)
					edf:edfSetElementPosition(autoShade.shades[element][4], shadeX, shadeY, shadeZ)
					edf:edfSetElementRotation(autoShade.shades[element][4], shadeRX,shadeRY,shadeRZ)
					edf:edfSetElementProperty(autoShade.shades[element][4],"id","GXET: Shade (" .. getShadeCount() .. ")")
					setElementID(autoShade.shades[element][4],"GXET: Shade (" .. getShadeCount() .. ")")
				end
				-- FRONT
				if sides["elol"] then
					autoShade.shades[element][5] = edf:edfCloneElement(element)
					local elementMatrix = element.matrix
					local viktorVektor = Vector3(18.673532485962,0.0049999998882413,-18.67325592041)
					local positionVector = elementMatrix.transformPosition(elementMatrix,viktorVektor)
					local shadeX,shadeY,shadeZ	= positionVector.x, positionVector.y, positionVector.z
					local shadeRX,shadeRY,shadeRZ = getElementRotation(element)
					local shadeRX,shadeRY,shadeRZ = rotateY(shadeRX,shadeRY,shadeRZ,90)
					edf:edfSetElementProperty(autoShade.shades[element][5],"model",elemid)
					edf:edfSetElementPosition(autoShade.shades[element][5], shadeX, shadeY, shadeZ)
					edf:edfSetElementRotation(autoShade.shades[element][5], shadeRX,shadeRY,shadeRZ)
					edf:edfSetElementProperty(autoShade.shades[element][5],"id","GXET: Shade (" .. getShadeCount() .. ")")
					setElementID(autoShade.shades[element][5],"GXET: Shade (" .. getShadeCount() .. ")")
				end
				-- CRATE FRONT
				if sides["box_elol"] then
					autoShade.shades[element][6] = edf:edfCloneElement(element)
					local elementMatrix = element.matrix
					local viktorVektor = Vector3(17.64528465271,-0.00016043272626121,-3.595388412476)
					local positionVector = elementMatrix.transformPosition(elementMatrix,viktorVektor)
					local shadeX,shadeY,shadeZ	= positionVector.x, positionVector.y, positionVector.z
					local shadeRX,shadeRY,shadeRZ = getElementRotation(element)
					edf:edfSetElementProperty(autoShade.shades[element][6],"model",3798)
					edf:edfSetElementPosition(autoShade.shades[element][6], shadeX, shadeY, shadeZ)
					edf:edfSetElementRotation(autoShade.shades[element][6], shadeRX,shadeRY,shadeRZ)
					edf:edfSetElementProperty(autoShade.shades[element][6],"id","GXET: Shade [Crate] (" .. getShadeCount() .. ")")
					edf:edfSetElementProperty(autoShade.shades[element][6],"scale",2.55)
					setElementID(autoShade.shades[element][6],"GXET: Shade [Crate] (" .. getShadeCount() .. ")")
				end
				-- CRATE BACK
				if sides["box_hatul"] then
					autoShade.shades[element][7] = edf:edfCloneElement(element)
					local elementMatrix = element.matrix
					local viktorVektor = Vector3(-17.656122207642,-0.00016043272626121,-3.595388412476)
					local positionVector = elementMatrix.transformPosition(elementMatrix,viktorVektor)
					local shadeX,shadeY,shadeZ	= positionVector.x, positionVector.y, positionVector.z
					local shadeRX,shadeRY,shadeRZ = getElementRotation(element)
					edf:edfSetElementProperty(autoShade.shades[element][7],"model",3798)
					edf:edfSetElementPosition(autoShade.shades[element][7], shadeX, shadeY, shadeZ)
					edf:edfSetElementRotation(autoShade.shades[element][7], shadeRX,shadeRY,shadeRZ)
					edf:edfSetElementProperty(autoShade.shades[element][7],"id","GXET: Shade [Crate] (" .. getShadeCount() .. ")")
					edf:edfSetElementProperty(autoShade.shades[element][7],"scale",2.55)
					setElementID(autoShade.shades[element][7],"GXET: Shade [Crate] (" .. getShadeCount() .. ")")
				end
			end
		end
	end
end

addEvent("requestAutoShade",true)
addEventHandler("requestAutoShade",root,addShades)

-- Everything below is made by Arezu
-- I found this in AMT.

function rotateX(rx, ry, rz, add)
	rx, ry, rz = convertRotationFromMTA(rx, ry, rz)
	rx = rx + add
	rx, ry, rz = convertRotationToMTA(rx, ry, rz)
	return rx, ry, rz
end

function rotateY(rx, ry, rz, add)
	return rx, ry + add, rz
end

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

-- End of taken stuff