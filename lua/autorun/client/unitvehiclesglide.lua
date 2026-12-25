local PAGES = {
    { category = "unitvehiclesglide", name = "Unit Vehicles", icon = "unitvehicles/icons/MILESTONE_OUTRUN_PURSUITS_WON.png" }
}

for _, info in ipairs( PAGES ) do
    list.Set( "GlideCategories", info.category, { name = info.name, icon = info.icon } )
end

local function Manufacturer( class, name )
    local stored = scripted_ents.GetStored( class )
    local maker = stored and stored.t and stored.t.GlideManufacturer
    if isstring( maker ) and maker ~= "" then return UVString(maker) end
    return string.match( name, "^%S+" ) or "Other"
end

local function FillPage( page, category )
    local makers = {}
    for class, data in pairs( list.Get( "GlideVehicles" ) ) do
        if data.Category == category then
            local name = data.Name or class
            local maker = Manufacturer( class, name )
            makers[maker] = makers[maker] or {}
            table.insert( makers[maker], { class = class, name = name,
                icon = data.IconOverride or "entities/" .. class .. ".png" } )
        end
    end

    for maker, cars in SortedPairs( makers ) do
        local header = vgui.Create( "ContentHeader", page )
        header:SetText( maker )
        page:Add( header )

        for _, car in SortedPairsByMemberValue( cars, "name" ) do
            spawnmenu.CreateContentIcon( "entity", page, { nicename = car.name, spawnname = car.class,
                material = car.icon } )
        end
    end
end

local function FindFolder( parent, name )
    for _, node in ipairs( parent:GetChildNodes() ) do
        if node:GetText() == name then return node end
    end
end

local function AddPage( parent, panel, info )
    local node = parent:AddNode( info.name, info.icon )
    node.DoClick = function( self )
        if not self.page then
            self.page = vgui.Create( "ContentContainer", panel )
            self.page:SetVisible( false )
            self.page:SetTriggerSpawnlistChange( false )
            FillPage( self.page, info.category )
        end
        panel:SwitchPanel( self.page )
    end
end

hook.Add( "PopulateVehicles", "UVGlidePagePopulate", function( panel, tree )
    timer.Simple( 0, function()
        if not IsValid( panel ) or not IsValid( tree ) then return end

        local glide = FindFolder( tree:Root(), "Glide" )
        if not IsValid( glide ) then return end

        for _, info in ipairs( PAGES ) do
            local plain = FindFolder( glide, info.name )
            if IsValid( plain ) then plain:Remove() end
        end

        for _, info in ipairs( PAGES ) do AddPage( glide, panel, info ) end
    end )
end )

function UVDrawCursorText(panel, text, font, x, y, color, xAlign, yAlign, outline, outlineColor, left, right)
    surface.SetFont(font)

    local textWidth = surface.GetTextSize(text)
    local availableWidth = right - left
    local drawX = x

    if textWidth > availableWidth then
        if panel:IsHovered() then
            local cursorX = panel:CursorPos()
            local centeredX = cursorX - textWidth * 0.5

            if xAlign == TEXT_ALIGN_LEFT then
                drawX = math.Clamp(centeredX, left, right - textWidth)
            else
                drawX = math.Clamp(centeredX + textWidth * 0.5, left + textWidth * 0.5, right - textWidth * 0.5)
            end
        elseif xAlign == TEXT_ALIGN_LEFT then
            drawX = left
        else
            drawX = (left + right) * 0.5
        end
    end

    local screenX, screenY = panel:LocalToScreen(left, 0)
    local _, screenBottom = panel:LocalToScreen(right, panel:GetTall())
    render.SetScissorRect(screenX, screenY, screenX + availableWidth, screenBottom, true)
    draw.SimpleTextOutlined(text, font, drawX, y, color, xAlign, yAlign, outline, outlineColor)
    render.SetScissorRect(0, 0, 0, 0, false)
end