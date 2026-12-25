UVRoad = UVRoad or {}
UVRoad.Nodes = UVRoad.Nodes or {}
UVRoad.NextID = UVRoad.NextID or 1

local ROAD_DIR = "unitvehicles/roads/"

local ROAD_LEVEL_STEP = 128
local ROAD_LEVEL_SLOPE = 0.85
local ROAD_CELL = 2048

local roadGrid, roadGridRevision
local nodeGrid, nodePositions
local onRoadCache, onRoadCacheFrame = {}, -1

if SERVER then
	util.AddNetworkString("uv_road_full")
	file.CreateDir(ROAD_DIR)
end

-- vector reconstructors
local function vecFrom( v )
	if isvector( v ) then return Vector( v.x, v.y, v.z ) end

	if istable( v ) then
		return Vector( 
			tonumber( v[1] or v.x ) or 0, 
			tonumber( v[2] or v.y ) or 0, 
			tonumber( v[3] or v.z ) or 0
		)
	end

	return Vector()
end

local function vecTo( v )
	v = v or Vector() return { v.x, v.y, v.z }
end
--

function UVRoad_File( mapOverride )
	local fileName = mapOverride or game.GetMap()
	return ROAD_DIR .. fileName .. ".json"
end

function UVRoad_Export()
	local list = {}

	for id, node in pairs(UVRoad.Nodes) do
		local links = {} for linkId in pairs( node.Links or {} ) do table.insert( links, tonumber( linkId ) or linkId ) end

		table.insert( list, {
			id = id,
			pos = vecTo( node.Pos ),
			chunk = vecTo( node.Chunk ),
			width = node.Width or 400,
			links = links,
		} )
	end

	return list
end

function UVRoad_Replace( list )
	UVRoad.Nodes = {}
	local maxId = 0

	for _, raw in ipairs( list or {} ) do
		local id = tonumber( raw.id )

		if id then
			local links = {}

			for _, linkId in ipairs( raw.links or {} ) do
				local n = tonumber( linkId )
				if n then links[n] = true end
			end

			UVRoad.Nodes[id] = {
				Pos = vecFrom( raw.pos ),
				Chunk = vecFrom( raw.chunk ),
				Width = tonumber( raw.width ) or 400,
				Links = links,
			}

			if id > maxId then maxId = id end
		end
	end

	for _, node in pairs( UVRoad.Nodes ) do
		for linkId in pairs( node.Links ) do
			if not UVRoad.Nodes[linkId] then node.Links[linkId] = nil end
		end
	end

	UVRoad.NextID = maxId + 1
	UVRoad.Revision = ( UVRoad.Revision or 0 ) + 1
end

-- // utils //

function UVRoad_HasNetwork()
	return next( UVRoad.Nodes ) ~= nil
end

-- this exists for infmap coordinate sys 
function UVRoad_NormalizeStoredPos( pos, chunk, ply )
	if not InfMap then return pos, chunk end

	pos = vecFrom( pos )
	chunk = vecFrom( chunk )

	local margin = ( InfMap.chunk_size or 32768 ) + 64
	local alreadyLocal = InfMap.in_chunk( pos, margin )

	if alreadyLocal then
		local localPos, offset = InfMap.localize_vector( pos )
		-- local base = pos
		-- ok i guess
		if chunk:LengthSqr() < 0.01 and IsValid( ply ) then chunk = vecFrom( ply.CHUNK_OFFSET ) end
		return localPos, chunk + ( offset or vector_origin )
	end

	local localPos, localChunk = InfMap.localize_vector( pos )
	return localPos, localChunk or chunk
end

function UVRoad_ToDrivePos( node, ent )
	local pos, chunk = UVRoad_NormalizeStoredPos( node and node.Pos, node and node.Chunk )

	if InfMap then
		return InfMap.unlocalize_vector( pos, chunk )
	else
		return pos
	end
end

if CLIENT then
	function UVRoad_RenderPos( node )
		local pos, chunk = UVRoad_NormalizeStoredPos( node and node.Pos, node and node.Chunk )
		if not InfMap then return pos end
	
		local ply = LocalPlayer()
		local lpChunk = ply.CHUNK_OFFSET and vecFrom( ply.CHUNK_OFFSET ) or nil
	
		if lpChunk then return InfMap.unlocalize_vector( pos, chunk - lpChunk ) else return InfMap.unlocalize_vector( pos, chunk ) end
	end
end

