local ENT = ENT
local dvd = DecentVehicleDestination
local TurnOnLights = dvd and dvd.CVars.TurnOnLights or nil
local LIGHTLEVEL = {
	NONE = 0,
	RUNNING = 1,
	HEADLIGHTS = 2,
	ALL = 3,
}

local function GetPhoton2Siren(vehicle)
	local pc = vehicle:GetPhotonControllerFromAncestor()
    if IsValid(pc) and pc.CurrentProfile.Siren then
		local sirenname = pc.CurrentProfile.Siren[1]
		local siren = Photon2.GetSiren( sirenname )
		return siren
    end
end

function ENT:GetMaxSteeringAngle()
	if self.v.IsScar then
		return self.v.MaxSteerForce * 3 -- Obviously this is not actually steering angle
	elseif self.v.IsSimfphyscar then
		return self.v.VehicleData.steerangle
	else
		local mph = self.v:GetSpeed()
		if mph < self.SteeringSpeedFast then
			return Lerp((mph - self.SteeringSpeedSlow)
			/ (self.SteeringSpeedFast - self.SteeringSpeedSlow),
			self.SteeringAngleSlow, self.SteeringAngleFast)
		else
			return Lerp((mph - self.SteeringSpeedFast)
			/ (self.BoostSpeed - self.SteeringSpeedFast),
			self.SteeringAngleFast, self.SteeringAngleBoost)
		end
	end
end

local TRACE_FILTER_LIFETIME = 0.5

local function isRemoved(part)
	return isentity(part) and not IsValid(part)
end

