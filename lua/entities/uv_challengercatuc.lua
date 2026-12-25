AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car"
ENT.Author = "Unit Vehicles Police Department"

ENT.PrintName = "#uv.veh.chlcat.uc"

ENT.VehicleName = "uv_challengercat" -- Change this to the class name of your vehicle
ENT.EntityModelName = "uv_challengercat" -- Change this to the model name of your vehicle
ENT.GlideCategory = "unitvehiclesglide"
ENT.ChassisModel = string.format( "models/unitvehiclescars/%s/%s.mdl", ENT.VehicleName, ENT.EntityModelName )
ENT.CanSwitchSiren = true
ENT.UVVehicleModel = "policecar"
ENT.GlideManufacturer = "uv.unit.pursuit"

ENT.StartSound = "uvcars/shared/startup_muscle.mp3"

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
        {
            pos = Vector(-103.95,23.67,4.09),
	    	ang = Angle(180,-180,0),
	    },
        {
            pos = Vector(-103.95,-23.67,4.09),
	    	ang = Angle(180,-180,0),
        },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector(101.7,0,22.14), angle = Angle(), width = 28 }
    }

    ENT.EngineFireOffsets = {
        { offset = Vector(77.7,0,26.85), angle = Angle() }
    }

    ENT.Headlights = {
        {
            offset = Vector(103.41,33.88,23.75),
            color = Color(255,255,255)
        },
        {
            offset = Vector(103.41,-33.88,23.75),
            color = Color(255,255,255)
        },
    }

    ENT.LightSprites = {
        { type = "headlight", ifBodygroupId = 1, ifSubModelId = 0, offset = Vector(102.57,33.88,23.75),color = Color(255,255,255), dir = Vector( 1, 0, 0 ),size = 40 },
        { type = "headlight", ifBodygroupId = 1, ifSubModelId = 0, offset = Vector(102.57,-33.88,23.75),color = Color(255,255,255), dir = Vector( 1, 0, 0 ),size = 40 },
        { type = "headlight", ifBodygroupId = 1, ifSubModelId = 1, offset = Vector(105.57,35.04,23.75),color = Color(255,255,255), dir = Vector( 1, 0, 0 ),size = 40 },
        { type = "headlight", ifBodygroupId = 1, ifSubModelId = 1, offset = Vector(102.57,-33.88,23.75),color = Color(255,255,255), dir = Vector( 1, 0, 0 ),size = 40 },
        { type = "headlight", ifBodygroupId = 1, ifSubModelId = 2, offset = Vector(105.73,35.22,22.31),color = Color(255,255,255), dir = Vector( 1, 0, 0 ),size = 40 },
        { type = "headlight", ifBodygroupId = 1, ifSubModelId = 2, offset = Vector(104.75,-34.97,23.75),color = Color(255,255,255), dir = Vector( 1, 0, 0 ),size = 40 },

        { type = "headlight", ifBodygroupId = 1, ifSubModelId = 0, offset = Vector(102.85,26.12,23.75),color = Color(255,255,255), dir = Vector( 1, 0, 0 ),beamType = "high",size = 40 },
        { type = "headlight", ifBodygroupId = 1, ifSubModelId = 0, offset = Vector(102.85,-26.12,23.75),color = Color(255,255,255), dir = Vector( 1, 0, 0 ),beamType = "high",size = 40 },
        { type = "headlight", ifBodygroupId = 1, ifSubModelId = 1, offset = Vector(105.08,27.23,23.75),color = Color(255,255,255), dir = Vector( 1, 0, 0 ),beamType = "high",size = 40 },
        { type = "headlight", ifBodygroupId = 1, ifSubModelId = 1, offset = Vector(102.85,-26.12,23.75),color = Color(255,255,255), dir = Vector( 1, 0, 0 ),beamType = "high",size = 40 },
        { type = "headlight", ifBodygroupId = 1, ifSubModelId = 2, offset = Vector(105.15,27.41,22.53),color = Color(255,255,255), dir = Vector( 1, 0, 0 ),beamType = "high",size = 40 },
        { type = "headlight", ifBodygroupId = 1, ifSubModelId = 2, offset = Vector(104.11,-27.16,23.75),color = Color(255,255,255), dir = Vector( 1, 0, 0 ),beamType = "high",size = 40 },

        { type = "headlight", ifBodygroupId = 0, ifSubModelId = 0, offset = Vector(36.61,37.5,46.23),color = Color(255,255,255), dir = Vector( 1, 0, 0 ),beamType = "high",size = 50 },
        { type = "headlight", ifBodygroupId = 0, ifSubModelId = 0, offset = Vector(36.61,-37.5,46.23),color = Color(255,255,255), dir = Vector( 1, 0, 0 ),beamType = "high",size = 50 },

        { type = "taillight", ifBodygroupId = 3, ifSubModelId = 0, offset = Vector(-105.96,27.54,29.84),color = Color(255,0,0,50), dir = Vector( -1, 0, 0 ),size = 40 },
        { type = "taillight", ifBodygroupId = 3, ifSubModelId = 0, offset = Vector(-105.96,-27.54,29.84),color = Color(255,0,0,50), dir = Vector( -1, 0, 0 ),size = 40 },
        { type = "taillight", ifBodygroupId = 3, ifSubModelId = 1, offset = Vector(-105.96,27.54,29.84),color = Color(255,0,0,50), dir = Vector( -1, 0, 0 ),size = 40 },
        { type = "taillight", ifBodygroupId = 3, ifSubModelId = 1, offset = Vector(-107.77,-28.32,29.84),color = Color(255,0,0,50), dir = Vector( -1, 0, 0 ),size = 40 },
        { type = "taillight", ifBodygroupId = 3, ifSubModelId = 2, offset = Vector(-107.88,28.5,29.79),color = Color(255,0,0,50), dir = Vector( -1, 0, 0 ),size = 40 },
        { type = "taillight", ifBodygroupId = 3, ifSubModelId = 2, offset = Vector(-111.4,-29.27,28.35),color = Color(255,0,0,50), dir = Vector( -1, 0, 0 ),size = 40 },

        { type = "taillight", ifBodygroupId = 3, ifSubModelId = 0, offset = Vector(-107.12,15.98,29.8), color = Color(255,0,0,50), dir = Vector( -1, 0, 0 ),size = 40 },
        { type = "taillight", ifBodygroupId = 3, ifSubModelId = 0, offset = Vector(-107.12,-15.98,29.8), color = Color(255,0,0,50), dir = Vector( -1, 0, 0 ),size = 40 },
        { type = "taillight", ifBodygroupId = 3, ifSubModelId = 1, offset = Vector(-107.67,15.98,32.9), color = Color(255,0,0,50), dir = Vector( -1, 0, 0 ),size = 40 },
        { type = "taillight", ifBodygroupId = 3, ifSubModelId = 1, offset = Vector(-107.67,-15.98,32.9), color = Color(255,0,0,50), dir = Vector( -1, 0, 0 ),size = 40 },
        { type = "taillight", ifBodygroupId = 3, ifSubModelId = 2, offset = Vector(-108.66,15.98,42.5), color = Color(255,0,0,50), dir = Vector( -1, 0, 0 ),size = 40 },
        { type = "taillight", ifBodygroupId = 3, ifSubModelId = 2, offset = Vector(-108.66,-15.98,42.5), color = Color(255,0,0,50), dir = Vector( -1, 0, 0 ),size = 40 },

        { type = "brake", offset = Vector(-55.57,0,51.64),color = Color(255,0,0), dir = Vector( -1, 0, 0 ),size = 25 },

        { type = "brake", ifBodygroupId = 3, ifSubModelId = 0, offset = Vector(-105.96,27.54,29.84),color = Color(255,0,0), dir = Vector( -1, 0, 0 ),size = 40 },
        { type = "brake", ifBodygroupId = 3, ifSubModelId = 0, offset = Vector(-105.96,-27.54,29.84),color = Color(255,0,0), dir = Vector( -1, 0, 0 ),size = 40 },
        { type = "brake", ifBodygroupId = 3, ifSubModelId = 1, offset = Vector(-105.96,27.54,29.84),color = Color(255,0,0), dir = Vector( -1, 0, 0 ),size = 40 },
        { type = "brake", ifBodygroupId = 3, ifSubModelId = 1, offset = Vector(-107.77,-28.32,29.84),color = Color(255,0,0), dir = Vector( -1, 0, 0 ),size = 40 },
        { type = "brake", ifBodygroupId = 3, ifSubModelId = 2, offset = Vector(-107.88,28.5,29.79),color = Color(255,0,0), dir = Vector( -1, 0, 0 ),size = 40 },
        { type = "brake", ifBodygroupId = 3, ifSubModelId = 2, offset = Vector(-111.4,-29.27,28.35),color = Color(255,0,0), dir = Vector( -1, 0, 0 ),size = 40 },

        { type = "reverse", ifBodygroupId = 3, ifSubModelId = 0, offset = Vector(-107.12,15.98,29.8), dir = Vector( -1, 0, 0 ),size = 30 },
        { type = "reverse", ifBodygroupId = 3, ifSubModelId = 0, offset = Vector(-107.12,-15.98,29.8), dir = Vector( -1, 0, 0 ),size = 30 },
        { type = "reverse", ifBodygroupId = 3, ifSubModelId = 1, offset = Vector(-107.67,15.98,32.9), dir = Vector( -1, 0, 0 ),size = 30 },
        { type = "reverse", ifBodygroupId = 3, ifSubModelId = 1, offset = Vector(-107.67,-15.98,32.9), dir = Vector( -1, 0, 0 ),size = 30 },
        { type = "reverse", ifBodygroupId = 3, ifSubModelId = 2, offset = Vector(-108.66,15.98,42.5), dir = Vector( -1, 0, 0 ),size = 30 },
        { type = "reverse", ifBodygroupId = 3, ifSubModelId = 2, offset = Vector(-108.66,-15.98,42.5), dir = Vector( -1, 0, 0 ),size = 30 },

        { type = "signal_left", ifBodygroupId = 1, ifSubModelId = 0, offset = Vector(102.85,26.12,23.75), color = Color(255, 192, 0), dir = Vector( 1, 0, 0 ),size = 30 },
        { type = "signal_right", ifBodygroupId = 1, ifSubModelId = 0, offset = Vector(102.85,-26.12,23.75), color = Color(255, 192, 0), dir = Vector( 1, 0, 0 ),size = 30 },
        { type = "signal_left", ifBodygroupId = 1, ifSubModelId = 1, offset = Vector(105.08,27.23,23.75), color = Color(255, 192, 0), dir = Vector( 1, 0, 0 ),size = 30 },
        { type = "signal_right", ifBodygroupId = 1, ifSubModelId = 1, offset = Vector(102.85,-26.12,23.75), color = Color(255, 192, 0), dir = Vector( 1, 0, 0 ),size = 30 },
        { type = "signal_left", ifBodygroupId = 1, ifSubModelId = 2, offset = Vector(105.15,27.41,22.53), color = Color(255, 192, 0), dir = Vector( 1, 0, 0 ),size = 30 },
        { type = "signal_right", ifBodygroupId = 1, ifSubModelId = 2, offset = Vector(104.11,-27.16,23.75), color = Color(255, 192, 0), dir = Vector( 1, 0, 0 ),size = 30 },

        { type = "signal_left", ifBodygroupId = 3, ifSubModelId = 0, offset = Vector(-105.96,27.54,29.84),color = Color(255,0,0), dir = Vector( -1, 0, 0 ),size = 30 },
        { type = "signal_right", ifBodygroupId = 3, ifSubModelId = 0, offset = Vector(-105.96,-27.54,29.84),color = Color(255,0,0), dir = Vector( -1, 0, 0 ),size = 30 },
        { type = "signal_left", ifBodygroupId = 3, ifSubModelId = 1, offset = Vector(-105.96,27.54,29.84),color = Color(255,0,0), dir = Vector( -1, 0, 0 ),size = 30 },
        { type = "signal_right", ifBodygroupId = 3, ifSubModelId = 1, offset = Vector(-107.77,-28.32,29.84),color = Color(255,0,0), dir = Vector( -1, 0, 0 ),size = 30 },
        { type = "signal_left", ifBodygroupId = 3, ifSubModelId = 2, offset = Vector(-107.88,28.5,29.79),color = Color(255,0,0), dir = Vector( -1, 0, 0 ),size = 30 },
        { type = "signal_right", ifBodygroupId = 3, ifSubModelId = 2, offset = Vector(-111.4,-29.27,28.35),color = Color(255,0,0), dir = Vector( -1, 0, 0 ),size = 30 },

    }

    ENT.SirenCycle = 0.3

    ENT.SirenLights = {

        { ifBodygroupId = 12, ifSubModelId = 0, bodygroup = 11, time = 0, duration = 0.5 },
        { ifBodygroupId = 12, ifSubModelId = 0, bodygroup = 10, time = 0.5, duration = 0.5 },

    -- WIG-WAG

        { ifBodygroupId = 1, ifSubModelId = 0, offset = Vector(102.57,33.88,23.75), time = 0, duration = 0.5,size = 50 },
        { ifBodygroupId = 1, ifSubModelId = 0, offset = Vector(102.57,-33.88,23.75),time = 0.5, duration = 0.5,size = 50 },
        { ifBodygroupId = 1, ifSubModelId = 1, offset = Vector(105.57,35.04,23.75), time = 0, duration = 0.5,size = 50 },
        { ifBodygroupId = 1, ifSubModelId = 1, offset = Vector(102.57,-33.88,23.75),time = 0.5, duration = 0.5,size = 50 },
        { ifBodygroupId = 1, ifSubModelId = 2, offset = Vector(105.73,35.22,22.31), time = 0, duration = 0.5,size = 50 },
        { ifBodygroupId = 1, ifSubModelId = 2, offset = Vector(104.75,-34.97,23.75),time = 0.5, duration = 0.5,size = 50 },

        { ifBodygroupId = 3, ifSubModelId = 0, offset = Vector(-107.12,15.98,29.8), time = 0.5, duration = 0.5, size = 50 },
        { ifBodygroupId = 3, ifSubModelId = 0, offset = Vector(-107.12,-15.98,29.8), time = 0, duration = 0.5, size = 50 },
        { ifBodygroupId = 3, ifSubModelId = 1, offset = Vector(-107.67,15.98,32.9), time = 0.5, duration = 0.5, size = 50 },
        { ifBodygroupId = 3, ifSubModelId = 1, offset = Vector(-107.67,-15.98,32.9), time = 0, duration = 0.5, size = 50 },
        { ifBodygroupId = 3, ifSubModelId = 2, offset = Vector(-108.66,15.98,42.5), time = 0.5, duration = 0.5, size = 50 },
        { ifBodygroupId = 3, ifSubModelId = 2, offset = Vector(-108.66,-15.98,42.5), time = 0, duration = 0.5, size = 50 },

	-- RED

        { ifBodygroupId = 1, ifSubModelId = 0, offset = Vector(105.31,-9.61,22.84), time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },
        { ifBodygroupId = 1, ifSubModelId = 1, offset = Vector(105.31,-9.61,22.84), time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },
        { ifBodygroupId = 1, ifSubModelId = 2, offset = Vector(105.31,-9.61,22.84), time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },

        { ifBodygroupId = 3, ifSubModelId = 0, offset = Vector(-111.79,8.06,15.09), time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },
        { ifBodygroupId = 3, ifSubModelId = 1, offset = Vector(-111.79,8.06,15.09), time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },
        { ifBodygroupId = 3, ifSubModelId = 2, offset = Vector(-111.99,8.05,14.93), time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },

        { ifBodygroupId = 12, ifSubModelId = 0, offset = Vector(19.64,23.59,48.01), time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },
        { ifBodygroupId = 12, ifSubModelId = 0, offset = Vector(20.66,18.84,48.01), time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },
        { ifBodygroupId = 12, ifSubModelId = 0, offset = Vector(19.64,-23.59,48.01), time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },
        { ifBodygroupId = 12, ifSubModelId = 0, offset = Vector(20.66,-18.84,48.01), time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },
        { ifBodygroupId = 12, ifSubModelId = 0, offset = Vector(-54.59,21.64,49.15), time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },
        { ifBodygroupId = 12, ifSubModelId = 0, offset = Vector(-55.47,16.87,49.15), time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },
        { ifBodygroupId = 12, ifSubModelId = 0, offset = Vector(-54.59,-21.64,49.15), time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },
        { ifBodygroupId = 12, ifSubModelId = 0, offset = Vector(-55.47,-16.87,49.15), time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },
        { ifBodygroupId = 12, ifSubModelId = 0, offset = Vector(19.64,23.59,48.01), dir = Vector( 1, 0, 0 ), spriteMaterial = Material( "models/unitvehiclescars/shared/policesprite" ), time = 0, duration = 0.5, size = 180, color = Color(255,30,0) },
        { ifBodygroupId = 12, ifSubModelId = 0, offset = Vector(19.64,-23.59,48.01), dir = Vector( 1, 0, 0 ), spriteMaterial = Material( "models/unitvehiclescars/shared/policesprite" ), time = 0, duration = 0.5, size = 180, color = Color(255,30,0) },
        { ifBodygroupId = 12, ifSubModelId = 0, offset = Vector(-54.59,21.64,49.15), dir = Vector( -1, 0, 0 ), spriteMaterial = Material( "models/unitvehiclescars/shared/policesprite" ), time = 0, duration = 0.5, size = 180, color = Color(255,30,0) },
        { ifBodygroupId = 12, ifSubModelId = 0, offset = Vector(-54.59,-21.64,49.15), dir = Vector( -1, 0, 0 ), spriteMaterial = Material( "models/unitvehiclescars/shared/policesprite" ), time = 0, duration = 0.5, size = 180, color = Color(255,30,0) },

	-- BLUE

        { ifBodygroupId = 1, ifSubModelId = 0, offset = Vector(105.31,9.61,22.84), time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },
        { ifBodygroupId = 1, ifSubModelId = 1, offset = Vector(106.28,10.33,22.84), time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },
        { ifBodygroupId = 1, ifSubModelId = 2, offset = Vector(106.22,10.5,22.45), time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },

        { ifBodygroupId = 3, ifSubModelId = 0, offset = Vector(-111.79,-8.06,15.09), time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },
        { ifBodygroupId = 3, ifSubModelId = 1, offset = Vector(-111.79,-8.06,15.09), time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },
        { ifBodygroupId = 3, ifSubModelId = 2, offset = Vector(-113.38,-8.07,14.4), time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },

        { ifBodygroupId = 12, ifSubModelId = 0, offset = Vector(21.48,14.06,48.01), time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },
        { ifBodygroupId = 12, ifSubModelId = 0, offset = Vector(22.15,9.25,48.01), time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },
        { ifBodygroupId = 12, ifSubModelId = 0, offset = Vector(21.48,-14.06,48.01), time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },
        { ifBodygroupId = 12, ifSubModelId = 0, offset = Vector(22.15,-9.25,48.01), time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },
        { ifBodygroupId = 12, ifSubModelId = 0, offset = Vector(-56.4,12.1,49.15), time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },
        { ifBodygroupId = 12, ifSubModelId = 0, offset = Vector(-57.03,7.31,49.15), time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },
        { ifBodygroupId = 12, ifSubModelId = 0, offset = Vector(-56.4,-12.1,49.15), time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },
        { ifBodygroupId = 12, ifSubModelId = 0, offset = Vector(-57.03,-7.31,49.15), time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },
        { ifBodygroupId = 12, ifSubModelId = 0, offset = Vector(22.15,9.25,48.01), dir = Vector( 1, 0, 0 ), spriteMaterial = Material( "models/unitvehiclescars/shared/policesprite" ), time = 0.5, duration = 0.5, size = 180, color = Color(0,115,255) },
        { ifBodygroupId = 12, ifSubModelId = 0, offset = Vector(22.15,-9.25,48.01), dir = Vector( 1, 0, 0 ), spriteMaterial = Material( "models/unitvehiclescars/shared/policesprite" ), time = 0.5, duration = 0.5, size = 180, color = Color(0,115,255) },
        { ifBodygroupId = 12, ifSubModelId = 0, offset = Vector(-57.03,7.31,49.15), dir = Vector( -1, 0, 0 ), spriteMaterial = Material( "models/unitvehiclescars/shared/policesprite" ), time = 0.5, duration = 0.5, size = 180, color = Color(0,115,255) },
        { ifBodygroupId = 12, ifSubModelId = 0, offset = Vector(-57.03,-7.31,49.15), dir = Vector( -1, 0, 0 ), spriteMaterial = Material( "models/unitvehiclescars/shared/policesprite" ), time = 0.5, duration = 0.5, size = 180, color = Color(0,115,255) },

    }

    function ENT:OnCreateEngineStream( stream )
        stream:LoadPreset( "6.1lv8" )
    end

    local path = string.format("models/unitvehiclescars/uv_challengercat/", ENT.VehicleName)

    local Lights = {
        ['Off'] = {
            [18] = "",
        },
        ['On'] = {
            [3] = "",
            [22] = "",
            [18] = "models/unitvehiclescars/shared/uvlight_white",
        },
        ['Brake'] = {
            [3] = path .. "brakelightlit",
            [22] = path .. "brakelightlit",
        },
        ['Beams'] = {
            ['Off'] = {
                [15] = "",
                [16] = "",
                [17] = "",
                [21] = "",
            },
            [1] = {
                [15] = "",
                [16] = path .. "brakelightlit",
                [17] = "models/unitvehiclescars/shared/uvlight_white",
                [21] = "models/unitvehiclescars/shared/uvlight_red",
            },
            [2] = {
                [15] = "models/unitvehiclescars/shared/uvlight_white",
                [16] = path .. "brakelightlit",
                [17] = "models/unitvehiclescars/shared/uvlight_white",
                [21] = "models/unitvehiclescars/shared/uvlight_red",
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
            model = "models/unitvehiclescars/uv_challengercat/hood.mdl",
        },
        {
            bodygroup = 9,
            detachedAt = 1,
            model = "models/unitvehiclescars/uv_challengercat/lightbar.mdl",
        },
        {
            bodygroup = 1,
            detachedAt = 3,
            model = "models/unitvehiclescars/uv_challengercat/frbumper.mdl",
        },
        {
            bodygroup = 3,
            detachedAt = 3,
            model = "models/unitvehiclescars/uv_challengercat/rebumper.mdl",
        },
        {
            bodygroup = 3,
            detachedAt = 4,
            model = "models/unitvehiclescars/uv_challengercat/trunk.mdl",
        },
        {
            bodygroup = 4,
            detachedAt = 4,
            model = "models/unitvehiclescars/uv_challengercat/doorleft.mdl",
        },
        {
            bodygroup = 5,
            detachedAt = 4,
            model = "models/unitvehiclescars/uv_challengercat/doorright.mdl",
        },
    {
            bodygroup = 4,
            detachedAt = 2,
            model = "models/unitvehiclescars/uv_challengercat/mirrorleft.mdl",
        },
        {
            bodygroup = 5,
            detachedAt = 2,
            model = "models/unitvehiclescars/uv_challengercat/mirrorright.mdl",
        },
    }

    ENT.ExplosionDamageBodygroups = {
        [1] = 3,
        [2] = 3,
        [3] = 4,
        [4] = 3,
        [5] = 3,
        [6] = 2,
        [7] = 2,
        [9] = 1,
    }

    ENT.ExplosionDamagedSubMaterials = {
        [10] = "models/unitvehiclescars/shared/windowdamage1",
        [11] = "models/unitvehiclescars/shared/windowdamage1",
        [12] = "models/unitvehiclescars/shared/windowdamage1",
        [13] = "models/unitvehiclescars/shared/windowdamage1",
    }

    ENT.ExplosionDamagedSkin = 3

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 7, 0, -5 ) )
    end

    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 800
    ENT.IsHeavyVehicle = false

    ENT.BurnoutForce = 40
    ENT.UnflipForce = 20

    ENT.AirControlForce = Vector( 0.8, 0.6, 0.8 )

    ENT.AirMaxAngularVelocity = Vector( 290, 280, 290 )

    function ENT:GetGears()
        return {


            [1] = 4.71,
            [2] = 3.14,
            [3] = 2.10,
            [4] = 1.67,
            [5] = 1.29,
            [6] = 1.00,
            [7] = 0.84,
            [8] = 0.67,
            [-1] = 3.30,
            [0] = 0,

        }


    end

    function ENT:CreateFeatures()
        self:CreateSeat( Vector(-14.5,17,4), Angle( 0.000000, -90.000000, 5.000000 ), Vector( 0.000000,  80.000000, 10.000000 ), true )
        self:CreateSeat( Vector(0.5,-17.5,10), Angle( 0.000000, -90.000000, 18.000000 ), Vector( 0.000000, -80.000000, 15.000000 ), true )
        self:CreateSeat( Vector(-40,-16,10), Angle( 0.000000, -90.000000, 18.000000 ), Vector( 0.000000, -80.000000, 15.000000 ), true )
        self:CreateSeat( Vector(-40,16,10), Angle( 0.000000, -90.000000, 18.000000 ), Vector( 0.000000, -80.000000, 15.000000 ), true )

        self:SetSuspensionLength( 7 )
        self:SetSpringStrength( 1000 )
        self:SetSpringDamper( 3000 )

        self:SetDifferentialRatio( 1.00 )
        self:SetTransmissionEfficiency( 0.80 )
        self:SetPowerDistribution( -0.90 )
        self:SetBrakePower( 4000 )

        self:SetMinRPM( 800 )
        self:SetMaxRPM( 13850 )
        self:SetMinRPMTorque( 8200 )
        self:SetMaxRPMTorque( 8000 )

        self:SetMaxSteerAngle( 45 )
        self:SetSteerConeChangeRate( 8 )
        self:SetSteerConeMaxSpeed( 1800 )
        self:SetSteerConeMaxAngle( 0.25 )
		self:SetCounterSteer ( 0.8 )

        self:SetForwardTractionMax( 7000 )
        self:SetForwardTractionBias( 0 )
        self:SetSideTractionMultiplier( 30 )
        self:SetSideTractionMaxAng( 30 )
        self:SetSideTractionMax( 5000 )
        self:SetSideTractionMin( 2250 )

		self:SetTurboCharged( false )
		self:SetFastTransmission( true )

        self:CreateWheel( Vector(70,36.5,13), {
            model = "models/unitvehiclescars/uv_challengercat/uv_challengercat_wheel.mdl",
            modelAngle = Angle( 0.000000, 90.000000, 0.000000 ),
            steerMultiplier = 1,
            modelScale = Vector( 0.35, 1, 1 ),
			radius = 17.2
        } )
        self:CreateWheel( Vector(70,-36.5,13), {
            model = "models/unitvehiclescars/uv_challengercat/uv_challengercat_wheel.mdl",
            modelAngle = Angle( 0.000000, -90.000000, 0.000000 ),
            steerMultiplier = 1,
            modelScale = Vector( 0.35, 1, 1 ),
			radius = 17.2
        } )
        self:CreateWheel( Vector(-63,36.6,13), {
            model = "models/unitvehiclescars/uv_challengercat/uv_challengercat_wheel.mdl",
            modelAngle = Angle( 0.000000, 90.000000, 0.000000 ),
            modelScale = Vector( 0.35, 1, 1 ),
			radius = 17.2
        } )
        self:CreateWheel( Vector(-63,-36.6,13), {
            model = "models/unitvehiclescars/uv_challengercat/uv_challengercat_wheel.mdl",
            modelAngle = Angle( 0.000000, -90.000000, 0.000000 ),
            modelScale = Vector( 0.35, 1, 1 ),
			radius = 17.2
        } )

    end

    function ENT:OnPostThink( dt, selfTbl ) --Changing submaterials/bodygroups for the entire vehicle
        BaseClass.OnPostThink( self, dt, selfTbl )

        --Hood detachment when driving at high speeds
        if self:GetVelocity():LengthSqr() > 4000000 and self:GetBodygroup( 2 ) == 2 then
            local gibmodels = {
                "models/unitvehiclescars/uv_challengercat/hood.mdl",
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
        self:SetBodygroup( 0, 1 )
        self:SetBodygroup( 1, 0 )
        self:SetBodygroup( 2, 0 )
        self:SetBodygroup( 3, 0 )
        self:SetBodygroup( 4, 0 )
        self:SetBodygroup( 5, 0 )
        self:SetBodygroup( 6, 2 )
        self:SetBodygroup( 7, 2 )
        self:SetBodygroup( 9, 1 )
        self:SetBodygroup( 10, 0 )
        self:SetBodygroup( 11, 0 )
        self:SetBodygroup( 12, 0 )
        self:SetSkin(2)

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
            self:SetSkin(3)
        end

        if self:GetBodygroup( 9 ) != 1 then --LIGHT BAR
            local gibchance = math.random(1, 5)
            if gibchance == 1 and (lefthit or righthit) then
                self:SetBodygroup( 9, 1 )
                local gibmodels = {
                    "models/unitvehiclescars/uv_challengercat/lightbar.mdl",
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
                self:SetSubMaterial(12, "models/unitvehiclescars/shared/windowdamage")
                self.frontdamaged = 2
            elseif self.frontdamaged < 3 and CanDamage(3) then
                self:SetBodygroup( 1, 3 )
                self:SetSubMaterial(12, "models/unitvehiclescars/shared/windowdamage1")
                local gibmodels = {
                    "models/unitvehiclescars/uv_challengercat/frbumper.mdl",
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
                self:SetSubMaterial(11, "models/unitvehiclescars/shared/windowdamage")
                self.reardamaged = 1
            elseif self.reardamaged < 2 and CanDamage(2) then
                self:SetBodygroup( 3, 2 )
                self:SetSubMaterial(11, "models/unitvehiclescars/shared/windowdamage1")
                self.reardamaged = 2
            elseif self.reardamaged < 3 and CanDamage(3) then
                self:SetBodygroup( 3, 3 )
                self:SetSubMaterial(11, "models/unitvehiclescars/shared/windowdamage1")
                local gibmodels = {
                    "models/unitvehiclescars/uv_challengercat/rebumper.mdl",
                }
                timer.Simple(0, function()
                    self:DetachGibs(gibmodels)
                end)
                self.reardamaged = 3
            elseif self.reardamaged < 4 and CanDamage(4) then
                self:SetBodygroup( 3, 4 )
                self:SetSubMaterial(11, "models/unitvehiclescars/shared/windowdamage1")
                local gibmodels = {
                    "models/unitvehiclescars/uv_challengercat/trunk.mdl",
                }
                timer.Simple(0, function()
                    self:DetachGibs(gibmodels)
                end)
                self.reardamaged = 4
            end
        end

        if lefthit then --LEFT
            if self.leftdamaged < 1 and CanDamage(1) then
                self:SetBodygroup( 4, 1 )
                self:SetSubMaterial(12, "models/unitvehiclescars/shared/windowdamage")
                self.leftdamaged = 1
            elseif self.leftdamaged < 2 and CanDamage(2) then
                self:SetBodygroup( 4, 2 )
                self:SetSubMaterial(12, "models/unitvehiclescars/shared/windowdamage1")
                local gibmodels = {
                    "models/unitvehiclescars/uv_challengercat/mirrorleft.mdl",
                }
                timer.Simple(0, function()
                    self:DetachGibs(gibmodels)
                end)
                self.leftdamaged = 2
            elseif self.leftdamaged < 3 and CanDamage(3) then
                self:SetBodygroup( 4, 3 )
                self:SetSubMaterial(12, "models/unitvehiclescars/shared/windowdamage1")
                local gibmodels = {
                    "models/unitvehiclescars/uv_challengercat/doorleft.mdl",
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
                self:SetSubMaterial(13, "models/unitvehiclescars/shared/windowdamage")
                self.rightdamaged = 1
            elseif self.rightdamaged < 2 and CanDamage(2) then
                self:SetBodygroup( 5, 2 )
                self:SetSubMaterial(13, "models/unitvehiclescars/shared/windowdamage1")
                local gibmodels = {
                    "models/unitvehiclescars/uv_challengercat/mirrorright.mdl",
                }
                timer.Simple(0, function()
                    self:DetachGibs(gibmodels)
                end)
                self.rightdamaged = 2
            elseif self.rightdamaged < 3 and CanDamage(3) then
                self:SetBodygroup( 5, 3 )
                self:SetSubMaterial(13, "models/unitvehiclescars/shared/windowdamage1")
                local gibmodels = {
                    "models/unitvehiclescars/uv_challengercat/doorright.mdl",
                }
                timer.Simple(0, function()
                    self:DetachGibs(gibmodels)
                end)
                self.rightdamaged = 3
            end
        end

    end
end

local spawnColors = {
    Color(30, 107, 184),
    Color(184, 189, 194),
    Color(244, 246, 248),
    Color(90, 94, 99),
    Color(239, 236, 228),
    Color(37, 78, 122),
    Color(20, 22, 26),
    Color(13, 14, 16),
    Color(142, 22, 30),
    Color(122, 201, 28),
    Color(200, 29, 17),
}

function ENT:GetSpawnColor()
    return spawnColors[math.random(#spawnColors)]
end

function ENT:GetFirstPersonOffset( _, localEyePos )
    if self:GetDriver() == LocalPlayer() then
        return Vector(-4.5,17,45)
    else return localEyePos
    end
end