function UVRoad_SameLevel( worldPos, nodePos )
	local diffX = nodePos.x - worldPos.x
	local diffY = nodePos.y - worldPos.y
	local diffZ = math.abs( nodePos.z - worldPos.z )

	if diffZ <= ROAD_LEVEL_STEP then return true end

	local hSqr = ( diffX^2 ) + ( diffY^2 )

	return ( diffZ^2 ) <= hSqr * ( ROAD_LEVEL_SLOPE^2 )
end

local function roadAbsolutePos( pos, chunk )
	pos, chunk = UVRoad_NormalizeStoredPos( pos, chunk )
	if InfMap then return InfMap.unlocalize_vector( pos, chunk ) else return pos end
end

local function roadQueryAbsolute( worldPos, ent )
	if InfMap and IsValid( ent ) and ent.CHUNK_OFFSET then return InfMap.unlocalize_vector( worldPos, ent.CHUNK_OFFSET ) else return worldPos end
end

local function roadAddSegment( p1X, p1Y, p1Z, p2X, p2Y, p2Z, width1, width2 )
	local pad = math.max( width1, width2 ) * 0.5
	local seg = { ax = p1X, ay = p1Y, az = p1Z, bx = p2X, by = p2Y, bz = p2Z, abx = p2X - p1X, aby = p2Y - p1Y, abz = p2Z - p1Z, w1 = width1, w2 = width2 }
	seg.lenSqr = ( seg.abx^2 ) + ( seg.aby^2 ) + ( seg.abz^2 )

	local minX 	= math.min( p1X, p2X )
	local maxX 	= math.max( p1X, p2X )
	local minY 	= math.min( p1Y, p2Y )
	local maxY 	= math.max( p1Y, p2Y )
	local x0 	= math.floor( ( minX - pad ) / ROAD_CELL )
	local x1 	= math.floor( ( maxX + pad ) / ROAD_CELL )
	local y0 	= math.floor( ( minY - pad ) / ROAD_CELL )
	local y1 	= math.floor( ( maxY + pad ) / ROAD_CELL )

	for ix = x0, x1 do
		for iy = y0, y1 do
			local key = ix .. ":" .. iy
			local bucket = roadGrid[key]

			if not bucket then
				bucket = {}
				roadGrid[key] = bucket
			end table.insert( bucket, seg )
		end
	end
end