function ENT:GetTraceFilter()
	local cached = self._traceFilter
	if cached and self._traceFilterVehicle == self.v and CurTime() < self._traceFilterExpires then
		local intact = true

		for i = 1, #cached do
			if isRemoved(cached[i]) then intact = false break end
		end

		if intact then return cached end
	end

	local parts = table.Add({self, self.v}, constraint.GetAllConstrainedEntities(self.v))
	if self.v.IsScar then
		table.Add(parts, self.v.Seats or {})
		table.Add(parts, self.v.Wheels)
		table.Add(parts, self.v.StabilizerProp)
	elseif self.v.IsSimfphyscar then
		table.Add(parts, self.v.VehicleData.filter)
	else
		table.Add(parts, self.v:GetChildren())
	end

	local filter = {}
	for _, part in ipairs(parts) do
		if not isRemoved(part) then filter[#filter + 1] = part end
	end

	self._traceFilter = filter
	self._traceFilterVehicle = self.v
	self._traceFilterExpires = CurTime() + TRACE_FILTER_LIFETIME

	return filter
end

function ENT:HasPursuitTechHazardAhead(forward, distance)
	if not IsValid(self.v) then return false end

	local direction = Vector(forward.x, forward.y, 0)
	if direction:LengthSqr() == 0 then return false end
	direction:Normalize()

	local vehiclePosition = self.v:GetPos()
	local forwardRange = (self.v.length or 120) * 0.5 + 10 + distance
	local lateralRange = 100

	for _, hazard in ipairs(ents.FindInSphere(vehiclePosition, forwardRange + lateralRange)) do
		local class = hazard:GetClass()
		if class ~= "entity_uvspikestrip" and class ~= "entity_uvstunmine" then continue end

		local offset = hazard:GetPos() - vehiclePosition
		if math.abs(offset.z) > 80 then continue end

		local aheadDistance = offset:Dot(direction)
		if aheadDistance < 0 or aheadDistance > forwardRange then continue end

		local lateralOffset = offset - direction * aheadDistance
		if lateralOffset:Length2DSqr() <= lateralRange * lateralRange then
			return true
		end
	end

	return false
end

function ENT:GetRunningLights()
	if self.v.IsScar then
		return self.v:GetNWBool "HeadlightsOn"
	elseif self.v.IsSimfphyscar then
		return self.SimfphysRunningLights
	elseif self.v.LVS or self.v.LVS_GUNNER then
        local lh = isfunction(self.v.GetLightsHandler) and self.v:GetLightsHandler()
        return isfunction(self.v.HasFogLights) and self.v:HasFogLights()
           and IsValid(lh) and lh:GetFogActive()
	elseif vcmod_main
	and isfunction(self.v.VC_getStates) then
		local states = self.v:VC_getStates()
		return istable(states) and states.RunningLights
	elseif Photon2
    and isfunction(vehicle.GetPhotonControllerFromAncestor) then
        local pc = self.v:GetPhotonControllerFromAncestor()
        if IsValid(pc) and on then
            pc:SetChannelMode("Vehicle.Lights", "AUTO")
        end
	end
end

function ENT:GetFogLights()
	if self.v.IsScar then
		return self.v:GetNWBool "HeadlightsOn"
	elseif self.v.IsSimfphyscar then
		return self.SimfphysFogLights
	elseif vcmod_main
	and isfunction(self.v.VC_getStates) then
		local states = self.v:VC_getStates()
		return istable(states) and states.FogLights
	end
end

function ENT:GetLights(highbeams)
	if self.v.IsScar then
		return self.v:GetNWBool "HeadlightsOn"
	elseif self.v.IsSimfphyscar then
		return Either(highbeams, self.v.LampsActivated, self.v.LightsActivated)
	elseif self.v.LVS or self.v.LVS_GUNNER then
        local lh = isfunction(self.v.GetLightsHandler) and self.v:GetLightsHandler()
        if not (IsValid(lh) and lh:GetActive()) then return false end
        if highbeams then
            return isfunction(self.v.HasHighBeams) and self.v:HasHighBeams() and lh:GetHighActive()
        else
            return lh:GetActive()
        end
	elseif vcmod_main
	and isfunction(self.v.VC_getStates) then
		local states = self.v:VC_getStates()
		return istable(states) and Either(highbeams, states.HighBeams, states.LowBeams)
	elseif Photon2
    and isfunction(vehicle.GetPhotonControllerFromAncestor) then
        local pc = self.v:GetPhotonControllerFromAncestor()
        if IsValid(pc) then
            return pc:GetChannelMode("Vehicle.Lights") ~= "HEADLIGHTS"
        end
	elseif Photon
	and isfunction(self.v.ELS_Illuminate) then
		return self.v:ELS_Illuminate()
	end
end

function ENT:GetTurnLight(left)
	if self.v.IsScar then -- Does SCAR have turn lights?
	elseif self.v.IsSimfphyscar then
		return Either(left, self.TurnLightLeft, self.TurnLightRight)
	elseif vcmod_main
	and isfunction(self.v.VC_getStates) then
		local states = self.v:VC_getStates()
		return istable(states) and Either(left, states.TurnLightLeft, states.TurnLightRight)
	elseif Photon
	and isfunction(self.v.CAR_TurnLeft)
	and isfunction(self.v.CAR_TurnRight) then
		return Either(left, self.v:CAR_TurnLeft(), self.v:CAR_TurnRight())
	end
end

function ENT:GetHazardLights()
	if self.v.IsScar then
	elseif self.v.IsSimfphyscar then
		return self.HazardLights
	elseif vcmod_main
	and isfunction(self.v.VC_getStates) then
		local states = self.v:VC_getStates()
		return istable(states) and states.HazardLights
	elseif Photon
	and isfunction(self.v.CAR_Hazards) then
		return self.v:CAR_Hazards()
	end
end

function ENT:GetELS(v)
	local vehicle = v or self.v
	if not (IsValid(vehicle) and vehicle:IsVehicle()) then return end
	if vehicle.IsScar then
		return vehicle.SirenIsOn
	elseif vehicle.IsSimfphyscar then
		return vehicle:GetEMSEnabled()
	elseif vehicle.LVS or vehicle.LVS_GUNNER then
        return isfunction(vehicle.GetSirenMode) and vehicle:GetSirenMode() >= 0
    elseif vehicle.IsGlideVehicle then
        return vehicle:GetSirenState() >= 1
	elseif Photon2
    and isfunction(vehicle.GetPhotonControllerFromAncestor) then
        local pc = self.v:GetPhotonControllerFromAncestor()
        if IsValid(pc) then
            return pc:GetChannelMode("Emergency.Warning") ~= "OFF"
        end
	elseif Photon and not GetConVar("unitvehicle_vcmodelspriority"):GetBool()
	and isfunction(self.v.ELS_Siren)
	and isfunction(self.v.ELS_Lights) then
		return self.v:ELS_Siren() and self.v:ELS_Lights()
	elseif vcmod_main and vcmod_els
	and isfunction(vehicle.VC_getELSLightsOn) then
		return vehicle:VC_getELSLightsOn()
	end
end

function ENT:GetELSSound(v)
	local vehicle = v or self.v
	if not (IsValid(vehicle) and vehicle:IsVehicle()) then return end
	if vehicle.IsScar then
		return vehicle.SirenIsOn
	elseif vehicle.IsSimfphyscar then
		return vehicle.ems and vehicle.ems:IsPlaying()
	elseif vehicle.LVS or vehicle.LVS_GUNNER then
        return isfunction(vehicle.GetSirenMode) and vehicle:GetSirenMode() >= 0
    elseif vehicle.IsGlideVehicle then
        return vehicle:GetSirenState() == 2
	elseif Photon2
    and isfunction(vehicle.GetPhotonControllerFromAncestor) then
        local pc = self.v:GetPhotonControllerFromAncestor()
        if IsValid(pc) then
            return pc:GetChannelMode("Emergency.Siren") ~= "OFF"
        end
	elseif Photon and not GetConVar("unitvehicle_vcmodelspriority"):GetBool()
	and isfunction(self.v.ELS_Siren) then
		return self.v:ELS_Siren()
	elseif vcmod_main and vcmod_els
	and isfunction(vehicle.VC_getELSSoundOn)
	and isfunction(vehicle.VC_getStates) then
		local states = vehicle:VC_getStates()
		return vehicle:VC_getELSSoundOn() or istable(states) and states.ELS_ManualOn
	end
end

function ENT:GetHorn(v)
	local vehicle = v or self.v
	if not (IsValid(vehicle) and vehicle:IsVehicle()) then return end
	if self.v.IsGlideVehicle then
		return vehicle:GetIsHonking()
	elseif vehicle.IsScar then
		return vehicle.Horn:IsPlaying()
	elseif vehicle.IsSimfphyscar then
		return vehicle.HornKeyIsDown
	elseif vehicle.LVS or vehicle.LVS_GUNNER then
        return IsValid(vehicle.HornSound) and vehicle.HornSound:IsPlaying()
	elseif Photon2
    and isfunction(vehicle.GetPhotonControllerFromAncestor) then
        local pc = self.v:GetPhotonControllerFromAncestor()
        if IsValid(pc) then
            return pc:GetChannelMode("Emergency.SirenOverride") == "AIR"
        end
	elseif Photon and not GetConVar("unitvehicle_vcmodelspriority"):GetBool()
	and isnumber(EMV_HORN)
	and isfunction(vehicle.ELS_Horn) then
		return vehicle:GetDTBool(EMV_HORN)
	elseif vcmod_main
	and isfunction(vehicle.VC_getStates) then
		local states = vehicle:VC_getStates()
		return istable(states) and states.HornOn
	end
end

function ENT:GetLocked(v)
	local vehicle = v or self.v
	if not (IsValid(vehicle) and vehicle:IsVehicle()) then return end
	if vehicle.IsScar then
		return vehicle:IsLocked()
	elseif vehicle.IsSimfphyscar then
		return vehicle.VehicleLocked
	elseif vcmod_main
	and isfunction(vehicle.VC_isLocked) then
		return vehicle:VC_isLocked()
	else
		return tonumber(vehicle:GetKeyValues().VehicleLocked) ~= 0
	end
end

function ENT:GetEngineStarted(v)
	local vehicle = v or self.v
	if not (IsValid(vehicle) and vehicle:IsVehicle()) then return end
	if vehicle.IsScar then
		return vehicle.IsOn
	elseif vehicle.IsSimfphyscar then
		return vehicle:EngineActive()
	else
		return vehicle:IsEngineStarted()
	end
end

function ENT:SetRunningLights(on)
	local lightlevel = TurnOnLights:GetInt()
	on = on and lightlevel ~= LIGHTLEVEL.NONE
	if on == self:GetRunningLights() then return end
	if self.v.IsScar then
	elseif self.v.IsSimfphyscar then
		self.SimfphysRunningLights = on
		self.v:SetFogLightsEnabled(not on)
		numpad.Activate(self, KEY_V, false)
		self.keystate = nil
	elseif self.v.LVS or self.v.LVS_GUNNER then
        local lh = isfunction(self.v.GetLightsHandler) and self.v:GetLightsHandler()
        if IsValid(lh) and isfunction(self.v.HasFogLights) and self.v:HasFogLights() then
            lh:SetFogActive(on)
        end
	elseif vcmod_main
	and isfunction(self.v.VC_setRunningLights) then
		self.v:VC_setRunningLights(on)
	elseif Photon2
    and isfunction(self.v.GetPhotonControllerFromAncestor) then
        local pc = self.v:GetPhotonControllerFromAncestor()
        if IsValid(pc) and on then
            pc:SetChannelMode("Vehicle.Lights", "AUTO")
        end
	end
end

function ENT:SetFogLights(on)
	local lightlevel = TurnOnLights:GetInt()
	on = on and lightlevel == LIGHTLEVEL.ALL
	if on == self:GetFogLights() then return end
	if self.v.IsScar then
	elseif self.v.IsSimfphyscar then
		self.SimfphysFogLights = on
		self.v:SetFogLightsEnabled(not on)
		numpad.Activate(self, KEY_V, false)
		self.keystate = nil
	elseif vcmod_main
	and isfunction(self.v.VC_setFogLights) then
		self.v:VC_setFogLights(on)
	end
end

local function SCAREmulateKey(self, key, state, func, ...)
	local dummy = player.GetByID(1)
	local dummyinput = dummy.ScarSpecialKeyInput
	local controller = self.v.AIController
	self.v.AIController = dummy
	dummy.ScarSpecialKeyInput = {[key] = state}
	if isfunction(func) then func(self.v, ...) end
	self.v.AIController = controller
	dummy.ScarSpecialKeyInput = dummyinput
end

function ENT:SetLights(on, highbeams)
	local lightlevel = TurnOnLights:GetInt()
	on = on and lightlevel >= LIGHTLEVEL.HEADLIGHTS
	if self.v.IsScar then
		if on == self:GetLights() then return end
		self.v.IncreaseFrontLightCol = not on
		SCAREmulateKey(self, "ToggleHeadlights", 3, self.v.UpdateLights)
	elseif self.v.IsSimfphyscar then
		local LightsActivated = self:GetLights()
		if on ~= LightsActivated then
			self.v.LightsActivated = not on
			self.v.KeyPressedTime = CurTime() - .23
			numpad.Deactivate(self, KEY_F, false)
		end
		
		if on and highbeams ~= self:GetLights(true) then
			self.v.LampsActivated = not highbeams
			self.v.KeyPressedTime = CurTime()
			if LightsActivated then
				numpad.Deactivate(self, KEY_F, false)
			else
				timer.Simple(.05, function()
					if not (IsValid(self) and IsValid(self.v)) then return end
					numpad.Deactivate(self, KEY_F, false)
				end)
			end
		end
		
		self.keystate = nil
	elseif self.v.LVS or self.v.LVS_GUNNER then
        local lh = isfunction(self.v.GetLightsHandler) and self.v:GetLightsHandler()
        if not IsValid(lh) then return end
        lh:SetActive(on)
        if highbeams and isfunction(self.v.HasHighBeams) and self.v:HasHighBeams() then
            lh:SetHighActive(on)
        end
	elseif vcmod_main
	and isfunction(self.v.VC_setHighBeams)
	and isfunction(self.v.VC_setLowBeams) then
		if on == self:GetLights(highbeams) then return end
		if highbeams then
			self.v:VC_setHighBeams(on)
		else
			self.v:VC_setLowBeams(on)
		end
	elseif Photon
	and isfunction(self.v.ELS_IllumOn)
	and isfunction(self.v.ELS_IllumOff)
	and isfunction(self.v.ELS_Illuminate) then
		if on == self:GetLights(highbeams) then return end
		if on then
			self.v:ELS_IllumOn()
		else
			self.v:ELS_IllumOff()
		end
	end
end

local SIMFPHYS = {OFF = 0, HAZARD = 1, LEFT = 2, RIGHT = 3}
function ENT:SetTurnLight(on, left)
	if on == self:GetTurnLight(left) then return end
	if self.v.IsScar then
	elseif self.v.IsSimfphyscar then
		if player.GetCount() > 0 then
			net.Start "simfphys_turnsignal"
			net.WriteEntity(self.v)
			net.WriteInt(on and (left and SIMFPHYS.LEFT or SIMFPHYS.RIGHT) or SIMFPHYS.OFF, 32)
			net.Broadcast()
		end
		
		self.TurnLightLeft = on and left
		self.TurnLightRight = on and not left
		self.HazardLights = false
	elseif vcmod_main
	and isfunction(self.v.VC_setTurnLightLeft)
	and isfunction(self.v.VC_setTurnLightRight) then
		self.v:VC_setTurnLightLeft(on and left)
		self.v:VC_setTurnLightRight(on and not left)
	elseif Photon
	and isfunction(self.v.CAR_TurnLeft)
	and isfunction(self.v.CAR_TurnRight)
	and isfunction(self.v.CAR_StopSignals) then
		if on then
			if left then
				self.v:CAR_TurnLeft(true)
			else
				self.v:CAR_TurnRight(true)
			end
		else
			self.v:CAR_StopSignals()
		end
	end
end

function ENT:SetHazardLights(on)
	if on == self:GetHazardLights() then return end
	if self.v.IsScar then
	elseif self.v.IsSimfphyscar then
		if player.GetCount() > 0 then
			net.Start "simfphys_turnsignal"
			net.WriteEntity(self.v)
			net.WriteInt(on and SIMFPHYS.HAZARD or SIMFPHYS.OFF, 32)
			net.Broadcast()
		end
		
		self.TurnLightLeft = false
		self.TurnLightRight = false
		self.HazardLights = true
	elseif vcmod_main
	and isfunction(self.v.VC_setHazardLights) then
		self.v:VC_setHazardLights(on)
	elseif Photon
	and isfunction(self.v.CAR_Hazards)
	and isfunction(self.v.CAR_StopSignals) then
		if on then
			self.v:CAR_Hazards(true)
		else
			self.v:CAR_StopSignals()
		end
	end
end

function ENT:SetELS(on)
	if on == self:GetELS() or self.v.DontHaveEMS then return end
	if self.v.IsGlideVehicle and self.v.CanSwitchSiren then
		if on then
			self.v:SetSirenState(2)
		else
			self.v:SetSirenState(0)
		end
	elseif self.v.IsScar then
		if self.v.SirenIsOn == nil then return end
		if not self.v.SirenSound then return end
		if on then self:SetHorn(false) end
		self.v.SirenIsOn = on
		self.v:SetNWBool("SirenIsOn", on)
		if on then
			self.v.SirenSound:Play()
		else
			self.v.SirenSound:Stop()	
		end
	elseif self.v.IsSimfphyscar then
		local v_list = list.Get( "simfphys_lights" )[self.v.LightsTable]
		if not v_list then self.v.DontHaveEMS = true return end
		local sounds = v_list.ems_sounds or false
		if sounds == false then self.v.DontHaveEMS = true return end

		table.remove(sounds)
		
		local numsounds = table.Count( sounds )
		local sirenNum
		
		if on then
			self.v.emson = true
			self.v:SetEMSEnabled( self.v.emson )
		else
			self.v.emson = false
			self.v:SetEMSEnabled( false )
			if self.v.ems then
				if on and not self.v.ems:IsPlaying() and not self.v.honking then
					self.v.ems:Play()
				elseif not on and self.v.ems:IsPlaying() or self.v.honking then
					self.v.ems:Stop()
				end
			end
		end
		sirenNum = math.random( 1, numsounds )
		
		if sirenNum ~= 0 and not self.v.honking then
			self.v.ems = CreateSound(self.v, sounds[sirenNum])
			self.v.ems:Play()
		end
	elseif self.v.LVS or self.v.LVS_GUNNER then
        if on then
            if isfunction(self.v.StartSiren) then
                self.v:StartSiren(false, true)
            end
        elseif isfunction(self.v.SetSirenMode) and isfunction(self.v.StopSiren) then
            self.v:SetSirenMode(-1)
            self.v:StopSiren()
        end
	elseif Photon2
    and isfunction(self.v.GetPhotonControllerFromAncestor) then
        local pc = self.v:GetPhotonControllerFromAncestor()
        if IsValid(pc) then
			local sirendata = GetPhoton2Siren(self.v)
			self.selectedsiren = self.selectedsiren or "T"..math.random(1, #sirendata.OrderedTones)
            pc:SetChannelMode("Emergency.Warning", on and "MODE3" or "OFF")
            pc:SetChannelMode("Emergency.Siren", on and self.selectedsiren or "OFF")
        end
	elseif Photon and not GetConVar("unitvehicle_vcmodelspriority"):GetBool()
	and isfunction(self.v.ELS_SirenOn)
	and isfunction(self.v.ELS_SirenOff)
	and isfunction(self.v.ELS_LightsOff) then
		if on then
			self.v:ELS_SirenOn()
		else
			self.v:ELS_SirenOff()
			self.v:ELS_LightsOff()
		end
	elseif vcmod_main and vcmod_els
	and isfunction(self.v.VC_setELSLights)
	and isfunction(self.v.VC_setELSSound) then
		self.v:VC_setELSLights(on)
		self.v:VC_setELSSound(on)
	end
end

function ENT:SetELSSound(on)
	if on == self:GetELSSound() or self.v.DontHaveEMS then return end
	if self.v.IsGlideVehicle and self.v.CanSwitchSiren then
		if on then
			self.v:SetSirenState(2)
		else
			self.v:SetSirenState(0)
		end
	elseif self.v.IsScar then
		if not self.v.SirenSound then return end
		if on then
			self.v.SirenSound:Play()
		else
			self.v.SirenSound:Stop()
		end
	elseif self.v.IsSimfphyscar then
		if self.v.ems then
			if on and not self.v.ems:IsPlaying() and not self.v.honking then
				self.v.ems:Play()
			elseif not on and self.v.ems:IsPlaying() or self.v.honking then
				self.v.ems:Stop()
			end
		end
	elseif self.v.LVS or self.v.LVS_GUNNER then
        if on then
            if isfunction(self.v.StartSiren) then
                self.v:StartSiren(false, true)
            end
        elseif isfunction(self.v.SetSirenMode) and isfunction(self.v.StopSiren) then
            self.v:SetSirenMode(-1)
            self.v:StopSiren()
        end
	elseif Photon2
    and isfunction(self.v.GetPhotonControllerFromAncestor) then
        local pc = self.v:GetPhotonControllerFromAncestor()
        if IsValid(pc) then
			local sirendata = GetPhoton2Siren(self.v)
			self.selectedsiren = self.selectedsiren or "T"..math.random(1, #sirendata.OrderedTones)
            pc:SetChannelMode("Emergency.Siren", on and self.selectedsiren or "OFF")
        end
	elseif Photon and not GetConVar("unitvehicle_vcmodelspriority"):GetBool()
	and isfunction(self.v.ELS_SirenOn)
	and isfunction(self.v.ELS_SirenOff)
	and isfunction(self.v.ELS_LightsOff) 
	and isfunction(self.v.ELS_SirenToggle) then --test
		if on then
			self.v:ELS_SirenOn()
			self.v:ELS_SirenToggle()
		else
			self.v:ELS_SirenOff()
		end

		self.v:ELS_LightsOff()
	elseif vcmod_main and vcmod_els
	and isfunction(self.v.VC_setELSSound) then
		self.v:VC_setELSSound(on)
	end
end

function ENT:ChangeELSSiren()
	if self.v.IsGlideVehicle and isfunction(CFswitchSiren) and self.v.CanSwitchSiren then
		CFswitchSiren( self.v, true )
	elseif self.v.IsSimfphyscar then
		if self.v.ems then self.v.ems:Stop() end

		local v_list = list.Get( "simfphys_lights" )[self.v.LightsTable]
		if not v_list then return end
		local sounds = v_list.ems_sounds or false
		if sounds == false then return end

		table.remove(sounds)
		
		local numsounds = table.Count( sounds )
		local sirenNum
		
		sirenNum = math.random( 1, numsounds )
		
		if sirenNum ~= 0 and not self.v.honking then
			self.v.ems = CreateSound(self.v, sounds[sirenNum])
			self.v.ems:Play()
		end
	elseif Photon2
    and isfunction(self.v.GetPhotonControllerFromAncestor) then
        local pc = self.v:GetPhotonControllerFromAncestor()
        if IsValid(pc) then
			local sirendata = GetPhoton2Siren(self.v)
			self.selectedsiren = "T"..math.random(1, #sirendata.OrderedTones)
            pc:SetChannelMode("Emergency.Siren", self.selectedsiren)
        end
	elseif Photon
	and isfunction(self.v.ELS_SirenToggle) then
		self.v:ELS_SirenToggle(math.random(1,4))
	end
end

function ENT:SetHorn(on)
	if on == self:GetHorn() then return end
	if self.v.IsGlideVehicle then
		if on then
			self.v:TriggerInput("Horn", 1)
		else
			self.v:TriggerInput("Horn", 0)
		end
	elseif self.v.IsScar then
		if on then
			self.v:HornOn()
		else
			self.v:HornOff()
		end
	elseif self.v.IsSimfphyscar and self.v.snd_horn then
		if on and not self.wrecked then
			self.v:EmitSound(self.v.snd_horn)
			self.v.honking = true
			if self.v.ems then self.v.ems:Stop() end
		else
			self.v:StopSound(self.v.snd_horn)
			self.v.honking = nil
		end
	elseif self.v.LVS or self.v.LVS_GUNNER then
        if IsValid(self.v.HornSound) then
            if on then
                self.v.HornSound:Play()
            else
                self.v.HornSound:Stop()
            end
        end
	elseif vcmod_main
	and isfunction(self.v.VC_getStates)
	and isfunction(self.v.VC_setStates) then
		local states = self.v:VC_getStates()
		if not istable(states) then return end
		states.HornOn = true
		self.v:VC_setStates(states)
	end
end

function ENT:SetLocked(locked)
	if locked == self:GetLocked() then return end
	if self.v.IsScar then
		if locked then
			self.v:Lock()
		else
			self.v:UnLock()
		end
	elseif self.v.IsSimfphyscar then
		if locked then
			self.v:Lock()
		else
			self.v:UnLock()
		end
	else
		for _, seat in pairs(self.v:GetChildren()) do -- For Sligwolf's vehicles
			if not (seat:IsVehicle() and seat.__SW_Vars) then continue end
			seat:Fire(locked and "Lock" or "Unlock")
		end
		
		if vcmod_main
		and isfunction(self.v.VC_lock)
		and isfunction(self.v.VC_unLock) then
			if locked then
				self.v:VC_lock()
			else
				self.v:VC_unLock()
			end
		else
			self.v:Fire(locked and "Lock" or "Unlock")
		end
	end
end

function ENT:SetEngineStarted(on)
	if on == self:GetEngineStarted() then return end
	if self.v.IsScar then -- SCAR automatically starts the engine.
		self:SetLocked(not on)
		self.v.AIController = on and self or nil
		if not on then self.v:TurnOffCar() end
	elseif self.v.IsSimfphyscar then
		self.v:SetActive(on)
		if on then
			self.v:StartEngine()
		else
			self.v:StopEngine()
		end
	elseif isfunction(self.v.StartEngine) then
		self.v:StartEngine(on)
	end
end

function ENT:SetHandbrake(brake)
	self.HandBrake = brake
	if self.v.IsScar then
		if brake then
			self.v:HandBrakeOn()
		else
			self.v:HandBrakeOff()
		end
	elseif self.v.IsSimfphyscar then
		self.v.PressedKeys.Space = brake
	elseif isfunction(self.v.SetHandbrake) then
		self.v:SetHandbrake(brake)
	end
end

function ENT:SetThrottle(throttle)
	self.Throttle = throttle
	if self.v.IsScar then
		if throttle > 0 then
			self.v:GoForward(throttle)
		elseif throttle < 0 then
			self.v:GoBack(-throttle)
		else
			self.v:GoNeutral()
		end
	elseif self.v.IsSimfphyscar then
		self.v.PressedKeys.W = throttle > .01
		self.v.PressedKeys.S = throttle < -.01
	elseif isfunction(self.v.SetThrottle) then
		self.v:SetThrottle(throttle)
	end
end

function ENT:SetSteering(steering)
	steering = math.Clamp(steering, -1, 1)
	self.Steering = steering
	if self.v.IsScar then
		if steering > 0 then
			self.v:TurnRight(steering)
		elseif steering < 0 then
			self.v:TurnLeft(-steering)
		else
			self.v:NotTurning()
		end
	elseif self.v.IsSimfphyscar then
		local s = self.v:GetVehicleSteer()
		self.v:PlayerSteerVehicle(self, -math.min(steering, 0), math.max(steering, 0))
		self.v.PressedKeys.A = steering < -.01 and steering < s and s < 0
		self.v.PressedKeys.D = steering > .01 and 0 < s and s < steering
	elseif isfunction(self.v.SetSteering) then
		self.v:SetSteering(steering, 0)
	end
	
	local pose = self:GetPoseParameter "vehicle_steer" or 0
	self:SetPoseParameter("vehicle_steer", pose + (steering - pose) / 10)
end

-- pathfinding related funcs

local PATH_REPATH_DRIFT_SQ = 250000
local PATH_REPATH_INTERVAL = 0.75
local PATH_REPATH_STAGGER = 0.1
local PATH_LEAD_MIN = 500
local PATH_LEAD_MAX = 4000
local PATH_LOOK_MIN = 350
local PATH_LOOK_MAX = 1800
local PATH_LOOK_SPEED = 1200
local PATH_ARRIVE_DIST_SQ = 250000
local PATH_LANE_WIDTH = 160
local PATH_VISIBLE_FRACTION = 0.92
local PATH_TURN_SOFT_DEG = 40
local PATH_TURN_HARD_DEG = 80
local PATH_TURN_MIN_SPEED = 220
local PATH_TURN_MAX_SPEED = 2000
local PATH_TURN_LOOK_DEFAULT = 2000
local PATH_ONCOMING_MIN_SPEED = 300
local PATH_ONCOMING_TIME = 5
local PATH_ONCOMING_RANGE_MIN = 2500
local PATH_ONCOMING_RANGE_MAX = 9000
local PATH_ONCOMING_HOLD = 2

local function roadBasis( dir )
	local flat = Vector( dir.x, dir.y, 0 )

	if flat:LengthSqr() < 0.0001 then flat = Vector( dir ) end
	if flat:LengthSqr() < 0.0001 then flat = Vector( 1, 0, 0 ) end

	flat:Normalize()
	local right = flat:Cross( vector_up )

	if right:LengthSqr() < 0.0001 then right = Vector( 0, -1, 0 ) else right:Normalize() end

	return flat, right
end

function ENT:GetRandomSearchWaypoint()
	if not dvd or next( dvd.Waypoints or {} ) == nil then return end

	local selectedWaypoint = dvd.Waypoints[math.random( #dvd.Waypoints )]
	if not selectedWaypoint then return end

	return selectedWaypoint.Target
end

function ENT:GetOncomingLeadPathTarget( suspectPos, suspectDir, speed, leadDist )
	local range = math.Clamp( speed * PATH_ONCOMING_TIME, PATH_ONCOMING_RANGE_MIN, PATH_ONCOMING_RANGE_MAX )
	if CurTime() < ( self._oncomingUntil or 0 ) then range = range * 1.5 end

	self._oncomingUntil = nil

	if speed < PATH_ONCOMING_MIN_SPEED or self.v.rhino then return end

	local unitPos 	= self.v:WorldSpaceCenter()
	local toUnit 	= unitPos - suspectPos if toUnit:LengthSqr() > range^2 or toUnit:Dot( suspectDir ) <= 0 then return end

	local points, _, ids = UVRoad_FindPath( suspectPos, unitPos, self.v ) 
	if not points or self:PathRemainingLength( points, 1, 0 ) > range * 1.5 then return end
	if #ids > 1 and ( points[2] - suspectPos ):Dot( suspectDir ) <= 0 then return end

	local travelDir = suspectDir

	for i = 1, #ids - 1 do
		local nextDir = roadBasis( points[i + 1] - points[i] )
		if travelDir:Dot( nextDir ) < 0.5 and table.Count( UVRoad.Nodes[ids[i]].Links ) > 2 then return end
		travelDir = nextDir
	end

	local lead = UVRoad_LeadOnNetwork( unitPos, travelDir, math.max( leadDist, 1800 ), self.v ) if not lead or ( lead - unitPos ):Dot( travelDir ) < 200 then return end

	self._oncomingUntil = CurTime() + PATH_ONCOMING_HOLD
	return lead
end

function ENT:GetSuspectLeadPathTarget( enemy )
	if not IsValid( enemy ) then return end

	local suspectPos = enemy:WorldSpaceCenter()
	local vel = enemy:GetVelocity()
	local speed = vel:Length()
	local suspectDir = vector_forward

	if speed > 50 then
		suspectDir = vel:GetNormalized()
	elseif IsValid( self.v ) then
		suspectDir = ( suspectPos - self.v:WorldSpaceCenter() ):GetNormalized()
	end

	local leadDist = PATH_LEAD_MIN
	if speed > 50 then
		leadDist = math.Clamp( speed * math.Clamp( speed / 800, 1, 4 ), PATH_LEAD_MIN, PATH_LEAD_MAX )
	end

	if UVRoad_HasNetwork() and IsValid( self.v ) then
		local unitPos = self.v:WorldSpaceCenter()
		local flatSuspect = Vector( suspectDir.x, suspectDir.y, 0 )
		local forward = self:GetVehicleDriveForward()
		local flatForward = Vector( forward.x, forward.y, 0 )

		if flatSuspect:LengthSqr() > 0.0001 then flatSuspect:Normalize() end
		if flatForward:LengthSqr() > 0.0001 then flatForward:Normalize() else flatForward = nil end

		local oncomingLead = self:GetOncomingLeadPathTarget( suspectPos, flatSuspect, speed, leadDist ) if oncomingLead then return oncomingLead end
		local roadLead = UVRoad_LeadOnNetwork( suspectPos, suspectDir, leadDist, self.v )

		-- A hairpin folds the suspect's heading back toward the unit. Following that
		-- heading from far away builds a path that starts behind the unit, so it turns
		-- around instead of driving through the turn.
		if flatForward and flatForward:Dot( flatSuspect ) < -0.2 then
			local ahead = UVRoad_LeadOnNetwork( unitPos, flatForward, math.max( leadDist, 1800 ), self.v )
			local unitToSuspect = unitPos:DistToSqr( suspectPos )

			if ahead and ahead:DistToSqr( suspectPos ) < unitToSuspect * 0.9 then
				if not roadLead or ( roadLead - unitPos ):Dot( flatForward ) < 200 then
					return ahead
				end
			end
		end

		if roadLead then return roadLead end
	end

	local leadPos = suspectPos + suspectDir * leadDist
	local mask = InfMap and MASK_ALL or MASK_NPCWORLDSTATIC
	local tr = util.TraceLine( {
		start = suspectPos + ( vector_up * 24 ),
		endpos = leadPos + ( vector_up * 24 ),
		mask = mask,
		filter = { self, self.v, enemy },
	} )

	if tr.Hit and not tr.HitSky then
		local span = leadPos - suspectPos
		local spanLen = span:Length()

		if spanLen > 1 then
			leadPos = suspectPos + span:GetNormalized() * math.max( tr.Fraction * spanLen - 120, 0 )
		end
	end

	return leadPos
end

function ENT:ResolvePathfindTarget( enemy )
	enemy = enemy or self.e
	if not IsValid( enemy ) then return end

	if UV_IsInCooldown( enemy ) then return self:GetRandomSearchWaypoint() or enemy:WorldSpaceCenter() end
	return self:GetSuspectLeadPathTarget( enemy )
end

function ENT:InvalidateNavigationPath()
	self.tableroutetoenemy = {}
	self.PathGoal = nil
	self.PathMode = nil
	self.PathCurvature = nil
	self.PathRoadWidths = nil
	self.PathRoadNodeIDs = nil
	self.PathRoadChunkKey = nil
	self._roadProjIndex = nil
	self._roadProjAlong = nil
end

function ENT:RecordNavigationPath( goalPos )
	if isvector( goalPos ) then self.PathGoal = Vector( goalPos ) end
	self.PathFoundTime = CurTime()
end

function ENT:GetVehicleDriveForward()
	if not IsValid( self.v ) then return vector_forward end
	if self.v.IsSimfphyscar then return self.v:LocalToWorldAngles( self.v.VehicleData.LocalAngForward ):Forward() end

	return self.v:GetForward()
end

function ENT:GetDriveOnPathFallback( unitpos, forward )
	if UVRoad_HasNetwork() and IsValid( self.e ) and IsValid( self.v ) then
		local toSuspect = self.e:WorldSpaceCenter() - unitpos

		if toSuspect:Dot( forward ) < 0 then
			local roadAhead = UVRoad_LeadOnNetwork( unitpos, forward, PATH_LEAD_MIN, self.v )
			if roadAhead then return roadAhead end
		end
	end

	return IsValid( self.e ) and self.e:WorldSpaceCenter() or unitpos + ( forward * 100 )
end

function ENT:ProjectOntoPath( waypoints, unitpos, hintIndex, useFacing )
	local count = #waypoints
	if count == 0 then return end

	if count == 1 then
		local flat, right = roadBasis( waypoints[1] - unitpos )

		return {
			closest = waypoints[1],
			lateral = 0,
			right = right,
			dir = flat,
			index = 1,
			along = 0,
			single = true,
		}
	end

	local flatForward

	if useFacing and self.GetVehicleDriveForward then
		local forward = self:GetVehicleDriveForward()
		flatForward = Vector( forward.x, forward.y, 0 ) if flatForward:LengthSqr() < 0.0001 then flatForward = nil else flatForward:Normalize() end
	end

	local function consider( i, bestScore, best )
		local a = waypoints[i]
		local b = waypoints[i + 1]
		local ab = b - a
		local lenSq = ab:LengthSqr() if lenSq < 1 then return bestScore, best end

		local len = math.sqrt( lenSq )
		local t = math.Clamp( ( unitpos - a ):Dot( ab ) / lenSq, 0, 1 )
		local closest = a + ab * t
		local delta = unitpos - closest
		local distSq = delta:LengthSqr()
		local penalty = 0

		if flatForward then
			local seg = Vector( ab.x, ab.y, 0 )

			if seg:LengthSqr() > 0.0001 then
				seg:Normalize()
				local align = flatForward:Dot( seg ) if align < 0 then penalty = penalty + ( -align ) * 450000 end
			end
		end

		if hintIndex then
			local jump = i - hintIndex
			if jump < -1 then penalty = penalty + ( -jump ) * 250000 end
			if jump > 8 then penalty = penalty + ( jump - 8 ) * 120000 end
		end

		local score = distSq + penalty
		if score >= bestScore then return bestScore, best end

		local flat, right = roadBasis( ab )

		return score, {
			closest = closest,
			lateral = delta:Dot( right ),
			right = right,
			dir = flat,
			index = i,
			along = t * len,
			single = false,
		}
	end

	local bestScore = math.huge
	local best
	local fromIndex, toIndex = 1, count - 1

	if hintIndex then
		fromIndex = math.max( 1, hintIndex - 1 )
		toIndex = math.min( count - 1, hintIndex + 8 )
	end

	for i = fromIndex, toIndex do
		bestScore, best = consider( i, bestScore, best )
	end

	if hintIndex and ( not best or bestScore > 360000 ) then
		hintIndex = nil
		bestScore = math.huge
		best = nil

		for i = 1, count - 1 do
			bestScore, best = consider( i, bestScore, best )
		end
	end

	return best
end

function ENT:WalkPath( waypoints, startIndex, startAlong, distance )
	local count = #waypoints
	local i, along, remaining = startIndex, startAlong, distance

	while i < count do
		local a = waypoints[i]
		local b = waypoints[i + 1]
		if not b then break end

		local segment = b - a
		local segLen = segment:Length()

		if segLen < 1 then
			i, along = i + 1, 0
			continue
		end

		local left = segLen - along

		if remaining <= left then
			local dir = segment / segLen
			local flat, right = roadBasis( dir )
			return a + dir * ( along + remaining ), right, flat
		end

		remaining = remaining - left
		i, along = i + 1, 0
	end

	local last = waypoints[count]
	local prev = waypoints[count - 1] or last
	local flat, right = roadBasis( last - prev )

	return last, right, flat
end

function ENT:PathRemainingLength( waypoints, startIndex, startAlong )
	local count = #waypoints
	if startIndex >= count then return 0 end

	local nextPoint = waypoints[startIndex + 1]
	if not nextPoint then return 0 end

	local remain = math.max( waypoints[startIndex]:Distance( nextPoint ) - startAlong, 0 )

	for i = startIndex + 1, count - 1 do
		remain = remain + waypoints[i]:Distance( waypoints[i + 1] )
	end

	return remain
end

function ENT:AnalyzePathCurvature( waypoints, proj, lookDist )
	local empty = {
		maxAngle = 0,
		sharpness = 0,
		distance = math.huge,
		recommendedSpeed = PATH_TURN_MAX_SPEED,
		recommendedSpeedSqr = PATH_TURN_MAX_SPEED^2,
		turnPos = nil,
	}

	if not waypoints or not proj or proj.single or #waypoints < 3 then return empty end
	lookDist = lookDist or PATH_TURN_LOOK_DEFAULT if lookDist <= 0 then return empty end

	local count = #waypoints
	local pathDist = 0

	if proj.index < count then
		pathDist = math.max( waypoints[proj.index]:Distance( waypoints[proj.index + 1] ) - proj.along, 0 )
	end

	local soft, hard = PATH_TURN_SOFT_DEG, PATH_TURN_HARD_DEG
	local bestScore, bestAngle, bestDist, bestPos, bestSharp = 0, 0, math.huge, nil, 0
	local inChain, chainAngle, chainSign, chainStartDist, chainLen, chainPos = false, 0, 0, 0, 0

	local function closeChain()
		if not inChain then return end inChain = false

		local urgency = 1 - math.Clamp( chainStartDist / lookDist, 0, 1 )
		local angleSharpness = math.Clamp( ( chainAngle - soft ) / math.max( hard - soft, 1 ), 0, 1 )
		local radius = chainLen > 32 and ( chainLen / math.rad( math.max( chainAngle, 1 ) ) ) or 180
		local radiusSharpness = math.Clamp( ( 1600 - radius ) / 1400, 0, 1 )
		local sharp = angleSharpness * ( 0.4 + 0.6 * radiusSharpness )
		local score = sharp * ( 0.35 + 0.65 * urgency )

		if score > bestScore then
			bestScore = score
			bestAngle = chainAngle
			bestDist = chainStartDist
			bestPos = chainPos
			bestSharp = sharp
		end

		chainAngle, chainSign, chainLen = 0, 0, 0
	end

	for vertex = proj.index + 1, count - 1 do
		local limit = inChain and ( lookDist + 1800 ) or lookDist if pathDist > limit then break end

		local prev = waypoints[vertex - 1]
		local curr = waypoints[vertex]
		local nxt = waypoints[vertex + 1]
		local flatIn = Vector( curr.x - prev.x, curr.y - prev.y, 0 )
		local flatOut = Vector( nxt.x - curr.x, nxt.y - curr.y, 0 )
		local segLen = curr:Distance( nxt )

		if flatIn:LengthSqr() < 1 or flatOut:LengthSqr() < 1 then
			pathDist = pathDist + segLen
			continue
		end

		flatIn:Normalize()
		flatOut:Normalize()

		local signed = math.deg( math.atan2( flatIn.x * flatOut.y - flatIn.y * flatOut.x, flatIn:Dot( flatOut ) ) )
		local angle = math.abs( signed )
		local sign = signed >= 0 and 1 or -1

		if not inChain then
			if angle >= 4 then
				inChain = true
				chainSign = sign
				chainAngle = angle
				chainStartDist = pathDist
				chainLen = segLen
				chainPos = curr
			end
		elseif sign ~= chainSign and angle >= 8 then
			closeChain()

			if angle >= 4 and pathDist <= lookDist then
				inChain = true
				chainSign = sign
				chainAngle = angle
				chainStartDist = pathDist
				chainLen = segLen
				chainPos = curr
			end
		elseif angle < 3 and segLen > 450 then
			closeChain()
		elseif angle >= 3 then
			chainAngle = chainAngle + angle
			chainLen = chainLen + segLen
		end

		pathDist = pathDist + segLen
	end

	closeChain()

	local sharpness = bestSharp
	local proximity = bestDist < math.huge and ( 1 - math.Clamp( bestDist / lookDist, 0, 1 ) ) or 0
	local aggressiveness = 1
	local aggrCvar = GetConVar( "unitvehicle_pathturnaggressiveness" )
	if aggrCvar then aggressiveness = math.Clamp( aggrCvar:GetFloat(), 0, 2 ) end

	local brakeFactor = math.Clamp( sharpness * proximity * aggressiveness, 0, 1 )
	local recommended = Lerp( brakeFactor, PATH_TURN_MAX_SPEED, PATH_TURN_MIN_SPEED )

	if bestPos and UVDebugDraw() then
		debugoverlay.Box( bestPos, Vector( -12, -12, 0 ), Vector( 12, 12, 60 ), 0.15, Color( 255, 180, 0 ) )
		debugoverlay.Text( bestPos + ( vector_up * 70 ), string.format( "turn %.0f° @ %.0f", bestAngle, bestDist ), 0.15 )
	end

	return {
		maxAngle = bestAngle,
		sharpness = sharpness,
		distance = bestDist,
		recommendedSpeed = recommended,
		recommendedSpeedSqr = recommended^2,
		turnPos = bestPos,
		brakeFactor = brakeFactor,
	}
end

function ENT:UpdatePathCurvature( waypoints, proj )
	local lookDist = PATH_TURN_LOOK_DEFAULT
	local lookCvar = GetConVar( "unitvehicle_pathturnlookahead" )
	if lookCvar then lookDist = math.max( lookCvar:GetFloat(), 0 ) end

	self.PathCurvature = self:AnalyzePathCurvature( waypoints, proj, lookDist ) return self.PathCurvature
end

function ENT:GetPathCurvature()
	return self.PathCurvature
end

function ENT:ApplyPathCurvatureSpeed( throttle, selfvelocity )
	local enabled = GetConVar( "unitvehicle_pathturnbraking" )
	if enabled and not enabled:GetBool() then return throttle end

	local curve = self.PathCurvature
	if not curve or not curve.recommendedSpeedSqr then return throttle end
	if not selfvelocity or curve.sharpness <= 0 then return throttle end

	local limit = curve.recommendedSpeedSqr
	if selfvelocity <= limit then return throttle end

	local over = selfvelocity / limit

	if over >= 1.35 then return -1 end
	if over >= 1.1 then return math.min( throttle, 0 ) end return math.min( throttle, 0.35 )
end

function ENT:GetSuspectMatchSpeed( throttle, straightToEnemy, eedistSqr, ahead, selfvelocity, enemyvelocity, unitAlong, enemyAlong )
	local isActiveState 	= self.stuck or self.ramming or self.v.roadblocking
	local isTooClose 		= not eedistSqr or eedistSqr < 1
	local curTime 			= CurTime()

	if isActiveState or isTooClose then
		self._matchBraking = false return throttle
	end

	local dist 			= math.sqrt( eedistSqr )
	local selfSpeed 	= math.sqrt( selfvelocity )
	local enemySpeed 	= math.sqrt( enemyvelocity )
	local closing 		= unitAlong - enemyAlong

	--

	if dist < 64 then
		if closing > 120 and selfSpeed > enemySpeed + 80 then
			self.moving = curTime return math.min( throttle, 0 )
		end

		self._matchBraking = false return throttle
	end

	if curTime < ( self._oncomingUntil or 0 ) and ahead < 0 and unitAlong < 0 and eedistSqr > 1500000 and selfSpeed > math.max( enemySpeed * 0.7, 350 ) then
		self._matchBraking = false return math.min( throttle, 0 )
	end

	local lateralSqr 	= math.max( eedistSqr - ( ahead^2 ), 0 )
	local passingFast 	= self.driveinfront and enemySpeed > 550

	if ahead < 160 and dist < 1400 and lateralSqr < 160000 and enemySpeed < 1000 and selfSpeed > enemySpeed + 320 and selfSpeed > 450 and not passingFast then
		self._matchBraking 	= true
		self.moving 		= curTime
		return math.min( throttle, selfSpeed > 700 and -1 or 0 )
	end

	--

	local isOutOfView 		= not straightToEnemy and dist > 2000
	local isFurtherAhead 	= ahead < 0 and dist > 500
	local isClosingFast 	= enemyAlong < -200 and enemySpeed > 500 and selfSpeed < enemySpeed + 450 and dist > 280
	local isSlowingDown 	= selfSpeed < 260
	local isSlowingDownFast = ahead > 0 and dist < 1100 and closing > 50 and selfSpeed > enemySpeed + 60

	if isOutOfView or isFurtherAhead or isClosingFast then
		self._matchBraking = false return throttle
	end

	if isSlowingDown then
		if isSlowingDownFast then
			self.moving = curTime return math.min( throttle, 0 )
		end

		self._matchBraking = false return throttle
	end

	local arrival = 220
	local decel = 180

	if UVCalm or enemySpeed < 320 then
		arrival 	= 140
		decel 		= 145
	elseif self.driveinfront and enemySpeed > 450 then
		arrival 	= dist > 850 and 680 or 300
		decel	 	= 210
	elseif self.aggressive and enemySpeed > 420 then
		arrival 	= 380
		decel 		= 220
	end

	--

	local bleed 			= closing - arrival
	local buffer 			= 320 + math.min( enemySpeed * 0.22, 380 )
	local brakeDist 		= bleed > 0 and ( bleed^2 ) / ( 2 * decel ) or 0
	local startDist 		= brakeDist + buffer
	local isMatchBraking 	= bleed > 80 and dist <= startDist and ( ahead > -40 or dist < 800 )

	if self._matchBraking then if bleed < 35 or closing < 50 or dist > startDist * 1.25 then self._matchBraking = false end
	elseif isMatchBraking then self._matchBraking = true end

	if self._matchBraking then
		self.moving = curTime return math.min( throttle, -1 )
	end

	if bleed > 50 and dist < startDist * 1.4 and ahead > 0 then return math.min( throttle, 0.35 ) end

	return throttle
end

function ENT:ClampLookaheadToVisible( waypoints, unitpos, proj, desired )
	local filter = self:GetTraceFilter() or { self, self.v }
	local mask = InfMap and MASK_ALL or MASK_NPCWORLDSTATIC
	local origin = unitpos + ( vector_up * 20 )

	local function pointAt( dist ) return self:WalkPath( waypoints, proj.index, proj.along, dist ) end

	local function visible( point )
		return util.TraceLine( {
			start = origin,
			endpos = point + ( vector_up * 50 ),
			mask = mask,
			filter = filter,
		} ).Fraction >= PATH_VISIBLE_FRACTION
	end

	local far, farRight, farDir = pointAt( desired )
	if visible( far ) then return far, farRight, farDir end

	local step = math.max( desired / 8, 100 )
	local dist = 0
	local best, bestRight, bestDir = pointAt( 0 )

	while dist < desired do
		local nextDist = math.min( dist + step, desired )
		local point, right, dir = pointAt( nextDist )
		if not visible( point ) then break end

		dist = nextDist
		best, bestRight, bestDir = point, right, dir
	end

	if dist < 1 then
		local lo, hi = 0, math.min( step, desired )
		local found, foundRight, foundDir

		for _ = 1, 5 do
			local mid = ( lo + hi ) * 0.5
			local point, right, dir = pointAt( mid )

			if mid > 50 and visible( point ) then
				lo = mid
				found, foundRight, foundDir = point, right, dir
			else
				hi = mid
			end
		end

		if found then return found, foundRight, foundDir end
		return pointAt( math.min( PATH_LOOK_MIN, desired ) )
	end

	return best, bestRight, bestDir
end

local routeX, routeY, routeZ = {}, {}, {}

local function loadRoute( waypoints )
	local count = #waypoints

	for i = 1, count do
		routeX[i], routeY[i], routeZ[i] = waypoints[i]:Unpack()
	end

	return count
end

local function closestSegment( fromIndex, toIndex, x, y, z )
	local bestScore, bestIndex, bestT = math.huge

	for i = fromIndex, toIndex do
		local ax, ay, az = routeX[i], routeY[i], routeZ[i]
		local abx, aby, abz = routeX[i + 1] - ax, routeY[i + 1] - ay, routeZ[i + 1] - az
		local lenSq = abx * abx + aby * aby + abz * abz

		if lenSq >= 1 then
			local t = math.Clamp( ( ( x - ax ) * abx + ( y - ay ) * aby + ( z - az ) * abz ) / lenSq, 0, 1 )
			local dx, dy, dz = x - ( ax + abx * t ), y - ( ay + aby * t ), z - ( az + abz * t )
			local score = dx * dx + dy * dy + dz * dz

			if score < bestScore then bestScore, bestIndex, bestT = score, i, t end
		end
	end

	return bestScore, bestIndex, bestT
end

local function projectOntoRoute( count, x, y, z, hintIndex )
	local score, index, t = closestSegment( math.max( 1, hintIndex - 1 ), math.min( count - 1, hintIndex + 8 ), x, y, z )
	if not index or score > 360000 then score, index, t = closestSegment( 1, count - 1, x, y, z ) end
	if not index then return end

	local ax, ay, az = routeX[index], routeY[index], routeZ[index]
	local abx, aby, abz = routeX[index + 1] - ax, routeY[index + 1] - ay, routeZ[index + 1] - az
	local dx, dy = x - ( ax + abx * t ), y - ( ay + aby * t )
	local flatSqr = abx * abx + aby * aby
	local lateral = flatSqr < 0.0001 and -dy or ( dx * aby - dy * abx ) / math.sqrt( flatSqr )

	return index, t * math.sqrt( flatSqr + abz * abz ), lateral
end

function ENT:ChordLeavesRoad( count, from, to, leftLimit, rightLimit )
	local fromX, fromY, fromZ = from:Unpack()
	local toX, toY, toZ = to:Unpack()

	for s = 1, 5 do
		local f = s / 6
		local index, along, lateral = projectOntoRoute( count,
			fromX + ( toX - fromX ) * f, fromY + ( toY - fromY ) * f, fromZ + ( toZ - fromZ ) * f, self._roadProjIndex )

		if index then
			local sampleLeft, sampleRight = leftLimit, rightLimit

			if self.PathMode == "road" then
				local width = self:GetPathWidth( index, along ) if width then
					local half = math.max( width * 0.5 - 70, 24 )
					sampleLeft, sampleRight = half, half
				end
			end

			if sampleLeft and ( lateral > sampleRight or -lateral > sampleLeft ) then return true end
		end
	end

	return false
end

function ENT:LimitLookaheadToRoad( waypoints, proj, desired, unitpos )
	local minLook = 140 if desired <= minLook then return desired end

	self._roadProjIndex = proj.index
	self._roadProjAlong = proj.along

	local leftLimit, rightLimit

	if self.PathMode ~= "road" then
		leftLimit, rightLimit = self:GetRoadCorridor( proj.closest )

		if leftLimit then
			leftLimit = math.max( leftLimit - 70, 24 )
			rightLimit = math.max( rightLimit - 70, 24 )
		end
	end

	local count = loadRoute( waypoints )

	local function leaves( dist )
		local point = self:WalkPath( waypoints, proj.index, proj.along, dist )
		return self:ChordLeavesRoad( count, unitpos, point, leftLimit, rightLimit )
	end

	if not leaves( desired ) then return desired end

	local lo, hi = minLook, desired

	for _ = 1, 6 do
		local mid = ( lo + hi ) * 0.5
		if leaves( mid ) then hi = mid else lo = mid end
	end

	return lo
end

function ENT:GetPathWidth( index, along )
	local widths = self.PathRoadWidths if not widths then return end
	local width = tonumber( widths[index] or widths[1] ) if not width then return end

	local nextWidth = tonumber( widths[index + 1] ) or width
	local waypoints = self.tableroutetoenemy
	
	local a = waypoints and waypoints[index]
	local b = waypoints and waypoints[index + 1]
	local t = 0

	if a and b then
		local segLen = a:Distance( b )
		if segLen > 1 then t = math.Clamp( ( along or 0 ) / segLen, 0, 1 ) end
	end

	return width + ( nextWidth - width ) * t
end

function ENT:GetRoadCorridor( origin )
	local width

	if self.PathMode == "road" then width = self:GetPathWidth( self._roadProjIndex or 1, self._roadProjAlong or 0 ) end
	if not width and UVRoad_HasNetwork() and isvector( origin ) then
		width = UVRoad_WidthAt( origin, self.v )
	end if not width then return end

	local half = width * 0.5 return half, half
end

function ENT:GetRoadSteerTarget( waypoints, unitpos, forward )
	local proj = self:ProjectOntoPath( waypoints, unitpos, self._roadProjIndex, true )
	if not proj then
		self.PathCurvature = nil
		return self:GetDriveOnPathFallback( unitpos, forward )
	end

	if GetConVar("unitvehicle_pathturnbraking"):GetBool() then
		self:UpdatePathCurvature( waypoints, proj )
	end

	local center = proj.closest
	local right = proj.right
	local lateral = 0

	if not proj.single then
		local flatForward = Vector( forward.x, forward.y, 0 )
		if flatForward:LengthSqr() < 0.0001 then flatForward = Vector( proj.dir ) else flatForward:Normalize() end

		local align = math.Clamp( flatForward:Dot( proj.dir ), 0, 1 )
		local speed = IsValid( self.v ) and self.v:GetVelocity():Length() or 0
		local look = PATH_LOOK_MIN + ( PATH_LOOK_MAX - PATH_LOOK_MIN ) * math.Clamp( speed / PATH_LOOK_SPEED, 0, 1 ) * align
		look = self:LimitLookaheadToRoad( waypoints, proj, look, unitpos )

		center, right = self:ClampLookaheadToVisible( waypoints, unitpos, proj, look )

		local remain = self:PathRemainingLength( waypoints, proj.index, proj.along )
		self._roadProjIndex = proj.index
		self._roadProjAlong = proj.along

		local leftLimit, rightLimit = self:GetRoadCorridor( proj.closest )

		if leftLimit and self.PathMode == "road" then
			lateral = proj.lateral

			local span = leftLimit + rightLimit
			local lanes = math.max( math.floor( span / PATH_LANE_WIDTH ), 1 )
			local lane = self:EntIndex() % lanes
			local laneCenter = -leftLimit + ( lane + 0.5 ) * ( span / lanes )

			lateral = Lerp( math.Clamp( FrameTime() * 2, 0, 1 ), lateral, laneCenter )

			if UVDebugDraw() then
				debugoverlay.Line( proj.closest - proj.right * leftLimit, proj.closest + proj.right * rightLimit, 0.1, Color( 255, 200, 0 ), true )
			end
		end

		if leftLimit then lateral = math.Clamp( lateral, -leftLimit, rightLimit ) end
		if look > 0 then lateral = lateral * math.Clamp( remain / look, 0, 1 ) end
	end

	local target = center + right * lateral

	if UVDebugDraw() then
		debugoverlay.Box( proj.closest, Vector( -8, -8, 0 ), Vector( 8, 8, 40 ), 0.1, Color( 0, 180, 255 ) )
		debugoverlay.Line( proj.closest, center, 0.1, Color( 0, 180, 255 ), true )
		debugoverlay.Line( center, target, 0.1, Color( 0, 180, 255 ), true )
		debugoverlay.Line( unitpos, target, 1, Color( 255, 0, 0 ), true )
		debugoverlay.Box( target, Vector( -10, -10, 0 ), Vector( 10, 10, 50 ), 0.1, Color( 255, 0, 0 ) )
	end

	return target
end

function ENT:PrunePathWaypoints( waypoints, unitpos, _forward, drawDebug )
	local count = #waypoints if count == 0 then return end

	if drawDebug then
		for i = 1, count do
			debugoverlay.Box( waypoints[i], Vector( -10, -10, 0 ), Vector( 10, 10, 50 ), 0.1, Color( 0, 255, 0 ) )
			if waypoints[i + 1] then
				debugoverlay.Line( waypoints[i], waypoints[i + 1], 0.1, Color( 0, 255, 0 ), true )
			end
		end
	end

	local keep = 1

	while keep < count do
		local waypoint = waypoints[keep]
		local nextWaypoint = waypoints[keep + 1]
		local segment = nextWaypoint - waypoint

		if segment:LengthSqr() < 1 then
			keep = keep + 1
		elseif ( unitpos - waypoint ):Dot( segment ) > 0 then
			keep = keep + 1
		else
			break
		end
	end

	if keep == count and waypoints[count]:DistToSqr( unitpos ) < PATH_ARRIVE_DIST_SQ then keep = count + 1 end
	if keep <= 1 then return end

	local dest = 1

	for i = keep, count do
		waypoints[dest] = waypoints[i]
		dest = dest + 1
	end

	for i = dest, count do
		waypoints[i] = nil
	end

	local function shiftParallel( arr )
		if not arr then return end

		local slot = 1

		for i = keep, count do
			arr[slot] = arr[i]
			slot = slot + 1
		end

		for i = slot, count do
			arr[i] = nil
		end
	end

	shiftParallel( self.PathRoadWidths )
	shiftParallel( self.PathRoadNodeIDs )
end

function ENT:DriveOnPath()
	return self:DriveOnPathDV()
end

function ENT:RefreshRoadPathSpace()
	if self.PathMode ~= "road" or not InfMap or not IsValid( self.v ) then return end

	local chunk = self.v.CHUNK_OFFSET
	local key = chunk and ( chunk.x .. "|" .. chunk.y .. "|" .. chunk.z ) or ""

	if self.PathRoadChunkKey == nil then self.PathRoadChunkKey = key return end
	if self.PathRoadChunkKey ~= key then self:InvalidateNavigationPath() end
end

function ENT:DriveAlongRoad()
	if self.PathMode == "road" then self:RefreshRoadPathSpace() end

	local unitpos = self.v:WorldSpaceCenter()
	local forward = self:GetVehicleDriveForward()
	local waypoints = self.tableroutetoenemy

	if not waypoints or next( waypoints ) == nil then
		self.PathCurvature = nil
		return self:GetDriveOnPathFallback( unitpos, forward )
	end

	self:PrunePathWaypoints( waypoints, unitpos, forward, UVDebugDraw() )

	if next( waypoints ) == nil then
		self:InvalidateNavigationPath()
		return self:GetDriveOnPathFallback( unitpos, forward )
	end

	return self:GetRoadSteerTarget( waypoints, unitpos, forward )
end

function ENT:DriveOnPathDV()
	return self:DriveAlongRoad()
end

function ENT:IsNavigationGrounded()
	if not IsValid( self.v ) then return false end
	if math.abs( self.v:GetVelocity().z ) > 200 then return false end

	local pos = self.v:WorldSpaceCenter()

	return util.TraceLine( {
		start = pos,
		endpos = pos - ( vector_up * 128 ),
		mask = MASK_NPCWORLDSTATIC,
		filter = self:GetTraceFilter() or { self, self.v },
	} ).Hit
end

function ENT:IsPathWaypointBlocked()
	local route = self.tableroutetoenemy
	if not route or not IsValid( self.v ) or next( route ) == nil then return false end

	local unitpos = self.v:WorldSpaceCenter()
	local nextWaypoint

	for _, waypoint in ipairs( route ) do
		if ( waypoint - unitpos ):LengthSqr() > 250000 then
			nextWaypoint = waypoint
			break
		end
	end

	if not nextWaypoint then return false end

	return util.TraceLine( {
		start = unitpos,
		endpos = nextWaypoint + ( vector_up * 50 ),
		mask = InfMap and MASK_ALL or MASK_NPCWORLDSTATIC,
		filter = self:GetTraceFilter() or { self, self.v },
	} ).Fraction < 0.8
end

function ENT:ShouldRepath( targetPos )
	if not isvector( targetPos ) then return false end
	if self.stuck then return true end
	if self:IsPathWaypointBlocked() then return true end
	if isvector( self.PathGoal ) and targetPos:DistToSqr( self.PathGoal ) > PATH_REPATH_DRIFT_SQ then return true end

	return false
end

function ENT:ShouldCheckRepath()
	local entIndex = self.__entIndex or self:EntIndex()
	local now = CurTime()

	self._nextRepathCheck = self._nextRepathCheck or ( now + ( entIndex % 10 ) * PATH_REPATH_STAGGER )
	if now < self._nextRepathCheck then return false end

	self._nextRepathCheck = now + PATH_REPATH_INTERVAL
	return true
end

function ENT:TryRefreshPathToTarget( enemy )
	enemy = enemy or self.e if not IsValid( enemy ) then return end

	local route = self.tableroutetoenemy
	local hasRoute = route and next( route ) ~= nil

	if hasRoute and UV_IsInCooldown( enemy ) then return end

	if not hasRoute or #route <= 1 then
		if self.NavigateCooldown or self.v.roadblocking then return end

		local pathTarget = self:ResolvePathfindTarget( enemy )
		if isvector( pathTarget ) then self:PathFindToEnemy( pathTarget, enemy ) end
		return
	end

	if not self:ShouldCheckRepath() then return end

	local pathTarget = self:ResolvePathfindTarget( enemy )
	if not self:ShouldRepath( pathTarget ) then return end

	if self.NavigateCooldown then
		self.NavigateCooldown = nil
		if self._cooldownString then timer.Remove( self._cooldownString ) end
	end

	self:InvalidateNavigationPath()
	self:PathFindToEnemy( pathTarget, enemy )
end

-- other shit

function ENT:DetectObstacles()
	if not self.v or not self.v.width then return end

	local center 	= self.v:GetPos()
	local width 	= self.v.width/4
	local length 	= self.v.length/2
	local velo 		= self.v:GetVelocity()
	local speed 	= math.sqrt(velo:LengthSqr())
	
	local left = Vector(-0, math.Clamp(speed, length, 3000), 20)
	local right = Vector(0, math.Clamp(speed, length, 3000), 20)
	local leftstart = Vector(-width, length, 20)
	local rightstart = Vector(width, length, 20)

	if self.v.IsSimfphyscar then
		left:Rotate(Angle(0, (self.v.VehicleData.LocalAngForward.y-90), 0))
		right:Rotate(Angle(0, (self.v.VehicleData.LocalAngForward.y-90), 0))
		leftstart:Rotate(Angle(0, (self.v.VehicleData.LocalAngForward.y-90), 0))
		rightstart:Rotate(Angle(0, (self.v.VehicleData.LocalAngForward.y-90), 0))
	elseif self.v.IsGlideVehicle or self.v.LVS then
		left:Rotate(Angle(0, -90, 0))
		right:Rotate(Angle(0, -90, 0))
		leftstart:Rotate(Angle(0, -90, 0))
		rightstart:Rotate(Angle(0, -90, 0))
	-- elseif self.v.LVS then
	-- 	left:Rotate(Angle(0, 90, 0))
	-- 	right:Rotate(Angle(0, 90, 0))
	-- 	leftstart:Rotate(Angle(0, 90, 0))
	-- 	rightstart:Rotate(Angle(0, 90, 0))
	end

	local traceendleft = nil
	local traceendright = nil

	-- LocalToWorld in this case uses the entity's position instead of worldspacecenter, which can lead to the traces going out of bounds due to the vehicle's origin being offset thanks to the vehicle devs negligence
	if self.v.IsGlideVehicle or self.v.LVS or self.v.IsSimfphyscar then
		traceendleft 	= self.v:LocalToWorld( left + ( Vector( 0, 1, 0 ) * 50 ) )
		traceendright 	= self.v:LocalToWorld( right + ( Vector( 0, -1, 0 ) * 50 ) )
	else
		traceendleft 	= self.v:LocalToWorld( left + ( Vector( -1, 0, 0 ) * 50 ) )
		traceendright 	= self.v:LocalToWorld( right + ( Vector( 1, 0, 0 ) * 50 ) )
	end
	
	local hull = math.max( width * 0.9, 12 )
	local mins = Vector( -hull, -hull, -4 )
	local maxs = Vector( hull, hull, 40 )

	local filter = {}
	--local constrained = self.v.UVConstrainedEntities or constraint.GetAllConstrainedEntities(self.v)

	-- if constrained then
	-- 	for _, ent in pairs(constrained) do
	-- 		if IsValid(ent) then filter[#filter + 1] = ent end
	-- 	end
	-- end
	
	for ent, _ in pairs( UVUnitVehicles ) do
		if ent == self.v then continue end
		filter[#filter + 1] = ent
	end

	for _, ent in ipairs( ents.FindByClass( "npc_trafficvehicle" ) ) do
		filter[#filter + 1] = ent
	end

	for _, ent in ipairs( UVWreckedVehicles ) do
		filter[#filter + 1] = ent
	end

	--local tr = util.TraceLine({start = center, endpos = self.v:LocalToWorld( Vector( 1, 0, 0 ) * length * 5 ), mask = MASK_SOLID, filter = {self.v}})
	local trleft = util.TraceHull( {
		start = self.v:LocalToWorld(leftstart), 
		endpos = traceendleft, 
		mins = mins, 
		maxs = maxs, 
		filter = filter, 
		whitelist = true,
		ignoreworld = true
	} )
	local trright = util.TraceHull( {
		start = self.v:LocalToWorld(rightstart), 
		endpos = traceendright, 
		mins = mins, 
		maxs = maxs, 
		filter = filter, 
		whitelist = true,
		ignoreworld = true
	} )

	if UVDebugDraw() then
		debugoverlay.SweptBox( self.v:LocalToWorld(leftstart), traceendleft, mins, maxs, angle_zero, 0.5, Color(0, 0, 255) )
		debugoverlay.SweptBox( self.v:LocalToWorld(rightstart), traceendright, mins, maxs, angle_zero, 0.5, Color(0, 0, 255) )
	end

	local trleftvalid 	= IsValid(trleft.Entity)
	local trrightvalid 	= IsValid(trright.Entity)

	local trleftvelo 	= trleftvalid and trleft.Entity:GetVelocity():LengthSqr() or 0
	local trrightvelo 	= trrightvalid and trright.Entity:GetVelocity():LengthSqr() or 0

	if trleftvalid and trrightvalid then
		return "lr", {trleftvelo, trrightvelo}
	elseif trleftvalid then
		return "l", {trleftvelo, 0}
	elseif trrightvalid then
		return "r", {0, trrightvelo}
	end
		
	return false

end

function ENT:RoadblockThink()
	if not self.v.UVRoadblock then 
		self.v.UVRoadblock = self.v 

		timer.Simple(math.random(), function()
			self:ChangeELSSiren()
		end)
	end

	-- Wreck check: ENT:Think() returns before its own wreck check while roadblocking,
	-- so damaged/wrecked roadblock units never counted as takedowns.
	if UVUnitIsWrecked( self.v ) then
		UVPlayerWreck( self.v )
		return
	end

	if not self.roadblockCalled and Chatter and Chatter:GetBool() then
		self.roadblockCalled = true
		UVChatterRoadblockDeployed( self )
	end

	self:SetThrottle( 0 )
	self:SetSteering( 0 )
	self:UVHandbrakeOn()
		
	--Set ELS
	self:SetELS(true)
	self:SetELSSound(true)

	if self.v.IsGlideVehicle then
		self.v:TriggerInput( "Throttle", 0 )
		self.v:TriggerInput( "Steer", 0 )
	end

	local unitPos = self.v:WorldSpaceCenter()
	local closestSuspect, closestDist = nil, math.huge

	for _, suspect in pairs( UVWantedTableVehicle or {} ) do
		if IsValid( suspect ) then
			local scope = UVGetScope( suspect )

			if scope and scope.InPursuit and not scope.InCooldown then
				local dist = unitPos:DistToSqr( suspect:WorldSpaceCenter() )
				if dist < closestDist then
					closestDist = dist
					closestSuspect = suspect
				end
			end
		end
	end

	local enemy = IsValid( closestSuspect ) and closestSuspect or ( IsValid( self.e ) and self.e or nil )
	local eScope = IsValid( self.e ) and UVGetScope( self.e ) or ( IsValid( enemy ) and UVGetScope( enemy ) or nil )

	if IsValid( enemy ) then
		self:SetPursuitEnemy( enemy )
	elseif self.UVTrackedEnemy then
		self:SetPursuitEnemy( self.e )
	end

	eScope = IsValid( self.e ) and UVGetScope( self.e ) or eScope

	if closestDist > 100000000 and not ( eScope and eScope.EnemyBusted ) and not ( eScope and eScope.EnemyEscaped ) and self.uvmarkedfordeletion then
		local unitCount = #ents.FindByClass( "npc_uv*" )

		if ( self.v.disengaging or self.v.roadblockingmissed ) or not OptimizeRespawn:GetBool() or ( UVGlobalPursuit.ResourcePoints <= unitCount and unitCount ~= 1 ) then
			SafeRemoveEntity( self )
			if Chatter and Chatter:GetBool() and not ( eScope and eScope.EnemyEscaping ) and not ( eScope and eScope.EnemyBusted ) then
				UVChatterLeftPursuit( self )
			end
		else
			UVOptimizeRespawn( self.v )
		end

		return
	end

	if self.v.roadblockingmissed then return end

	if not IsValid( enemy ) then return end

	local toEnemy = enemy:WorldSpaceCenter() - self.v:WorldSpaceCenter()
	if toEnemy:LengthSqr() <= 1 then return end
	if toEnemy:GetNormalized():Dot( enemy:GetVelocity() ) <= 0 then return end
	if not self:StraightToTarget( enemy, true ) then return end

	self.v.roadblockingmissed = true

	if self.v.disperse then
		self.v.roadblocking = nil
		self.v.UVRoadblock = nil
	end

	if Chatter and Chatter:GetBool() then UVChatterRoadblockMissed( self ) end
end

function ENT:GetVehiclePrefix()
    if self.v.IsScar then
        return "SCAR_"
    elseif self.v.IsSimfphyscar then
        return "Simfphys_"
    elseif self.v.LVS or self.v.LVS_GUNNER then
        return "LVS_"
    elseif self.v.IsGlideVehicle then
        return "Glide_"
    else
        return "Source_"
    end
end

function ENT:GetVehicleIdentifier()
    local id = ""
    if self.v.IsScar then
        id = self.v:GetClass()
    else
        id = self.v:GetModel() or "INVALID_MODEL"
    end

    return self:GetVehiclePrefix() .. id
end

function ENT:GetDefaultDriverModel()
	local modelTable = {
		["ModelName"] = "models/player/kleiner.mdl",
	}

    return modelTable
end

function ENT:AttachDriverModel(filename)
	if not IsValid(self.v) then return end

	local usingDefaultModel = false

	if not filename or filename == "" then
		--print("[Unit Vehicles]: Assigned Driver Model(s) for " .. self:GetClass() .. " seems to be empty. Using default model instead.")
		usingDefaultModel = true
	end

    local v = self.v
    local seat = v
    if v.IsScar then
        seat = v.Seats and v.Seats[1]
    elseif self.v.IsSimfphyscar then
        seat = v.DriverSeat
    elseif v.LVS or v.LVS_GUNNER then
        seat = v:GetDriverSeat()
    elseif v.IsGlideVehicle then
        seat = v.seats and v.seats[1]
    end

    if not IsValid(seat) then return end

	if self.v.DriverModel and IsValid(self.v.DriverModel) then self.v.DriverModel:Remove() end

    local anim = dvd.DriverAnimation[self:GetVehicleIdentifier()] or dvd.DriverAnimation[self:GetVehiclePrefix()] or "drive_jeep"

	local data = {}
	
	if not usingDefaultModel then
		data = UV_LoadFile("drivermodels", filename)
		if not data then
			print("[Unit Vehicles]: Failed to load Driver Model data '" .. filename .. "' for " .. self:GetClass() .. ".")
			usingDefaultModel = true 
		end
	end
	
	if usingDefaultModel and isfunction(self.v.UVVehicleInitialize) then
		self.v:UVVehicleInitialize()
		return
	end

	local DMMemory = usingDefaultModel and self:GetDefaultDriverModel() or util.JSONToTable(data, true)

	local model = DMMemory.ModelName
	if not util.IsValidModel(model) then
		print("[Unit Vehicles]: Driver Model '" .. model .. "' is either missing or invalid for " .. self:GetClass() .. ".")
		model = "models/player/kleiner.mdl"
	end
	
	local DriverModel = ents.Create("prop_dynamic")
	DriverModel:SetSolid(SOLID_NONE)
	DriverModel:SetMoveType(MOVETYPE_NONE)
	DriverModel:SetCollisionGroup(10)
    DriverModel:SetModel(model)
	DriverModel:SetNoDraw(true)
	DriverModel:SetPos(seat:GetPos())
	DriverModel:SetAngles(seat:GetAngles())
    DriverModel:SetParent(seat)
	DriverModel:Spawn()
	DriverModel:Activate()

	if DMMemory.Bodygroups and not DMMemory.RandomizeBodygroups then
		for index, value in pairs(DMMemory.Bodygroups) do
		    DriverModel:SetBodygroup(index, value)
		end
	else
		for k = 0, DriverModel:GetNumBodyGroups() do
			DriverModel:SetBodygroup( k, math.random( 0, DriverModel:GetBodygroupCount( k ) - 1 ) )
		end
	end

	if DMMemory.Skin and not DMMemory.RandomizeSkin then
		DriverModel:SetSkin(DMMemory.Skin)
	else
		local totalSkins = DriverModel:SkinCount()
    	if totalSkins > 0 then
    	    DriverModel:SetSkin(math.random(0, totalSkins - 1))
    	end
	end

	local color = (DMMemory.RandomizeColor and Color(math.random(0, 255), math.random(0, 255), math.random(0, 255))) 
	or (DMMemory.Color and Color(DMMemory.Color.r, DMMemory.Color.g, DMMemory.Color.b))
	or color_white

	self.v.DriverModel = DriverModel
	self.v.DriverModel.vehicle = self.v
    seat:SetSequence(0)

	local attachedEntity = DriverModel.AttachedEntity or DriverModel
	local nonUnit = (class == "npc_racervehicle" or class == "npc_trafficvehicle") and true

    timer.Simple(.1, function()
        if not IsValid(seat) then return end
        if not IsValid(DriverModel) then return end
        if not IsValid(self.v) then return end

        local a = seat:GetAttachment(assert(seat:LookupAttachment("vehicle_driver_eyes"), dvd.Texts.Errors.AttachmentNotFound))
        local d = dvd.SeatPos[self:GetVehicleIdentifier()] or dvd.SeatPos[self:GetVehiclePrefix()] or Vector(-8, 0, -32)
        local seatang = seat:WorldToLocalAngles(a.Ang)
        local seatpos = seat:WorldToLocal(a.Pos + a.Ang:Forward() * d.x + a.Ang:Right() * d.y + a.Ang:Up() * d.z)

        DriverModel:SetLocalPos(seatpos)
		DriverModel:SetLocalAngles(seatang)
        DriverModel:SetSequence(anim)

		DriverModel:SetNoDraw(false)

		for i = 0, DriverModel:GetFlexNum() - 1 do
		    DriverModel:SetFlexWeight(i, 0)
		end
		DriverModel:SetFlexScale(1)

		net.Start("UVHUDAddUV")
		net.WriteInt(DriverModel:EntIndex(), 32)
		net.WriteInt(DriverModel:GetCreationID(), 32)
		net.WriteString("drivermodel")
		net.WriteColor(color)
		net.Broadcast()
    end)
end

UV_PURSUIT_MAX_DIST_SQR = 100000000
UV_PURSUIT_ENGAGED_DIST_SQR = 4000000
UV_PURSUIT_SWITCH_HOLD = 4
UVPursuitCount = UVPursuitCount or {}

function ENT:CountsTowardPursuitBalance()
	if not IsValid( self.v ) then return false end
	if self.stopped or self.wrecked then return false end
	if self.v.disengaging or self.v.roadblocking then return false end
	if self.IsWrecked and self:IsWrecked() then return false end

	--

	return true
end

function ENT:SetPursuitEnemy( enemy )
	if not IsValid( enemy ) then enemy = nil end

	local track = ( enemy and self:CountsTowardPursuitBalance() ) and enemy or nil
	if self.e == enemy and self.UVTrackedEnemy == track then return end

	local previous = self.e
	local wasTracked = self.UVTrackedEnemy

	if IsValid( wasTracked ) then
		local left = ( UVPursuitCount[wasTracked] or 1 ) - 1
		UVPursuitCount[wasTracked] = left > 0 and left or nil
	end

	self.e = enemy
	self.UVTrackedEnemy = track

	if track then
		UVPursuitCount[track] = ( UVPursuitCount[track] or 0 ) + 1
		if not wasTracked and UVConsumePursuitSpawn then
			UVConsumePursuitSpawn( track )
		end
	end

	if wasTracked and track and previous ~= enemy then
		self.UVPursuitHold = CurTime() + UV_PURSUIT_SWITCH_HOLD
	end
end

function ENT:GetBalancedPursuitTarget()
	if not IsValid( self.v ) then return self.e end

	if not self:CountsTowardPursuitBalance() then
		if self.UVTrackedEnemy then self:SetPursuitEnemy( self.e ) end
		return self.e
	end

	if self.v.disperse or self.uvmarkedfordeletion then
		if self.UVTrackedEnemy ~= self.e then self:SetPursuitEnemy( self.e ) end
		return self.e
	end

	if self.UVTrackedEnemy ~= self.e then self:SetPursuitEnemy( self.e ) end

	local pos = self.v:WorldSpaceCenter()
	local current = self.e
	local best, bestCount, bestDist

	for _, suspect in pairs( UVWantedTableVehicle or {} ) do
		if IsValid( suspect ) then
			local scope = UVGetScope( suspect )

			if scope and scope.InPursuit and not scope.InCooldown then
				local dist = pos:DistToSqr( suspect:WorldSpaceCenter() )
				local count = UVPursuitCount[suspect] or 0

				if suspect == current then count = math.max( count - 1, 0 ) end

				if not best or count < bestCount or ( count == bestCount and dist < bestDist ) then
					best, bestCount, bestDist = suspect, count, dist
				end
			end
		end
	end

	if not IsValid( best ) then return current end
	if not IsValid( current ) or current == best then return best end

	local curScope = UVGetScope( current )
	if not curScope or not curScope.InPursuit or curScope.InCooldown then return best end
	if self.UVPursuitHold and CurTime() < self.UVPursuitHold then return current end

	local mine = math.max( ( UVPursuitCount[current] or 1 ) - 1, 0 ) if mine <= bestCount then return current end

	local curDist = pos:DistToSqr( current:WorldSpaceCenter() )
	local engaged = curDist <= UV_PURSUIT_ENGAGED_DIST_SQR
	local severe = mine >= bestCount + 2
	local uncovered = bestCount == 0

	local muchFarther = bestDist > curDist * 4 and bestDist > UV_PURSUIT_ENGAGED_DIST_SQR
	local bestOutOfRange = curDist <= UV_PURSUIT_MAX_DIST_SQR and bestDist > UV_PURSUIT_MAX_DIST_SQR

	if bestOutOfRange then return current end
	if engaged and not severe and not uncovered then return current end
	if engaged and muchFarther then return current end
	if not engaged and not severe and not uncovered and muchFarther then return current end

	return best
end

function ENT:GetClosestPursuitTarget()
	if not IsValid( self.v ) then return self.e end

	local pos = self.v:WorldSpaceCenter()
	local nearest, nearestDist

	for _, suspect in pairs( UVWantedTableVehicle or {} ) do
		if IsValid( suspect ) then
			local scope = UVGetScope( suspect )
			if scope and scope.InPursuit and not scope.InCooldown and self:Validate( suspect ) then
				local dist = pos:DistToSqr( suspect:WorldSpaceCenter() )
				if not nearest or dist < nearestDist then
					nearest, nearestDist = suspect, dist
				end
			end
		end
	end

	if not IsValid( nearest ) then return self.e end

	local curScope = IsValid( self.e ) and UVGetScope( self.e )
	local currentActive = curScope and curScope.InPursuit and not curScope.InCooldown
	if not currentActive or nearest.inunitview or nearest == self.e then return nearest end

	return self.e
end
