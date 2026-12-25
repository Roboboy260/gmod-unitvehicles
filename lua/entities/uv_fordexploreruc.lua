AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_glide_car"
ENT.Author = "Unit Vehicles Police Department"

-- ENT.PrintName = "Ford Police Interceptor Utility 2011 Police Cruiser"
ENT.PrintName = "#uv.veh.explorer.uc"

ENT.GlideCategory = "unitvehiclesglide"
ENT.ChassisModel = "models/unitvehiclescars/uv_fordexplorer/uv_fordexplorer.mdl"
ENT.CanSwitchSiren = true
ENT.UVVehicleModel = "policecar"
ENT.GlideManufacturer = "uv.unit.support"

ENT.StartSound = "uvcars/shared/startup_suv.mp3"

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

    ENT.CameraOffset = Vector( -250, 0, 75 )
	ENT.CameraCenterOffset = Vector( 0, 0, 0 )

    ENT.SirenVolume = 1

    ENT.SirenLoopSound = ")uvcars/federal sig ss/emv_wail.wav"
    ENT.SirenLoopAltSound = ")uvcars/federal sig ss/emv_horn.wav"
    ENT.HornSound = ")uvcars/federal sig ss/emv_horn.wav"

    ENT.ExhaustPopSound = ""

    ENT.ExhaustOffsets = {
        {
            pos = Vector(-104.82,24.22,6.18)
        },
        {
            pos = Vector(-104.82,-24.22,6.18)
        },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector(109.91,0,9.79), angle = Angle(0,0,0), width = 40 },
    }

    ENT.EngineFireOffsets = {
        { offset = Vector(84.69,0,35.64), angle = Angle() }
    }

    ENT.Headlights = {
        {
            offset = Vector(104,30.14,29.56),
            color = Color(255,255,255)
        },
        {
            offset = Vector(104,-30.14,29.56),
            color = Color(255,255,255)
        },
    }


    ENT.LightSprites = {

        { type = "brake", offset = Vector(-96.72,0,62.43), ifBodygroupId = 5, ifSubModelId = 0, size = 25, color = Color(255,0,0,255), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector(-96.43,0,63.71), ifBodygroupId = 5, ifSubModelId = 1, size = 25, color = Color(255,0,0,255), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector(-96.43,0,69.62), ifBodygroupId = 5, ifSubModelId = 2, size = 25, color = Color(255,0,0,255), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector(-96.43,0,69.62), ifBodygroupId = 5, ifSubModelId = 3, size = 25, color = Color(255,0,0,255), dir = Vector( -1, 0, 0 ) },

        { type = "brake", offset = Vector(-101.48,34.27,34.81), size = 50, color = Color(255,0,0,255), dir = Vector( -1, 0.5, 0 ) },
        { type = "brake", offset = Vector(-101.48,-34.27,34.81), size = 50, color = Color(255,0,0,255), dir = Vector( -1, -0.5, 0 ) },
        { type = "taillight", offset = Vector(-101.48,34.27,34.81), size = 50, color = Color(255,0,0,50), dir = Vector( -1, 0.5, 0 ) },
        { type = "taillight", offset = Vector(-101.48,-34.27,34.81), size = 50, color = Color(255,0,0,50), dir = Vector( -1, -0.5, 0 ) },
        { type = "headlight", offset = Vector(99.21,30.14,29.56), size = 40, color = Color(255,255,255), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", offset = Vector(99.21,-30.14,29.56), size = 40, color = Color(255,255,255), dir = Vector( 1, 0, 0 ) },
        { type = "headlight", ifBodygroupId = 0, ifSubModelId = 0, offset = Vector(45.51,38.38,58.18),color = Color(255,255,255), dir = Vector( 1, 0, 0 ),beamType = "high",size = 50 },
        { type = "headlight", ifBodygroupId = 0, ifSubModelId = 0, offset = Vector(45.51,-38.38,58.18),color = Color(255,255,255), dir = Vector( 1, 0, 0 ),beamType = "high",size = 50 },
        { type = "reverse", offset = Vector(-99.94,35.2,40.17), dir = Vector( -1, 0, 0 ),size = 30 },
        { type = "reverse", offset = Vector(-99.94,-35.2,40.17), dir = Vector( -1, 0, 0 ),size = 30 },

		{ type = "signal_left", offset = Vector( 95.88,33.1,34.92 ), dir = Vector( 1, 0.5, 0 ), color = Color(255, 192, 0),size = 25 },
        { type = "signal_right", offset = Vector( 95.88,-33.1,34.92 ), dir = Vector( 1, -0.5, 0 ), color = Color(255, 192, 0),size = 25 },

        { type = "signal_left", offset = Vector(-101.48,34.27,34.81), size = 30, color = Color(255, 192, 0), dir = Vector( -1, 0, 0 ) },
        { type = "signal_right", offset = Vector(-101.48,-34.27,34.81), size = 30, color = Color(255, 192, 0), dir = Vector( -1, 0, 0 ) },

        { type = "signal_left", ifBodygroupId = 6, ifSubModelId = 0, offset = Vector(36.27,49.84,44.45), size = 30, color = Color(255, 192, 0), dir = Vector( 1, 1, 0 ) },
        { type = "signal_right", ifBodygroupId = 7, ifSubModelId = 0, offset = Vector(36.27,-49.84,44.45), size = 30, color = Color(255, 192, 0), dir = Vector( 1, -1, 0 ) },

        { type = "signal_left", ifBodygroupId = 6, ifSubModelId = 1, offset = Vector(36.27,49.84,44.45), size = 30, color = Color(255, 192, 0), dir = Vector( 1, 1, 0 ) },
        { type = "signal_right", ifBodygroupId = 7, ifSubModelId = 1, offset = Vector(36.27,-49.84,44.45), size = 30, color = Color(255, 192, 0), dir = Vector( 1, -1, 0 ) },

        { type = "signal_left", ifBodygroupId = 6, ifSubModelId = 2, offset = Vector(36.27,49.84,44.45), size = 30, color = Color(255, 192, 0), dir = Vector( 1, 1, 0 ) },
        { type = "signal_right", ifBodygroupId = 7, ifSubModelId = 2, offset = Vector(36.27,-49.84,44.45), size = 30, color = Color(255, 192, 0), dir = Vector( 1, -1, 0 ) },

    }

    ENT.SirenCycle = 0.3

    ENT.SirenLights = {

        { ifBodygroupId = 14, ifSubModelId = 0, bodygroup = 12, time = 0.5, duration = 0.5 },
        { ifBodygroupId = 14, ifSubModelId = 0, bodygroup = 13, time = 0, duration = 0.5 },

        -- WIG-WAG

        { offset = Vector(99.21,30.14,29.56), time = 0, duration = 0.5, size = 50, color = Color(255,255,255) },
        { offset = Vector(99.21,-30.14,29.56), time = 0.5, duration = 0.5, size = 50, color = Color(255,255,255) },

        { offset = Vector(-99.94,-35.2,40.17), time = 0, duration = 0.5, size = 50, color = Color(255,255,255) },
        { offset = Vector(-99.94,35.2,40.17), time = 0.5, duration = 0.5, size = 50, color = Color(255,255,255) },

        -- RED

        { ifBodygroupId = 14, ifSubModelId = 0, offset = Vector(28.02,26.16,58.36), dir = Vector( 1, 0, 0 ), spriteMaterial = Material( "models/unitvehiclescars/shared/policesprite" ), time = 0, duration = 0.5, size = 180, color = Color(255,30,0) },
        { ifBodygroupId = 14, ifSubModelId = 0, offset = Vector(28.02,-26.16,58.36), dir = Vector( 1, 0, 0 ), spriteMaterial = Material( "models/unitvehiclescars/shared/policesprite" ), time = 0, duration = 0.5, size = 180, color = Color(255,30,0) },

        { ifBodygroupId = 14, ifSubModelId = 0, offset = Vector(-83.79,19.19,58.36), dir = Vector( -1, 0, 0 ), spriteMaterial = Material( "models/unitvehiclescars/shared/policesprite" ), time = 0, duration = 0.5, size = 180, color = Color(255,30,0) },
        { ifBodygroupId = 14, ifSubModelId = 0, offset = Vector(-83.79,-19.19,58.36), dir = Vector( -1, 0, 0 ), spriteMaterial = Material( "models/unitvehiclescars/shared/policesprite" ), time = 0, duration = 0.5, size = 180, color = Color(255,30,0) },

        { offset = Vector(-76.81,36.15,49.83), time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },

        { ifBodygroupId = 14, ifSubModelId = 0, offset = Vector(28.02,26.16,58.36), time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },
        { ifBodygroupId = 14, ifSubModelId = 0, offset = Vector(29.37,21.3,58.36), time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },

        { ifBodygroupId = 14, ifSubModelId = 0, offset = Vector(28.02,-26.16,58.36), time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },
        { ifBodygroupId = 14, ifSubModelId = 0, offset = Vector(29.37,-21.3,58.36), time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },

        { ifBodygroupId = 14, ifSubModelId = 0, offset = Vector(-83.79,19.19,58.36), time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },
        { ifBodygroupId = 14, ifSubModelId = 0, offset = Vector(-84.93,14.33,58.36), time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },

        { ifBodygroupId = 14, ifSubModelId = 0, offset = Vector(-83.79,-19.19,58.36), time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },
        { ifBodygroupId = 14, ifSubModelId = 0, offset = Vector(-84.93,-14.33,58.36), time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },

        { offset = Vector(117.61,-9.75,24.04), ifBodygroupId = 1, ifSubModelId = 0, time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },
        { offset = Vector(117.61,-9.75,24.04), ifBodygroupId = 1, ifSubModelId = 1, time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },
        { offset = Vector(118.9,-8.91,24.17), ifBodygroupId = 1, ifSubModelId = 2, time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },

        { offset = Vector(115.44,-19.27,25.81), ifBodygroupId = 1, ifSubModelId = 0, time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },
        { offset = Vector(115.44,-19.27,25.81), ifBodygroupId = 1, ifSubModelId = 1, time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },
        { offset = Vector(116.98,-18.39,26.1), ifBodygroupId = 1, ifSubModelId = 2, time = 0, duration = 0.5, size = 50, color = Color(255,30,0) },

        -- BLUE

        { ifBodygroupId = 14, ifSubModelId = 0, offset = Vector(30.65,11.52,58.36), dir = Vector( 1, 0, 0 ), spriteMaterial = Material( "models/unitvehiclescars/shared/policesprite" ), time = 0.5, duration = 0.5, size = 180, color = Color(0,115,255) },
        { ifBodygroupId = 14, ifSubModelId = 0, offset = Vector(30.65,-11.52,58.36), dir = Vector( 1, 0, 0 ), spriteMaterial = Material( "models/unitvehiclescars/shared/policesprite" ), time = 0.5, duration = 0.5, size = 180, color = Color(0,115,255) },

        { ifBodygroupId = 14, ifSubModelId = 0, offset = Vector(-86.43,4.55,58.36), dir = Vector( -1, 0, 0 ), spriteMaterial = Material( "models/unitvehiclescars/shared/policesprite" ), time = 0.5, duration = 0.5, size = 180, color = Color(0,115,255) },
        { ifBodygroupId = 14, ifSubModelId = 0, offset = Vector(-86.43,-4.55,58.36), dir = Vector( -1, 0, 0 ), spriteMaterial = Material( "models/unitvehiclescars/shared/policesprite" ), time = 0.5, duration = 0.5, size = 180, color = Color(0,115,255) },

        { offset = Vector(-76.81,-36.15,49.83), time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },

        { ifBodygroupId = 14, ifSubModelId = 0, offset = Vector(29.97,16.43,58.36), time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },
        { ifBodygroupId = 14, ifSubModelId = 0, offset = Vector(30.65,11.52,58.36), time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },

        { ifBodygroupId = 14, ifSubModelId = 0, offset = Vector(29.97,-16.43,58.36), time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },
        { ifBodygroupId = 14, ifSubModelId = 0, offset = Vector(30.65,-11.52,58.36), time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },

        { ifBodygroupId = 14, ifSubModelId = 0, offset = Vector(-85.78,9.44,58.36), time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },
        { ifBodygroupId = 14, ifSubModelId = 0, offset = Vector(-86.43,4.55,58.36), time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },

        { ifBodygroupId = 14, ifSubModelId = 0, offset = Vector(-85.78,-9.44,58.36), time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },
        { ifBodygroupId = 14, ifSubModelId = 0, offset = Vector(-86.43,-4.55,58.36), time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },

        { offset = Vector(117.61,9.75,24.04), ifBodygroupId = 1, ifSubModelId = 0, time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },
        { offset = Vector(118.96,9.06,24.02), ifBodygroupId = 1, ifSubModelId = 1, time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },
        { offset = Vector(119.83,8.27,24.07), ifBodygroupId = 1, ifSubModelId = 2, time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },

        { offset = Vector(115.44,19.27,25.81), ifBodygroupId = 1, ifSubModelId = 0, time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },
        { offset = Vector(116.89,18.16,26), ifBodygroupId = 1, ifSubModelId = 1, time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },
        { offset = Vector(118.57,17.53,25.99), ifBodygroupId = 1, ifSubModelId = 2, time = 0.5, duration = 0.5, size = 50, color = Color(0,115,255) },
}

    function ENT:OnCreateEngineStream( stream )
        stream:LoadPreset( "3.5ltv6" )
    end


    local path = string.format("models/unitvehiclescars/uv_fordexplorer/", ENT.VehicleName)
    local lightsPath = path .. "lights/"

    local Lights = {
        ['Off'] = {
            [11] = "",
        },
        ['On'] = {},
        ['Brake'] = {
            [11] = lightsPath .. "beam",
        },
        ['Beams'] = {
            ['Off'] = {
                [11] = "",
                [13] = "",
            },
            [1] = {
                [11] = lightsPath .. "beam",
                [13] = lightsPath .. "litfull",
            },
            [2] = {
                [11] = lightsPath .. "beam",
                [13] = lightsPath .. "litfull",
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

        local lightbarIsEmpty = self:GetBodygroup( 11 ) == 1

        if lightbarIsEmpty then
            self:SetBodygroup( 8, 2 )
            self:SetBodygroup( 9, 2 )
        end

        local visorIsEmpty = self:GetBodygroup( 14 ) == 1

        if visorIsEmpty then
            self:SetBodygroup( 12, 2 )
            self:SetBodygroup( 13, 2 )
        end
    end
end

if SERVER then

    ENT.ExplosionBodygroupGibs = {
        {
            bodygroup = 2,
            detachedAt = 3,
            model = "models/unitvehiclescars/uv_fordexplorer/hood.mdl",
        },
        {
            bodygroup = 11,
            detachedAt = 1,
            model = "models/unitvehiclescars/uv_fordexplorer/lightbar.mdl",
        },
        {
            bodygroup = 1,
            detachedAt = 3,
            model = "models/unitvehiclescars/uv_fordexplorer/frbumper.mdl",
        },
        {
            bodygroup = 3,
            detachedAt = 3,
            model = "models/unitvehiclescars/uv_fordexplorer/fenderleft.mdl",
        },
        {
            bodygroup = 4,
            detachedAt = 3,
            model = "models/unitvehiclescars/uv_fordexplorer/fenderright.mdl",
        },
        {
            bodygroup = 5,
            detachedAt = 3,
            model = "models/unitvehiclescars/uv_fordexplorer/rebumper.mdl",
        },
        {
            bodygroup = 5,
            detachedAt = 4,
            model = "models/unitvehiclescars/uv_fordexplorer/trunk.mdl",
        },
        {
            bodygroup = 6,
            detachedAt = 2,
            model = "models/unitvehiclescars/uv_fordexplorer/redoorleft.mdl",
        },
        {
            bodygroup = 6,
            detachedAt = 3,
            model = "models/unitvehiclescars/uv_fordexplorer/doorleft.mdl",
        },
        {
            bodygroup = 7,
            detachedAt = 2,
            model = "models/unitvehiclescars/uv_fordexplorer/redoorright.mdl",
        },
        {
            bodygroup = 7,
            detachedAt = 3,
            model = "models/unitvehiclescars/uv_fordexplorer/doorright.mdl",
        },
    }

    ENT.ExplosionDamageBodygroups = {
        [1] = 3,
        [2] = 3,
        [3] = 3,
        [4] = 3,
        [5] = 4,
        [6] = 3,
        [7] = 3,
        [8] = 2,
        [9] = 2,
        [11] = 1,
        [12] = 0,
        [13] = 0,
        [14] = 0,
    }

    ENT.ExplosionDamagedSubMaterials = {
        [15] = "models/unitvehiclescars/shared/windowdamage1",
        [19] = "models/unitvehiclescars/shared/windowdamage1",
        [14] = "models/unitvehiclescars/shared/windowdamage1",
        [16] = "models/unitvehiclescars/shared/windowdamage1",
    }

    ENT.ExplosionDamagedSkin = 3

    ENT.SpawnPositionOffset = Vector( 0, 0, 20 )
    ENT.ChassisMass = 990

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 7, 0, -8 ) )
    end
    function ENT:GetGears()
        return {


            [-1] = 3,
            [0] = 0,
            [1] = 6.9,
            [2] = 4.8,
            [3] = 3.6,
            [4] = 2.8,
            [5] = 2,
            [6] = 1.4,

        }


    end

    function ENT:CreateFeatures()

        self:CreateSeat( Vector(-4,21.5,14), Angle( 0.000000, -90.000000, 2.000000 ), Vector( 0.000000,  80.000000, 10.000000 ), true )
        self:CreateSeat( Vector(15,-19.5,15), Angle( 0.000000, -90.000000, 15.000000 ), Vector( 0.000000, 80.000000, 10.000000 ), true )
        self:CreateSeat( Vector(-30,-19,15), Angle( 0.000000, -90.000000, 15.000000 ), Vector( 0.000000, -80.000000, 10.000000 ), true )
        self:CreateSeat( Vector(-30,19,15), Angle( 0.000000, -90.000000, 15.000000 ), Vector( 0.000000, -80.000000, 10.000000 ), true )

		self:SetSpringStrength( 1200 )
        self:SetSpringDamper( 3000 )
        self:SetSuspensionLength ( 7 )

        self:SetDifferentialRatio( 1.00 )
        self:SetTransmissionEfficiency( 0.80 )
        self:SetPowerDistribution( 0 )
        self:SetBrakePower( 3500 )

        self:SetMinRPM( 700 )
        self:SetMaxRPM( 22000 )
        self:SetMinRPMTorque( 5200 )
        self:SetMaxRPMTorque( 4800 )

        self:SetMaxSteerAngle( 40 )
        self:SetSteerConeChangeRate( 7 )
        self:SetSteerConeMaxSpeed( 1400 )
        self:SetSteerConeMaxAngle( 0.20 )
		self:SetCounterSteer ( 0.8 )

        self:SetForwardTractionMax( 6000 )
        self:SetForwardTractionBias( 0 )
        self:SetSideTractionMultiplier( 20 )
        self:SetSideTractionMaxAng( 25 )
        self:SetSideTractionMax( 4000 )
        self:SetSideTractionMin( 1500 )

		self:SetTurboCharged( true )
		self:SetFastTransmission( true )

        self:CreateWheel( Vector( 69.0, 38.5, 11.5 ), {
            model = "models/unitvehiclescars/uv_fordcrownvic/uv_fordcrownvic_wheel.mdl",
            modelAngle = Angle( 0.000000, 90.000000, 0.000000 ),
            steerMultiplier = 1,
            modelScale = Vector( 1, 1, 1 ),
			radius = 17.0
        } )
        self:CreateWheel( Vector( 69.0, -38.5, 11.5 ), {
            model = "models/unitvehiclescars/uv_fordcrownvic/uv_fordcrownvic_wheel.mdl",
            modelAngle = Angle( -0.000000, -90.000000, -0.000000 ),
            steerMultiplier = 1,
            modelScale = Vector( 1, 1, 1 ),
			radius = 17.0
        } )
        self:CreateWheel( Vector( -60, 38.5, 11.5 ), {
            model = "models/unitvehiclescars/uv_fordcrownvic/uv_fordcrownvic_wheel.mdl",
            modelAngle = Angle( 0.000000, 90.000000, 0.000000 ),
            modelScale = Vector( 1, 1, 1 ),
			radius = 17.0
        } )
        self:CreateWheel( Vector( -60, -38.5, 11.5 ), {
            model = "models/unitvehiclescars/uv_fordcrownvic/uv_fordcrownvic_wheel.mdl",
            modelAngle = Angle( -0.000000, -90.000000, -0.000000 ),
            modelScale = Vector( 1, 1, 1 ),
			radius = 17.0
        } )

    end

    function ENT:OnPostThink( dt, selfTbl ) --Changing submaterials/bodygroups for the entire vehicle
        BaseClass.OnPostThink( self, dt, selfTbl )

        --Hood detachment when driving at high speeds
        if self:GetVelocity():LengthSqr() > 4000000 and self:GetBodygroup( 2 ) == 2 then
            local gibmodels = {
                "models/unitvehiclescars/uv_fordexplorer/hood.mdl",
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
        self:SetBodygroup( 6, 0 )
        self:SetBodygroup( 7, 0 )
        self:SetBodygroup( 11, 1 )
        self:SetBodygroup( 14, 0 )
        self:SetSkin(2)

        self.frontdamaged = 0
        self.frontleftdamaged = 0
        self.frontrightdamaged = 0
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
        self:SetBodygroup( 10, 1 )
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
        self.frontleftdamaged = self.frontleftdamaged or 0
        self.frontrightdamaged = self.frontrightdamaged or 0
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

        if self:GetBodygroup( 11 ) != 1 then --LIGHT BAR
            local gibchance = math.random(1, 5)
            if gibchance == 1 and (lefthit or righthit) then
                self:SetBodygroup( 11, 1 )
                local gibmodels = {
                    "models/unitvehiclescars/uv_fordexplorer/lightbar.mdl",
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
                self:SetSubMaterial(15, "models/unitvehiclescars/shared/windowdamage")
                self.frontdamaged = 2
            elseif self.frontdamaged < 3 and CanDamage(3) then
                self:SetBodygroup( 1, 3 )
                self:SetSubMaterial(15, "models/unitvehiclescars/shared/windowdamage1")
                local gibmodels = {
                    "models/unitvehiclescars/uv_fordexplorer/frbumper.mdl",
                }
                timer.Simple(0, function()
                    self:DetachGibs(gibmodels)
                end)
                self.frontdamaged = 3
            end
        end

        if frontlefthit then --FRONT LEFT
            if self.frontleftdamaged < 1 and CanDamage(1) then
                self:SetBodygroup( 3, 1 )
                self.frontleftdamaged = 1
            elseif self.frontleftdamaged < 2 and CanDamage(2) then
                self:SetBodygroup( 3, 2 )
                self.frontleftdamaged = 2
            elseif self.frontleftdamaged < 3 and CanDamage(3) then
                self:SetBodygroup( 3, 3 )
                local gibmodels = {
                    "models/unitvehiclescars/uv_fordexplorer/fenderleft.mdl",
                }
                timer.Simple(0, function()
                    self:DetachGibs(gibmodels)
                end)
                self.frontleftdamaged = 3
            end
        end

        if frontrighthit then --FRONT RIGHT
            if self.frontrightdamaged < 1 and CanDamage(1) then
                self:SetBodygroup( 4, 1 )
                self.frontrightdamaged = 1
            elseif self.frontrightdamaged < 2 and CanDamage(2) then
                self:SetBodygroup( 4, 2 )
                self.frontrightdamaged = 2
            elseif self.frontrightdamaged < 3 and CanDamage(3) then
                self:SetBodygroup( 4, 3 )
                local gibmodels = {
                    "models/unitvehiclescars/uv_fordexplorer/fenderright.mdl",
                }
                timer.Simple(0, function()
                    self:DetachGibs(gibmodels)
                end)
                self.frontrightdamaged = 3
            end
        end

        if rearhit then --REAR
            if self.reardamaged < 1 and CanDamage(1) then
                self:SetBodygroup( 5, 1 )
                self:SetSubMaterial(19, "models/unitvehiclescars/shared/windowdamage")
                self.reardamaged = 1
            elseif self.reardamaged < 2 and CanDamage(2) then
                self:SetBodygroup( 5, 2 )
                self:SetSubMaterial(19, "models/unitvehiclescars/shared/windowdamage1")
                self.reardamaged = 2
            elseif self.reardamaged < 3 and CanDamage(3) then
                self:SetBodygroup( 5, 3 )
                self:SetSubMaterial(19, "models/unitvehiclescars/shared/windowdamage1")
                local gibmodels = {
                    "models/unitvehiclescars/uv_fordexplorer/rebumper.mdl",
                }
                timer.Simple(0, function()
                    self:DetachGibs(gibmodels)
                end)
                self.reardamaged = 3
            elseif self.reardamaged < 4 and CanDamage(4) then
                self:SetBodygroup( 5, 4 )
                self:SetSubMaterial(19, "models/unitvehiclescars/shared/windowdamage1")
                local gibmodels = {
                    "models/unitvehiclescars/uv_fordexplorer/trunk.mdl",
                }
                timer.Simple(0, function()
                    self:DetachGibs(gibmodels)
                end)
                self.reardamaged = 4
            end
        end

        if lefthit then --LEFT
            if self.leftdamaged < 1 and CanDamage(1) then
                self:SetBodygroup( 6, 1 )
                self:SetSubMaterial(14, "models/unitvehiclescars/shared/windowdamage")
                self.leftdamaged = 1
            elseif self.leftdamaged < 2 and CanDamage(2) then
                self:SetBodygroup( 6, 1 )
                self:SetSubMaterial(14, "models/unitvehiclescars/shared/windowdamage1")
                self.leftdamaged = 2
            elseif self.leftdamaged < 3 and CanDamage(3) then
                self:SetBodygroup( 6, 2 )
                self:SetSubMaterial(14, "models/unitvehiclescars/shared/windowdamage1")
                local gibmodels = {
                    "models/unitvehiclescars/uv_fordexplorer/redoorleft.mdl",
                }
                timer.Simple(0, function()
                    self:DetachGibs(gibmodels)
                end)
                self.leftdamaged = 3
            elseif self.leftdamaged < 4 and CanDamage(4) then
                self:SetBodygroup( 6, 3 )
                self:SetSubMaterial(14, "models/unitvehiclescars/shared/windowdamage1")
                local gibmodels = {
                    "models/unitvehiclescars/uv_fordexplorer/doorleft.mdl",
                }
                timer.Simple(0, function()
                    self:DetachGibs(gibmodels)
                end)
                self.leftdamaged = 4
            end
        end

        if righthit then --RIGHT
            if self.rightdamaged < 1 and CanDamage(1) then
                self:SetBodygroup( 7, 1 )
                self:SetSubMaterial(16, "models/unitvehiclescars/shared/windowdamage")
                self.rightdamaged = 1
            elseif self.rightdamaged < 2 and CanDamage(2) then
                self:SetBodygroup( 7, 1 )
                self:SetSubMaterial(16, "models/unitvehiclescars/shared/windowdamage1")
                self.rightdamaged = 2
            elseif self.rightdamaged < 3 and CanDamage(3) then
                self:SetBodygroup( 7, 2 )
                self:SetSubMaterial(16, "models/unitvehiclescars/shared/windowdamage1")
                local gibmodels = {
                    "models/unitvehiclescars/uv_fordexplorer/redoorright.mdl",
                }
                timer.Simple(0, function()
                    self:DetachGibs(gibmodels)
                end)
                self.rightdamaged = 3
            elseif self.rightdamaged < 4 and CanDamage(4) then
                self:SetBodygroup( 7, 3 )
                self:SetSubMaterial(16, "models/unitvehiclescars/shared/windowdamage1")
                local gibmodels = {
                    "models/unitvehiclescars/uv_fordexplorer/doorright.mdl",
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