local function roadEnsureGrid()
	if roadGrid and roadGridRevision == UVRoad.Revision then return end

	roadGridRevision, roadGrid = UVRoad.Revision, {}
	nodeGrid, nodePositions = {}, {}

	for id, node in pairs( UVRoad.Nodes ) do
		local pos = roadAbsolutePos( node.Pos, node.Chunk )
		nodePositions[id] = pos

		local cellX, cellY = math.floor( pos.x / ROAD_CELL ), math.floor( pos.y / ROAD_CELL )
		local column = nodeGrid[cellX] if not column then column = {} nodeGrid[cellX] = column end
		local cell = column[cellY] if not cell then cell = {} column[cellY] = cell end
		cell[#cell + 1] = id

		local width = tonumber( node.Width ) or 400
		local linked = false

		for linkId in pairs( node.Links or {} ) do
			local other = UVRoad.Nodes[linkId]
			
			if other then
				linked = true

				if id < linkId or not ( other.Links and other.Links[id] ) then
					local pos2 = roadAbsolutePos( other.Pos, other.Chunk )
					roadAddSegment( pos.x, pos.y, pos.z, pos2.x, pos2.y, pos2.z, width, tonumber( other.Width ) or 400 )
				end
			end
		end


		-- print(pos)

		if not linked then
			roadAddSegment(pos.x, pos.y, pos.z, pos.x, pos.y, pos.z, width, width)
		end
	end
end

function UVRoad_Nearest( worldPos, ent, maxDist )
	if not isvector( worldPos ) then return end

	roadEnsureGrid() 
	maxDist = maxDist or 2000

	local worldX, worldY = worldPos.x, worldPos.y
	local cellX, cellY = math.floor( worldX / ROAD_CELL ), math.floor( worldY / ROAD_CELL )
	local best, bestDist = nil, maxDist^2

	for ring = 0, math.ceil( maxDist / ROAD_CELL ) do
		if ring > 0 and ( ( ring - 1 ) * ROAD_CELL )^2 >= bestDist then break end

		for ix = cellX - ring, cellX + ring do
			local column = nodeGrid[ix]

			if column then
				local isEdge = ix == cellX - ring or ix == cellX + ring

				for iy = cellY - ring, cellY + ring, ( isEdge or ring == 0 ) and 1 or ring * 2 do
					local cell = column[iy]

					if cell then
						for i = 1, #cell do
							local pos = nodePositions[cell[i]]

							if UVRoad_SameLevel( worldPos, pos ) then
								local dist = ( pos.x - worldX )^2 + ( pos.y - worldY )^2
								if dist < bestDist then best, bestDist = cell[i], dist end
							end
						end
					end
				end
			end
		end
	end

	return best, bestDist
end

function UVRoad_IsOnRoad( worldPos, ent )
	if not UVRoad_HasNetwork() then return true end
	if not isvector( worldPos ) then return false end

	local frame = FrameNumber()

	if onRoadCacheFrame ~= frame then
		onRoadCacheFrame = frame
		onRoadCache = {}
	end

	local cacheId = IsValid( ent ) and ent:EntIndex() or 0
	local cached = onRoadCache[cacheId] if cached ~= nil then return cached end

	roadEnsureGrid()

	local absPos = worldPos --roadQueryAbsolute( worldPos, ent )
	local ix = math.floor( absPos.x / ROAD_CELL )
	local iy = math.floor( absPos.y / ROAD_CELL )

	local bucket = roadGrid[ix .. ":" .. iy]
	local onRoad = false

	if bucket then
		local query = Vector( absPos.x, absPos.y, absPos.z )
		local closest = Vector()

		for i = 1, #bucket do
			local seg = bucket[i]
			local t = 0

			if seg.lenSqr > 1 then
				t = math.Clamp( ( ( absPos.x - seg.ax ) * seg.abx + ( absPos.y - seg.ay ) * seg.aby + ( absPos.z - seg.az ) * seg.abz ) / seg.lenSqr, 0, 1 )
			end

			local closestX = seg.ax + seg.abx * t
			local closestY = seg.ay + seg.aby * t
			local closestZ = seg.az + seg.abz * t

			local half = ( seg.w1 + ( seg.w2 - seg.w1 ) * t ) * 0.5 half = math.max( half, 32 )

			local dx = closestX - absPos.x
			local dy = closestY - absPos.y

			closest.x, closest.y, closest.z = closestX, closestY, closestZ

			if ( dx^2 ) + ( dy^2 ) <= ( half^2 ) and UVRoad_SameLevel( query, closest ) then
				onRoad = true
				break
			end
		end
	end

	onRoadCache[cacheId] = onRoad return onRoad
end

function UVRoad_WidthAt( worldPos, ent )
	if not UVRoad_HasNetwork() or not isvector( worldPos ) then return end

	roadEnsureGrid()

	local absPos = roadQueryAbsolute( worldPos, ent )
	local bucket = roadGrid[math.floor( absPos.x / ROAD_CELL ) .. ":" .. math.floor( absPos.y / ROAD_CELL )]
	if not bucket then return end

	local query = Vector( absPos.x, absPos.y, absPos.z )
	local closest = Vector()
	local bestWidth, bestDist

	for i = 1, #bucket do
		local seg = bucket[i]
		local t = 0

		if seg.lenSqr > 1 then
			t = math.Clamp( ( ( absPos.x - seg.ax ) * seg.abx + ( absPos.y - seg.ay ) * seg.aby + ( absPos.z - seg.az ) * seg.abz ) / seg.lenSqr, 0, 1 )
		end

		local closestX = seg.ax + seg.abx * t
		local closestY = seg.ay + seg.aby * t
		local closestZ = seg.az + seg.abz * t
		local width = seg.w1 + ( seg.w2 - seg.w1 ) * t
		local half = width * 0.5 if half < 32 then half = 32 end

		local dx = closestX - absPos.x
		local dy = closestY - absPos.y
		local dist = ( dx^2 ) + ( dy^2 )

		closest.x, closest.y, closest.z = closestX, closestY, closestZ

		if dist <= ( half^2 ) and UVRoad_SameLevel( query, closest ) and ( not bestDist or dist < bestDist ) then
			bestDist = dist
			bestWidth = width
		end
	end

	return bestWidth
end

function UVRoad_LeadOnNetwork( origin, heading, leadDist, ent )
	if not UVRoad_HasNetwork() or not isvector( origin ) or not isvector( heading ) then return end

	local flat = Vector( heading.x, heading.y, 0 ) if flat:LengthSqr() < 0.0001 then return end
	local currentId = UVRoad_Nearest( origin, ent, 3000 ) if not currentId then return end

	flat:Normalize()

	local traveled = 0
	local seen = { [currentId] = true }

	for _ = 1, 16 do
		if traveled >= ( leadDist or 0 ) then break end

		local node = UVRoad.Nodes[currentId] if not node then break end

		local pos = UVRoad_ToDrivePos( node, ent )
		local bestId, bestDot, bestLen

		for linkId in pairs( node.Links or {} ) do
			local other = UVRoad.Nodes[linkId]

			if other and not seen[linkId] then
				local delta = UVRoad_ToDrivePos( other, ent ) - pos
				local lenSqr = delta:LengthSqr()

				if lenSqr > 1 then
					local len = math.sqrt( lenSqr )
					local dot = ( delta / len ):Dot( flat )
					if dot > 0.1 and ( not bestDot or dot > bestDot ) then
						bestDot = dot
						bestId 	= linkId
						bestLen = len
					end
				end
			end
		end

		if not bestId then break end

		seen[bestId] = true
		traveled = traveled + ( bestLen or 0 )
		currentId = bestId
	end

	local node = UVRoad.Nodes[currentId] if not node then return end
	return UVRoad_ToDrivePos( node, ent )
end

function UVRoad_ShouldAppendGoal( from, goal, ent )
	if not isvector( from ) or not isvector( goal ) then return false end
	if not UVRoad_SameLevel( from, goal ) then return false end

	local distSqr = from:DistToSqr( goal )
	if distSqr < ( 64 ^ 2 ) or distSqr > ( 1500 ^ 2 ) then return false end

	local mask = InfMap and MASK_ALL or MASK_NPCWORLDSTATIC
	local tr = util.TraceLine( {
		start = from + ( vector_up * 24 ),
		endpos = goal + ( vector_up * 24 ),
		mask = mask,
		filter = IsValid( ent ) and ent or nil,
	} )

	return not tr.Hit or tr.HitSky or tr.Fraction > 0.95
end

local function pathPack( idList, goalPos, ent )
	local points, widths, ids = {}, {}, {}

	for i, id in ipairs( idList ) do
		local node = UVRoad.Nodes[id]

		points[i] = UVRoad_ToDrivePos( node, ent )
		widths[i] = node.Width or 400
		ids[i] = id
	end

	local last = points[#points]

	if last and UVRoad_ShouldAppendGoal( last, goalPos, ent ) then
		table.insert( points, Vector( goalPos.x, goalPos.y, goalPos.z ) )
		table.insert( widths, widths[#widths] or 400 )
	end

	return points, widths, ids
end

-- use this for pathfinding, 
-- returns three arrays containing the points, widths, and ids of the path
function UVRoad_FindPath( startPos, goalPos, ent )
	if not UVRoad_HasNetwork() or not isvector( startPos ) or not isvector( goalPos ) then return end

	local startId = UVRoad_Nearest( startPos, ent, 3000 )
	local goalId = UVRoad_Nearest( goalPos, ent, 5000 )
	if not startId or not goalId then return end

	if startId == goalId then return pathPack( { startId }, goalPos, ent ) end

	local open = { startId }
	local inOpen = { [startId] = true }
	local closed = {}
	local came = {}
	local gScore = { [startId] = 0 }
	local goalNodePos = nodePositions[goalId]
	local fScore = { [startId] = nodePositions[startId]:Distance( goalNodePos ) }
	local expansions = 0

	while #open > 0 and expansions < 800 do
		expansions = expansions + 1

		local bestIndex, bestScore = 1, math.huge

		for i, id in ipairs( open ) do
			local score = fScore[id] or math.huge
			if score < bestScore then bestIndex, bestScore = i, score end
		end

		local current = table.remove( open, bestIndex )
		inOpen[current] = nil

		if current == goalId then
			local chain = {}
			local walk = current

			while walk do
				table.insert( chain, walk )
				walk = came[walk]
			end

			for i = 1, math.floor( #chain / 2 ) do
				chain[i], chain[#chain - i + 1] = chain[#chain - i + 1], chain[i]
			end return pathPack( chain, goalPos, ent )
		end

		closed[current] = true

		local node = UVRoad.Nodes[current]
		local currentPos = nodePositions[current]

		for linkId in pairs( node.Links or {} ) do
			if UVRoad.Nodes[linkId] and not closed[linkId] then
				local nextPos = nodePositions[linkId]
				local tentative = ( gScore[current] or math.huge ) + currentPos:Distance( nextPos )

				if tentative < ( gScore[linkId] or math.huge ) then
					came[linkId] = current
					gScore[linkId] = tentative
					fScore[linkId] = tentative + nextPos:Distance( goalNodePos )

					if not inOpen[linkId] then
						table.insert( open, linkId )
						inOpen[linkId] = true
					end
				end
			end
		end
	end
end

if SERVER then
	function UVRoad_SendAll( ply )
		local json = util.TableToJSON( UVRoad_Export() ) or "[]"
		local data = util.Compress( json )
		if not data then return end

		net.Start( "uv_road_full" )
			net.WriteUInt( #data, 32 )
			net.WriteData( data, #data )

		if IsValid( ply ) then net.Send( ply ) else net.Broadcast() end
	end

	function UVRoad_Save()
		file.CreateDir( ROAD_DIR )
		file.Write( UVRoad_File(), util.TableToJSON( UVRoad_Export(), false ) or "[]" )
	end

	function UVRoad_Load()
		local raw = UV_LoadFile( "roads", game.GetMap() .. ".json" )
		local list = raw and util.JSONToTable( raw ) or {}

		UVRoad_Replace( list )
		UVRoad_SendAll()
	end

	local function commit()
		UVRoad.Revision = ( UVRoad.Revision or 0 ) + 1
		UVRoad_Save()
		UVRoad_SendAll()
	end

	function UVRoad_AddNode( pos, chunk, width, linkFrom, bidirectional )
		local id = UVRoad.NextID
		UVRoad.NextID = id + 1

		UVRoad.Nodes[id] = {
			Pos = vecFrom( pos ),
			Chunk = vecFrom( chunk ),
			Width = width or 400,
			Links = {},
		}

		if linkFrom and UVRoad.Nodes[linkFrom] and linkFrom ~= id then
			UVRoad.Nodes[linkFrom].Links[id] = true
			if bidirectional ~= false then UVRoad.Nodes[id].Links[linkFrom] = true end
		end

		commit() return id
	end

	function UVRoad_Link( a, b, bidirectional )
		local nodeA, nodeB = UVRoad.Nodes[a], UVRoad.Nodes[b] if not nodeA or not nodeB or a == b then return false end

		nodeA.Links[b] = true
		if bidirectional ~= false then nodeB.Links[a] = true end

		commit() return true
	end

	function UVRoad_Unlink( a, b, bidirectional )
		local nodeA, nodeB = UVRoad.Nodes[a], UVRoad.Nodes[b] if not nodeA or not nodeB or a == b then return false end
		if not nodeA.Links[b] then return false end

		nodeA.Links[b] = nil
		if bidirectional ~= false then nodeB.Links[a] = nil end

		commit() return true
	end

	function UVRoad_SetWidth( id, width )
		local node = UVRoad.Nodes[id] if not node then return false end

		node.Width = math.Clamp( tonumber( width ) or node.Width or 400, 64, 4000 )
		commit() return true
	end

	function UVRoad_Remove( id )
		if not UVRoad.Nodes[id] then return false end

		UVRoad.Nodes[id] = nil
		for _, node in pairs( UVRoad.Nodes ) do node.Links[id] = nil end

		commit() return true
	end

	function UVRoad_Clear()
		UVRoad.Nodes = {}
		UVRoad.NextID = 1
		commit()
	end

	hook.Add( "InitPostEntity", "UVRoad_Load", UVRoad_Load )
	hook.Add( "PlayerInitialSpawn", "UVRoad_Sync", function( ply )
		timer.Simple( 1, function()
			if IsValid( ply ) then UVRoad_SendAll( ply ) end
		end )
	end )
	timer.Simple( 0, UVRoad_Load )

	concommand.Add( "uv_road_save", function( ply )
		if not ply:IsSuperAdmin() then return end

		UVRoad_Save()
		if IsValid( ply ) then ply:ChatPrint( "Road network saved for " .. game.GetMap() .. "." ) end
	end )

	concommand.Add( "uv_road_load", function( ply )
		if not ply:IsSuperAdmin() then return end

		UVRoad_Load()
		if IsValid( ply ) then ply:ChatPrint( "Road network loaded for " .. game.GetMap() .. "." ) end
	end )

	concommand.Add( "uv_road_clear", function( ply )
		if not ply:IsSuperAdmin() then return end

		UVRoad_Clear()
		if IsValid( ply ) then ply:ChatPrint( "Road network cleared for " .. game.GetMap() .. "." ) end
	end )
end

if CLIENT then
	net.Receive( "uv_road_full", function()
		local len = net.ReadUInt( 32 )
		local data = net.ReadData( len )
		local json = data and util.Decompress( data )

		UVRoad_Replace( json and util.JSONToTable( json ) or {} )
	end )
end
