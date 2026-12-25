--[[
	Unit Vehicles - Lap Knockout race type
	---------------------------------------
	A Lap Knockout is a special variation of a circuit race: when a lap is
	completed by every remaining racer except one, that last-placed racer is
	eliminated. This repeats each lap until a single racer is left, who wins.

	This module is purely additive. It does not edit any existing file; it
	hooks into the existing race flow from the outside:
	  * UVRaceStart  -> sets the lap count to (racers - 1) and arms the knockout
	  * UVRaceBegin  -> tells clients a knockout race has begun
	  * UVRaceEnd    -> disarms the knockout
	  * Think hook   -> watches lap progress and eliminates the last racer

	Select it with the "Race Type" option in Race Manager > Options, or with:
	    unitvehicle_racetype knockout   (lap knockout)
	    unitvehicle_racetype standard   (normal circuit / sprint race, default)
]]

AddCSLuaFile()

UVRaceType = CreateConVar( "unitvehicle_racetype", "standard", {FCVAR_ARCHIVE, FCVAR_REPLICATED}, "Race type: 'standard' (circuit/sprint, uses unitvehicle_racelaps) or 'knockout' (Lap Knockout: last place is eliminated every lap until one racer is left)." )

UVKnockout = UVKnockout or {}
local KO = UVKnockout

function KO.IsSelected()
	return string.lower( string.Trim( UVRaceType:GetString() ) ) == "knockout"
end

