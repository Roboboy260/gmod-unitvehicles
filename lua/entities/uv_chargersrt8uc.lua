AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car"
ENT.Author = "Unit Vehicles Police Department"

ENT.PrintName = "#uv.veh.chrsrt8.uc"

ENT.VehicleName = "uv_chargersrt8" -- Change this to the class name of your vehicle
ENT.EntityModelName = "uv_chargersrt8" -- Change this to the model name of your vehicle
ENT.GlideCategory = "unitvehiclesglide"
ENT.ChassisModel = string.format( "models/unitvehiclescars/%s/%s.mdl", ENT.VehicleName, ENT.EntityModelName )
ENT.CanSwitchSiren = true
ENT.UVVehicleModel = "policecar"
ENT.GlideManufacturer = "uv.unit.patrol"

ENT.StartSound = "uvcars/shared/startup_muscle.mp3"

ENT.NitrousPower = 2.5
ENT.NitrousDepletionRate = 0.55
ENT.NitrousRegenRate = 0.2
ENT.NitrousRegenDelay = 0.6

DEFINE_BASECLASS( "base_glide_car" )

ENT.SirenTable = {
    ")uvcars/federal sig ss/emv_wail.wav",
    ")uvcars/federal sig ss/emv_yelp.wav",
    ")uvcars/federal sig ss/emv_priority.wav",
    ")uvcars/federal sig ss/emv_hilo.wav"
}

