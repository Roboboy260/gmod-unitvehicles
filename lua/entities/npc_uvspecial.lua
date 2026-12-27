list.Set("NPC", "npc_uvspecial", {
	Name = "#uv.npc.5special",
	Class = "npc_uvspecial",
	Category = "#uv.unitvehicles"
})

AddCSLuaFile("npc_uvspecial.lua")

ENT.Base = "base_entity"
ENT.Type = "ai"

if SERVER then include("entities/uvapi.lua") end

ENT.PrintName = "UVSpecial"
ENT.Author = "UVPD Vehicular Autonomous Navigation and General Unit Automated Research Division"
ENT.Contact = "Echo"
ENT.Purpose = "To commit vehicular manslaughter."
ENT.Instruction = "Spawn on/under the vehicle until it shows a spawn effect."
ENT.Spawnable = false

local ENT = ENT

local dvd = DecentVehicleDestination

if SERVER then	
	--Setting ConVars.
	local DetectionRange = GetConVar("unitvehicle_detectionrange")
	local NeverEvade = GetConVar("unitvehicle_neverevade")
	local BustedTimer = GetConVar("unitvehicle_bustedtimer")
	local EvadeTimer = GetConVar("unitvehicle_evadetimer")
	local CanWreck = GetConVar("unitvehicle_canwreck")
	local Chatter = GetConVar("unitvehicle_chatter")
	local SpeedLimit = GetConVar("unitvehicle_speedlimit")
	local AutoHealth = GetConVar("unitvehicle_autohealth")
	local MinHeatLevel = GetConVar("unitvehicle_unit_minheat")
	local MaxHeatLevel = GetConVar("unitvehicle_unit_maxheat")
	local HeatLevels = GetConVar("unitvehicle_heatlevels")
	local PursuitTech = GetConVar("unitvehicle_unit_pursuittech")
	local OptimizeRespawn = GetConVar("unitvehicle_optimizerespawn")
	local TrafficStreaming = GetConVar("unitvehicle_trafficstreaming") 
	local Catchup = GetConVar("unitvehicle_unitcatchup")
	local UVPathClasses = {
		["npc_uvpatrol"] = true, ["npc_uvpursuit"] = true, ["npc_uvsupport"] = true,
		["npc_uvinterceptor"] = true, ["npc_uvcommander"] = true, ["npc_uvspecial"] = true,
	}
	
	function ENT:OnRemove()
		self:SetPursuitEnemy(nil)
		if table.HasValue(UVUnitsChasing, self) then
			table.RemoveByValue(UVUnitsChasing, self)
		end
		local isValid = IsValid(self.v)
		if Chatter:GetBool() and isValid and not self.wrecked and not UVTargeting then
			UVChatterOnRemove(self)
		end
		--By undoing, driving, diving in water, or getting stuck, and the vehicle is remaining.
		if isValid then
			self.v.UVSpecial = nil
			self.v.UnitVehicle = nil
			local steerinput = (math.random(-100, 100)) / 100
			if self.v.IsScar then --If the vehicle is SCAR.
				self.v.HasDriver = self.v.BaseClass.HasDriver --Restore some functions.
				self.v.SpecialThink = self.v.BaseClass.SpecialThink
				if not self.v:HasDriver() then --If there's no driver, stop the engine.
					self.v:TurnOffCar()
					self.v:HandBrakeOn()
					self.v:GoNeutral()
					self.v:NotTurning()
				end
			elseif self.v.IsSimfphyscar then --The vehicle is Simfphys Vehicle.
				self.v.GetDriver = self.v.OldGetDriver or self.v.GetDriver
				if not IsValid(self.v:GetDriver()) then --If there's no driver, stop the engine.
					self.v:StopEngine()
				end
				self.v.PressedKeys = self.v.PressedKeys or {} --Reset key states.
				self.v.PressedKeys["Shift"] = false
				if self.v.wrecked then
					local randomno = math.random(1, 3)
					if randomno == 1 then
						self.v.PressedKeys["Space"] = false
					elseif randomno == 2 then
						self.v.PressedKeys["Space"] = true
					elseif randomno == 3 then
						self.v:SetActive(false)
					end
					self.v:PlayerSteerVehicle(self, steerinput < 0 and -steerinput or 0, steerinput > 0 and steerinput or 0)
				end
			elseif not IsValid(self.v:GetDriver()) and --The vehicle is normal vehicle.
			(isfunction(self.v.StartEngine) and isfunction(self.v.SetHandbrake) and 
			isfunction(self.v.SetThrottle) and isfunction(self.v.SetSteering) and not self.v.IsGlideVehicle) or self.v.LVS then
				self.v.GetDriver = self.v.OldGetDriver or self.v.GetDriver
				--self.v:StartEngine(false) --Reset states.
				--self:UVHandbrakeOn()
				self.v:SetThrottle(0)
				if self.v.wrecked then
					if self.v.LVS then
						self.v:SetSteer(steerinput * self.v:GetMaxSteerAngle())
					else
						self.v:SetSteering(steerinput, 0)
					end
				end
			elseif self.v.IsGlideVehicle then
				self.v:TurnOff()
				self.v:TriggerInput("Throttle", 0)
				if self.v.wrecked then
					local randomno = math.random(1, 4)
					if randomno == 1 then
						self.v:TriggerInput("Handbrake", 0)
						self.v:TriggerInput("Brake", 0)
					elseif randomno == 2 then
						self.v:TriggerInput("Handbrake", 1)
						self.v:TriggerInput("Brake", 0)
					elseif randomno == 3 then
						self.v:TriggerInput("Handbrake", 0)
						self.v:TriggerInput("Brake", 1)
					elseif randomno == 4 then
						self.v:TriggerInput("Handbrake", 1)
						self.v:TriggerInput("Brake", 1)
					end
					self.v:TriggerInput("Steer", steerinput)
				else
					self.v:TriggerInput("Handbrake", 1)
					self.v:TriggerInput("Brake", 0)
				end
			end

			if self.v.roadblocking then
				self.roadblocking = true
			end
			
			self:SetELS(false)
			self:SetELSSound(false)
			self:SetHorn(false)
			
			local e = EffectData()
			e:SetEntity(self.v)
			util.Effect("entity_remove", e) --Perform an effect.
			
			if (self.uvscripted and not self.wrecked) then
				SafeRemoveEntity(self.v)
			end

			if not self.wrecked and self.v.DriverModel and IsValid(self.v.DriverModel) then 
				self.v.DriverModel:Remove() 
			end
			
		end
		
		if self.v and not self.v.disengaging and self.metwithenemy and not UVResourcePointsRefreshing and UVGlobalPursuit.ResourcePoints > 1 and not self.v.rhino and not UVOneCommanderActive and not self.roadblocking then
			UVUpdateGlobalPursuit('ResourcePoints', UVGlobalPursuit.ResourcePoints - 1)
		end	
		
	end
	
	--Find an enemy around.
	function ENT:TargetEnemy()
		local t = UVWantedTableVehicle
		local distance, nearest = math.huge, nil --The nearest enemy is the target.
		for k, v in pairs(t) do
			if self:Validate(v) and ((not v.TargetingUnit and v.closestunit == self.v) or (v.TargetingUnit == self.v)) then --Target conditions
				local d = v:WorldSpaceCenter():DistToSqr(self.v:WorldSpaceCenter())
				if distance > d then
					distance = d
					nearest = v
				end
			end
		end
		
		return nearest
	end
	
	function ENT:TargetEnemyAdvanced()
		local assigned = PursuitDistribute:GetBool() and self:GetBalancedPursuitTarget()
		if IsValid(assigned) and self:Validate(assigned) then
			local assignedScope = UVGetScope(assigned)
			if assignedScope and not assignedScope.InCooldown then return assigned end
		end

		local t = UVWantedTableVehicle
		local distance, nearest = math.huge, nil --The nearest enemy is the target.
		local availableEnemies = {}
		for k, v in pairs(t) do
			local scope = UVGetScope(v)
			local d = v:WorldSpaceCenter():DistToSqr(self.v:WorldSpaceCenter())

			if scope.InPursuit then table.insert(availableEnemies, v) end

			if self:Validate(v) and not scope.InCooldown then --Target conditions
				if distance > d then
					distance = d
					nearest = v
				end
			end
		end

		if ( not nearest ) and #availableEnemies > 0 then
			nearest = availableEnemies[math.random(1, #availableEnemies)]
		end
		
		return nearest
	end
		
	function ENT:ForgetEnemy()
		if IsValid(self.e) then
			self.e.TargetingUnit = nil
		end
		self:SetPursuitEnemy(nil)
		self.edriver = nil
	end
	
	--Validate the given enemy.
	function ENT:Validate(v)
		if not v then return false end

		local valid = 
		IsValid(v) and --Has existence
		IsValid(v:GetPhysicsObject()) and --Has physics
		not v.UnitVehicle and
		(not GetConVar("ai_ignoreplayers"):GetBool()) 
		if not valid then return false end

		if not UVPassConVarFilter(v) then return false end
		local scope = UVGetScope(v)
		if UVTargeting and not scope.InPursuit then return false end

		return true
	end
	
	function ENT:IsWrecked()
		if not self.v then return end
		if self.v:IsFlagSet(FL_DISSOLVING) then return true end
		if self.v.IsScar then
			return self.v:IsDestroyed()
		elseif self.v.IsSimfphyscar then
			return self.v:GetCurHealth() <= 0 or self.v:OnFire() or self.v.destroyed
		elseif self.v.IsGlideVehicle then
			return self.v:GetEngineHealth() <= 0 or self.v:GetIsEngineOnFire()
		elseif self.v.LVS then
			local vehEngine = self.v:GetEngine()
			return (self.v:GetHP() <= 0 or self.v.ExplodedAlready) or (vehEngine and (vehEngine:GetHP() <= 0 or vehEngine:GetDestroyed()))
		elseif isfunction(self.v.VC_GetHealth) then
			local health = self.v:VC_GetHealth(false)
			return isnumber(health) and health <= 0
		end
	end
	
	function ENT:Stop()
		self.moving = CurTime()
		self:InvalidateNavigationPath()
		self.PatrolWaypoint = nil
		self:SetELS(false)
		self:SetELSSound(false)
		self:SetHorn(false)
		if self.v.IsScar then
			self.v:GoNeutral()
			self.v:NotTurning()
			self.v:HandBrakeOn()
		elseif self.v.IsSimfphyscar then
			self.v:SetActive(true)
			self.v:StartEngine()
			self.v.PressedKeys = self.v.PressedKeys or {}
			self.v.PressedKeys["W"] = false
			self.v.PressedKeys["A"] = false
			self.v.PressedKeys["S"] = false
			self.v.PressedKeys["D"] = false
			self.v.PressedKeys["Shift"] = false
			self.v.PressedKeys["Space"] = true
			self.v.PressedKeys["joystick_throttle"] = 0
			self.v.PressedKeys["joystick_brake"] = 0
		elseif (isfunction(self.v.SetThrottle) and isfunction(self.v.SetSteering) and isfunction(self.v.SetHandbrake) and not self.v.IsGlideVehicle) or self.v.LVS then
			self.v:SetThrottle(0)
			if self.v.LVS then
				self.v:SetSteer(0)
				self.v:SetReverse(false)
			else
				self.v:SetSteering(0, 0)
			end
			self.v:SetHandbrake(true)
		elseif self.v.IsGlideVehicle then
			self.v:TriggerInput("Handbrake", 1)
			self.v:TriggerInput("Throttle", 0)
			self.v:TriggerInput("Brake", 0)
			self.v:TriggerInput("Steer", 0)
		end
	end
	
	function ENT:StraightToTarget(target, considerVelocity, checkDist)
		if not self.v or not target then
			return false
		end
		
		local targetPos = target:WorldSpaceCenter()

		if checkDist then
			if targetPos:DistToSqr(self.v:WorldSpaceCenter()) > checkDist then return false end
		end

		if considerVelocity then
			local targetVel = vector_origin
			local physObj = target:GetPhysicsObject()

			if IsValid(physObj) then
				local vel = physObj:GetVelocity()
				targetVel = vel * 5
			else
				local vel = target:GetVelocity()
				targetVel = vel * 5
			end

			targetPos = targetPos + targetVel
			local trace = util.TraceLine({
				start = target:WorldSpaceCenter(), 
				endpos = targetPos, 
				mask = (InfMap and MASK_ALL or MASK_NPCWORLDSTATIC), 
				filter = {self, self.v, target, 'glide_wheel', table.GetKeys(UVUnitVehicles)}
			})

			if trace.Hit then targetPos = trace.HitPos end
		end
	
		local startPos = self.v:WorldSpaceCenter()
		
		local tr = util.TraceLine({
			start = startPos, 
			endpos = targetPos, 
			mask = (InfMap and MASK_ALL or MASK_NPCWORLDSTATIC), 
			filter = {self, self.v, target, 'glide_wheel', table.GetKeys(UVUnitVehicles)}
		})
		
		if tr.Fraction < 0.9 then return false end
		
		-- local midPoint = (startPos + targetPos) / 2
		-- local groundCheck = util.TraceLine({
		-- 	start = midPoint,
		-- 	endpos = midPoint - Vector(0, 0, 250),
		-- 	mask = MASK_NPCWORLDSTATIC,
		-- 	filter = {self, self.v, target}
		-- })

		return true
		
		-- return groundCheck.Hit and groundCheck.Fraction < 0.7
	end

	function ENT:VisualOnTarget(target)
		if not self.v or not target then
			return
		end
		local tr = util.TraceLine({start = self.v:WorldSpaceCenter(), endpos = target:WorldSpaceCenter(), mask = MASK_OPAQUE, filter = {self.v, target}}).Fraction==1
		return tobool(tr)
	end

	function ENT:ObstaclesNearby()
		if not self.v or not self.v.rideheight then
			return
		end

		local class = self.v:GetClass()
		local pos = self.v:WorldSpaceCenter()
		pos.z = pos.z + self.v.rideheight

		local tr = util.TraceLine({start = pos, endpos = (pos+(self.v:GetVelocity()*2)), mask = MASK_NPCWORLDSTATIC})
		if tr.HitTexture == "TOOLS/TOOLSSKYBOX" then return false end
		local Fraction = tr.Fraction ~= 1
		local HitNormal = tr.HitNormal.z < 0.45 --Ignore small inclines

		return tobool(Fraction and HitNormal)
	end

	function ENT:ObstaclesNearbySide()
		if not self.v or not self.v.width then
			return
		end

		local width = self.v.width/2
		local turnleft = -1
		local turnright = 1

		local speed = self.v:GetVelocity():LengthSqr()
		speed = math.sqrt(speed)

		local left = Vector(-width,math.Clamp(speed, width, math.huge),0)
		local right = Vector(width,math.Clamp(speed, width, math.huge),0)
		local leftstart = Vector(-width,0,0)
		local rightstart = Vector(width,0,0)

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
		end
		
		local trleft = util.TraceLine({start = self.v:LocalToWorld(leftstart), endpos = (self.v:LocalToWorld(left)+(vector_up * 50)), mask = MASK_NPCWORLDSTATIC})
		local trright = util.TraceLine({start = self.v:LocalToWorld(rightstart), endpos = (self.v:LocalToWorld(right)+(vector_up * 50)), mask = MASK_NPCWORLDSTATIC})
		if trleft.HitTexture == "TOOLS/TOOLSSKYBOX" then return false end
		if trright.HitTexture == "TOOLS/TOOLSSKYBOX" then return false end
		local Fraction = trleft.Fraction ~= 1 or trright.Fraction ~= 1
		local HitNormal = trleft.HitNormal.z < 0.45 or trright.HitNormal.z < 0.45 --Ignore small inclines

		if not tobool(Fraction and HitNormal) then return false end

		if trleft.Fraction > trright.Fraction then
			return turnleft
		end
		if trleft.Fraction < trright.Fraction then
			return turnright
		end

		return false

	end

	function ENT:DetectObstacles()
		if not self.v or not self.v.width then
			return
		end

		local center = self.v:GetPos()
		local width = self.v.width/4
		local length = self.v.length/2
		local velo = self.v:GetVelocity()
		local speed = velo:LengthSqr()
		speed = math.sqrt(speed)
		
		local left = Vector(-0,math.Clamp(speed, length, 3000),20)
		local right = Vector(0,math.Clamp(speed, length, 3000),20)
		local leftstart = Vector(-width,length,20)
		local rightstart = Vector(width,length,20)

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
			traceendleft = self.v:LocalToWorld( left + ( Vector( 0, 1, 0 ) * 50 ) )
			traceendright = self.v:LocalToWorld( right + ( Vector( 0, -1, 0 ) * 50 ) )
		else
			traceendleft = self.v:LocalToWorld( left + ( Vector( -1, 0, 0 ) * 50 ) )
			traceendright = self.v:LocalToWorld( right + ( Vector( 1, 0, 0 ) * 50 ) )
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

		-- debugoverlay.Line( center, self.v:LocalToWorld( Vector( 1, 0, 0 ) * length * 5 ), .5, Color( 255, 0, 0 ), true )
		if UVDebugDraw() then
			debugoverlay.SweptBox( self.v:LocalToWorld(leftstart), traceendleft, mins, maxs, angle_zero, 0.5, Color(0, 0, 255) )
			debugoverlay.SweptBox( self.v:LocalToWorld(rightstart), traceendright, mins, maxs, angle_zero, 0.5, Color(0, 0, 255) )
		end

		-- if IsValid(tr.Entity) and tr.Entity.UnitVehicle then
		-- 	return "fr", tr.Entity:GetVelocity():LengthSqr()
		-- end

		local trleftvalid = IsValid(trleft.Entity)
		local trrightvalid = IsValid(trright.Entity)

		local trleftvelo = trleftvalid and trleft.Entity:GetVelocity():LengthSqr() or 0
		local trrightvelo = trrightvalid and trright.Entity:GetVelocity():LengthSqr() or 0

		if trleftvalid and trrightvalid then
			return "lr", {trleftvelo, trrightvelo}
		elseif trleftvalid then
			return "l", {trleftvelo, 0}
		elseif trrightvalid then
			return "r", {0, trrightvelo}
		end
		
		-- if IsValid(trleft.Entity) then
		-- 	return "l", {trleft.Entity:GetVelocity():LengthSqr(), 0}
		-- end

		-- if IsValid(trright.Entity) then
		-- 	return "r", {0, trright.Entity:GetVelocity():LengthSqr()}
		-- end
		
		return false

	end


	function ENT:FriendlyNearbySide()
		if not self.v or not self.v.width then
			return
		end

		local width = self.v.width/2

		local speed = self.v:GetVelocity():LengthSqr()
		speed = math.sqrt(speed)

		local left = Vector(-width,math.Clamp(speed, width, math.huge),0)
		local right = Vector(width,math.Clamp(speed, width, math.huge),0)
		local leftstart = Vector(-width,0,0)
		local rightstart = Vector(width,0,0)

		if self.v.IsSimfphyscar then
			left:Rotate(Angle(0, (self.v.VehicleData.LocalAngForward.y-90), 0))
			right:Rotate(Angle(0, (self.v.VehicleData.LocalAngForward.y-90), 0))
			leftstart:Rotate(Angle(0, (self.v.VehicleData.LocalAngForward.y-90), 0))
			rightstart:Rotate(Angle(0, (self.v.VehicleData.LocalAngForward.y-90), 0))
		elseif self.v.IsGlideVehicle then
			left:Rotate(Angle(0, -90, 0))
			right:Rotate(Angle(0, -90, 0))
			leftstart:Rotate(Angle(0, -90, 0))
			rightstart:Rotate(Angle(0, -90, 0))
		end
		
		local tr = util.TraceLine({start = self.v:WorldSpaceCenter(), endpos = (self.v:WorldSpaceCenter()+(self.v:GetVelocity()*2)), mask = MASK_SOLID})
		local trleft = util.TraceLine({start = self.v:LocalToWorld(leftstart), endpos = (self.v:LocalToWorld(left)+(vector_up * 50)), mask = MASK_SOLID})
		local trright = util.TraceLine({start = self.v:LocalToWorld(rightstart), endpos = (self.v:LocalToWorld(right)+(vector_up * 50)), mask = MASK_SOLID})

		if IsValid(tr.Entity) and tr.Entity.UnitVehicle then
			return tr.Entity:GetVelocity():LengthSqr()
		end

		if IsValid(trleft.Entity) and trleft.Entity.UnitVehicle then
			return trleft.Entity:GetVelocity():LengthSqr()
		end

		if IsValid(trright.Entity) and trleft.Entity.UnitVehicle then
			return trright.Entity:GetVelocity():LengthSqr()
		end
		
		return

	end
	
	function ENT:PathFindToEnemy(vectors, enemy)

		if not vectors or not isvector(vectors) or self.NavigateCooldown or self.v.roadblocking then -- or self.NavigateBlind
			return self.e and self.e:WorldSpaceCenter() or self.v:WorldSpaceCenter()
		end
		
		self.NavigateCooldown = true
		timer.Create(self._cooldownString, 1, 1, function()
			self.NavigateCooldown = nil 
		end)

		if UVNavigateRoadNetwork(self, vectors) then return end
		if not UVRoad_HasNetwork() and UVNavigateDVWaypoint(self, vectors) then
			return
		end

		if next(self.tableroutetoenemy) == nil and not self.NavigateBlind then
			self.NavigateBlind = true
			if self.returningtopatrol then
				self.returningtopatrol = nil
			end
		end

	end
	
	function ENT:FindPatrol()
		
		if next(dvd.Waypoints) == nil then
			return
		end
		
		local Waypoint = dvd.GetNearestWaypoint(self.v:WorldSpaceCenter())
		if UVTargeting and Waypoint.Neighbors then --Keep going straight whilst in pursuit
			self.PatrolWaypoint = dvd.Waypoints[Waypoint.Neighbors[math.random(#Waypoint.Neighbors)]]
		else
			self.PatrolWaypoint = Waypoint
		end
		
	end
	
	function ENT:Patrol()
		
		if next(dvd.Waypoints) == nil then
			return
		end
		
		--Determine patrol standards
		if not UVCallLocation then
			if self.respondingtocall then
				self.PatrolWaypoint = nil
				self.respondingtocall = nil
			end
			if self.returningtopatrol then
				self.returningtopatrol = true
			end
		else
			if not self.respondingtocall or not self.returningtopatrol then --Respond to call when not busy
				self.respondingtocall = true
			end
		end
		
		if self.PatrolWaypoint then
			
			if not self.patrolling then
				self.patrolling = true
			end

			local forceStop = false
			
			--Set handbrake
			if self.v.IsScar then
				self.v:HandBrakeOff()
			elseif self.v.IsSimfphyscar then
				self.v:SetActive(true)
				self.v:StartEngine()
				self.v.PressedKeys = self.v.PressedKeys or {}
				self.v.PressedKeys["Space"] = false
			elseif isfunction(self.v.SetHandbrake) and not self.v.IsGlideVehicle then
				self.v:SetHandbrake(false)
			elseif self.v.IsGlideVehicle then
				self.v:TriggerInput("Handbrake", 0)
			end
			
			if not self.respondingtocall and not self.returningtopatrol then
				self:InvalidateNavigationPath()
				self.waypointPos = self.PatrolWaypoint["Target"]+(vector_up * 50)
				self:SetELS(false)
				self:SetELSSound(false)
				self:SetHorn(false)
			elseif not self.returningtopatrol then
				if self.tableroutetoenemy and next(self.tableroutetoenemy) ~= nil then
					local Waypoint = self.tableroutetoenemy[#self.tableroutetoenemy]
					local Neighbor = self.tableroutetoenemy[(#self.tableroutetoenemy-1)]
					self.waypointPos = self:DriveOnPath()
				else
					self:PathFindToEnemy(UVCallLocation)
					self:SetELS(true)
					self:SetELSSound(true)
					self:ChangeELSSiren()
					return
				end
			else
				if self.tableroutetoenemy and next(self.tableroutetoenemy) ~= nil then
					local Waypoint = self.tableroutetoenemy[#self.tableroutetoenemy]
					local Neighbor = self.tableroutetoenemy[(#self.tableroutetoenemy-1)]
					self.waypointPos = self:DriveOnPath()
				else
					self:PathFindToEnemy(self.PatrolWaypoint["Target"])
					self:SetELS(false)
					self:SetELSSound(false)
					self:SetHorn(false)
					return
				end
			end

			local selfvelocity = self.v:GetVelocity():LengthSqr()
			
			--Patrolling techniques
			local forward = self.v.IsSimfphyscar and self.v:LocalToWorldAngles(self.v.VehicleData.LocalAngForward):Forward() or self.v:GetForward()
			local dist = self.waypointPos - self.v:WorldSpaceCenter()
			local vect = dist:GetNormalized()
			local vectdot = vect:Dot(self.v:GetVelocity())
			local throttle = dist:Dot(forward) > 0 and 1 or -1
			local right = vect:Cross(forward)
			local steer_amount = right:Length()
			local steer = right.z > 0 and steer_amount or -steer_amount
			local speedlimitmph = self.PatrolWaypoint["SpeedLimit"]
			self.Speeding = speedlimitmph^2
			
			--Unique patrolling techniques
			if self.stuck then
				if right.z > 0 then 
					steer = -1 
				else 
					steer = 1 
				end
				throttle = throttle * -1
			end --Getting unstuck
			if not self.respondingtocall and (selfvelocity > self.Speeding or selfvelocity > 1115136) then
				throttle = 0
			end
			throttle = self:ApplyPathCurvatureSpeed(throttle, selfvelocity)
			if GetConVar("unitvehicle_tractioncontrol"):GetBool() and selfvelocity > 10000 and not self.stuck then
				if self.v.IsSimfphyscar then
					if istable(self.v.Wheels) then
						for i = 1, table.Count( self.v.Wheels ) do
							local Wheel = self.v.Wheels[ i ]
							if not Wheel then return end
							if isfunction(Wheel.GetGripLoss) and Wheel:GetGripLoss() > 0 then
								throttle = throttle * Wheel:GetGripLoss() --Simfphys traction control
							end
						end
					end
				elseif self.v.IsGlideVehicle then
					local EntityMeta = FindMetaTable( "Entity" )
					local getTable = EntityMeta.GetTable
					local selfvTbl = getTable( self.v )
					local wheelslip = selfvTbl.avgForwardSlip > 0 and selfvTbl.avgForwardSlip or selfvTbl.avgForwardSlip < 0 and selfvTbl.avgForwardSlip * -1
					if wheelslip ~= false then
						throttle = throttle - (wheelslip/10) --Glide traction control
					end
				else
					local maththrottle = throttle - math.abs(steer)
					if maththrottle >= 0 then
						throttle = maththrottle
					end --Cornering
				end
			end
			if dist:Dot(forward) < 0 and not self.stuck then
				if vectdot > 0 then
					if right.z > 0 then 
						steer = -1 
					else 
						steer = 1 
					end
				else
					if right.z < 0 then 
						steer = -1 
					else 
						steer = 1 
					end
				end
			end --K turn
			if vectdot > 0 and dist:LengthSqr() < (selfvelocity*2) and selfvelocity > 774400 then
				if self.v:GetClass() == "prop_vehicle_jeep" then
					throttle = 0
				else
					throttle = -1
				end
			end --Slow down
			local turn = self:ObstaclesNearbySide()
			if turn then
				if turn == -1 then
					if vectdot > 0 then
						steer = -1
					else
						steer = 1
					end
				end
				if turn == 1 then
					if vectdot > 0 then
						steer = 1
					else
						steer = -1
					end
				end
			end

			local speedInUnits = self.v:GetVelocity():Length()

			if self.PatrolWaypoint.TrafficLight and IsValid(self.PatrolWaypoint.TrafficLight) and self.PatrolWaypoint.TrafficLight:GetNWInt("DVTL_LightColor") == 3 then
				forceStop = true
			end
			
			--When there
			if not forceStop and dist:LengthSqr() < 250000 and UVStraightToWaypoint(self.v:WorldSpaceCenter(), self.waypointPos) then
				if not self.respondingtocall and not self.returningtopatrol then
					if self.PatrolWaypoint.Neighbors then
						local WaypointTable = {}
						for k, v in pairs(self.PatrolWaypoint.Neighbors) do
							if not dvd.Waypoints[v] then continue end
							if (not self.PreviousPatrolWaypoint or self.PreviousPatrolWaypoint["Target"] ~= dvd.Waypoints[v]["Target"]) then
								table.insert(WaypointTable, v)
							end
						end --Don't turn around
						self.PreviousPatrolWaypoint = self.PatrolWaypoint
						self.PatrolWaypoint = dvd.Waypoints[WaypointTable[math.random(#WaypointTable)]] or nil
					else
						self.PatrolWaypoint = nil
					end
				elseif not self.returningtopatrol then
					if self.tableroutetoenemy then
						if next(self.tableroutetoenemy) == nil then
							self.PatrolWaypoint = nil
							self.respondingtocall = false
							self.returningtopatrol = true
							UVCallLocation = nil --Remove the call, allow for new calls to come in
							UVChatterCallResponded(self)
						end
					end --When there
				else
					if self.tableroutetoenemy then
						if next(self.tableroutetoenemy) == nil then
							self.returningtopatrol = false
						end
					end --When there
				end
			end

			if self.v.honkwhenrammed then
				self:SetHorn(true)
			else
				self:SetHorn(false)
			end
			
			-- === START OF NEW OBSTACLE DETECTION STOP LOGIC ===
			local lookDist = math.max(250, speedInUnits)
		
			local traceStart = self.v:WorldSpaceCenter()
			traceStart.z = traceStart.z + self.v.rideheight
			local carLength = self.v.length or 120
			-- Project trace slightly ahead of the vehicle to prevent clipping own bumper
			traceStart = traceStart + (forward * (carLength * 0.5 + 10))

			-- Gather all parts of the vehicle to prevent self-collision in trace
			local filterTable = self:GetTraceFilter()

			local trBlock = util.TraceHull({
				start = traceStart,
				endpos = traceStart + (forward * lookDist),
				mins = Vector(-30, -30, -10),
				maxs = Vector(30, 30, 50),
				filter = filterTable
			})

			if trBlock.Hit and IsValid(trBlock.Entity) then
				local hitEnt = trBlock.Entity
				local class = string.lower(hitEnt:GetClass() or "")
			
				-- Ignore wheels entirely to prevent phantom stops
				if not string.find(class, "wheel") then
					local isPerson = hitEnt:IsPlayer() or hitEnt:IsNPC() or hitEnt:IsNextBot()
					local isVehicle = hitEnt:IsVehicle() or string.find(class, "simfphys") or string.find(class, "lvs") or string.find(class, "scar") or string.find(class, "vehicle")
					local isProp = string.find(class, "prop_")
				
					if isPerson or isVehicle or isProp then
						forceStop = true
						throttle = 0
						steer = 0
					end
				end
			end
			if self:HasPursuitTechHazardAhead(forward, lookDist) then
				forceStop = true
				throttle = 0
				steer = 0
			end
			-- === END OF NEW OBSTACLE DETECTION STOP LOGIC ===

			local side, obstVelo = self:DetectObstacles()
			if obstVelo then
				if side == "lr" then
					if selfvelocity - obstVelo[1] > 100000 and selfvelocity - obstVelo[2] > 100000 then
						throttle = -1
					end
				elseif side == "l" then
					throttle = -1
					if selfvelocity - obstVelo[1] > 100000 then
						steer = 1
					end
				elseif side == "r" then
					throttle = -1
					if selfvelocity - obstVelo[2] > 100000 then
						steer = -1
					end
				end
			end

			--Emergency Stop
			if self.emergencystop then
				if not self.emergencystopcooldown then
					self.emergencystopcooldown = true
					timer.Simple(10, function()
						if IsValid(self) then
							self.emergencystop = nil
							self.emergencystopcooldown = nil
						end
					end)
				end

				throttle = 0
				
				forceStop = true
			end

			if forceStop then
				self.moving = CurTime()
			end

			--Set throttle/steering based on forced stop values
			if self.v.IsScar then
				if forceStop then
					self.v:GoForward(0)
					self.v:GoBack(0)
					self.v:HandBrakeOn()
					self.v:NotTurning()
				else
					if throttle > 0 then
						self.v:GoForward(throttle)
					else
						self.v:GoBack(-throttle)
					end
					if steer > 0 then
						self.v:TurnRight(steer)
					elseif steer < 0 then
						self.v:TurnLeft(-steer)
					else
						self.v:NotTurning()
					end
				end
			elseif self.v.IsSimfphyscar then
				self.v:SetActive(true)
				self.v:StartEngine()
				self.v.PressedKeys = self.v.PressedKeys or {}
				self.v.PressedKeys["Shift"] = false
				
				if forceStop then
					if selfvelocity > 10000 then
						if self.v:GetGear() >= 3 then
							throttle = -1
						else
							throttle = 1
						end
					else
						throttle = 0
						self.v.PressedKeys["Space"] = true
					end
				end

				self.v.PressedKeys["joystick_throttle"] = throttle
				self.v.PressedKeys["joystick_brake"] = throttle * -1
				
				self.v:PlayerSteerVehicle(self, steer < 0 and -steer or 0, steer > 0 and steer or 0)
			elseif self.v.IsGlideVehicle then
				if cffunctions then
					self.usenitrous = false
					CFtoggleNitrous( self.v, false )
				end
				if forceStop then
					if selfvelocity > 10000 then
						if self.v:GetGear() >= 1 then
							throttle = -1
						else
							throttle = 1
						end
					else
						throttle = 0
						self.v:TriggerInput("Handbrake", 1)
					end
				end

				self.v:TriggerInput("Throttle", throttle)
				self.v:TriggerInput("Brake", throttle * -1)
				
				steer = steer * 2 
				self.v:TriggerInput("Steer", steer)
			elseif isfunction(self.v.SetThrottle) and not self.v.IsGlideVehicle then
				local lvsReverse = false
				if throttle < 0 and self.v.LVS then
					local velo = self.v:GetVelocity()
					local norm = velo:GetNormalized()
					local dot = forward:Dot(norm)

					lvsReverse = dot < 0 or selfvelocity < 10000
					throttle = math.abs(throttle)
				end

				if self.v.LVS then self.v:SetReverse( lvsReverse ) end
				self.v:SetThrottle(throttle)
				
				if forceStop then
					if isfunction(self.v.SetHandbrake) then
						self.v:SetHandbrake(true)
					end
				end
				
				if self.v.LVS then
					self.v:SetSteer(steer * self.v:GetMaxSteerAngle())
				else
					self.v:SetSteering(steer, 0)
				end
			end
			
			--Resetting
			if not (selfvelocity < 10000 and (throttle > 0 or throttle < 0)) then 
				self.moving = CurTime()
			end
			if self.stuck then 
				self.moving = CurTime()
				if selfvelocity > 100000 and vectdot > 0 and not UVEnemyEscaping then
					self.stuck = nil
				end
			end
			
			local timeout = 1
			if timeout and timeout > 0 then
				if CurTime() > self.moving + timeout and not UVTargeting then --If it has got stuck for enough time.
					self.stuck = true
					self.moving = CurTime()
					self.PatrolWaypoint = nil

					timer.Simple(1, function() if IsValid(self.v) then self.stuck = nil end end)
					-- if not self.respondingtocall then
					-- 	self.returningtopatrol = false
					-- end
				end
			end
			
		else
			if self.patrolling then
				self.patrolling = nil
				self.Speeding = (SpeedLimit:GetFloat()*17.6)^2
			end
			self:Stop()
			self:FindPatrol()
		end

		
		
	end
	
	function ENT:UVHandbrakeOff()
		if self.v.IsScar then
			self.v:HandBrakeOff()
		elseif self.v.IsSimfphyscar then
			self.v:SetActive(true)
			self.v:StartEngine()
			self.v.PressedKeys = self.v.PressedKeys or {}
			self.v.PressedKeys["Space"] = false
		elseif isfunction(self.v.SetHandbrake) and not self.v.IsGlideVehicle then
			self.v:SetHandbrake(false)
		end
	end
	
	function ENT:UVHandbrakeOn()
		if self.v.IsScar then
			self.v:HandBrakeOn()
		elseif self.v.IsSimfphyscar then
			self.v.PressedKeys = self.v.PressedKeys or {}
			self.v.PressedKeys["Space"] = true
		elseif isfunction(self.v.SetHandbrake) and not self.v.IsGlideVehicle then
			self.v:SetHandbrake(true)
		elseif self.v.IsGlideVehicle then
			self.v:TriggerInput("Handbrake", 1)
		end
	end

	function ENT:ApplyUnitDifficulty(multiplier, catchup)
		if not IsValid(self.v) then return end

		local mult = multiplier or 1 + (GetConVar("unitvehicle_unitdifficulty"):GetFloat() or 0)

		if catchup then
			mult = mult * 2
		end

		if mult == self.perfmult then return end

		UVSetVehiclePerformanceMultiplier(self.v, mult, catchup)
		self.perfmult = mult
	end

	function ENT:PickOvertakePoint()
		self.overtakepoint = math.random(1,2) == 1 and Vector(-200, 0, 0) or Vector(200, 0, 0)
	end

	function ENT:DeployWeapon(car, slot)
		if not IsValid(car) or self.deploying then return end
		self.deploying = true

		local reactionTime = math.Rand( 0, 1 )

		timer.Simple(reactionTime, function()
			if IsValid(self) and IsValid(car) then
				UVDeployWeapon(car, slot)
				self.deploying = nil
			end
		end)
	end
	
	function ENT:Think()
		if not IsValid(self.v) then SafeRemoveEntity(self) return end
		if self.v.roadblocking then
			self:RoadblockThink()
			if self.v.roadblocking then return end
		elseif self.v.UVRoadblock then
			self.v.UVRoadblock = nil
		end
		-- if UVTargeting then return end
		self:SetPos(self.v:GetPos() + (vector_up * 50))
		self:SetAngles(self.v:GetPhysicsObject():GetAngles()+Angle(0,180,0))
		local vehiclePhys = self.__vehiclePhysicsObject or self.v:GetPhysicsObject()
		self.__vehiclePhysicsObject = vehiclePhys
		local vehicleAnglesZ = IsValid(vehiclePhys) and vehiclePhys:GetAngles().z or 0
		local vehicleVelSqr = self.v:GetVelocity():LengthSqr()
		
		if not self.spawned and not self.damaged then
			if self.v.IsGlideVehicle then
				if self.v:GetEngineHealth() <= 0.5 then
					self.damaged = true
					if Chatter:GetBool() and self.v.rammed then
						UVChatterDamaged(self)
					end
				end
			elseif self.v.IsSimfphyscar then
				if self.v:GetCurHealth() <= self.v:GetMaxHealth()/2 then
					self.damaged = true
					if Chatter:GetBool() and self.v.rammed then
						UVChatterDamaged(self)
					end
				end
			elseif not vcmod_main then
				if self.v:Health() <= self.v:GetMaxHealth()/4 then 
					self.damaged = true
					if Chatter:GetBool() and self.v.rammed then
						UVChatterDamaged(self)
					end
				end
			else
				if self.v:GetClass() == "prop_vehicle_jeep" and self.v:VC_GetHealth(true) < 25 then
					self.damaged = true
					if Chatter:GetBool() and self.v.rammed then
						UVChatterDamaged(self)
					end
				end
			end
		end
		
		--Flipping/crash
		if UVUnitIsWrecked(self.v) then
			UVPlayerWreck(self.v)
		end
		
		local eScope = IsValid(self.e) and UVGetScope(self.e) or nil

		if not UVTargeting then
			self.bountytimer = CurTime() --Bounty parameters
		end
		
		--Target nearest enemy/remove when marked for deletion
		if IsValid(self.e) and UVTargeting then
			local closestsuspect
			local closestdistancetosuspect
			local closestscope
			local suspects = UVWantedTableVehicle
			local r = math.huge
			local closestdistancetosuspect, closestsuspect = r^2
			local unitpos = self.v:WorldSpaceCenter()
			for i, w in pairs(suspects) do
				local distance = unitpos:DistToSqr(w:WorldSpaceCenter())
				if distance < closestdistancetosuspect then
					closestdistancetosuspect, closestsuspect = distance, w
					closestscope = scope
				end
			end

			local assigned if PursuitDistribute:GetBool() then
				assigned = self:GetBalancedPursuitTarget()
			else assigned = self:GetClosestPursuitTarget() end

			if assigned ~= self.e then
				self:InvalidateNavigationPath()
				self:SetPursuitEnemy(IsValid(assigned) and assigned or nil)
				eScope = IsValid(self.e) and UVGetScope(self.e) or nil
				if IsValid(self.e) then
					UVCalm = nil
					local chatterchance = math.random(1,10)
					if chatterchance == 1 and Chatter:GetBool() and IsValid(self.v) then
						UVChatterFoundMultipleEnemies(self)
					end
				end
			end
			if closestdistancetosuspect > 100000000 and 
			not (eScope and eScope.EnemyBusted) and not (eScope and eScope.EnemyEscaped) and self.uvmarkedfordeletion then
				if ( self.v.disengaging or self.v.roadblockingmissed ) or not OptimizeRespawn:GetBool() or (UVGlobalPursuit.ResourcePoints <= (#ents.FindByClass("npc_uv*")) and #ents.FindByClass("npc_uv*") ~= 1) then
					SafeRemoveEntity(self)
					if Chatter:GetBool() and not (eScope and eScope.EnemyEscaping) and not (eScope and eScope.EnemyBusted) then
						UVChatterLeftPursuit(self) 
					end
				else
					UVOptimizeRespawn(self.v)
				end
			end
		elseif TrafficStreaming:GetBool() then
			local suspects = UVPotentialSuspects
			if next(UVPotentialSuspects) ~= nil then
				local closestsuspect
				local closestdistancetosuspect
				local closestscope
				local r = math.huge
				local closestdistancetosuspect, closestsuspect = r^2
				local unitpos = self.v:WorldSpaceCenter()
				for i, w in pairs(suspects) do
					local distance = unitpos:DistToSqr(w:WorldSpaceCenter())
					if distance < closestdistancetosuspect then
						closestdistancetosuspect, closestsuspect = distance, w
						closestscope = scope
					end
				end
				if closestdistancetosuspect > 100000000 and self.uvmarkedfordeletion then
					SafeRemoveEntity(self)
				end
			end
		end
		
		if not self:Validate(self.e) then --If it doesn't have an enemy.

			self:ApplyUnitDifficulty(1)

			if (UVEnemyBusted and #UVWantedTableVehicle == 0) or self.stopped or GetConVar("ai_disabled"):GetBool() then --Stop moving
				self:Stop()
			else --Patrol
				self:Patrol()
				-- if self.v.roadblocking and not self.spawned then
				-- 	self.v.roadblocking = nil
				-- end
			end
			
			if UVTargeting then 
				self:InvalidateNavigationPath()
				local enemy = self:TargetEnemyAdvanced() --Find an ongoing pursuit.
				if IsValid(enemy) then
					self.idle = nil
					self:SetPursuitEnemy(enemy)
					eScope = IsValid(self.e) and UVGetScope(self.e) or nil
				
					if not enemy.UVWanted then
						enemy.UVWanted = enemy
					end
					local driver = UVGetDriver(self.e)
					if isfunction(self.e.GetDriver) and IsValid(driver) and driver:IsPlayer() then 
						self.edriver = driver
						
					else
						self.edriver = nil
					end
					self.moving = CurTime()
					if Chatter:GetBool() then
						if self.v.roadblocking then
							UVChatterRoadblockDeployed(self)
						else
							UVChatterResponding(self)
						end
					end
				end
			else
				local enemy = self:TargetEnemy() --Find an enemy.
				if enemy then
					local scope = UVGetScope(enemy)
					local isPursuable = scope.Bounty >= GetConVar("unitvehicle_unit_heatminimumbounty1"):GetInt() or ( UVTargeting and scope.FinesDue >= 500 )
					if IsValid(enemy) and not isPursuable then
						self:SetPursuitEnemy(enemy)
						eScope = IsValid(self.e) and UVGetScope(self.e) or nil
					
						if not enemy.UVWanted then
							enemy.UVWanted = enemy
						end
	
						
	
						self.moving = CurTime()
						self.idle = nil
						self.aggressive = nil
	
						if not UVCalm then
							UVCalm = true
						end
	
						UVInitiateTrafficStop( self.v, self.e )
						if not self.v.rammed then
							if Chatter:GetBool() then
								UVChatterTrafficStopSpeeding(self)
							end
						else
							if Chatter:GetBool() then
								UVChatterTrafficStopRammed(self) 
							end
						end
					end	
				end
			end 
			
			if UVEnemyBusted then
				self.moving = CurTime()
			end
			
			self.idle = true
			
			if self.chasing and IsValid(self.e) then
				self.chasing = nil
			end
			
			if not self.toofar then
				self.toofar = true
			end
			
			if table.HasValue(UVUnitsChasing, self) then
				table.RemoveByValue(UVUnitsChasing, self)
			end
			
		else --It does.
			
			self.chasing = true
			
			if self.idle then
				self.idle = nil
			end
			
			--Drive the vehicle.
			--Set handbrake off.
			
			if self.v.IsScar then
				self.v:HandBrakeOff()
			elseif self.v.IsSimfphyscar then
				self.v:SetActive(true)
				self.v:StartEngine()
				self.v.PressedKeys = self.v.PressedKeys or {}
				self.v.PressedKeys["Space"] = false
			elseif isfunction(self.v.SetHandbrake) and not self.v.IsGlideVehicle then
				self.v:SetHandbrake(false)
			elseif self.v.IsGlideVehicle then
				self.v:TriggerInput("Handbrake", 0)
			end
			
			--Figures
			local forceStop = false

			local edist --Fixed/Varied distance between the vehicle and the enemy.
			if not self.formationpoint then
				edist = self.e:WorldSpaceCenter() - self.v:WorldSpaceCenter()
			else
				edist = self.e:LocalToWorld(self.formationpoint) - self.v:WorldSpaceCenter()
			end
			local edistSqr = edist:LengthSqr()
			
			local eedist = self.e:WorldSpaceCenter() - self.v:WorldSpaceCenter() --Fixed distance between the vehicle and the enemy.
			local eedistSqr = eedist:LengthSqr()
			
			local selfvelocity = self.v:GetVelocity():LengthSqr()
			local enemyvelocity = self.e:GetVelocity():LengthSqr()

			local suspectPos = self.e:WorldSpaceCenter()
			local suspectLocal = self.e:WorldToLocal(suspectPos)

			-- pursuit tactic
			local forward = (self.v.IsSimfphyscar and self.v:LocalToWorldAngles(self.v.VehicleData.LocalAngForward):Forward() or self.v:GetForward())

			local enemyVel = self.e:GetVelocity()
			local enemyVelLenSqr = enemyVel:LengthSqr()
			local eedistNorm = eedist:GetNormalized()
			local suspectPulledOver = enemyVelLenSqr <= UVBustSpeed * 30
			local suspectHeadingTowardNPC = enemyVelLenSqr > 30976 and enemyVel:GetNormalized():Dot(eedistNorm) < -0.3
			local suspectHeadingAwayFromNPC = enemyVelLenSqr > 30976 and enemyVel:GetNormalized():Dot(eedistNorm) > 0.3
			local suspectBehindNPC = eedist:Dot(forward) < 0
			local suspectSameDirectionAsNPC = enemyVelLenSqr > 30976 and enemyVel:GetNormalized():Dot(forward) > 0

			local selfOvertake = (self.formationpoint and
			(math.abs(self.formationpoint.x) == 0) and
			self.formationpoint.y > 0 or self.driveinfront) and
			not suspectBehindNPC and
			suspectSameDirectionAsNPC and
			selfvelocity > (enemyVelLenSqr)

			if not self.overtakepoint then
				self:PickOvertakePoint()
			end

			local suspectOnRoad = UVRoad_IsOnRoad(suspectPos, self.e)

			self.tableroutetoenemy = self.tableroutetoenemy or {}
			local straightToEnemy = self:StraightToTarget(self.e, false)
			local distanceCheck = eedistSqr <= 1500000
			-- if DVWaypointsDistanceBased:GetBool() then
			-- 	distanceCheck = eedistSqr <= 1500000
			-- end
			local suspectInView = not (eScope and eScope.EnemyEscaping) and straightToEnemy
			local shouldGoTowards = (suspectHeadingAwayFromNPC or suspectPulledOver or not suspectOnRoad)
			local useDirectDriveBranch = suspectInView and shouldGoTowards and distanceCheck
			-- if suspectSameDirectionAsNPC and not suspectPulledOver then
			-- 	useDirectDriveBranch = suspectInView and distanceCheck
			-- end
			-- if suspectSameDirectionAsNPC and not suspectPulledOver and not suspectOnRoad and suspectBehindNPC then
			-- 	followSuspectHeadingOnGrid = false
			-- end
			if suspectInView and suspectHeadingTowardNPC and self.v.rhino then useDirectDriveBranch = true end
			local followSuspectHeadingOnGrid = (suspectOnRoad and suspectBehindNPC and suspectSameDirectionAsNPC) or (InfMap and suspectOnRoad and suspectSameDirectionAsNPC and not suspectInView)
			if InfMap and eedistSqr > 1000000 and not suspectBehindNPC then followSuspectHeadingOnGrid = false end
			local obstaclesNearbySide = self:ObstaclesNearbySide()

			if InfMap and ( suspectSameDirectionAsNPC and not suspectPulledOver and suspectOnRoad and ( not suspectInView or suspectBehindNPC ) ) and not self.v.rhino then
				followSuspectHeadingOnGrid = true
				useDirectDriveBranch = false
			end

			if ( suspectInView and distanceCheck ) or ( suspectInView and not suspectOnRoad ) then
				useDirectDriveBranch = true
			end

			if useDirectDriveBranch then
				if (not suspectOnRoad or suspectHeadingAwayFromNPC or suspectPulledOver or rhinoForceDirect) and next(self.tableroutetoenemy) ~= nil then
					self:InvalidateNavigationPath()
				end
				if self.NavigateBlind then
					self.NavigateBlind = nil
				end
				if self.NavigateCooldown then
					self.NavigateCooldown = nil
					timer.Remove(self._cooldownString)
				end
				local point = selfOvertake and self.e:LocalToWorld(self.overtakepoint) or self.formationpoint and self.e:LocalToWorld(self.formationpoint) or self.e:WorldSpaceCenter()
				if UVCalm or (eScope and eScope.EnemyEscaping) or obstaclesNearbySide then
					self.targetpos = self.e:WorldSpaceCenter()
				elseif self.v.rhino then
					self.targetpos = (self.e:WorldSpaceCenter() + (self.e:GetVelocity() / 2))
				elseif enemyvelocity <= UVBustSpeed * 10 then
					self.targetpos = (self.e:WorldSpaceCenter() + self.e:GetVelocity())
				else
					self.targetpos = (point + self.e:GetVelocity())
				end
			-- elseif followSuspectHeadingOnGrid and not self.v.rhino then
			-- 	local suspectDir = enemyVelLenSqr > 0 and enemyVel:GetNormalized() or forward
			-- 	local aheadDist = 2000
			-- 	local aheadTarget = suspectPos + suspectDir * aheadDist

			-- 	local myPos = self.v:WorldSpaceCenter()
			-- 	local Waypoint, WaypointID = dvd.GetNearestWaypoint(myPos)
				
			-- 	self.targetpos = myPos + suspectDir * 2000

			-- 	if Waypoint and Waypoint.Target then

			-- 		-- searches for waypoints that are neighboring the nearest waypoint to unit (right way)
			-- 		local laneStart = Waypoint.Target
			-- 		local neighborTarget

			-- 		local bestDot = -1

			-- 		if Waypoint.Neighbors then	
			-- 			for _, n in pairs( Waypoint.Neighbors ) do
			-- 				local waypoint = dvd.Waypoints[n]

			-- 				local dir = ( waypoint.Target - laneStart ):GetNormalized()
			-- 				local dot = dir:Dot( suspectDir )

			-- 				if dot > bestDot then
			-- 					bestDot = dot
			-- 					neighborTarget = waypoint.Target
			-- 				end
			-- 			end
			-- 		end

			-- 		-- if we can't find any viable neighbors then we can assume that the pursuit is going the wrong way,
			-- 		-- for which we must look for waypoints that connect to the nearest waypoint
			-- 		-- (tried to keep it optimized ¯\_(ツ)_/¯)
			-- 		if 0 > bestDot then
			-- 			local possibleNeighbors = {}
			-- 			local bestDot = -1
						
			-- 			for _, waypoint in pairs( dvd.Waypoints ) do
			-- 				if not waypoint.Neighbors then continue end
			-- 				if not table.HasValue( waypoint.Neighbors, WaypointID ) then continue end
							
			-- 				local direction = ( waypoint.Target - laneStart ):GetNormalized()
			-- 				local dot = direction:Dot( suspectDir )
							
			-- 				if dot > bestDot then
			-- 					bestDot = dot
			-- 					neighborTarget = waypoint.Target
			-- 				end
			-- 			end
			-- 		end

			-- 		if neighborTarget then
			-- 			self.targetpos = neighborTarget
			-- 		else
			-- 			self.targetpos = myPos + suspectDir * 2000
			-- 		end
			-- 	end

			else
				self:TryRefreshPathToTarget(self.e)
				self.targetpos = self:DriveOnPath()
			end
			-- 	if next(self.tableroutetoenemy) ~= nil and #self.tableroutetoenemy > 1 then
			-- 	self.targetpos = self:DriveOnPath()
			-- 	if next(self.tableroutetoenemy) == nil then
			-- 		self.targetpos = self.e:WorldSpaceCenter()
			-- 	else
			-- 		local toTarget = self.targetpos - self.v:WorldSpaceCenter()
			-- 		if toTarget:LengthSqr() < 10000 then
			-- 			self:InvalidateNavigationPath()
			-- 			self.targetpos = self.e:WorldSpaceCenter()
			-- 		end
			-- 	end
			-- else
			-- 	self:PathFindToEnemy(self.e:WorldSpaceCenter())
			-- 	if next(self.tableroutetoenemy) ~= nil and #self.tableroutetoenemy > 1 then
			-- 		self.targetpos = self:DriveOnPath()
			-- 		if next(self.tableroutetoenemy) == nil then
			-- 			self.targetpos = self.e:WorldSpaceCenter()
			-- 		else
			-- 			local toTarget = self.targetpos - self.v:WorldSpaceCenter()
			-- 			if toTarget:LengthSqr() < 10000 then
			-- 				self:InvalidateNavigationPath()
			-- 				self.targetpos = self.e:WorldSpaceCenter()
			-- 			end
			-- 		end
			-- 	else
			-- 		if self.NavigateBlind then
			-- 			self.NavigateBlind = nil
			-- 		end
			-- 		if self.NavigateCooldown then
			-- 			self.NavigateCooldown = nil
			-- 			timer.Remove(self._cooldownString)
			-- 		end
			-- 		if (not self.formationpoint or enemyvelocity <= UVBustSpeed * 30)
			-- 			or UVCalm or (eScope and eScope.EnemyEscaping) or obstaclesNearbySide then
			-- 			if self.v.rhino then
			-- 				self.targetpos = (self.e:WorldSpaceCenter() + (self.e:GetVelocity() / 2)) --Drive infront of the enemy (Rhino)
			-- 			elseif (not self.driveinfront or obstaclesNearbySide) then
			-- 				self.targetpos = self.e:WorldSpaceCenter() --Drive towards the enemy
			-- 			else
			-- 				self.targetpos = (self.e:WorldSpaceCenter() + self.e:GetVelocity()) --Drive infront of the enemy
			-- 			end
			-- 		else
			-- 			self.targetpos = (self.e:LocalToWorld(self.formationpoint) + self.e:GetVelocity())
			-- 		end
			-- 	end
			-- end
			
			--Driving techniques
			forward = self.v.IsSimfphyscar and self.v:LocalToWorldAngles(self.v.VehicleData.LocalAngForward):Forward() or self.v:GetForward() --Forward vector.
			local dist = self.targetpos - self.v:WorldSpaceCenter() --Varied distance between the vehicle and the enemy.
			local distSqr = dist:LengthSqr()
			local dist2DSqr = dist:Length2DSqr()
			local distDotForward = dist:Dot(forward)
			local edist2DSqr = edist:Length2DSqr()
			local edistDotForward = edist:Dot(forward)
			local eedist2DSqr = eedist:Length2DSqr()
			local eedistDotForward = eedist:Dot(forward)
			local vect = dist:GetNormalized() --Enemy direction vector.
			local vectdot = vect:Dot(self.v:GetVelocity()) --Dot product, velocity and direction.
			local throttle = distDotForward > 0 and 1 or -1 --Throttle depends on their positional relationship.
			local right = vect:Cross(forward) --The enemy is right side or not.
			local steer_amount = right:Length() --Steering parameter/sensitivity.
			local steer = right.z > 0 and steer_amount or -steer_amount --Actual steering parameter.
			local evect = edist:GetNormalized() --Fixed enemy direction vector.
			local eevectdot = evect:Dot(self.v:GetVelocity()) --Fixed dot product, velocity and direction.
			local eeright = evect:Cross(forward) --Fixed value for when enemy is right side or not.
			local evectdot = vect:Dot(self.e:GetVelocity()) --Enemy's dot product, velocity and direction.
			local eeevectdot = evect:Dot(self.e:GetVelocity()) --Fixed enemy's dot product, velocity and direction.
			local eforward = self.e.IsSimfphyscar and --Forward vector.
			self.e:LocalToWorldAngles(self.e.VehicleData.LocalAngForward):Forward() or self.e:GetForward() --Enemy foward vector
			local edistDotEForward = edist:Dot(eforward)
			local eright = vect:Cross(eforward) --The pursuer is right side or not
			local eevect = eedist:GetNormalized() --Fixed enemy direction vector.
			local eeeright = eevect:Cross(forward) --Fixed value for when enemy is right side or not.
			local straightToEnemy = self:StraightToTarget(self.e, true)
			local visualOnEnemy = self:VisualOnTarget(self.e)
			local ph = self.v:GetPhysicsObject() --Get pursuer's physics
			if not (ph and IsValid(ph)) then return end
			local eph = self.e:GetPhysicsObject() --Get enemy's physics
			if not (eph and IsValid(eph)) then return end
			
			--Unique driving techniques
			if not useDirectDriveBranch and not distanceCheck then
				if self.stuck then
					if right.z > 0 then steer = -1 else steer = 1 end
					if (eScope and eScope.EnemyEscaping) then throttle = -1 else throttle = throttle * -1 end
				elseif distDotForward < 0 then
					if vectdot > 0 then
						if right.z > 0 then
							steer = -1
						else
							steer = 1
						end
					else
						if right.z < 0 then
							steer = -1
						else
							steer = 1
						end
					end
				end --K turn
			elseif ((eScope and eScope.EnemyEscaping) or not straightToEnemy) and not self.stuck then
				if distDotForward < 0 and not self.stuck then
					if vectdot > 0 then
						if right.z > 0 then 
							steer = -1 
						else 
							steer = 1 
						end
					else
						if right.z < 0 then 
							steer = -1 
						else 
							steer = 1 
						end
					end
				end --K turn
				local turn = obstaclesNearbySide
				if turn then
					if turn == -1 then
						if vectdot > 0 then
							steer = -1
						else
							steer = 1
						end
					end
					if turn == 1 then
						if vectdot > 0 then
							steer = 1
						else
							steer = -1
						end
					end
				end
			elseif (distSqr > 250000 or distSqr < 250000 and not straightToEnemy) and self.stuck then --No eyes on the target
				if right.z > 0 then steer = -1 else steer = 1 end
				if (eScope and eScope.EnemyEscaping) then throttle = -1 else throttle = throttle * -1 end
			elseif UVCalm then
				if distDotForward < 0 and dist2DSqr > 250000 and vectdot > 0 and not self.stuck then
					if eeevectdot > 0 or enemyvelocity < 100000 then
						if right.z > 0 then steer = -1 else steer = 1 end
					else
						throttle = throttle * -1
					end
				end --K/J turn
				if selfvelocity > math.max(250000, enemyvelocity) or eedistSqr < 250000 then
					forceStop = true
				end
			else --Getting unstuck
				if distDotForward < 0 and dist2DSqr > 250000 and vectdot > 0 and not self.stuck then
					if eeevectdot > 0 or enemyvelocity < 100000 then
						if right.z > 0 then steer = -1 else steer = 1 end
					else
						throttle = throttle * -1
					end
				end --K/J turn
				if eeeright.z > -0.2 and eeeright.z < 0.2 and eeevectdot < 0 and eedistDotForward < 0 and eedist2DSqr < 250000 and self.aggressive then
					throttle = -1
				end --Brake checking
				if selfvelocity > enemyvelocity and edistDotForward > 0 and edistDotEForward > 0 and eevectdot > 0 and eeevectdot > 0 and edist2DSqr < 250000 and enemyvelocity > 250000 then
					if self.aggressive and not self.formationpoint and eright.z > -0.5 and eright.z < 0.5 then throttle = 2 end
				end --PIT technique/get infront
				if edistDotForward < 0 and (edist2DSqr > 100000 or self.formationpoint) and eevectdot < 0 and distanceCheck then
					if eeevectdot > 0 or enemyvelocity < 100000 then
						throttle = 0
						if self.v.IsSimfphyscar or self.v.IsGlideVehicle then
							self:UVHandbrakeOn()
						end
						if right.z < 0 then steer = -1 else steer = 1 end 
					else 
						if (enemyvelocity/1.25) > selfvelocity then 
							throttle = 1 
						else
							if self.v.IsSimfphyscar or self.v.IsGlideVehicle then
								throttle = throttle * -1
							else
								throttle = 0
							end
						end
					end
				end --U turn/rolling roadblock
				if enemyvelocity < 100000 and dist2DSqr < selfvelocity and distanceCheck then
					if self.v.IsSimfphyscar or self.v.IsGlideVehicle then
						throttle = throttle * -1
					else
						self:UVHandbrakeOn()
					end
				end --Slow down when enemy's stopped
				--if selfvelocity < 100000 and enemyvelocity > 100000 and evectdot < 0 then throttle = 0 end --Create roadblock	
				if dist:Dot(forward) < 0 and vectdot < 0 and evectdot < 0 and dist:Dot(eforward) < 0 and enemyvelocity > 100000 then 
					steer = eright.z
					if eright.z < 0.5 and eright.z > -0.5 then if right.z > 0.75 then steer = -1 elseif right.z < -0.75 then steer = 1 end end
				end --Herding
				
				--Ramming
				if edistDotForward > 0 and eeevectdot < 0 and enemyvelocity > 100000 and (straightToEnemy or not self.aggressive) then
					if self.aggressive then 
						self:SetHorn(true) 
					end
				elseif not self.ramming then
					self:SetHorn(false)
				end
				
				--If the vehicle is too close to the enemy...
				if (edist2DSqr < 100000 and eevectdot < 0 and enemyvelocity > 100000 and eeevectdot < 0) and not self.formationpoint and not obstaclesNearbySide then 
					if not self.driveinfront and not self.formationpoint then
						if selfvelocity > enemyvelocity then
							throttle = 0
						else
							throttle = 2
						end
					else
						if selfvelocity < enemyvelocity then 
							throttle = 2 
						else
							throttle = 0
						end
					end
				end --Herding technique
				if enemyvelocity < 30976 and dist2DSqr < 100000 and straightToEnemy and distanceCheck then
					throttle = 0 
					if vectdot < 0 or eright.z > -0.2 and eright.z < 0.2 then self:UVHandbrakeOn() end
				end --Pinning/boxing in
			end

			if self.v.rhino then
				local eeeevectdot = eevect:Dot(self.e:GetVelocity()) --Fixed enemy's dot product, velocity and direction.
				if edistSqr < 25000000 and eeeevectdot > 0 and enemyvelocity > selfvelocity then
					if not self.v.rhinohit then
						self.v.rhinohit = true
						if Chatter:GetBool() and UVTargeting and not self.v.roadblocking and not self.v.disperse then
							UVSoundChatter(self, self.voice, "rhinomiss", 1)
						end
					end
				end
				if edistDotForward > 0 and eeeevectdot < 0 and enemyvelocity > 100000 and (straightToEnemy or not self.aggressive) then 
					if selfvelocity < enemyvelocity then 
						throttle = 2
					else 
						throttle = 0 
					end
				end
				if right.z > -0.1 and right.z < 0.1 then
					steer = 0
				end
			end --Rhino

			--Awareness to friendly vehicles
			if useDirectDriveBranch or distanceCheck then
			local t = UVUnitVehicles
			local distance, nearest = math.huge, nil --The nearest friendly.
			for k, f in pairs(t) do
				if f ~= self.v and IsValid(f) then --Friendly conditions
					local d = f:WorldSpaceCenter():DistToSqr(self.v:WorldSpaceCenter())
					if distance > d then
						distance = d
						nearest = f --Friendly
						local fforward = f.IsSimfphyscar and f:LocalToWorldAngles(f.VehicleData.LocalAngForward):Forward() or f:GetForward() --Forward vector.
						local fdist = f:WorldSpaceCenter() - self.v:WorldSpaceCenter() --Distance between the vehicle and the friendly.
						local fedist = self.e:WorldSpaceCenter() - f:WorldSpaceCenter() --Distance between the enemy and the friendly.
						local fvect = fdist:GetNormalized() --Friendly direction vector.
						local fvectdot = fvect:Dot(self.v:GetVelocity()) --Dot product, velocity and direction.
						local fright = fvect:Cross(forward) --The friendly is right side or not.
						if distSqr > fedist:LengthSqr() then
							if fvectdot > 0 then
								if UVCalm and fdist:LengthSqr() < 100000 then
									throttle = -1
								elseif fdist:LengthSqr() < 100000 and enemyvelocity > 200000 and not self.formationpoint then
									if selfvelocity > f:GetVelocity():LengthSqr() and fdist:Dot(forward) > 0 then
										throttle = 2
									end
								end
							end
						end -- Follow behind
						if fvectdot > 0 and f:GetVelocity():LengthSqr() < (UVBustSpeed*2) and distSqr < 2500000 and selfvelocity > fdist:LengthSqr() and enemyvelocity < (UVBustSpeed*2) then
							if fright.z < 0.1 and fright.z > -0.9 then
								steer = 1
							end
							if fright.z > -0.1 and fright.z < 0.9 then 
								steer = -1
							end
						end -- Surronding target vehicles
					end
				end
			end
			end

			local side, obstVelo = self:DetectObstacles()
			if obstVelo then
				if side == "lr" then
					if selfvelocity - obstVelo[1] > 100000 and selfvelocity - obstVelo[2] > 100000 then
						throttle = -1
					end
				elseif side == "l" then
					throttle = -1
					if selfvelocity - obstVelo[1] > 100000 then
						steer = 1
					end
				elseif side == "r" then
					throttle = -1
					if selfvelocity - obstVelo[2] > 100000 then
						steer = -1
					end
				end
			end

			throttle = self:ApplyPathCurvatureSpeed(throttle, selfvelocity)

			-- PURSUIT TECH
			if self.v.PursuitTech and PursuitTech:GetBool() then
				for i, v in pairs(self.v.PursuitTech) do
					if v.Tech == 'Repair Kit' then
						if self.v.IsGlideVehicle then
							if self.v:GetChassisHealth() <= (self.v.MaxChassisHealth / 3) then
								self:DeployWeapon(self.v, i)
							else
								for _, v in pairs(self.v.wheels) do
									if IsValid(v) and v.bursted and not self.repairtimer then
										local id = "tire_repair"..self.v:EntIndex()
										self.repairtimer = true

										timer.Create(id, 1, 1, function()
											if IsValid(self.v) then
												self:DeployWeapon(self.v, i)
												timer.Simple(5, function() self.repairtimer = false; end)
											end
										end)
										break
									end
								end
							end
						elseif self.v.IsSimfphyscar then
							if self.v:GetCurHealth() <= (self.v:GetMaxHealth() / 3) then
								self:DeployWeapon(self.v, i)
							else
								for _, wheel in pairs(self.v.Wheels) do
									if IsValid(wheel) and wheel:GetDamaged() and not self.repairtimer then
										local id = "tire_repair"..self.v:EntIndex()
										self.repairtimer = true

										timer.Create(id, 1, 1, function()
											if IsValid(self.v) then
												self:DeployWeapon(self.v, i)
												timer.Simple(5, function() self.repairtimer = false; end)
											end
										end)
										break
									end
								end
							end
						elseif vcmod_main and self.v:GetClass() == "prop_vehicle_jeep" then
							if self.v:VC_getHealth() and self.v:VC_getHealthMax() and self.v:VC_getHealth() <= (self.v:VC_getHealthMax() / 3) then
								self:DeployWeapon(self.v, i)
							end
						end
					elseif not (self.v.roadblocking or UVCalm or (eScope and eScope.EnemyEscaping) or not self.aggressive) then
						if v.Tech == 'Spikestrip' then
							if eeevectdot < 0 and eedist:Length2DSqr() < 25000000 and eedist:Length2DSqr() > 100000 then
								self:DeployWeapon(self.v, i)
							end
						elseif v.Tech == 'ESF' then
							if eedistSqr < 6250000 then
								self:DeployWeapon(self.v, i)
							end
						elseif v.Tech == 'EMP' then
							if UVIsVehicleInCone( self.v, self.e, 90, 1000000 ) then
								self:DeployWeapon(self.v, i)
							end
						elseif v.Tech == 'Killswitch' then
							if eedistSqr < 250000 then
								self:DeployWeapon(self.v, i)
							end
						elseif v.Tech == 'Shock Ram' then
							if not self.shrampreferredrange then
								self.shrampreferredrange = math.random(10000, 1000000) --Each Unit has their own preferred range :)
							end

							if UVIsVehicleInCone( self.v, self.e, 20, self.shrampreferredrange ) then
								self:DeployWeapon(self.v, i)
							end
						elseif v.Tech == 'GPS Dart' then
							if not self.gpspreferredrange then
								self.gpspreferredrange = math.random(10000, 1000000) --Each Unit has their own preferred range :)
							end

							if UVIsVehicleInCone( self.v, self.e, 10, self.gpspreferredrange ) then
								self:DeployWeapon(self.v, i)
							end
						elseif v.Tech == 'Grappler' then
							if eedistSqr < 1000000 and not IsValid(self.v.grappler) then
								self:DeployWeapon(self.v, i)
							end
						end
					end
				end
			end

			--Busting 
			local btimeout = GetConVar("unitvehicle_bustedtimer"):GetFloat()

			--Resetting
			if not (selfvelocity < 10000 and (throttle > 0 or throttle < 0)) then --Reset conditions.
				self.moving = CurTime()
			end
			if self.displaybusting then
				self.moving = CurTime()
			end
			if self.stuck then 
				self.moving = CurTime()
				if selfvelocity > 100000 and vectdot > 0 and not (eScope and eScope.EnemyEscaping) then
					self.stuck = nil
				end
			end

			local timeout = 1
			if timeout and timeout > 0 then
				if CurTime() > self.moving + timeout then --If it has got stuck for enough time.
					self.stuck = true
					self.moving = CurTime()
					if self.toofar and self.uvmarkedfordeletion then
						UVOptimizeRespawn(self.v)
						self.stuck = nil
					end
					timer.Simple(1, function() if IsValid(self.v) then self.stuck = nil end end)
				end
			end

			--First encounter with enemy
			if not self.metwithenemy and edistSqr < 25000000 and self:StraightToTarget(self.e) then
				self.metwithenemy = true
				local chance = math.random(1,5)
				if chance == 1 and Chatter:GetBool() and UVTargeting and not (eScope and eScope.EnemyEscaping) and not self.v.roadblocking and not self.v.disperse then
					UVChatterOnScene(self) 
				end
			end
			
			--Bounty
			local botimeout = 10
			if botimeout then
				if CurTime() > self.bountytimer + botimeout then
					self.bountytimer = CurTime()
					local aggressive = math.random(0,1)
					if aggressive == 0 then
						self.driveinfront = nil
					else
						self.driveinfront = true
					end
					local MathAggressive = math.random(1,10) 
					if MathAggressive == 1 then
						if not self.aggressive and UVTargeting then
							self.aggressive = true
						else
							self.aggressive = nil
						end
						self:PickOvertakePoint()
					elseif MathAggressive == 2 then
						if Chatter:GetBool() and HeatLevels:GetBool() and IsValid(self.v) and not UVCalm and #UVUnitsChasing == 1 then
							UVChatterRequestBackup(self)
						end
					elseif MathAggressive == 3 then
						if Chatter:GetBool() and not UVCalm then
							UVChatterRequestSitrep(self)
						end
					else
						local MathAggressive2 = math.random(1,10)
						if Chatter:GetBool() and MathAggressive2 == 1 and not (eScope and eScope.EnemyEscaping) then
							UVChatterRequestDisengage(self)
						end
					end
					local driver = UVGetDriver(self.e)
					if isfunction(self.e.GetDriver) and IsValid(driver) and driver:IsPlayer() then 
						self.edriver = driver
						
					else
						self.edriver = nil
					end
					local MathSiren = math.random(1,100)
					if MathSiren < 30 then
						self:ChangeELSSiren()
					end
					if Chatter:GetBool() and enemyvelocity > 100000 and self:StraightToTarget(self.e) and MathAggressive ~= 1 then
						UVChatterCloseToEnemy(self, self.e) 
					end
				end
			end
			
			if GetConVar("unitvehicle_tractioncontrol"):GetBool() and selfvelocity > 10000 and not self.stuck then
				if (useDirectDriveBranch or distanceCheck) and not (eScope and eScope.EnemyEscaping) and straightToEnemy and self.metwithenemy then
					if math.abs(steer) > 0.5 and selfvelocity > math.max(250000, enemyvelocity) then
						forceStop = true
					end --Cornering
				end
				if self.v.IsSimfphyscar then
					if istable(self.v.Wheels) then
						for i = 1, table.Count( self.v.Wheels ) do
							local Wheel = self.v.Wheels[ i ]
							if not Wheel then return end
							if isfunction(Wheel.GetGripLoss) and Wheel:GetGripLoss() > 0 then
								throttle = throttle * Wheel:GetGripLoss() --Simfphys traction control
							end
						end
					end
				elseif self.v.IsGlideVehicle then
					local maxSlip = 0
					for _, wheel in pairs(self.v.wheels) do
						maxSlip = math.max(maxSlip, math.abs(wheel:GetForwardSlip() or 0))
					end
					local minThrottle = 0.5
					local recoverRate = FrameTime()
					self.AI_ThrottleMul = self.AI_ThrottleMul or 1
					if maxSlip > 8 then
						self.AI_ThrottleMul = math.max(self.AI_ThrottleMul - FrameTime()*2, minThrottle)
					else
						self.AI_ThrottleMul = math.min(self.AI_ThrottleMul + recoverRate, 1)
					end
					throttle = throttle * self.AI_ThrottleMul --Glide traction control
					if dist2DSqr > 250000 and vectdot < 0 and distDotForward > 0 and (right.z > 0.75 or right.z < -0.75) and not self.stuck then
						steer = 0
						throttle = 1
					end --Straighten out
				else
					if (useDirectDriveBranch or distanceCheck) and vectdot > 0 and evectdot > 0 and distDotForward > 0 and dist2DSqr > 250000 and straightToEnemy then 
						local maththrottle = throttle - math.abs(steer)
						if maththrottle >= 0 then
							throttle = maththrottle
						end
					end --Cornering
				end
			end

			if IsValid(self.v.grappler) then
				forceStop = true --Slow down when grappling
			end

			if self.v.disengaging then
				if selfvelocity > 774400 then
					throttle = 0
				end
			end

			if forceStop then
				self.moving = CurTime()
			end
			
			throttle = self:GetSuspectMatchSpeed( throttle, straightToEnemy, eedistSqr, eedistDotForward, selfvelocity, enemyvelocity, eevectdot, eeevectdot )

			--Set throttle/steering
			if self.v.IsScar then
				if forceStop then
					self.v:GoForward(0)
					self.v:GoBack(0)
					self.v:HandBrakeOn()
					self.v:NotTurning()
				else
					if throttle > 0 then
						self.v:GoForward(throttle)
					else
						self.v:GoBack(-throttle)
					end
					if steer > 0 then
						self.v:TurnRight(steer)
					elseif steer < 0 then
						self.v:TurnLeft(-steer)
					else
						self.v:NotTurning()
					end
				end
			elseif self.v.IsSimfphyscar then
				self.v:SetActive(true)
				self.v:StartEngine()
				self.v.PressedKeys = self.v.PressedKeys or {}
				self.v.PressedKeys["Shift"] = false
				
				if forceStop then
					if selfvelocity > 10000 then
						if self.v:GetGear() >= 3 then
							throttle = -1
						else
							throttle = 1
						end
					else
						throttle = 0
						self.v.PressedKeys["Space"] = true
					end
				end

				self.v.PressedKeys["joystick_throttle"] = throttle
				self.v.PressedKeys["joystick_brake"] = throttle * -1
				
				self.v:PlayerSteerVehicle(self, steer < 0 and -steer or 0, steer > 0 and steer or 0)
			elseif self.v.IsGlideVehicle then
				if cffunctions then
					local tractionOn = GetConVar("unitvehicle_tractioncontrol"):GetBool()
					local gripOk = not tractionOn or (self.AI_ThrottleMul or 1) >= 1
					self.usenitrous = gripOk and throttle > 0 and not forceStop and not self.stuck and UVCFUnitShouldUseNitrous(self, visualOnEnemy, eedistSqr, selfvelocity, enemyvelocity, not suspectBehindNPC)
					CFtoggleNitrous( self.v, self.usenitrous )
				end
				if forceStop then
					if selfvelocity > 10000 then
						if self.v:GetGear() >= 1 then
							throttle = -1
						else
							throttle = 1
						end
					else
						throttle = 0
						self.v:TriggerInput("Handbrake", 1)
					end
				end

				self.v:TriggerInput("Throttle", throttle)
				self.v:TriggerInput("Brake", throttle * -1)
				
				steer = steer * 2 
				self.v:TriggerInput("Steer", steer)
			elseif isfunction(self.v.SetThrottle) and not self.v.IsGlideVehicle then
				local lvsReverse = false
				if throttle < 0 and self.v.LVS then
					local velo = self.v:GetVelocity()
					local norm = velo:GetNormalized()
					local dot = forward:Dot(norm)

					lvsReverse = dot < 0 or selfvelocity < 10000
					throttle = math.abs(throttle)
				end

				if self.v.LVS then self.v:SetReverse( lvsReverse ) end
				self.v:SetThrottle(throttle)
				
				if forceStop then
					if isfunction(self.v.SetHandbrake) then
						self.v:SetHandbrake(true)
					end
				end
				
				if self.v.LVS then
					self.v:SetSteer(steer * self.v:GetMaxSteerAngle())
				else
					self.v:SetSteering(steer, 0)
				end
			end
			
			--Losing conditions
			local visualrange = (eScope and eScope.Hiding) and 6250000 or 25000000
			if visualOnEnemy and eedistSqr < visualrange then
				self:ApplyUnitDifficulty()
				if not table.HasValue(UVUnitsChasing, self) then
					table.insert(UVUnitsChasing, self)
				end
			else
				self:ApplyUnitDifficulty(nil, Catchup:GetBool() and (CurTime() - (self.__spawn_time or 0) > 3))
				if table.HasValue(UVUnitsChasing, self) then
					table.RemoveByValue(UVUnitsChasing, self)
				end
			end
			
			--Set ELS
			self:SetELS(true)
			self:SetELSSound(true)
			
			--When too far to chase enemy
			if edistSqr > 25000000 and not visualOnEnemy then
				if not self.toofar then
					self.toofar = true
				end
			else
				if self.toofar then
					self.toofar = nil
					self:ChangeELSSiren()
				end
			end
			
		end --if not self:Validate(self.e)
		
		--Targeting
		--if IsValid(self.e) and not UVTargeting and not UVCalm then
		--	UVTargeting = true
		--end
		
	end
	
	function ENT:Initialize()
		local hasDV = dvd and dvd.Waypoints and next(dvd.Waypoints) ~= nil
		local hasRoad = UVRoad_HasNetwork()

		if not hasDV and not hasRoad then
			net.Start("UV_OpenDVWarning")
			net.Broadcast() -- or target a specific player
			SafeRemoveEntity(self)
			return
		end

		self:SetNoDraw(true)
		self:SetMoveType(MOVETYPE_NONE)
		self:SetSolid(SOLID_NONE)
		self:SetHealth(-1)
		self.bountytimer = CurTime()
		self.type = "special"
		self.callsign = "uv.unit.special"
		self.moving = CurTime()
		self.stuck = nil
		self.spawned = true
		self.perfmult = 1

		local selectedVoice = GetConVar("unitvehicle_unit_special_voice"):GetString()
		local splittedText = string.Explode( ",", selectedVoice )

		local ya = {}

		for k, v in pairs( splittedText ) do
			table.insert( ya, string.Trim( v ) )
		end

		self._cooldownString = "NavigateCooldown_Entity"..self:EntIndex()
		self.voice = ya[math.random(1, #ya)]

		UVCalm = nil
		UVEnemyBusted = nil
		UVEnemyEscaped = nil
		UVRCooldown = nil
		local aggressive = math.random(0,1)
		if aggressive == 0 then
			self.driveinfront = nil
		else
			self.driveinfront = true
		end
		local MathAggressive = math.random(0,1)
		if MathAggressive == 1 then
			self.aggressive = true
		end
		self.Speeding = (SpeedLimit:GetFloat()*17.6)^2 --MPH to in/s^2
		timer.Simple(1, function() 
			if IsValid(self.v) then
				timer.Simple(2, function()
					if IsValid(self.v) then
						if vcmod_main and self.v:GetClass() == "prop_vehicle_jeep" and GetConVar("unitvehicle_enableheadlights"):GetInt() == 2 then 
							self.v:VC_setRunningLights(true)
						end
					end
				end)
				self.spawned = nil
			end 
		end)
		
		--Pick up a vehicle in the given sphere.
		if self.vehicle then
			local v = self.vehicle
			if v.UnitVehicle and v.UnitVehicle:IsNPC() then return end
			if v.IsScar then --If it's a SCAR.
				if not v:HasDriver() then --If driver's seat is empty.
					self.v = v
					v.uvclasstospawnon = self:GetClass()
					v.UVSpecial = self
					v.UnitVehicle = self
					v.HasDriver = function() return true end --SCAR script assumes there's a driver.
					v.SpecialThink = function() end --Tanks or something sometimes make errors so disable thinking.
					v:StartCar()
				end
			elseif v.IsSimfphyscar and v:IsInitialized() then --If it's a Simfphys Vehicle.
				local driver = v:GetDriver()
				if not IsValid(driver) then --Fortunately, Simfphys Vehicles can use GetDriver()
					self.v = v
					v.uvclasstospawnon = self:GetClass()
					v.UVSpecial = self
					v.UnitVehicle = self
					v:SetActive(true)
					v:StartEngine()
					if GetConVar("unitvehicle_enableheadlights"):GetInt() == 2 then
						v:SetLightsEnabled(true)
					end
					v:SetBulletProofTires(true)
				end
			elseif isfunction(v.EnableEngine) and isfunction(v.StartEngine) and not v.IsGlideVehicle then --Normal vehicles should use these functions. (SCAR and Simfphys cannot.)
				local driver = v:GetDriver()
				if isfunction(v.GetWheelCount) and v:GetWheelCount() and not IsValid(driver) then
					self.v = v
					v.uvclasstospawnon = self:GetClass()
					v.UVSpecial = self
					v.UnitVehicle = self
					v:EnableEngine(true)
					v:StartEngine(true)
					UVApplyVehiclePrerequisites(v)
				end
			elseif v.IsGlideVehicle then --Glide
				local driver = v:GetDriver()
				if not IsValid(driver) then
					self.v = v
					v.uvclasstospawnon = self:GetClass()
					v.UVSpecial = self
					v.UnitVehicle = self
					v:SetEngineState(2)
					v.inputThrottleModifierMode = 2
					v.AirControlForce = vector_origin
					if GetConVar("unitvehicle_enableheadlights"):GetInt() == 2 and v.CanSwitchHeadlights then
						v:SetHeadlightState(1)
					end
					for k, v in pairs(v.wheels) do
						if v.params then
							v.params.isBulletProof = true
						end
					end
				end
			elseif v.LVS then
				if not v:IsInitialized() then return end
				local driver = v:GetDriver()
				if IsValid(driver) then return end
				self.v = v
				v.uvclasstospawnon = self:GetClass()
				v.UVSpecial = self
				v.UnitVehicle = self
				v:DisableManualTransmission()
				v:StartEngine()
			end
		else
			local distance = DetectionRange:GetFloat()
			for k, v in pairs(ents.FindInSphere(self:GetPos(), distance)) do
				if v:GetClass() == 'prop_vehicle_prisoner_pod' then continue end
				if v.UnitVehicle and v.UnitVehicle:IsNPC() then continue end
				if v.LVS then
					if not v:IsInitialized() then continue end
					local driver = v:GetDriver()
					if IsValid(driver) then continue end
					self.v = v
					v.UVSpecial = self
					v.UnitVehicle = self
					v:DisableManualTransmission()
					v:StartEngine()
					break
				end
				if v:IsVehicle() then
					if v.IsScar then --If it's a SCAR.
						if not v:HasDriver() then --If driver's seat is empty.
							self.v = v
							v.uvclasstospawnon = self:GetClass()
							v.UVSpecial = self
							v.UnitVehicle = self
							v.HasDriver = function() return true end --SCAR script assumes there's a driver.
							v.SpecialThink = function() end --Tanks or something sometimes make errors so disable thinking.
							v:StartCar()
						end
					elseif v.IsSimfphyscar and v:IsInitialized() then --If it's a Simfphys Vehicle.
						local driver = v:GetDriver()
						if not IsValid(driver) then --Fortunately, Simfphys Vehicles can use GetDriver()
							self.v = v
							v.uvclasstospawnon = self:GetClass()
							v.UVSpecial = self
							v.UnitVehicle = self
							v:SetActive(true)
							v:StartEngine()
							if GetConVar("unitvehicle_enableheadlights"):GetInt() == 2 then
								v:SetLightsEnabled(true)
							end
							v:SetBulletProofTires(true)
						end
					elseif isfunction(v.EnableEngine) and isfunction(v.StartEngine) and not v.IsGlideVehicle then --Normal vehicles should use these functions. (SCAR and Simfphys cannot.)
						local driver = v:GetDriver()
						if isfunction(v.GetWheelCount) and v:GetWheelCount() and not IsValid(driver) then
							self.v = v
							v.uvclasstospawnon = self:GetClass()
							v.UVSpecial = self
							v.UnitVehicle = self
							v:EnableEngine(true)
							v:StartEngine(true)
							UVApplyVehiclePrerequisites(v)
						end
					elseif v.IsGlideVehicle then --Glide
						local driver = v:GetDriver()
						if not IsValid(driver) then
							self.v = v
							v.uvclasstospawnon = self:GetClass()
							v.UVSpecial = self
							v.UnitVehicle = self
							v:TurnOn()
							v.inputThrottleModifierMode = 2
							v.AirControlForce = vector_origin
							if GetConVar("unitvehicle_enableheadlights"):GetInt() == 2 and v.CanSwitchHeadlights then
								v:SetHeadlightState(1)
							end
							for k, v in pairs(v.wheels) do
								if v.params then
									v.params.isBulletProof = true
								end
							end
						end
					end
				end
			end
		end
		
		local vehiclePhysics = IsValid(self.v) and self.v:GetPhysicsObject() or nil
		if not IsValid(self.v) or not IsValid(vehiclePhysics) then SafeRemoveEntity(self) return end --When there's no vehicle, remove Unit Vehicle.
		UVDeploys = UVDeploys + 1
		for _, v in pairs(UVPursuitScopes) do
			if v.InPursuit then
				v.Deploys = v.Deploys + 1
			end
		end

		if DriverModel:GetBool() then
			local selectedDriverModel = self.v.rhino and GetConVar("unitvehicle_unit_rhino_drivermodel"):GetString() or GetConVar("unitvehicle_unit_special_drivermodel"):GetString()
			local splittedText = string.Explode( " ", selectedDriverModel )

			local ya = {}

			for k, v in pairs( splittedText ) do
				table.insert( ya, string.Trim( v ) )
			end

			self._cooldownString = "NavigateCooldown_Entity"..self:EntIndex()
			self.drivermodel = ya[math.random(1, #ya)]

			self:AttachDriverModel(self.drivermodel)
		else
			if isfunction(self.v.UVVehicleInitialize) then
				self.v:UVVehicleInitialize() --For vehicles that has a driver bodygroup
			end
		end

		if cffunctions then
			UVCFInitialize(self)
		end
		
		local deletiontime = self.v.roadblocking and 10 or not UVTargeting and math.random(10, 60) or 1
		local roadblockingtime = math.random(20,60)

		if self.uvscripted then
			timer.Simple(deletiontime, function()
				if IsValid(self) then
					self.uvmarkedfordeletion = true
				end
			end)
			timer.Simple(roadblockingtime, function()
				if IsValid(self.v) and self.v.roadblocking then
					self.v.roadblocking = nil
				end
			end)
		else
			local e = EffectData()
			e:SetEntity(self.v)
			util.Effect("propspawn", e) --Perform a spawn effect.
		end
		
		if self.v.rhino then
			self.callsign = "uv.unit.rhino"
			self.type = "rhino"

			local selectedVoice = GetConVar("unitvehicle_unit_rhino_voice"):GetString()
			local splittedText = string.Explode( ",", selectedVoice )

			local ya = {}

			for k, v in pairs( splittedText ) do
				table.insert( ya, string.Trim( v ) )
			end

			self.voice = ya[math.random(1, #ya)]
		end
		
		if not UVTargeting then self.v:EmitSound( "plats/tram_hit1.wav" ) end
		self.mass = math.Round(self.v:GetPhysicsObject():GetMass())
		if Chatter:GetBool() and not UVTargeting then
			if self.v.roadblocking then
				UVChatterRoadblockDeployed(self)
			else
				UVChatterInitialize(self) 
			end
		end
		
		local collisionmin, collisionmax = self.v:GetCollisionBounds()
		if isvector(collisionmin) and isvector(collisionmax) then
			if self.v.IsSimfphyscar or self.v.IsGlideVehicle or self.v.LVS then
				self.v.width = ((collisionmax.y)-(collisionmin.y))
				self.v.length = ((collisionmax.x)-(collisionmin.x))
			else
				self.v.width = ((collisionmax.x)-(collisionmin.x))
				self.v.length = ((collisionmax.y)-(collisionmin.y))
			end
		end

		self.v.rideheight = collisionmin.z
		
		local min, max = self.v:GetHitBoxBounds(0, 0) --NPCs aim at the top of the vehicle referred by hit box.
		if not isvector(max) then min, max = self.v:GetModelBounds() end --If getting hit box bounds is failed, get model bounds instead.
		if not isvector(max) then max = vector_up * math.random(80, 200) end --If even getting model bounds is failed, set a random value.
		
		local tr = util.TraceHull({start = self.v:GetPos() + vector_up * max.z, 
		endpos = self.v:GetPos(), ignoreworld = true,
		mins = Vector(-16, -16, -1), maxs = Vector(16, 16, 1)})
		self.CollisionHeight = tr.HitPos.z - self.v:GetPos().z
		if self.CollisionHeight < 10 then self.CollisionHeight = max.z end
		self.v:DeleteOnRemove(self)

		self.__spawn_time = CurTime()
		self.__entIndex = self:EntIndex()

		if not UVUnitVehicles[self.v] then
			UVUnitVehicles[self.v] = self.v
		end
		
		net.Start("UVHUDAddUV")
		net.WriteInt(self.v:EntIndex(), 32)
		net.WriteInt(self.v:GetCreationID(), 32)
		net.WriteString(self.v.undercover and "undercover" or "unit")
		net.Broadcast()
		
	end
else --if CLIENT
	function ENT:Initialize()
		self:SetNoDraw(true)
		self:SetMoveType(MOVETYPE_NONE)
		self:SetSolid(SOLID_NONE)
	end
end --if SERVER

--For Half Life Renaissance Reconstructed
function ENT:GetNoTarget()
	return false
end

--For Simfphys Vehicles
function ENT:GetInfoNum(key, default)
	if key == "cl_simfphys_ctenable" then return 1 --returns the default value
	elseif key == "cl_simfphys_ctmul" then return 0.7 --because there's a little weird code in
	elseif key == "cl_simfphys_ctang" then return 15 --Simfphys:PlayerSteerVehicle()
	elseif isnumber(default) then return default end
	return 0
end
