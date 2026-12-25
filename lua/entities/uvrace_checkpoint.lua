AddCSLuaFile()

ENT.Base = "base_anim"
ENT.Type = "anim"
ENT.Editable = true

function ENT:SetupDataTables()
	self:NetworkVar("Vector", 0, "MaxPos")
	self:NetworkVar("Int", 0, "ID", {KeyName = "UVRace_CheckpointID", Edit = {type = "Generic", order = 1}})
	self:NetworkVar("Int", 1, "SpeedLimit", {KeyName = "UVRace_SpeedLimit", Edit = {type = "Generic", order = 2}})
	self:NetworkVar("Vector", 0, "LocalPos")
	self:NetworkVar("Vector", 1, "LocalMaxPos")
	self:NetworkVar("Vector", 2, "Chunk")
	self:NetworkVar("Vector", 3, "ChunkMax")
	self:NetworkVar("Bool", 0, "FinishLine")
end

local vec0 = Vector(0, 0, 0)

function ENT:Initialize()
	self:EnableCustomCollisions(true)
	self:SetSolid(SOLID_BBOX)
	self:SetCollisionBounds(vec0, self:GetMaxPos() - self:GetPos())

	self:DrawShadow(false)

	if CLIENT then
		self:SetRenderBoundsWS(self:GetPos(), self:GetMaxPos())
		if GMinimap then
			self.blip, self.blip_id = GMinimap:AddBlip( {
                id = "Checkpoint"..self:GetID(),
                position = (self:GetPos() + self:GetMaxPos())/2,
                icon = "unitvehicles/icons/MINIMAP_ICON_CIRCUIT.png",
                scale = 1.5,
                color = Color( 255, 255, 255),
				alpha = 0,
                lockIconAng = true
            } )
		end
	end

	if SERVER then
		hook.Add("SetupPlayerVisibility", "UVRace_Checkpoint" .. self:EntIndex(), function()
			AddOriginToPVS(self:GetLocalPos())
		end)
		UVRaceCheckFinishLine()
	end

end

local allowedMasks = {
	[1107312651] = true, -- tool trace
	[1174421519] = true -- remover trace
}
function ENT:TestCollision( startpos, delta, isbox, extents, mask )
	if allowedMasks[mask] then return true end -- only traces allowed
end

