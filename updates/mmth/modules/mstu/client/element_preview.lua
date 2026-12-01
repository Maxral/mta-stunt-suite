--Visit: thecrewgaming.com
--copyright by Krzysztof


-----------------------------------

engineSetModelLODDistance(2221, 200) 
engineSetModelLODDistance(2222, 200) 
engineSetModelLODDistance(2223, 200) 

function mstu:showPreview(state)

    if state then

        exports.editor_gui:setGUIShowing(false)
        exports.editor_main:toggleEditorKeys()

        local cam = {getCameraMatrix()}
        mstu.old_editor_set = {
            cam = cam,
            dim = localPlayer:getDimension(),
            interior = getCameraInterior(),
            time = {getTime()},
            weather = getWeather()
        }

        localPlayer:setDimension(202)
        setPlayerHudComponentVisible("radar", false)
        setSkyGradient(112,112,112,112,112,112)
        setCameraInterior(14)
        
        if mstu.anim_state and mstu.anim_state == 0 then
            mstu:showHud(true)
        else
            mstu.anim_current_state = 1
        end

        mstu.libPreview = {
            radius = 125,
            currentRadius = 125,
            radiusMax = 300,
            radiusMin = 5,
            target = Vector3(100,100,1000)
        }

    else

        exports.editor_gui:setGUIShowing(true)
        exports.editor_main:toggleEditorKeys(true)

        setTime(mstu.old_editor_set.time[1], mstu.old_editor_set.time[2])
        setWeather(mstu.old_editor_set.weather)
        localPlayer:setDimension(mstu.old_editor_set.dim)
        showPlayerHudComponent("radar", true)
        resetSkyGradient()
        setCameraInterior(mstu.old_editor_set.interior)
        setCameraMatrix(mstu.old_editor_set.cam[1], mstu.old_editor_set.cam[2], mstu.old_editor_set.cam[3], mstu.old_editor_set.cam[4], mstu.old_editor_set.cam[5], mstu.old_editor_set.cam[6])
        mstu.old_editor_set = nil
        mstu:showHud()
    end
end

function mstu:previewOnRender()

    if self.old_editor_set then

        --camera movement
		local cursorX, cursorY = getCursorPosition()
		if cursorX and cursorY and self.libPreview.target then

            if not self.libPreview.angleZ or not self.libPreview.angleY then
                self.libPreview.angleZ = 45
                self.libPreview.angleY = 45
            end

			local ped = getLocalPlayer()
			local cx, cy, cz = getPointOnSphere(self.libPreview.target.x, self.libPreview.target.y, self.libPreview.target.z, self.libPreview.radius, self.libPreview.angleZ, self.libPreview.angleY)

            if getKeyState("mouse1") == true and not mstu.notInArea then
                    
				if not self.libPreview.p_cursorX or not self.libPreview.p_cursorY then
					self.libPreview.p_cursorX = cursorX
					self.libPreview.p_cursorY = cursorY
				end

				if self.libPreview.cursorTick  then
					self.libPreview.cursorTick = nil
				end

				local stepZ = self.libPreview.p_cursorX-cursorX
				local stepY = self.libPreview.p_cursorY-cursorY

				self.libPreview.angleZ = math.fmod(self.libPreview.angleZ+stepZ*sx/3, 360)
				self.libPreview.angleY = math.max(math.min(self.libPreview.angleY+stepY*sy/3, 179), 1)

				self.libPreview.p_cursorX = cursorX
				self.libPreview.p_cursorY = cursorY

			elseif self.libPreview.p_cursorX or self.libPreview.p_cursorY then

				self.libPreview.p_cursorX = nil
				self.libPreview.p_cursorY = nil

			end

			do
				setCameraMatrix(cx, cy, cz, self.libPreview.target.x, self.libPreview.target.y, self.libPreview.target.z)
			end

		end

		if self.libPreview.radius ~= self.libPreview.currentRadius then
			self.libPreview.radius = animTo(self.libPreview.radius, self.libPreview.currentRadius, math.min((self.libPreview.currentRadius-self.libPreview.radius)/5, 2))
		end

    end

end

function mstu:onPreviewKey(key, state)

    if self.old_editor_set then

        local speed = (getKeyState("lshift") and 15) or (getKeyState("lalt") and 1) or 7
		if key == "mouse_wheel_down" and self.libPreview.currentRadius < self.libPreview.radiusMax then
			self.libPreview.currentRadius = math.min(self.libPreview.currentRadius+speed, self.libPreview.radiusMax)
		elseif key == "mouse_wheel_up" and self.libPreview.currentRadius > self.libPreview.radiusMin then
			self.libPreview.currentRadius = math.max(self.libPreview.currentRadius-speed, self.libPreview.radiusMin)
		end

        return true
    end

    return false
end

function mstu:setElementPropertiesForPreview(element)

    element:setDimension(202)
    element:setInterior(14)
    element:setCollisionsEnabled(false)

end

function mstu:createPreviewElement(element, type, pos)

    local mirrorObject
    local pos = pos or Vector3()
    if type == "object" then

        mirrorObject = Object(element:getModel(), pos)
        mirrorObject:setScale(element:getScale())
        mirrorObject:setDoubleSided(true)
        mirrorObject:setCollisionsEnabled(false)

        return mirrorObject, true

    elseif type == "vehicle" then

        mirrorObject = Vehicle(element:getModel(), pos)
        mirrorObject:setFrozen(true)
        mirrorObject:setCollisionsEnabled(false)

    elseif type == "marker" then

        local alpha = element:getAlpha()
        mirrorObject = Marker(pos, getMarkerType(element), getMarkerSize(element), getMarkerColor(element))
        mirrorObject:setAlpha(math.max(255, alpha*2))

    elseif type == "ped" then

        mirrorObject = Ped(element:getModel(), pos)
        mirrorObject:setFrozen(true)

    elseif type == "racepickup" then

        local type = exports.edf:edfGetElementProperty(element, "type")
        local model = type and ((type == "nitro" and 2221) or (type == "repair" and 2222) or (type == "vehiclechange" and 2223))
        if model then
            mirrorObject = Object(model, pos)
            mirrorObject:setCollisionsEnabled(false)
        end

    elseif type == "spawnpoint" then

        local model = tonumber(element:getData("vehicle"))
        if model then
            mirrorObject = Vehicle(model, pos)
            mirrorObject:setFrozen(true)
            mirrorObject:setCollisionsEnabled(false)
        end

    end

    return mirrorObject
end