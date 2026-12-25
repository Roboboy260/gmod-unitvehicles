TOOL.Category = "uv.unitvehicles"
TOOL.Name = "#tool.uvroadnetwork.name"
TOOL.Command = nil
TOOL.ConfigName = ""

TOOL.ClientConVar["width"] = 400
TOOL.ClientConVar["bidirectional"] = 1

if CLIENT then
	TOOL.Information = {
		{ name = "info" },
		{ name = "left" },
		{ name = "leftuse" },
		{ name = "right" },
		{ name = "rightuse" },
		{ name = "reload" },
	}
end

local function roadWidth( self )
	return math.Clamp( self:GetClientNumber( "width" ) or 400, 64, 4000 )
end

local function roadChunk( ply, hitPos )
	local chunk = IsValid( ply ) and ply.CHUNK_OFFSET or Vector()
	if UVRoad_NormalizeStoredPos then return UVRoad_NormalizeStoredPos( hitPos, chunk, ply ) end

	return hitPos, chunk
end

function TOOL:LeftClick( trace )
	if CLIENT then return true end
	if not trace.Hit then return false end

	local ply = self:GetOwner()
	if not IsValid( ply ) or not UVRoad_AddNode then return false end

	local nearId = UVRoad_Nearest( trace.HitPos, ply, 96 )

	if nearId then
		self.LastRoadNode = nearId
		ply:ChatPrint( "Next road node will connect to node " .. nearId .. "." )
		return true
	end

	local pos, chunk = roadChunk( ply, trace.HitPos )
	local linkFrom = ply:KeyDown( IN_USE ) and nil or self.LastRoadNode
	local id = UVRoad_AddNode( pos, chunk, roadWidth( self ), linkFrom, self:GetClientNumber( "bidirectional" ) > 0 )

	self.LastRoadNode = id

	undo.Create( "UV Road Node" )
	undo.AddFunction( function( _, nodeId )
		if UVRoad_Remove then UVRoad_Remove( nodeId ) end
	end, id )

	undo.SetPlayer( ply )
	undo.Finish()

	ply:ChatPrint( "Placed road node " .. id .. " (" .. math.floor( roadWidth( self ) ) .. " wide)." )
	return true
end

function TOOL:RightClick( trace )
	if CLIENT then return true end
	if not trace.Hit or not UVRoad_Nearest then return false end

	local ply = self:GetOwner()
	local id = UVRoad_Nearest( trace.HitPos, ply, 600 )
	if not id then ply:ChatPrint( "No road node in reach." ) return false end

	if ply:KeyDown( IN_USE ) and self.LastRoadNode and self.LastRoadNode ~= id then
		local both = self:GetClientNumber( "bidirectional" ) > 0
		local from = UVRoad.Nodes[self.LastRoadNode]
		local linked = from and from.Links and from.Links[id]

		if linked then
			UVRoad_Unlink( self.LastRoadNode, id, both )
			ply:ChatPrint( "Unlinked road node " .. self.LastRoadNode .. " from node " .. id .. "." )
		else
			UVRoad_Link( self.LastRoadNode, id, both )
			ply:ChatPrint( "Linked to road node " .. id .. "." )
		end

		self.LastRoadNode = id
		return true
	end

	UVRoad_SetWidth( id, roadWidth( self ) )
	ply:ChatPrint( "Road node " .. id .. " width set to " .. math.floor( roadWidth( self ) ) .. "." )
	return true
end

function TOOL:Reload( trace )
	if CLIENT then return true end
	if not trace.Hit or not UVRoad_Nearest then return false end

	local ply = self:GetOwner()
	local id = UVRoad_Nearest( trace.HitPos, ply, 600 ) if not id then return false end

	UVRoad_Remove( id )
	if self.LastRoadNode == id then self.LastRoadNode = nil end

	ply:ChatPrint( "Removed road node " .. id .. "." )
	return true
end