if CLIENT then
	local ang0 = Angle(0, 0, 0)
	local fadeStart = 9000
	local fadeEnd = 300
	local fadeRange = fadeStart - fadeEnd
	local drawColor = Color(255, 255, 255, 255)
	local outlineColor = Color(0, 0, 0, 50)
	local arrowMat
	local unitsCvar
	local visible = {}
	local visiblePool = {}

	local checkpointCache, checkpointFrame

	function UVGetCheckpoints()
		if checkpointFrame ~= FrameNumber() then
			checkpointFrame = FrameNumber()
			checkpointCache = ents.FindByClass("uvrace_checkpoint")
		end

		return checkpointCache
	end

	local function getFade(dist)
		return 1 - math.Clamp((dist - fadeEnd) / fadeRange, 0, 1)
	end

	local function setDrawColor(r, g, b, a)
		drawColor.r = r
		drawColor.g = g
		drawColor.b = b
		drawColor.a = a
		return drawColor
	end

	local function getCheckpointPos(ent)
		if InfMap then
			return ent:GetLocalPos(), ent:GetLocalMaxPos(), ent:GetChunk(), ent:GetChunkMax()
		end
		return ent:GetPos(), ent:GetMaxPos()
	end

	local function pushTextScale(cx, cy, textScale)
		local m = Matrix()
		m:Translate(Vector(cx, cy, 0))
		m:Scale(Vector(textScale, textScale, 1))
		m:Translate(Vector(-cx, -cy, 0))
		cam.PushModelMatrix(m)
	end

	local function getScreenPoint(ent, pos)
		local point = (InfMap and ((ent:GetLocalPos() + ent:GetLocalMaxPos()) / 2)) or (pos + ent:OBBCenter())
		return point:ToScreen()
	end

	-- Drawing is handled once per frame by UVRace_DrawCheckpoints.
	function ENT:Draw()
	end

	function ENT:TestCollision(startpos, delta, isbox, extents, mask)
    	return false  -- Will never be hit by traces
	end

	function ENT:OnRemove()
		if GMinimap then
			GMinimap:RemoveBlipById( self.blip_id )
		end
	end

	hook.Add("PostDrawOpaqueRenderables", "UVRace_DrawCheckpoints", function(depth, skybox)
		if depth or skybox then return end

		local lp = LocalPlayer()
		if not IsValid(lp) then return end

		local racing = UVHUDRace
		local showRace = racing and UVHUDDisplayRacing and UVHUDRaceCurrentCheckpoint
		if showRace and UVHUDRaceInfo and not UVHUDRaceInfo.Info.VisibleCheckpoints then
			showRace = false
		end

		local showTool = false
		if not racing then
			local wep = lp:GetActiveWeapon()
			showTool = IsValid(wep) and wep:GetClass() == "gmod_tool"
		end

		if not showRace and not showTool then return end

		local checkpoints = UVGetCheckpoints()
		local cpCount = #checkpoints
		if cpCount == 0 then return end

		local lpPos = lp:GetPos()
		local lpChunk = InfMap and lp.CHUNK_OFFSET or nil
		local totalCheckpoints = GetGlobalInt("uvrace_checkpoints")
		local currentcheckpoint, nextcheckpoint
		local byId

		if showRace then
			currentcheckpoint = UVHUDRaceCurrentCheckpoint + 1
			nextcheckpoint = currentcheckpoint + 1
			if nextcheckpoint > totalCheckpoints then
				nextcheckpoint = 1
			end
			byId = {}
		end

		local visibleCount = 0

		for i = 1, cpCount do
			local ent = checkpoints[i]
			local id = ent:GetID()
			if id then
				if showRace then
					byId[id] = ent
				end

				local shouldDraw = showTool
				if showRace then
					shouldDraw = (id == currentcheckpoint or id == nextcheckpoint) and id ~= 0
				end

				if shouldDraw then
					local dist = lpPos:Distance(ent:GetPos())
					local fade = getFade(dist)
					if fade > 0 then
						local pos, max, chunk, maxChunk = getCheckpointPos(ent)
						local skipChunk = false
						if InfMap then
							if showTool then
								skipChunk = lpChunk ~= chunk and lpChunk ~= maxChunk
							else
								skipChunk = lpChunk ~= chunk
							end
						end

						if not skipChunk then
							visibleCount = visibleCount + 1
							local data = visiblePool[visibleCount]
							if not data then
								data = {}
								visiblePool[visibleCount] = data
							end
							data.ent = ent
							data.id = id
							data.pos = pos
							data.max = max - pos
							data.dist = dist
							data.fade = fade
							visible[visibleCount] = data
						end
					end
				end
			end
		end

		if visibleCount == 0 then return end

		render.SetColorMaterial()
		if InfMap then render.OverrideDepthEnable(true, true) end

		if showTool then
			for i = 1, visibleCount do
				local data = visible[i]
				local ent = data.ent
				local id = data.id
				local fadeA = 100 * data.fade
				local finish = ent:GetFinishLine()

				if id == 0 then
					render.DrawWireframeBox(data.pos, ang0, vec0, data.max, setDrawColor(255, 255, 255, fadeA))
					if not InfMap then
						render.DrawBox(data.pos, ang0, vec0, data.max, setDrawColor(255, 255, 255, fadeA))
					end
				elseif finish then
					render.DrawWireframeBox(data.pos, ang0, vec0, data.max, setDrawColor(255, 0, 0, fadeA))
					if not InfMap then
						render.DrawBox(data.pos, ang0, vec0, data.max, setDrawColor(255, 0, 0, fadeA))
					end
				elseif id == 1 then
					render.DrawWireframeBox(data.pos, ang0, vec0, data.max, setDrawColor(0, 255, 0, fadeA))
					if not InfMap then
						render.DrawBox(data.pos, ang0, vec0, data.max, setDrawColor(0, 255, 0, fadeA))
					end
				else
					render.DrawWireframeBox(data.pos, ang0, vec0, data.max, setDrawColor(255, 255, 0, fadeA))
					if not InfMap then
						render.DrawBox(data.pos, ang0, vec0, data.max, setDrawColor(255, 255, 0, fadeA))
					end
				end
			end
		else
			for i = 1, visibleCount do
				local data = visible[i]
				local id = data.id
				local fadeA = 255 * data.fade

				if id == currentcheckpoint then
					if id == totalCheckpoints then
						render.DrawWireframeBox(data.pos, ang0, vec0, data.max, setDrawColor(255, 255, 255, fadeA))
					else
						render.DrawWireframeBox(data.pos, ang0, vec0, data.max, setDrawColor(0, 255, 0, fadeA))
					end
				elseif id == totalCheckpoints then
					render.DrawWireframeBox(data.pos, ang0, vec0, data.max, setDrawColor(255, 255, 255, fadeA))
				elseif UVHUDRaceCurrentLap ~= UVHUDRaceLaps or id ~= 1 then
					render.DrawWireframeBox(data.pos, ang0, vec0, data.max, setDrawColor(255, 255, 0, fadeA))
				end
			end
		end

		if InfMap then render.OverrideDepthEnable(false, false) end

		cam.Start2D()
		if InfMap then render.OverrideDepthEnable(true, true) end

		if showTool then
			local strInvalid = UVString("uv.racemanager.invalid")
			local strSpeedLimit = UVString("uv.racemanager.speedlimit")
			local strFinish = UVString("uv.racemanager.finishline")
			local strStart = UVString("uv.racemanager.startline")
			local strCheckpoint = UVString("uv.racemanager.checkpoint")
			local blink = 255 * math.abs(math.sin(RealTime() * 4))

			for i = 1, visibleCount do
				local data = visible[i]
				local ent = data.ent
				local id = data.id
				local fade = data.fade
				local textScale = Lerp(fade, 0.01, 1)
				local data2D = getScreenPoint(ent, data.pos)
				local cx, cy = data2D.x, data2D.y
				local speedlimit = ent:GetSpeedLimit() or math.huge
				local finish = ent:GetFinishLine()

				pushTextScale(cx, cy, textScale)
					if id == 0 then
						draw.SimpleText(strInvalid, "UVFont4", cx, cy - 10, setDrawColor(255, blink, blink, 255 * fade), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
						draw.SimpleText(string.format(strSpeedLimit, tostring(speedlimit)), "UVFont4", cx, cy + 10, setDrawColor(255, 255, 255, 255 * fade), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					elseif id == 1 then
						if finish then
							draw.SimpleText(strFinish, "UVFont4", cx, cy - 10, setDrawColor(255, 50, 50, 255 * fade), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
						else
							draw.SimpleText(strStart, "UVFont4", cx, cy - 10, setDrawColor(50, 255, 50, 255 * fade), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
						end
						draw.SimpleText(string.format(strSpeedLimit, tostring(speedlimit)), "UVFont4", cx, cy + 10, setDrawColor(255, 255, 255, 255 * fade), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					else
						if finish then
							draw.SimpleText(strFinish .. ": " .. id, "UVFont4", cx, cy - 10, setDrawColor(255, 50, 50, 255 * fade), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
						else
							draw.SimpleText(string.format(strCheckpoint, id), "UVFont4", cx, cy - 10, setDrawColor(255, 255, 0, 255 * fade), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
						end
						draw.SimpleText(string.format(strSpeedLimit, tostring(speedlimit)), "UVFont4", cx, cy + 10, setDrawColor(255, 255, 255, 255 * fade), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					end
				cam.PopModelMatrix()
			end
		else
			unitsCvar = unitsCvar or GetConVar("unitvehicle_unitstype")
			local unitType = unitsCvar and unitsCvar:GetInt() or 0
			local displayString
			if unitType == 1 then
				displayString = UVString("uv.dist.feet")
			elseif unitType == 2 then
				displayString = UVString("uv.dist.yards")
			else
				displayString = UVString("uv.dist.meter")
			end

			local strCheck = UVString("uv.race.hud.check")
			local strFinish = UVString("uv.race.finish")
			local strLap = UVString("uv.race.hud.lap")
			arrowMat = arrowMat or Material("unitvehicles/icons/minimap_icon_car.png")

			for i = 1, visibleCount do
				local data = visible[i]
				if data.id == currentcheckpoint then
					local ent = data.ent
					local fade = data.fade
					local dist = data.dist
					local distInMeters = dist * 0.01905
					local displayDist
					if unitType == 1 then
						displayDist = distInMeters * 3.28084
					elseif unitType == 2 then
						displayDist = distInMeters * 1.09361
					else
						displayDist = distInMeters
					end

					local textScale = Lerp(fade, 0.25, 1)
					local data2D = getScreenPoint(ent, data.pos)
					local cx, cy = data2D.x, data2D.y

					local cptext = strCheck
					local hidearrow = nil
					if data.id == totalCheckpoints then
						if UVHUDRaceCurrentLap == UVHUDRaceLaps then
							cptext = strFinish
							hidearrow = true
						else
							cptext = strLap .. " " .. (UVHUDRaceCurrentLap + 1)
						end
					end

					pushTextScale(cx, cy, textScale)
						draw.SimpleTextOutlined(string.format(displayString, math.Round(displayDist)), "UVFont5ShadowLarge", cx, cy - 125, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 2.25, outlineColor)
						draw.SimpleTextOutlined(cptext, "UVFont5UI", cx, cy - 70, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 2.25, outlineColor)

						local nextEnt = byId[nextcheckpoint]
						if not hidearrow and IsValid(nextEnt) then
							local playerForward = lp:GetForward()
							playerForward.z = 0
							playerForward:Normalize()

							local center = data.pos + ent:OBBCenter()
							local nextCenter = nextEnt:GetPos() + nextEnt:OBBCenter()
							local toNext = nextCenter - center
							toNext.z = 0
							toNext:Normalize()

							local dot = playerForward:Dot(toNext)
							local cross = playerForward:Cross(toNext).z
							local angleDiff = math.deg(math.atan2(cross, dot))
							angleDiff = math.Clamp(angleDiff * 2, -90, 90)

							surface.SetMaterial(arrowMat)
							surface.SetDrawColor(255, 255, 255, 255 * fade)
							surface.DrawTexturedRectRotated(cx, cy, 40, 40, angleDiff)
						end
					cam.PopModelMatrix()
				end
			end
		end

		if InfMap then render.OverrideDepthEnable(false, false) end
		cam.End2D()
	end)
end

if SERVER then
	function ENT:OnRemove()
		hook.Remove("SetupPlayerVisibility", "UVRace_Checkpoint" .. self:EntIndex())
		UVRaceCheckFinishLine()
	end
end
