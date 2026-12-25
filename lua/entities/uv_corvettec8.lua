AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car"
ENT.Author = "Unit Vehicles Police Department"

-- ENT.PrintName = "Chevrolet Corvette Grand Sport (C7) Police Cruiser"
ENT.PrintName = "#uv.veh.corvettec8"

ENT.VehicleName = "uv_corvettec8" -- Change this to the class name of your vehicle
ENT.EntityModelName = "uv_corvettec8" -- Change this to the model name of your vehicle
ENT.GlideCategory = "unitvehiclesglide"
ENT.ChassisModel = string.format( "models/unitvehiclescars/%s/%s.mdl", ENT.VehicleName, ENT.EntityModelName )
ENT.CanSwitchSiren = true
ENT.UVVehicleModel = "policecar"
ENT.GlideManufacturer = "uv.unit.interceptor"

ENT.StartSound = "uvcars/shared/startup_race.mp3"
ENT.StartedSound = "uvcars/6.2lv8/started.mp3"

ENT.NitrousPower = 2.5
ENT.NitrousDepletionRate = 0.55
ENT.NitrousRegenRate = 0.2
ENT.NitrousRegenDelay = 0.6

DEFINE_BASECLASS( "base_glide_car" )

ENT.SirenTable = {
    ")uvcars/federal sig tm/emv_wail.wav",
    ")uvcars/federal sig tm/emv_yelp.wav",
    ")uvcars/federal sig tm/emv_jingle.wav",
    ")uvcars/federal sig tm/emv_scan.wav"
}