if CLIENT then
	hook.Remove( "PostDrawOpaqueRenderables", "UVRoadNetworkDraw" )
	hook.Remove( "Think", "UVRoadNetworkVisibility" )

	local ROAD_LIFT = vector_up * 12
	local DRAW_DIST = 5000
	local DRAW_DIST_SQR = DRAW_DIST^2
	local VIS_INTERVAL = 0.1

	local COLOR_NODE = Color( 40, 140, 255 )
	local COLOR_BOTH = Color( 255, 210, 40 )
	local COLOR_ONE = Color( 255, 70, 50 )

	local RoadBeam = Material( "vgui/white" )
	local visibleNodes = {}
	local visibleEdges = {}
	local nextVisibility = 0
	local visibilityRevision = -1
	local visibilityActive = false

	local function edgeDir( a, b )
		local flat = Vector( b.x - a.x, b.y - a.y, 0 )
		if flat:LengthSqr() < 1 then flat = Vector( 1, 0, 0 ) else flat:Normalize() end

		return flat:Cross( vector_up )
	end

	local function inView( pos, eye, forward, limit )
		local delta 	= pos - eye
		local length 	= delta:Length() if length < 1 then return true end

		return delta:Dot( forward ) / length >= limit
	end

	local function isNear( pos, eye ) return pos:DistToSqr( eye ) <= DRAW_DIST_SQR end

	local function roadToolActive( ply )
		local wep = ply:GetActiveWeapon() if not IsValid( wep ) or wep:GetClass() ~= "gmod_tool" then return false end
		local tool = ply:GetTool()

		return tool and tool.Mode == "uvroadnetwork"
	end

	local function refreshVisibility( ply )
		local eye 			= ply:EyePos()
		local forward 		= ply:EyeAngles():Forward()
		local viewLimit 	= math.cos( math.rad( ply:GetFOV() * 0.5 ) )
		local near, viewed 	= {}, {}
		local count 		= 0
		local drawn, edges 	= {}, 0

		--

		for id, node in pairs( UVRoad.Nodes ) do
			local pos = UVRoad_RenderPos( node )

			if pos then
				pos = pos + ROAD_LIFT

				local close = isNear( pos, eye )
				local seen = inView( pos, eye, forward, viewLimit )

				near[id] = close
				viewed[id] = seen

				if close and seen then
					count = count + 1
					visibleNodes[count] = id
				end
			end
		end

		for i = #visibleNodes + 1, #visibleNodes do visibleNodes[i] = nil end

		--

		for id, node in pairs( UVRoad.Nodes ) do
			if near[id] == nil then continue end

			for linkId in pairs( node.Links or {} ) do
				if near[linkId] == nil or not UVRoad.Nodes[linkId] then continue end
				local key = id < linkId and ( id .. ":" .. linkId ) or ( linkId .. ":" .. id ) if drawn[key] then continue end

				drawn[key] = true

				if ( near[id] or near[linkId] ) and ( viewed[id] or viewed[linkId] ) then
					edges = edges + 1

					local edge = visibleEdges[edges] if not edge then
						edge = {}
						visibleEdges[edges] = edge
					end

					edge[1] = id
					edge[2] = linkId

				end
			end
		end

		for i = edges + 1, #visibleEdges do visibleEdges[i] = nil end
	end

	hook.Add( "Think", "UVRoadNetworkVisibility", function()
		local ply = LocalPlayer()
		if not IsValid( ply ) or not UVRoad or not UVRoad.Nodes or not UVRoad_RenderPos then return end

		if not roadToolActive( ply ) then
			visibilityActive = false return
		end

		local now = CurTime()
		local revision = UVRoad.Revision or 0

		if visibilityActive and now < nextVisibility and revision == visibilityRevision then return end

		visibilityActive = true
		nextVisibility = now + VIS_INTERVAL
		visibilityRevision = revision
	
		refreshVisibility( ply )
	end )

	local function drawArrow( origin, dir, side, color )
		local tip = origin + dir * 64 + vector_up * 8
		local base = origin - dir * 16 + vector_up * 8

		render.DrawBeam( base + side * 32, tip, 12, 0, 1, color )
		render.DrawBeam( base - side * 32, tip, 12, 0, 1, color )
	end

	local function drawFlow( from, to, both, color )
		local delta = to - from
		local length = delta:Length() if length < 48 then return end

		local dir = delta / length
		local side = edgeDir( from, to )
		local count = math.max( math.floor( length / 500 ), 1 )

		for i = 1, count do
			local origin = from + delta * ( i / ( count + 1 ) )

			if both then
				drawArrow( origin + dir * 40, dir, side, color )
				drawArrow( origin - dir * 40, -dir, side, color )
			else drawArrow( origin, dir, side, color ) end
		end
	end

	local function liftedPos( id )
		local node = UVRoad.Nodes[id] if not node then return end
		local pos = UVRoad_RenderPos( node ) if not pos then return end
		return pos + ROAD_LIFT
	end

	hook.Add( "PostDrawTranslucentRenderables", "UVRoadNetworkDraw", function( depth, skybox )
		if depth or skybox then return end
		if not visibilityActive or ( #visibleNodes == 0 and #visibleEdges == 0 ) then return end

		local ply = LocalPlayer()
		if not IsValid( ply ) or not roadToolActive( ply ) or not UVRoad or not UVRoad.Nodes or not UVRoad_RenderPos then return end

		render.SetMaterial( RoadBeam )
		cam.IgnoreZ( true )

		for _, id in pairs( visibleNodes ) do
			local nodePos = liftedPos( id )
			if nodePos then render.DrawBeam( nodePos, nodePos + vector_up * 72, 14, 0, 1, COLOR_NODE ) end
		end

		for _, edge in pairs( visibleEdges ) do
			local node 	= UVRoad.Nodes[edge[1]]
			local other = UVRoad.Nodes[edge[2]]

			if node and other then
				local a = liftedPos( edge[1] )
				local b = liftedPos( edge[2] ) if a and b then
					local right = edgeDir( a, b )
					local half 	= ( ( node.Width or 400 ) + ( other.Width or 400 ) ) * 0.25
					local both 	= other.Links and other.Links[edge[1]]
					local flow 	= both and COLOR_BOTH or COLOR_ONE

					render.DrawBeam( a, b, 22, 0, 1, flow )
					render.DrawBeam( a + right * half, b + right * half, 12, 0, 1, color_white )
					render.DrawBeam( a - right * half, b - right * half, 12, 0, 1, color_white )

					drawFlow( a, b, both, color_white )
				end
			end
		end

		cam.IgnoreZ( false )
	end )

	function TOOL.BuildCPanel( CPanel )
		CPanel:Help( "#tool.uvroadnetwork.panel" )

		CPanel:NumSlider( "#tool.uvroadnetwork.width", "uvroadnetwork_width", 64, 2000, 0 )
		CPanel:ControlHelp( "#tool.uvroadnetwork.width.desc" )

		CPanel:CheckBox( "#tool.uvroadnetwork.bidirectional", "uvroadnetwork_bidirectional" )
		CPanel:ControlHelp( "#tool.uvroadnetwork.bidirectional.desc" )

		local save = vgui.Create( "DButton" )
		save:SetText( "#tool.uvroadnetwork.save" )
		save.DoClick = function() RunConsoleCommand( "uv_road_save" ) end
		CPanel:AddItem( save )

		local load = vgui.Create( "DButton" )
		load:SetText( "#tool.uvroadnetwork.load" )
		load.DoClick = function() RunConsoleCommand( "uv_road_load" ) end
		CPanel:AddItem( load )

		local clear = vgui.Create( "DButton" )
		clear:SetText( "#tool.uvroadnetwork.clear" )
		clear.DoClick = function() RunConsoleCommand( "uv_road_clear" ) end
		CPanel:AddItem( clear )
	end
end