if CLIENT then

    ENT.SirenVolume = 1

    ENT.SirenLoopSound = ")uvcars/federal sig ss/emv_wail.wav"
    ENT.SirenLoopAltSound = ")uvcars/federal sig ss/emv_horn.wav"
    ENT.HornSound = ")uvcars/federal sig ss/emv_horn.wav"

    ENT.CameraOffset = Vector( -230, 0, 65 )

    ENT.ExhaustOffsets = {
        {
            pos = Vector(-108.95,23.38,6.39),
	    	ang = Angle(180,-180,0),
	    },
        {
            pos = Vector(-108.95,-23.38,6.39),
	    	ang = Angle(180,-180,0),
        },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector(103.65,0,25.38), angle = Angle(), width = 28 }
    }

    ENT.EngineFireOffsets = {
        { offset = Vector(71.14,0,30.72), angle = Angle() }
    }

    ENT.Headlights = {
        {
            offset = Vector( 97.6, 33.36, 25.61 ),
            color = Color(255,255,255)
        },
        {
            offset = Vector( 97.6, -33.36, 25.61 ),
            color = Color(255,255,255)
        },
    }

    ENT.LightSprites = {
        { type = "headlight", offset = Vector( 97.6, 33.36, 25.61 ),color = Color(215,240,255), dir = Vector( 1, 0, 0 ),size = 30 },
        { type = "headlight", offset = Vector( 97.6, -33.36, 25.61 ),color = Color(215,240,255), dir = Vector( 1, 0, 0 ),size = 30 },

        { type = "headlight", offset = Vector( 98.99, 26.39, 25.29 ),color = Color(255,255,255), dir = Vector( 1, 0, 0 ),beamType = "high",size = 40 },
        { type = "headlight", offset = Vector( 98.99, -26.39, 25.29 ),color = Color(255,255,255), dir = Vector( 1, 0, 0 ),beamType = "high",size = 40 },

        { type = "headlight", ifBodygroupId = 0, ifSubModelId = 0, offset = Vector( 44.40, 37.44, 46.90 ),color = Color(255,255,255), dir = Vector( 1, 0, 0 ),beamType = "high",size = 50 },
        { type = "headlight", ifBodygroupId = 0, ifSubModelId = 0, offset = Vector( 44.40, -37.44, 46.90 ),color = Color(255,255,255), dir = Vector( 1, 0, 0 ),beamType = "high",size = 50 },

        { type = "taillight", offset = Vector( -104.90, 28.82, 32.90 ),color = Color(255,0,0,50), dir = Vector( -1, 0, 0 ),size = 30 },
        { type = "taillight", offset = Vector( -104.90, -28.82, 32.90 ),color = Color(255,0,0,50), dir = Vector( -1, 0, 0 ),size = 30 },

        { type = "brake", offset = Vector( -104.90, 28.82, 32.90 ),color = Color(255,0,0,255), dir = Vector( -1, 0, 0 ),size = 40 },
        { type = "brake", offset = Vector( -104.90, -28.82, 32.90 ),color = Color(255,0,0,255), dir = Vector( -1, 0, 0 ),size = 40 },

        { type = "brake", ifBodygroupId = 3, ifSubModelId = 0, offset = Vector(-108.12,0,40), color = Color(255,0,0,255), dir = Vector( -1, 0, 0 ),size = 25},
        { type = "brake", ifBodygroupId = 3, ifSubModelId = 1, offset = Vector(-108.04,0,42.68), color = Color(255,0,0,255), dir = Vector( -1, 0, 0 ),size = 25},
        { type = "brake", ifBodygroupId = 3, ifSubModelId = 2, offset = Vector(-107.6,0,48.01), color = Color(255,0,0,255), dir = Vector( -1, 0, 0 ),size = 25},
        { type = "brake", ifBodygroupId = 3, ifSubModelId = 3, offset = Vector(-107.6,0,48.01), color = Color(255,0,0,255), dir = Vector( -1, 0, 0 ),size = 25},

        { type = "reverse", ifBodygroupId = 3, ifSubModelId = 0, offset = Vector( -106.11, 21.35, 33.42 ), dir = Vector( -1, 0, 0 ),size = 25},
        { type = "reverse", ifBodygroupId = 3, ifSubModelId = 0, offset = Vector( -106.11, -21.35, 33.42 ), dir = Vector( -1, 0, 0 ),size = 25},

        { type = "reverse", ifBodygroupId = 3, ifSubModelId = 1, offset = Vector(-106.8,21.35,35.8), dir = Vector( -1, 0, 0 ),size = 25},
        { type = "reverse", ifBodygroupId = 3, ifSubModelId = 1, offset = Vector(-106.8,-21.35,35.8), dir = Vector( -1, 0, 0 ),size = 25},

        { type = "reverse", ifBodygroupId = 3, ifSubModelId = 2, offset = Vector(-107.33,21.35,40.76), dir = Vector( -1, 0, 0 ),size = 25},
        { type = "reverse", ifBodygroupId = 3, ifSubModelId = 2, offset = Vector(-107.33,-21.35,40.76), dir = Vector( -1, 0, 0 ),size = 25},

        { type = "reverse", ifBodygroupId = 3, ifSubModelId = 3, offset = Vector(-107.33,21.35,40.76), dir = Vector( -1, 0, 0 ),size = 25},
        { type = "reverse", ifBodygroupId = 3, ifSubModelId = 3, offset = Vector(-107.33,-21.35,40.76), dir = Vector( -1, 0, 0 ),size = 25},

        { type = "signal_left", offset = Vector( 101.22, 27.10, 21.55 ), dir = Vector( 1, 0, 0 ), color = Color(255, 192, 0), size = 30 },
        { type = "signal_right", offset = Vector( 101.22, -27.10, 21.55 ), dir = Vector( 1, 0, 0 ), color = Color(255, 192, 0), size = 30 },

        { type = "signal_left", offset = Vector( -104.90, 28.82, 32.90 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ),size = 30 },
        { type = "signal_right", offset = Vector( -104.90, -28.82, 32.90 ),color = Color(255,0,0), dir = Vector( -1, 0, 0 ),size = 30 },

    }

    ENT.SirenCycle = 0.3

    ENT.SirenLights = {

        { ifBodygroupId = 12, ifSubModelId = 0, bodygroup = 10, time = 0.5, duration = 0.5 },
        { ifBodygroupId = 12, ifSubModelId = 0, bodygroup = 11, time = 0, duration = 0.5 },

    -- WIG-WAG

        { offset = Vector( 97.6, 33.36, 25.61 ), time = 0, duration = 0.5,  size = 50, color = Color(215,240,255) },
        { offset = Vector( 97.6, -33.36, 25.61 ), time = 0.5, duration = 0.5, size = 50, color = Color(215,240,255) },

        { ifBodygroupId = 3, ifSubModelId = 0, offset = Vector( -106.11, -21.35, 33.42 ), time = 0, duration = 0.5, size = 50, color = Color(255,255,255) },
        { ifBodygroupId = 3, ifSubModelId = 0, offset = Vector( -106.11, 21.35, 33.42 ), time = 0.5, duration = 0.5, size = 50, color = Color(255,255,255) },

        { ifBodygroupId = 3, ifSubModelId = 1, offset = Vector(-106.8,-21.35,35.8), time = 0, duration = 0.5, size = 50, color = Color(255,255,255) },
        { ifBodygroupId = 3, ifSubModelId = 1, offset = Vector(-106.8,21.35,35.8), time = 0.5, duration = 0.5, size = 50, color = Color(255,255,255) },

        { ifBodygroupId = 3, ifSubModelId = 2, offset = Vector(-107.33,-21.35,40.76), time = 0, duration = 0.5, size = 50, color = Color(255,255,255) },
        { ifBodygroupId = 3, ifSubModelId = 2, offset = Vector(-107.33,21.35,40.76), time = 0.5, duration = 0.5, size = 50, color = Color(255,255,255) },

        { ifBodygroupId = 3, ifSubModelId = 3, offset = Vector(-107.33,-21.35,40.76), time = 0, duration = 0.5, size = 50, color = Color(255,255,255) },
        { ifBodygroupId = 3, ifSubModelId = 3, offset = Vector(-107.33,21.35,40.76), time = 0.5, duration = 0.5, size = 50, color = Color(255,255,255) },

	-- RED

        { offset = Vector(116.57,-7.79,28.64), ifBodygroupId = 1, ifSubModelId = 0, time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },
        { offset = Vector(116.41,-18.25,22.81), ifBodygroupId = 1, ifSubModelId = 0, time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },

        { offset = Vector(117.02,-7.96,28.64), ifBodygroupId = 1, ifSubModelId = 1, time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },
        { offset = Vector(116.53,-18.41,22.81), ifBodygroupId = 1, ifSubModelId = 1, time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },

        { offset = Vector(117.27,-7.35,28.33), ifBodygroupId = 1, ifSubModelId = 2, time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },
        { offset = Vector(116.65,-18.1,22.81), ifBodygroupId = 1, ifSubModelId = 2, time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },

        { ifBodygroupId = 12, ifSubModelId = 0, offset = Vector(21.29,22.61,51.22), time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },
        { ifBodygroupId = 12, ifSubModelId = 0, offset = Vector(21.29,-22.61,51.22), time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },
        { ifBodygroupId = 12, ifSubModelId = 0, offset = Vector(22.41,17.86,51.22), time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },
        { ifBodygroupId = 12, ifSubModelId = 0, offset = Vector(22.41,-17.86,51.22), time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },
        { ifBodygroupId = 12, ifSubModelId = 0, offset = Vector(-47.74,20.64,51.22), time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },
        { ifBodygroupId = 12, ifSubModelId = 0, offset = Vector(-47.74,-20.64,51.22), time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },
        { ifBodygroupId = 12, ifSubModelId = 0, offset = Vector(-48.38,15.9,51.22), time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },
        { ifBodygroupId = 12, ifSubModelId = 0, offset = Vector(-48.38,-15.9,51.22), time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },
        { ifBodygroupId = 12, ifSubModelId = 0, offset = Vector(21.29,22.61,51.22), dir = Vector( 1, 0, 0 ), spriteMaterial = Material( "models/unitvehiclescars/shared/policesprite" ), time = 0, duration = 0.5, size = 180, color = Color(255,30,0) },
        { ifBodygroupId = 12, ifSubModelId = 0, offset = Vector(21.29,-22.61,51.22), dir = Vector( 1, 0, 0 ), spriteMaterial = Material( "models/unitvehiclescars/shared/policesprite" ), time = 0, duration = 0.5, size = 180, color = Color(255,30,0) },
        { ifBodygroupId = 12, ifSubModelId = 0, offset = Vector(-47.74,20.64,51.22), dir = Vector( -1, 0, 0 ), spriteMaterial = Material( "models/unitvehiclescars/shared/policesprite" ), time = 0, duration = 0.5, size = 180, color = Color(255,30,0) },
        { ifBodygroupId = 12, ifSubModelId = 0, offset = Vector(-47.74,-20.64,51.22), dir = Vector( -1, 0, 0 ), spriteMaterial = Material( "models/unitvehiclescars/shared/policesprite" ), time = 0, duration = 0.5, size = 180, color = Color(255,30,0) },

	-- BLUE

        { offset = Vector(116.57,7.79,28.64),  ifBodygroupId = 1, ifSubModelId = 0, time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },
        { offset = Vector(116.41,18.25,22.81), ifBodygroupId = 1, ifSubModelId = 0, time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },

        { offset = Vector(117.57,7.5,28.64), ifBodygroupId = 1, ifSubModelId = 1, time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },
        { offset = Vector(117.58,18.09,22.81), ifBodygroupId = 1, ifSubModelId = 1, time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },

        { offset = Vector(118,8.02,27.91), ifBodygroupId = 1, ifSubModelId = 2, time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },
        { offset = Vector(118.34,18.43,21.77), ifBodygroupId = 1, ifSubModelId = 2, time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },

        { ifBodygroupId = 12, ifSubModelId = 0, offset = Vector(23.9,8.29,51.22), time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },
        { ifBodygroupId = 12, ifSubModelId = 0, offset = Vector(23.9,-8.29,51.22), time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },
        { ifBodygroupId = 12, ifSubModelId = 0, offset = Vector(23.24,13.07,51.22), time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },
        { ifBodygroupId = 12, ifSubModelId = 0, offset = Vector(23.24,-13.07,51.22), time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },
        { ifBodygroupId = 12, ifSubModelId = 0, offset = Vector(-49.97,6.3,51.22), time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },
        { ifBodygroupId = 12, ifSubModelId = 0, offset = Vector(-49.97,-6.3,51.22), time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },
        { ifBodygroupId = 12, ifSubModelId = 0, offset = Vector(-49.28,11.09,51.22), time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },
        { ifBodygroupId = 12, ifSubModelId = 0, offset = Vector(-49.28,-11.09,51.22), time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },
        { ifBodygroupId = 12, ifSubModelId = 0, offset = Vector(23.9,8.29,51.22), dir = Vector( 1, 0, 0 ), spriteMaterial = Material( "models/unitvehiclescars/shared/policesprite" ), time = 0.5, duration = 0.5, size = 180, color = Color(0,115,255) },
        { ifBodygroupId = 12, ifSubModelId = 0, offset = Vector(23.9,-8.29,51.22), dir = Vector( 1, 0, 0 ), spriteMaterial = Material( "models/unitvehiclescars/shared/policesprite" ), time = 0.5, duration = 0.5, size = 180, color = Color(0,115,255) },
        { ifBodygroupId = 12, ifSubModelId = 0, offset = Vector(-49.97,6.3,51.22), dir = Vector( -1, 0, 0 ), spriteMaterial = Material( "models/unitvehiclescars/shared/policesprite" ), time = 0.5, duration = 0.5, size = 180, color = Color(0,115,255) },
        { ifBodygroupId = 12, ifSubModelId = 0, offset = Vector(-49.97,-6.3,51.22), dir = Vector( -1, 0, 0 ), spriteMaterial = Material( "models/unitvehiclescars/shared/policesprite" ), time = 0.5, duration = 0.5, size = 180, color = Color(0,115,255) },

    }

    function ENT:OnCreateEngineStream( stream )
        stream:LoadPreset( "4.6lv8" )
    end

    local path = string.format("models/unitvehiclescars/uv_chargersrt8/", ENT.VehicleName)

    local Lights = {
        ['Off'] = {
            [1] = "",
        },
        ['On'] = {
            [1] = path .. "interioron",
            [10] = "",
            [23] = "",
        },
        ['Brake'] = {
            [10] = path .. "brakelightlit",
            [23] = path .. "brakelightlit",
        },
        ['Beams'] = {
            ['Off'] = {
                [9] = "",
                [11] = "",
                [12] = "",
            },
            [1] = {
                [9] = path .. "brakelightlit",
                [11] = "",
                [12] = path .. "headlightlowlit",
            },
            [2] = {
                [9] = path .. "brakelightlit",
                [11] = path .. "headlighthighlit",
                [12] = path .. "headlightlowlit",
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
            model = "models/unitvehiclescars/uv_chargersrt8/hood.mdl",
        },
        {
            bodygroup = 9,
            detachedAt = 1,
            model = "models/unitvehiclescars/uv_chargersrt8/lightbar.mdl",
        },
        {
            bodygroup = 1,
            detachedAt = 3,
            model = "models/unitvehiclescars/uv_chargersrt8/frbumper.mdl",
        },
        {
            bodygroup = 3,
            detachedAt = 2,
            model = "models/unitvehiclescars/uv_chargersrt8/spoiler.mdl",
        },
        {
            bodygroup = 3,
            detachedAt = 3,
            model = "models/unitvehiclescars/uv_chargersrt8/rebumper.mdl",
        },
        {
            bodygroup = 3,
            detachedAt = 4,
            model = "models/unitvehiclescars/uv_chargersrt8/trunk.mdl",
        },
        {
            bodygroup = 4,
            detachedAt = 3,
            model =  "models/unitvehiclescars/uv_chargersrt8/redoorleft.mdl",
        },
        {
            bodygroup = 4,
            detachedAt = 4,
            model = "models/unitvehiclescars/uv_chargersrt8/doorleft.mdl",
        },
        {
            bodygroup = 5,
            detachedAt = 3,
            model = "models/unitvehiclescars/uv_chargersrt8/redoorright.mdl",
        },
        {
            bodygroup = 5,
            detachedAt = 4,
            model = "models/unitvehiclescars/uv_chargersrt8/doorright.mdl",
        },
    }

    ENT.ExplosionDamageBodygroups = {
        [1] = 3,
        [2] = 3,
        [3] = 4,
        [4] = 4,
        [5] = 4,
        [6] = 2,
        [7] = 2,
        [9] = 1,
        [10] = 0,
        [11] = 0,
        [12] = 0,
    }

    ENT.ExplosionDamagedSubMaterials = {
        [14] = "models/unitvehiclescars/shared/windowdamage1",
        [15] = "models/unitvehiclescars/shared/windowdamage1",
        [24] = "models/unitvehiclescars/shared/windowdamage1",
        [25] = "models/unitvehiclescars/shared/windowdamage1",
    }

    ENT.ExplosionDamagedSkin = 3

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 7, 0, -5 ) )
    end

    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 790
    ENT.IsHeavyVehicle = false

    ENT.BurnoutForce = 40
    ENT.UnflipForce = 20

    ENT.AirControlForce = Vector( 0.8, 0.6, 0.8 )

    ENT.AirMaxAngularVelocity = Vector( 290, 280, 290 )

    function ENT:GetGears()
        return {


            [-1] = 3.16,
            [0] = 0,
            [1] = 3.59,
            [2] = 2.19,
            [3] = 1.41,
            [4] = 1.00,
            [5] = 0.83,

        }


    end

    function ENT:CreateFeatures()
        self:CreateSeat( Vector(-12,18,3.5), Angle( 0.000000, -90.000000, 2.000000 ), Vector( 0.000000,  80.000000, 10.000000 ), true )
        self:CreateSeat( Vector(5,-18,7), Angle( 0.000000, -90.000000, 15.000000 ), Vector( 0.000000, -80.000000, 10.000000 ), true )
        self:CreateSeat( Vector(-40,-18,8.5), Angle( 0.000000, -90.000000, 15.000000 ), Vector( 0.000000, 80.000000, 10.000000 ), true )
        self:CreateSeat( Vector(-40,18,8.5), Angle( 0.000000, -90.000000, 15.000000 ), Vector( 0.000000, -80.000000, 10.000000 ), true )


		self:SetSpringStrength( 1000 )
        self:SetSpringDamper( 2500 )
        self:SetSuspensionLength ( 7 )


        self:SetDifferentialRatio( 1.00 )
        self:SetTransmissionEfficiency( 0.80 )
        self:SetPowerDistribution( -0.90 )
        self:SetBrakePower( 3000 )

        self:SetMinRPM( 700 )
        self:SetMaxRPM( 15500 )
        self:SetMinRPMTorque( 4200 )
        self:SetMaxRPMTorque( 3300 )

        self:SetMaxSteerAngle( 40 )
        self:SetSteerConeChangeRate( 6 )
        self:SetSteerConeMaxSpeed( 1500 )
        self:SetSteerConeMaxAngle( 0.25 )
		self:SetCounterSteer ( 0.6 )

        self:SetForwardTractionMax( 5000 )
        self:SetForwardTractionBias( 0 )
        self:SetSideTractionMultiplier( 20 )
        self:SetSideTractionMaxAng( 25 )
        self:SetSideTractionMax( 3500 )
        self:SetSideTractionMin( 1250 )

		self:SetTurboCharged( false )
		self:SetFastTransmission( true )

        self:CreateWheel( Vector( 71.55,34.5,14 ), {
            model = "models/unitvehiclescars/uv_chargersrt8/uv_chargersrt8_wheel.mdl",
            modelAngle = Angle( 0.000000, 90.000000, 0.000000 ),
            steerMultiplier = 1,
            modelScale = Vector( 0.42, 1, 1 ),
			radius = 17
        } )
        self:CreateWheel( Vector( 71.55,-34.5,14 ), {
            model = "models/unitvehiclescars/uv_chargersrt8/uv_chargersrt8_wheel.mdl",
            modelAngle = Angle( -0.000000, -90.000000, -0.000000 ),
            steerMultiplier = 1,
            modelScale = Vector( 0.42, 1, 1 ),
			radius = 17
        } )
        self:CreateWheel( Vector( -64,35,14 ), {
            model = "models/unitvehiclescars/uv_chargersrt8/uv_chargersrt8_wheel.mdl",
            modelAngle = Angle( 0.000000, 90.000000, 0.000000 ),
            modelScale = Vector( 0.42, 1, 1 ),
			radius = 17
        } )
        self:CreateWheel( Vector( -64,-35,14 ), {
            model = "models/unitvehiclescars/uv_chargersrt8/uv_chargersrt8_wheel.mdl",
            modelAngle = Angle( -0.000000, -90.000000, -0.000000 ),
            modelScale = Vector( 0.42, 1, 1 ),
			radius = 17
        } )

    end

    function ENT:OnPostThink( dt, selfTbl ) --Changing submaterials/bodygroups for the entire vehicle
        BaseClass.OnPostThink( self, dt, selfTbl )

        --Hood detachment when driving at high speeds
        if self:GetVelocity():LengthSqr() > 4000000 and self:GetBodygroup( 2 ) == 2 then
            local gibmodels = {
                "models/unitvehiclescars/uv_chargersrt8/hood.mdl",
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
                    "models/unitvehiclescars/uv_chargersrt8/lightbar.mdl",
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
                self:SetSubMaterial(14, "models/unitvehiclescars/shared/windowdamage")
                self.frontdamaged = 2
            elseif self.frontdamaged < 3 and CanDamage(3) then
                self:SetBodygroup( 1, 3 )
                self:SetSubMaterial(14, "models/unitvehiclescars/shared/windowdamage1")
                local gibmodels = {
                    "models/unitvehiclescars/uv_chargersrt8/frbumper.mdl",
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
                self:SetSubMaterial(15, "models/unitvehiclescars/shared/windowdamage")
                self.reardamaged = 1
            elseif self.reardamaged < 2 and CanDamage(2) then
                self:SetBodygroup( 3, 2 )
                self:SetSubMaterial(15, "models/unitvehiclescars/shared/windowdamage1")
                local gibmodels = {
                    "models/unitvehiclescars/uv_chargersrt8/spoiler.mdl",
                }
                timer.Simple(0, function()
                    self:DetachGibs(gibmodels)
                end)
                self.reardamaged = 2
            elseif self.reardamaged < 3 and CanDamage(3) then
                self:SetBodygroup( 3, 3 )
                self:SetSubMaterial(15, "models/unitvehiclescars/shared/windowdamage1")
                local gibmodels = {
                    "models/unitvehiclescars/uv_chargersrt8/rebumper.mdl",
                }
                timer.Simple(0, function()
                    self:DetachGibs(gibmodels)
                end)
                self.reardamaged = 3
            elseif self.reardamaged < 4 and CanDamage(4) then
                self:SetBodygroup( 3, 4 )
                self:SetSubMaterial(15, "models/unitvehiclescars/shared/windowdamage1")
                local gibmodels = {
                    "models/unitvehiclescars/uv_chargersrt8/trunk.mdl",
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
                self:SetSubMaterial(24, "models/unitvehiclescars/shared/windowdamage")
                self.leftdamaged = 1
            elseif self.leftdamaged < 2 and CanDamage(2) then
                self:SetBodygroup( 4, 2 )
                self:SetSubMaterial(24, "models/unitvehiclescars/shared/windowdamage1")
                self.leftdamaged = 2
            elseif self.leftdamaged < 3 and CanDamage(3) then
                self:SetBodygroup( 4, 3 )
                self:SetSubMaterial(24, "models/unitvehiclescars/shared/windowdamage1")
                local gibmodels = {
                    "models/unitvehiclescars/uv_chargersrt8/redoorleft.mdl",
                }
                timer.Simple(0, function()
                    self:DetachGibs(gibmodels)
                end)
                self.leftdamaged = 3
            elseif self.leftdamaged < 4 and CanDamage(4) then
                self:SetBodygroup( 4, 4 )
                self:SetSubMaterial(24, "models/unitvehiclescars/shared/windowdamage1")
                local gibmodels = {
                    "models/unitvehiclescars/uv_chargersrt8/doorleft.mdl",
                }
                timer.Simple(0, function()
                    self:DetachGibs(gibmodels)
                end)
                self.leftdamaged = 4
            end
        end

        if righthit then --RIGHT
            if self.rightdamaged < 1 and CanDamage(1) then
                self:SetBodygroup( 5, 1 )
                self:SetSubMaterial(25, "models/unitvehiclescars/shared/windowdamage")
                self.rightdamaged = 1
            elseif self.rightdamaged < 2 and CanDamage(2) then
                self:SetBodygroup( 5, 2 )
                self:SetSubMaterial(25, "models/unitvehiclescars/shared/windowdamage1")
                self.rightdamaged = 2
            elseif self.rightdamaged < 3 and CanDamage(3) then
                self:SetBodygroup( 5, 3 )
                self:SetSubMaterial(25, "models/unitvehiclescars/shared/windowdamage1")
                local gibmodels = {
                    "models/unitvehiclescars/uv_chargersrt8/redoorright.mdl",
                }
                timer.Simple(0, function()
                    self:DetachGibs(gibmodels)
                end)
                self.rightdamaged = 3
            elseif self.rightdamaged < 4 and CanDamage(4) then
                self:SetBodygroup( 5, 4 )
                self:SetSubMaterial(25, "models/unitvehiclescars/shared/windowdamage1")
                local gibmodels = {
                    "models/unitvehiclescars/uv_chargersrt8/doorright.mdl",
                }
                timer.Simple(0, function()
                    self:DetachGibs(gibmodels)
                end)
                self.rightdamaged = 4
            end
        end


    end
end

local spawnColors = {
    Color(74, 78, 81),
    Color(12, 12, 12),
    Color(244, 244, 244),
    Color(22, 31, 51),
    Color(192, 195, 198),
}

function ENT:GetSpawnColor()
    return spawnColors[math.random(#spawnColors)]
end

function ENT:GetFirstPersonOffset( _, localEyePos )
    if self:GetDriver() == LocalPlayer() then
        return Vector(2,16.5,45)
    else return localEyePos
    end
end