if CLIENT then

    ENT.SirenVolume = 1

    ENT.SirenLoopSound = ")uvcars/federal sig tm/emv_horn.wav"
    ENT.SirenLoopAltSound = ")uvcars/federal sig tm/emv_horn.wav"
    ENT.HornSound = ")uvcars/federal sig tm/emv_horn.wav"

    ENT.CameraOffset = Vector( -230, 0, 65 )

    ENT.ExhaustOffsets = {
        { pos = Vector(-102.74,2.55,3.15), ang = Angle(0,0,0), ifBodygroupId = 3, ifSubModelId = 0, },
        { pos = Vector(-102.72,8.02,3.15), ang = Angle(0,0,0), ifBodygroupId = 3, ifSubModelId = 0, },
        { pos = Vector(-102.74,-2.55,3.15), ang = Angle(0,0,0), ifBodygroupId = 3, ifSubModelId = 0, },
        { pos = Vector(-102.72,-8.02,3.15), ang = Angle(0,0,0), ifBodygroupId = 3, ifSubModelId = 0, },

        { pos = Vector(-102.74,2.55,3.15), ang = Angle(0,0,0), ifBodygroupId = 3, ifSubModelId = 1, },
        { pos = Vector(-102.72,8.02,3.15), ang = Angle(0,0,0), ifBodygroupId = 3, ifSubModelId = 1, },
        { pos = Vector(-102.74,-2.55,3.15), ang = Angle(0,0,0), ifBodygroupId = 3, ifSubModelId = 1, },
        { pos = Vector(-102.72,-8.02,3.15), ang = Angle(0,0,0), ifBodygroupId = 3, ifSubModelId = 1, },

        { pos = Vector(-103.48,8.78,3.05), ang = Angle(0,0,0), ifBodygroupId = 3, ifSubModelId = 2, },
        { pos = Vector(-103.94,3.38,2.62), ang = Angle(0,0,0), ifBodygroupId = 3, ifSubModelId = 2, },
        { pos = Vector(-104.8,-1.7,2.63), ang = Angle(0,0,0), ifBodygroupId = 3, ifSubModelId = 2, },
        { pos = Vector(-104.84,-7.11,2.42), ang = Angle(0,0,0), ifBodygroupId = 3, ifSubModelId = 2, },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector(-53.35,0,26.8), angle = Angle( -90.000000, 0.000000, 0.000000 ), width = 10 }
    }
    
    ENT.EngineFireOffsets = {
        { offset = Vector(-53.35,0,26.8), angle = Angle() }
    }

    ENT.Headlights = {
        {
            offset = Vector(80,30.44,20),
            color = Color(255,255,255)
        },
        {
            offset = Vector(80,-30.44,20),
            color = Color(255,255,255)
        },
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector(79.23,30.44,17.54), size = 25, color = Color(215,240,255), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector(79.23,-30.44,17.54), size = 25, color = Color(215,240,255), dir = Vector( 1, 0, 0 ) },

        { type = "headlight", offset = Vector(34.91,34.87,35.45), color = Color(255,255,255), dir = Vector( 1, 0, 0 ),beamType = "high",size = 50 },
        { type = "headlight", offset = Vector(34.91,-34.87,35.45), color = Color(255,255,255), dir = Vector( 1, 0, 0 ),beamType = "high",size = 50 },

        { type = "taillight", offset = Vector(-94.64,37.38,24.04), size = 30, color = Color(255,0,0,50),ifBodygroupId = 3, ifSubModelId = 0, dir = Vector( -1, 0, 0 ) },
        { type = "taillight", offset = Vector(-98.57,26.26,23.73), size = 30, color = Color(255,0,0,50),ifBodygroupId = 3, ifSubModelId = 0, dir = Vector( -1, 0, 0 ) },
        { type = "taillight", offset = Vector(-94.64,-37.38,24.04), size = 30, color = Color(255,0,0,50),ifBodygroupId = 3, ifSubModelId = 0, dir = Vector( -1, 0, 0 ) },
        { type = "taillight", offset = Vector(-98.57,-26.26,23.73), size = 30, color = Color(255,0,0,50),ifBodygroupId = 3, ifSubModelId = 0, dir = Vector( -1, 0, 0 ) },

        { type = "taillight", offset = Vector(-94.64,37.38,24.04), size = 30, color = Color(255,0,0,50),ifBodygroupId = 3, ifSubModelId = 1, dir = Vector( -1, 0, 0 ) },
        { type = "taillight", offset = Vector(-98.57,26.26,23.73), size = 30, color = Color(255,0,0,50),ifBodygroupId = 3, ifSubModelId = 1, dir = Vector( -1, 0, 0 ) },
        { type = "taillight", offset = Vector(-99.41,-26.82,23.82), size = 30, color = Color(255,0,0,50),ifBodygroupId = 3, ifSubModelId = 1, dir = Vector( -1, 0, 0 ) },
        { type = "taillight", offset = Vector(-96.41,-38.06,24.15), size = 30, color = Color(255,0,0,50),ifBodygroupId = 3, ifSubModelId = 1, dir = Vector( -1, 0, 0 ) },

        { type = "taillight", offset = Vector(-96.53,37.97,24.01), size = 30, color = Color(255,0,0,50),ifBodygroupId = 3, ifSubModelId = 2, dir = Vector( -1, 0, 0 ) },
        { type = "taillight", offset = Vector(-99.49,26.68,23.78), size = 30, color = Color(255,0,0,50),ifBodygroupId = 3, ifSubModelId = 2, dir = Vector( -1, 0, 0 ) },
        { type = "taillight", offset = Vector(-103.1,-26.58,22.07), size = 30, color = Color(255,0,0,50),ifBodygroupId = 3, ifSubModelId = 2, dir = Vector( -1, 0, 0 ) },
        { type = "taillight", offset = Vector(-101.17,-38.27,22.01), size = 30, color = Color(255,0,0,50),ifBodygroupId = 3, ifSubModelId = 2, dir = Vector( -1, 0, 0 ) },

        { type = "brake", offset = Vector(-93.18,33.43,27.23), ifBodygroupId = 3, ifSubModelId = 0, color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 30 },
        { type = "brake", offset = Vector(-93.18,-33.43,27.23), ifBodygroupId = 3, ifSubModelId = 0, color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 30 },

        { type = "brake", offset = Vector(-93.18,33.43,27.23), ifBodygroupId = 3, ifSubModelId = 1, color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 30 },
        { type = "brake", offset = Vector(-94.7,-34.05,27.23), ifBodygroupId = 3, ifSubModelId = 1, color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 30 },

        { type = "brake", offset = Vector(-94.53,34.12,27.28), ifBodygroupId = 3, ifSubModelId = 2, color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 30 },
        { type = "brake", offset = Vector(-99.28,-34.61,25.29), ifBodygroupId = 3, ifSubModelId = 2, color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 30 },

        { type = "brake", offset = Vector(-101.97,0,28.57), size = 30, color = Color(255,0,0),ifBodygroupId = 3, ifSubModelId = 0, dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector(-101.97,0,28.57), size = 30, color = Color(255,0,0),ifBodygroupId = 3, ifSubModelId = 1, dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector(-103.33,-0.12,27.95), size = 30, color = Color(255,0,0),ifBodygroupId = 3, ifSubModelId = 2, dir = Vector( -1, 0, 0 ) },

        { type = "reverse", offset = Vector(-97.03,22.9,26.59), size = 30, color = Color(255,255,255),ifBodygroupId = 3, ifSubModelId = 0, dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector(-97.03,-22.9,26.59), size = 30, color = Color(255,255,255),ifBodygroupId = 3, ifSubModelId = 0, dir = Vector( -1, 0, 0 ) },

        { type = "reverse", offset = Vector(-97.03,22.9,26.59), size = 30, color = Color(255,255,255),ifBodygroupId = 3, ifSubModelId = 1, dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector(-97.32,-23.39,26.59), size = 30, color = Color(255,255,255),ifBodygroupId = 3, ifSubModelId = 1, dir = Vector( -1, 0, 0 ) },

        { type = "reverse", offset = Vector(-97.96,23.28,26.65), size = 30, color = Color(255,255,255),ifBodygroupId = 3, ifSubModelId = 2, dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector(-100.95,-23.6,25.05), size = 30, color = Color(255,255,255),ifBodygroupId = 3, ifSubModelId = 2, dir = Vector( -1, 0, 0 ) },

        { type = "signal_left", offset = Vector(82.41,27.21,18.39), dir = Vector( 1, 0, 0 ), color = Color(255, 192, 0), size = 30 },
        { type = "signal_right", offset = Vector(82.41,-27.21,18.39), dir = Vector( 1, 0, 0 ), color = Color(255, 192, 0), size = 30 },

        { type = "signal_left", ifBodygroupId = 4, ifSubModelId = 0, offset = Vector(21.86,47.71,29.23), dir = Vector( 1, 1, 0 ), color = Color(255, 192, 0), size = 30 },
        { type = "signal_right", ifBodygroupId = 5, ifSubModelId = 0, offset = Vector(21.86,-47.71,29.23), dir = Vector( 1, -1, 0 ), color = Color(255, 192, 0), size = 30 },

        { type = "signal_left", offset = Vector(-93.18,33.43,27.23), ifBodygroupId = 3, ifSubModelId = 0, color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 30 },
        { type = "signal_right", offset = Vector(-93.18,-33.43,27.23), ifBodygroupId = 3, ifSubModelId = 0, color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 30 },

        { type = "signal_left", offset = Vector(-93.18,33.43,27.23), ifBodygroupId = 3, ifSubModelId = 1, color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 30 },
        { type = "signal_right", offset = Vector(-94.7,-34.05,27.23), ifBodygroupId = 3, ifSubModelId = 1, color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 30 },

        { type = "signal_left", offset = Vector(-94.53,34.12,27.28), ifBodygroupId = 3, ifSubModelId = 2, color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 30 },
        { type = "signal_right", offset = Vector(-99.28,-34.61,25.29), ifBodygroupId = 3, ifSubModelId = 2, color = Color(255,0,0), dir = Vector( -1, 0, 0 ), size = 30 },
    }

    ENT.SirenCycle = 0.3

    ENT.SirenLights = {

        { ifBodygroupId = 9, ifSubModelId = 0, bodygroup = 6, time = 0, duration = 0.5 },
        { ifBodygroupId = 9, ifSubModelId = 0, bodygroup = 7, time = 0.5, duration = 0.5 },

    -- WIG-WAG

        { offset = Vector(79.23,30.44,17.54), time = 0, duration = 0.5,  size = 50, color = Color(215,240,255) },
        { offset = Vector(79.23,-30.44,17.54), time = 0.5, duration = 0.5, size = 50, color = Color(215,240,255) },

	-- RED

        { ifBodygroupId = 1, ifSubModelId = 0, offset = Vector(88.94,-29.96,6.46), time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },
        { ifBodygroupId = 1, ifSubModelId = 1, offset = Vector(88.94,-29.96,6.46), time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },
        { ifBodygroupId = 1, ifSubModelId = 2, offset = Vector(89.44,-30.34,6.46), time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },

        { ifBodygroupId = 3, ifSubModelId = 0, offset = Vector(-102.13,9.11,19.6), time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },
        { ifBodygroupId = 3, ifSubModelId = 1, offset = Vector(-102.13,9.11,19.6), time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },
        { ifBodygroupId = 3, ifSubModelId = 2, offset = Vector(-102.74,9.29,19.33), time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },

        { ifBodygroupId = 9, ifSubModelId = 0, offset = Vector(-8.63,13.5,46.62), time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },
        { ifBodygroupId = 9, ifSubModelId = 0, offset = Vector(-8.63,18.9,46.62), time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },
        { ifBodygroupId = 9, ifSubModelId = 0, offset = Vector(-8.63,-13.5,46.62), time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },
        { ifBodygroupId = 9, ifSubModelId = 0, offset = Vector(-8.63,-18.9,46.62), time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },
        { ifBodygroupId = 9, ifSubModelId = 0, offset = Vector(-1.59,13.5,46.62), time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },
        { ifBodygroupId = 9, ifSubModelId = 0, offset = Vector(-1.59,18.9,46.62), time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },
        { ifBodygroupId = 9, ifSubModelId = 0, offset = Vector(-1.59,-13.5,46.62), time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },
        { ifBodygroupId = 9, ifSubModelId = 0, offset = Vector(-1.59,-18.9,46.62), time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },
        { ifBodygroupId = 9, ifSubModelId = 0, offset = Vector(-8.63,18.9,46.62), dir = Vector( -1, 0, 0 ), spriteMaterial = Material( "models/unitvehiclescars/shared/policesprite" ), time = 0, duration = 0.5, size = 180, color = Color(255,30,0) },
        { ifBodygroupId = 9, ifSubModelId = 0, offset = Vector(-8.63,-18.9,46.62), dir = Vector( -1, 0, 0 ), spriteMaterial = Material( "models/unitvehiclescars/shared/policesprite" ), time = 0, duration = 0.5, size = 180, color = Color(255,30,0) },
        { ifBodygroupId = 9, ifSubModelId = 0, offset = Vector(-1.59,18.9,46.62), dir = Vector( 1, 0, 0 ), spriteMaterial = Material( "models/unitvehiclescars/shared/policesprite" ), time = 0, duration = 0.5, size = 180, color = Color(255,30,0) },
        { ifBodygroupId = 9, ifSubModelId = 0, offset = Vector(-1.59,-18.9,46.62), dir = Vector( 1, 0, 0 ), spriteMaterial = Material( "models/unitvehiclescars/shared/policesprite" ), time = 0, duration = 0.5, size = 180, color = Color(255,30,0) },

	-- BLUE

        { ifBodygroupId = 1, ifSubModelId = 0, offset = Vector(88.94,29.96,6.46), time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },
        { ifBodygroupId = 1, ifSubModelId = 1, offset = Vector(90.51,30.78,6.46), time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },
        { ifBodygroupId = 1, ifSubModelId = 2, offset = Vector(94.91,31.14,4.8), time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },

        { ifBodygroupId = 3, ifSubModelId = 0, offset = Vector(-102.13,-9.11,19.6), time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },
        { ifBodygroupId = 3, ifSubModelId = 1, offset = Vector(-102.13,-9.11,19.6), time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },
        { ifBodygroupId = 3, ifSubModelId = 2, offset = Vector(-104.24,-8.84,18.59), time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },

        { ifBodygroupId = 9, ifSubModelId = 0, offset = Vector(-8.63,2.7,46.62), time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },
        { ifBodygroupId = 9, ifSubModelId = 0, offset = Vector(-8.63,8.1,46.62), time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },
        { ifBodygroupId = 9, ifSubModelId = 0, offset = Vector(-8.63,-2.7,46.62), time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },
        { ifBodygroupId = 9, ifSubModelId = 0, offset = Vector(-8.63,-8.1,46.62), time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },
        { ifBodygroupId = 9, ifSubModelId = 0, offset = Vector(-1.59,2.7,46.62),  time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },
        { ifBodygroupId = 9, ifSubModelId = 0, offset = Vector(-1.59,8.1,46.62),  time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },
        { ifBodygroupId = 9, ifSubModelId = 0, offset = Vector(-1.59,-2.7,46.62), time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },
        { ifBodygroupId = 9, ifSubModelId = 0, offset = Vector(-1.59,-8.1,46.62), time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },
        { ifBodygroupId = 9, ifSubModelId = 0, offset = Vector(-8.63,0,46.62), dir = Vector( -1, 0, 0 ), spriteMaterial = Material( "models/unitvehiclescars/shared/policesprite" ), time = 0.5, duration = 0.5, size = 180, color = Color(0,115,255) },
        { ifBodygroupId = 9, ifSubModelId = 0, offset = Vector(-1.59,0,46.62), dir = Vector( 1, 0, 0 ), spriteMaterial = Material( "models/unitvehiclescars/shared/policesprite" ), time = 0.5, duration = 0.5, size = 180, color = Color(0,115,255) },

    }

    function ENT:OnCreateEngineStream( stream )
        stream:LoadPreset( "6.2lv8" )
    end

    local path = string.format("models/unitvehiclescars/uv_corvettec8/", ENT.VehicleName)
    local lightsPath = path .. ""

    local Lights = {
        ['Off'] = {
            [11] = "",
        },
        ['On'] = {
            [11] = "models/unitvehiclescars/shared/uvlight_white",
            [16] = "",
        },
        ['Brake'] = {
            [16] = lightsPath .. "brakelightlit",
        },
        ['Beams'] = {
            ['Off'] = {
                [10] = "",
                [17] = "",
            },
            [1] = {
                [10] = "models/unitvehiclescars/shared/uvlight_white",
                [17] = lightsPath .. "taillightlit",
            },
            [2] = {
                [10] = "models/unitvehiclescars/shared/uvlight_white",
                [17] = lightsPath .. "taillightlit",
            }
        }
    }

    function ENT:OnUpdateMisc()
        local eo, hl, br = self:IsEngineOn(), self:GetHeadlightState(), self:IsBraking()
        BaseClass.OnUpdateMisc(self)

        local submaterials = {}

        for bodyId, subMaterial in pairs(Lights['On']) do
            submaterials[bodyId] = subMaterial
        end

        if hl >= 1 and Lights['Beams'][hl] then
            for bodyId, subMaterial in pairs(Lights['Beams'][hl]) do
                submaterials[bodyId] = subMaterial
            end
        else
            for bodyId in pairs(Lights['Beams']['Off']) do
                submaterials[bodyId] = ""
            end
        end

        for bodyId, subMaterial in pairs(Lights['Brake']) do
            submaterials[bodyId] = ((eo and br) and subMaterial) or submaterials[bodyId]
        end

        for bodyId, subMaterial in pairs(Lights['Off']) do
            submaterials[bodyId] = ((not eo) and subMaterial) or submaterials[bodyId]
        end

        for bodyId, subMaterial in pairs(submaterials) do
            self:SetSubMaterial(bodyId, subMaterial)
        end

        local lightbarIsEmpty = self:GetBodygroup( 9 ) == 1

        if lightbarIsEmpty then
            self:SetBodygroup( 6, 2 )
            self:SetBodygroup( 7, 2 )
        end

        local visorIsEmpty = self:GetBodygroup( 12 ) == 1

        if visorIsEmpty then
            self:SetBodygroup( 10, 2 )
            self:SetBodygroup( 11, 2 )
        end
    end