if SERVER then
	util.AddNetworkString( "UVKnockout_State" )
	util.AddNetworkString( "UVKnockout_Eliminated" )

	KO.Active = false      -- Is the current race a knockout?
	KO.TargetLap = 1       -- The lap whose last finisher is eliminated next
	KO.StartCount = 0      -- Number of racers at the start

	local function Reset()
		KO.Active = false
		KO.TargetLap = 1
		KO.StartCount = 0
	end

	local function BroadcastState( active )
		net.Start( "UVKnockout_State" )
		net.WriteBool( active )
		net.WriteUInt( math.Clamp( KO.StartCount or 0, 0, 255 ), 8 )
		net.Broadcast()
	end

	-- Shows a message to every player in the race (uses the addon's existing notification)
	local function NotifyRacers( key )
		local sent = {}
		for _, vehicle in ipairs( UVRaceCurrentParticipants or {} ) do
			if not IsValid( vehicle ) then continue end
			local driver = vehicle:GetDriver()
			if IsValid( driver ) and driver:IsPlayer() and not sent[driver] then
				sent[driver] = true
				net.Start( "uvrace_decline" )
				net.WriteString( key )
				net.Send( driver )
			end
		end
	end

	-- A racer still in the running. Finished racers always count, even if their car was removed.
	local function IsAlive( vehicle, array )
		if array.Finished then return true end
		if array.Disqualified or array.Busted or array.KnockedOut then return false end
		return IsValid( vehicle )
	end

	local function CompletedLaps( array )
		if array.Finished then return math.huge end
		return ( array.Lap or 1 ) - 1
	end

	local function CountAlive( participants )
		local count = 0
		for vehicle, array in pairs( participants ) do
			if IsAlive( vehicle, array ) then count = count + 1 end
		end
		return count
	end

	local function Eliminate( vehicle, array, lap )
		array.KnockedOut = true
		array.Disqualified = true -- So the existing leaderboard, HUD and checkpoints treat them as out

		-- Stop a later removal of this car from being reported as a wreck
		vehicle:RemoveCallOnRemove( "uvrace_participantremoved" )
		UVRaceRemoveParticipant( vehicle ) -- No reason given: avoids the generic "wrecked" message

		net.Start( "UVKnockout_Eliminated" )
		net.WriteEntity( vehicle )
		net.WriteString( array.Name or "Racer" )
		net.WriteUInt( math.Clamp( lap, 0, 255 ), 8 )
		net.WriteUInt( math.Clamp( CountAlive( UVRaceTable.Participants ), 0, 255 ), 8 )
		net.Broadcast()
	end

	-- Same finishing procedure as uvrace_brushpoint uses on the final lap
	local function DeclareWinner( vehicle, array )
		array.Lap = 1
		array.Finished = true

		vehicle.racefinished = true
		vehicle.uvraceparticipant = false

		local place = 1
		for veh, other in pairs( UVRaceTable.Participants ) do
			if other.Finished and veh ~= vehicle then
				place = place + 1
			end
		end

		net.Start( "uvrace_racecomplete" )
		net.WriteEntity( vehicle )
		net.WriteInt( place, 32 )
		net.WriteFloat( CurTime() - UVRaceTable.Info.Time )
		net.Broadcast()

		local driver = UVGetDriver( vehicle )
		if driver and UVActionCam then
			UVActionCam( driver, "RaceFinish" )
		end

		UVRaceRemoveParticipant( vehicle, 'Finished' )
	end

	hook.Add( "Think", "UVKnockout_Think", function()
		if not KO.Active then return end
		if not UVRaceInProgress then return end

		local info = UVRaceTable and UVRaceTable.Info
		local participants = UVRaceTable and UVRaceTable.Participants
		if not info or not participants then return end

		-- Eliminate the last racer of each lap. Loop, so several pending
		-- eliminations (e.g. after a disqualification) resolve at once.
		for _ = 1, 64 do
			local done = 0
			local notDone = {}
			local unfinishedAlive = 0

			for vehicle, array in pairs( participants ) do
				if IsAlive( vehicle, array ) then
					if not array.Finished then unfinishedAlive = unfinishedAlive + 1 end

					if CompletedLaps( array ) >= KO.TargetLap then
						done = done + 1
					else
						notDone[#notDone + 1] = { vehicle, array }
					end
				end
			end

			if #notDone == 0 then
				-- Everyone left has completed this lap (racers dropped out); move on
				if unfinishedAlive == 0 then break end
				KO.TargetLap = KO.TargetLap + 1
			elseif #notDone == 1 and done >= 1 then
				-- Everyone but one has completed this lap: last place is out
				Eliminate( notDone[1][1], notDone[1][2], KO.TargetLap )
				KO.TargetLap = KO.TargetLap + 1
			else
				break
			end
		end

		-- One racer left with nobody finished: they win
		local lastVehicle, lastArray
		local unfinished, finished = 0, 0

		for vehicle, array in pairs( participants ) do
			if IsAlive( vehicle, array ) then
				if array.Finished then
					finished = finished + 1
				else
					unfinished = unfinished + 1
					lastVehicle, lastArray = vehicle, array
				end
			end
		end

		if unfinished == 1 and finished == 0 and IsValid( lastVehicle ) then
			DeclareWinner( lastVehicle, lastArray )
		end
	end )

	-- Hooking into the existing race functions (re-applied if the race handler is reloaded)

	-- If this file is reloaded, unwrap first so wrappers don't stack
	if KO.OrigStart and UVRaceStart == KO.WrappedStart then UVRaceStart = KO.OrigStart end
	if KO.OrigBegin and UVRaceBegin == KO.WrappedBegin then UVRaceBegin = KO.OrigBegin end
	if KO.OrigEnd and UVRaceEnd == KO.WrappedEnd then UVRaceEnd = KO.OrigEnd end

	local function Install()
		if isfunction( UVRaceStart ) and UVRaceStart ~= KO.WrappedStart then
			local orig = UVRaceStart
			KO.OrigStart = orig
			KO.WrappedStart = function( laps, ... )
				Reset()

				if KO.IsSelected() then
					local racers = #( UVRaceCurrentParticipants or {} )
					local checkpoints = #ents.FindByClass( "uvrace_brushpoint" )

					if checkpoints <= 1 then
						NotifyRacers( "uv.knockout.fallback.track" )
					elseif racers < 2 then
						NotifyRacers( "uv.knockout.fallback.racers" )
					else
						KO.Active = true
						KO.StartCount = racers
						KO.TargetLap = 1
						laps = racers - 1 -- One elimination per lap until one racer is left
					end
				end

				return orig( laps, ... )
			end
			UVRaceStart = KO.WrappedStart
		end

		if isfunction( UVRaceBegin ) and UVRaceBegin ~= KO.WrappedBegin then
			local orig = UVRaceBegin
			KO.OrigBegin = orig
			KO.WrappedBegin = function( ... )
				local results = { orig( ... ) }
				if KO.Active then BroadcastState( true ) end
				return unpack( results )
			end
			UVRaceBegin = KO.WrappedBegin
		end

		if isfunction( UVRaceEnd ) and UVRaceEnd ~= KO.WrappedEnd then
			local orig = UVRaceEnd
			KO.OrigEnd = orig
			KO.WrappedEnd = function( ... )
				local wasActive = KO.Active
				Reset()
				local results = { orig( ... ) }
				if wasActive then BroadcastState( false ) end
				return unpack( results )
			end
			UVRaceEnd = KO.WrappedEnd
		end
	end

	Install()
	timer.Simple( 0, Install )
	timer.Create( "UVKnockout_Install", 2, 0, Install )

else -- CLIENT

	KO.ClientActive = false

	-- Localized string, with an English fallback if the phrase file isn't loaded yet
	local function L( key )
		local str = UVString and UVString( key ) or language.GetPhrase( key )
		return str
	end
	

	-- local function Notify( text, color, immediate )
		-- if UV_UI and UV_UI.general and UV_UI.general.events and UV_UI.general.events.CenterNotification then
			-- UV_UI.general.events.CenterNotification( {
				-- text = text,
				-- color = color,
				-- immediate = immediate,
			-- } )
		-- else
			-- chat.AddText( color or Color( 255, 255, 255 ), text )
		-- end
	-- end

	net.Receive( "UVKnockout_State", function()
		local active = net.ReadBool()
		local racers = net.ReadUInt( 8 )

		KO.ClientActive = active
		KO.StartCount = racers

		-- if active then
			-- Notify( L( "uv.knockout.start", "LAP KNOCKOUT\nLast place is eliminated every lap!" ), Color( 255, 200, 60 ) )
		-- end
	end )

	net.Receive( "UVKnockout_Eliminated", function()
		local vehicle = net.ReadEntity()
		local name = net.ReadString()
		local lap = net.ReadUInt( 8 )
		local remaining = net.ReadUInt( 8 )

		local isLocal = IsValid( vehicle ) and vehicle:GetDriver() == LocalPlayer()

		-- Mark them as out so the HUD and leaderboard update right away
		if UVHUDRaceInfo and UVHUDRaceInfo.Participants then
			local array = UVHUDRaceInfo.Participants[vehicle]

			if not array then
				for _, other in pairs( UVHUDRaceInfo.Participants ) do
					if other.Name == name and not other.Finished and not other.Disqualified then
						array = other
						break
					end
				end
			end

			if array then
				array.Disqualified = true
				array.KnockedOut = true
			end
		end

		if isLocal and RacingMusic and RacingMusic:GetBool() then
			local theme = GetConVar( "unitvehicle_sfxtheme" ):GetString()
			local soundfiles = file.Find( "sound/uvracesfx/" .. theme .. "/loss/*", "GAME" )
			if soundfiles and #soundfiles > 0 then
				table.Shuffle( soundfiles )
				surface.PlaySound( "uvracesfx/" .. theme .. "/loss/" .. soundfiles[1] )
			end
		end

		local text
		if isLocal then
			text = "#uv.knockout.out.you"
		else
			text = string.format( L( "uv.knockout.out" ), name )
		end

		hook.Run( "UIEventHook", "racing", "onKnockedOut", text )

		-- if remaining > 1 then
			-- text = text .. "\n" .. string.format( L( "uv.knockout.remaining" ), remaining )
		-- end

		-- Notify( text, Color( 255, 90, 90 ), isLocal )

		-- chat.AddText( Color( 255, 90, 90 ), "[" .. L( "uv.knockout.chat", "Knockout" ) .. "] ", Color( 255, 255, 255 ),
			-- string.format( L( "uv.knockout.out.chat", "%s was knocked out on lap %s." ), name, lap ) )
	end )

	-- Race Manager menu: add a "Race Type" option above every "Laps" slider

	local RACE_TYPE_OPTION = {
		type = "combo",
		text = "uv.rm.racetype",
		desc = "uv.rm.racetype.desc",
		convar = "unitvehicle_racetype",
		sv = true,
		content = {
			{ "uv.rm.racetype.standard", "standard" },
			{ "uv.rm.racetype.knockout", "knockout" },
		},
	}

	local function InjectRaceTypeOption( menu )
		if not istable( menu ) or not istable( menu.Tabs ) then return end

		for _, tab in ipairs( menu.Tabs ) do
			if not istable( tab ) then continue end

			local insertAt, present
			for i, item in ipairs( tab ) do
				if istable( item ) then
					if item.convar == "unitvehicle_racetype" then present = true break end
					if item.convar == "unitvehicle_racelaps" and not insertAt then insertAt = i end
				end
			end

			if insertAt and not present then
				table.insert( tab, insertAt, table.Copy( RACE_TYPE_OPTION ) )
			end
		end
	end

	if KO.OrigOpen and UVMenu and UVMenu.Open == KO.WrappedOpen then UVMenu.Open = KO.OrigOpen end

	local function InstallMenu()
		if not UVMenu or not isfunction( UVMenu.Open ) then return end
		if UVMenu.Open == KO.WrappedOpen then return end

		local orig = UVMenu.Open
		KO.OrigOpen = orig
		KO.WrappedOpen = function( self, menu, ... )
			pcall( InjectRaceTypeOption, menu )
			return orig( self, menu, ... )
		end
		UVMenu.Open = KO.WrappedOpen
	end

	InstallMenu()
	timer.Simple( 0, InstallMenu )
	timer.Create( "UVKnockout_InstallMenu", 2, 0, InstallMenu )
end