end


if SERVER then

    ENT.ExplosionBodygroupGibs = {
        {
            bodygroup = 2,
            detachedAt = 3,
            model = "models/unitvehiclescars/uv_corvettec8/hood.mdl",
        },
        {
            bodygroup = 9,
            detachedAt = 1,
            model = "models/unitvehiclescars/uv_corvettec8/lightbar.mdl",
        },
        {
            bodygroup = 1,
            detachedAt = 3,
            model = "models/unitvehiclescars/uv_corvettec8/frbumper.mdl",
        },
        {
            bodygroup = 3,
            detachedAt = 3,
            model = "models/unitvehiclescars/uv_corvettec8/rebumper.mdl",
        },
        {
            bodygroup = 3,
            detachedAt = 2,
            model = "models/unitvehiclescars/uv_corvettec8/spoiler.mdl",
        },
        {
            bodygroup = 4,
            detachedAt = 4,
            model = "models/unitvehiclescars/uv_corvettec8/doorleft.mdl",
        },
        {
            bodygroup = 5,
            detachedAt = 4,
            model = "models/unitvehiclescars/uv_corvettec8/doorright.mdl",
        },
        {
            bodygroup = 4,
            detachedAt = 2,
            model = "models/unitvehiclescars/uv_corvettec8/mirrorleft.mdl",
        },
        {
            bodygroup = 5,
            detachedAt = 2,
            model = "models/unitvehiclescars/uv_corvettec8/mirrorright.mdl",
        },
    }

    ENT.ExplosionDamageBodygroups = {
        [1] = 3,
        [2] = 3,
        [3] = 3,
        [4] = 3,
        [5] = 3,
        [6] = 2,
        [7] = 2,
        [9] = 1,
    }

    ENT.ExplosionDamagedSubMaterials = {
        [7] = "models/unitvehiclescars/shared/windowdamage1",
        [8] = "models/unitvehiclescars/shared/windowdamage1",
        [21] = "models/unitvehiclescars/shared/windowdamage1",
        [22] = "models/unitvehiclescars/shared/windowdamage1",
    }

    ENT.ExplosionDamagedSkin = 1

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 4, 0, -8 ) )
    end

    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 700
    ENT.IsHeavyVehicle = false

    ENT.BurnoutForce = 40
    ENT.UnflipForce = 20

    ENT.AirControlForce = Vector( 0.8, 0.6, 0.8 )

    ENT.AirMaxAngularVelocity = Vector( 290, 280, 290 )

    function ENT:GetGears()
        return {


            [-1] = 2.63,
            [0] = 0,
            [1] = 2.91,
            [2] = 1.76,
            [3] = 1.22,
            [4] = 0.88,
            [5] = 0.65,
            [6] = 0.51,
            [7] = 0.40,
            [8] = 0.33,

        }


    end


    function ENT:CreateFeatures()

        self.WheelPos = {
            [1] = Vector(56,39.5,11),
            [2] = Vector(56,-39.5,11),
            [3] = Vector(-65.5,38.5,12),
            [4] = Vector(-65.5,-38.5,12)
        }

        local WheelToUse = string.format( "models/unitvehiclescars/%s/%s_wheel.mdl", self.VehicleName, self.EntityModelName )

        self:CreateSeat( Vector(-16,15.5,-7), Angle( 0.000000, -90.000000, 5.000000 ), Vector( 0.000000,  80.000000, 10.000000 ), true )
        self:CreateSeat( Vector(0,-15.5,-1.5), Angle( 0.000000, -90.000000, 20.000000 ), Vector( 0.000000, -80.000000, 20.000000 ), true )

        self:SetSuspensionLength( 9 )
        self:SetSpringStrength( 800 )
        self:SetSpringDamper( 2000 )

        self:SetDifferentialRatio( 1.10 )
        self:SetTransmissionEfficiency( 0.90 )
        self:SetPowerDistribution( -0.90 )
        self:SetBrakePower( 4500 )

        self:SetMinRPM( 800 )
        self:SetMaxRPM( 10300 )
        self:SetMinRPMTorque( 18300 )
        self:SetMaxRPMTorque( 18000 )

        self:SetMaxSteerAngle( 45 )
        self:SetSteerConeChangeRate( 8 )
        self:SetSteerConeMaxSpeed( 1400 )
        self:SetSteerConeMaxAngle( 0.20 )
        self:SetCounterSteer ( 0.6 )

        self:SetForwardTractionMax( 8000 )
        self:SetForwardTractionBias( 0 )
        self:SetSideTractionMultiplier( 35 )
        self:SetSideTractionMaxAng( 30 )
        self:SetSideTractionMax( 6000 )
        self:SetSideTractionMin( 2500 )

        self:SetTurboCharged( false )
        self:SetFastTransmission( true )

        self:CreateWheel( self.WheelPos[1], {
            model = WheelToUse,
            modelAngle = Angle( 0.000000, 90.000000, 0.000000 ),
            steerMultiplier = 1,
            modelScale = Vector( 0.35, 1, 1 ),
            radius = 15
        } )
        self:CreateWheel( self.WheelPos[2], {
            model = WheelToUse,
            modelAngle = Angle( 0.000000, -90.000000, 0.000000 ),
            steerMultiplier = 1,
            modelScale = Vector( 0.35, 1, 1 ),
            radius = 15
        } )
        self:CreateWheel( self.WheelPos[3], {
            model = WheelToUse,
            modelAngle = Angle( 0.000000, 90.000000, 0.000000 ),
            modelScale = Vector( 0.45, 1, 1 ),
            radius = 15.8
        } )
        self:CreateWheel( self.WheelPos[4], {
            model = WheelToUse,
            modelAngle = Angle( 0.000000, -90.000000, 0.000000 ),
            modelScale = Vector( 0.45, 1, 1 ),
            radius = 15.8
        } )

    end

    function ENT:OnPostThink( dt, selfTbl ) --Changing submaterials/bodygroups for the entire vehicle
        BaseClass.OnPostThink( self, dt, selfTbl )

        --Hood detachment when driving at high speeds
        if self:GetVelocity():LengthSqr() > 4000000 and self:GetBodygroup( 2 ) == 2 then
            local gibmodels = {
                "models/unitvehiclescars/uv_corvettec8/hood.mdl",
            }
            timer.Simple(0, function()
                self:DetachGibs(gibmodels, true)
            end)
            self:SetBodygroup( 2, 3 )
        end
    end

    function ENT:Repair()
        BaseClass.Repair(self) --Overrides the repair function

        self:SetIsEngineOnFire( false )
        self:SetChassisHealth( self.MaxChassisHealth )
        self:SetEngineHealth( 1.0 )
        self:UpdateHealthOutputs()

        --reset bodygroups/submaterials
        self:SetSubMaterial()
        self:SetBodygroup( 0, 0 )
        self:SetBodygroup( 1, 0 )
        self:SetBodygroup( 2, 0 )
        self:SetBodygroup( 3, 0 )
        self:SetBodygroup( 4, 0 )
        self:SetBodygroup( 5, 0 )
        self:SetBodygroup( 9, 0 )
        self:SetBodygroup( 10, 2 )
        self:SetBodygroup( 11, 2 )
        self:SetBodygroup( 12, 1 )
        self:SetSkin(0)

        self.frontdamaged = 0
        self.reardamaged = 0
        self.leftdamaged = 0
        self.rightdamaged = 0

    end

    function ENT:DetachGibs(gibtable, ishood)
        for i = 1, #gibtable do
            local gib = ents.Create("prop_physics")
            gib:SetModel(gibtable[i])
            gib:SetPos(self:GetPos())
            gib:SetAngles(self:GetAngles())
            gib:SetColor(self:GetColor())
            gib:SetSkin(self:GetSkin())
            gib:SetCollisionGroup(COLLISION_GROUP_WORLD)
            gib:Spawn()
            local gibPhys = gib:GetPhysicsObject()
            if IsValid(gibPhys) then
                gibPhys:SetDragCoefficient(0)
                if ishood then
                    gibPhys:SetVelocity((self:GetVelocity()*0.75) + self:GetUp() * 500)
                    gibPhys:SetAngleVelocity(VectorRand() * 500)
                else
                    gibPhys:SetVelocity(self:GetVelocity())
                    gibPhys:AddAngleVelocity(VectorRand() * 100)
                end
            end
            local giblifetime = GetConVar("glide_bodygroupdamage_giblifetime"):GetInt() or 15
            timer.Simple(giblifetime, function() --Adjust the convar "glide_bodygroupdamage_giblifetime"
                if IsValid(gib) then
                    gib:Remove()
                end
            end)
        end
    end

    function ENT:UVVehicleInitialize()
        self:SetBodygroup( 8, 1 )
    end

    function ENT:UVPhysicsCollide(data)

        local velocityChange = data.OurNewVelocity - data.OurOldVelocity
        local surfaceNormal = data.HitNormal

        local speed = velocityChange:Length()

        if speed < 500 then return end --Minimum speed to trigger, you can adjust the speed here

        local hitpos = data.HitPos
        local forward = self:GetForward()
        local dist = data.HitPos - self:WorldSpaceCenter()
        local vect = dist:GetNormalized()
        local right = (vect:Cross(forward)).z
        local forwarddot = dist:Dot(forward)

        local fronthit = forwarddot > 0 and right > -0.5 and right < 0.5
        local frontlefthit = forwarddot > 0 and right < -0.5
        local frontrighthit = forwarddot > 0 and right > 0.5

        local rearhit = forwarddot < 0 and right > -0.5 and right < 0.5
        local lefthit = right < -0.5
        local righthit = right > 0.5

        self.frontdamaged = self.frontdamaged or 0
        self.reardamaged = self.reardamaged or 0
        self.leftdamaged = self.leftdamaged or 0
        self.rightdamaged = self.rightdamaged or 0

        local enginehealth = self:GetEngineHealth()
        local function CanDamage(state)
            return enginehealth <= (1 / state)
        end

        if enginehealth < .5 then --BASE
            self:SetSkin(1)
        end

        if self:GetBodygroup( 9 ) != 1 then --LIGHT BAR
            local gibchance = math.random(1, 5)
            if gibchance == 1 and (lefthit or righthit) then
                self:SetBodygroup( 9, 1 )
                local gibmodels = {
                    "models/unitvehiclescars/uv_corvettec8/lightbar.mdl",
                }
                timer.Simple(0, function()
                    self:DetachGibs(gibmodels)
                end)
            end
        end

        if fronthit then --FRONT
            if self.frontdamaged < 1 and CanDamage(1) then
                self:SetBodygroup( 1, 1 )
                self:SetBodygroup( 2, 1 )
                self.frontdamaged = 1
            elseif self.frontdamaged < 2 and CanDamage(2) then
                self:SetBodygroup( 1, 2 )
                self:SetBodygroup( 2, 2 )
                self:SetSubMaterial(8, "models/unitvehiclescars/shared/windowdamage")
                self.frontdamaged = 2
            elseif self.frontdamaged < 3 and CanDamage(3) then
                self:SetBodygroup( 1, 3 )
                self:SetSubMaterial(8, "models/unitvehiclescars/shared/windowdamage1")
                local gibmodels = {
                    "models/unitvehiclescars/uv_corvettec8/frbumper.mdl",
                }
                timer.Simple(0, function()
                    self:DetachGibs(gibmodels)
                end)
                self.frontdamaged = 3
            end
        end

        if rearhit then --REAR
            if self.reardamaged < 1 and CanDamage(1) then
                self:SetBodygroup( 3, 1 )
                self:SetSubMaterial(7, "models/unitvehiclescars/shared/windowdamage")
                self.reardamaged = 1
            elseif self.reardamaged < 2 and CanDamage(2) then
                self:SetBodygroup( 3, 2 )
                self:SetSubMaterial(7, "models/unitvehiclescars/shared/windowdamage1")
                local gibmodels = {
                    "models/unitvehiclescars/uv_corvettec8/spoiler.mdl",
                }
                timer.Simple(0, function()
                    self:DetachGibs(gibmodels)
                end)
                self.reardamaged = 2
            elseif self.reardamaged < 3 and CanDamage(3) then
                self:SetBodygroup( 3, 3 )
                self:SetSubMaterial(7, "models/unitvehiclescars/shared/windowdamage1")
                local gibmodels = {
                    "models/unitvehiclescars/uv_corvettec8/rebumper.mdl",
                }
                timer.Simple(0, function()
                    self:DetachGibs(gibmodels)
                end)
                self.reardamaged = 3
            end
        end

        if lefthit then --LEFT
            if self.leftdamaged < 1 and CanDamage(1) then
                self:SetBodygroup( 4, 1 )
                self:SetSubMaterial(21, "models/unitvehiclescars/shared/windowdamage")
                self.leftdamaged = 1
            elseif self.leftdamaged < 2 and CanDamage(2) then
                self:SetBodygroup( 4, 2 )
                self:SetSubMaterial(21, "models/unitvehiclescars/shared/windowdamage1")
                local gibmodels = {
                    "models/unitvehiclescars/uv_corvettec8/mirrorleft.mdl",
                }
                timer.Simple(0, function()
                    self:DetachGibs(gibmodels)
                end)
                self.leftdamaged = 2
            elseif self.leftdamaged < 3 and CanDamage(3) then
                self:SetBodygroup( 4, 3 )
                self:SetSubMaterial(21, "models/unitvehiclescars/shared/windowdamage1")
                local gibmodels = {
                    "models/unitvehiclescars/uv_corvettec8/doorleft.mdl",
                }
                timer.Simple(0, function()
                    self:DetachGibs(gibmodels)
                end)
                self.leftdamaged = 3
            end
        end

        if righthit then --RIGHT
            if self.rightdamaged < 1 and CanDamage(1) then
                self:SetBodygroup( 5, 1 )
                self:SetSubMaterial(22, "models/unitvehiclescars/shared/windowdamage")
                self.rightdamaged = 1
            elseif self.rightdamaged < 2 and CanDamage(2) then
                self:SetBodygroup( 5, 2 )
                self:SetSubMaterial(22, "models/unitvehiclescars/shared/windowdamage1")
                local gibmodels = {
                    "models/unitvehiclescars/uv_corvettec8/mirrorright.mdl",
                }
                timer.Simple(0, function()
                    self:DetachGibs(gibmodels)
                end)
                self.rightdamaged = 2
            elseif self.rightdamaged < 3 and CanDamage(3) then
                self:SetBodygroup( 5, 3 )
                self:SetSubMaterial(22, "models/unitvehiclescars/shared/windowdamage1")
                local gibmodels = {
                    "models/unitvehiclescars/uv_corvettec8/doorright.mdl",
                }
                timer.Simple(0, function()
                    self:DetachGibs(gibmodels)
                end)
                self.rightdamaged = 3
            end
        end


    end
end

function ENT:GetSpawnColor()
    return color_white
end

function ENT:GetFirstPersonOffset( _, localEyePos )
    if self:GetDriver() == LocalPlayer() then
        return Vector(-5,15.5,35)
    else return localEyePos
    end
end