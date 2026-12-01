dofile("data/scripts/lib/utilities.lua")
dofile( "data/scripts/perks/perk.lua" )

-- player.png frames have 2px of extra room at the back (so kicks and hair are never cut off),
-- so the sprite origin moves 2px right; the bottom fix (offset_y 15) is the same as before
local SUN_OFFSET_X = 8
local SUN_OFFSET_Y = 15

local function set_sprite_offsets( player_entity )
	local comps = EntityGetComponentIncludingDisabled( player_entity, "SpriteComponent" ) or {}
	for i,comp in ipairs( comps ) do
		if ComponentGetValue2( comp, "image_file" ) == "data/enemies_gfx/player.xml" then
			ComponentSetValue2( comp, "offset_x", SUN_OFFSET_X )
			ComponentSetValue2( comp, "offset_y", SUN_OFFSET_Y )
		end
	end
end

-- Sun has no cape
local function remove_cape( player_entity )
	local children = EntityGetAllChildren( player_entity ) or {}
	for i,child in ipairs( children ) do
		if EntityGetName( child ) == "cape" then
			EntityKill( child )
		end
	end
end

-- three physics hair strands stacked down the back edge of her hair, longest on top:
-- hair_long and hair_medium (1px lower) hang from the "hair" hotspot, hair_short from the (now unused) cape hotspot 1px below that
local function add_hair( player_entity )
	EntityAddComponent( player_entity, "HotspotComponent",
	{
		_tags = "sun_hair_root",
		sprite_hotspot_name = "hair",
	} )
	local x, y = EntityGetTransform( player_entity )
	for i,strand in ipairs( { "hair_long", "hair_medium", "hair_short" } ) do
		local hair = EntityLoad( "mods/Sun/files/entities/hair/" .. strand .. ".xml", x, y )
		EntityAddChild( player_entity, hair )
	end
end

-- starting perk (mod setting "Start with Vampirism", on by default)
local function give_vampirism( player_entity )
	if ModSettingGet( "Sun.VAMPIRISM_START" ) == false then return end
	local x, y = EntityGetTransform( player_entity )
	local perk = perk_spawn( x, y - 8, "VAMPIRISM" )
	if perk ~= nil then
		perk_pickup( perk, player_entity, nil, false, false )
	end
end

function OnPlayerSpawned( player_entity )

	if tonumber(StatsGetValue("playtime")) < 1 then
		-- Random starting loadouts compatibility fix, basically just setting several file paths back to default
		if ModIsEnabled("starting_loadouts") then
			ComponentSetValue( EntityGetFirstComponent( player_entity, "SpriteComponent" ), "image_file", "data/enemies_gfx/player.xml" )
			ComponentSetValue( EntityGetFirstComponent( player_entity, "DamageModelComponent" ), "ragdoll_filenames_file", "data/ragdolls/player/filenames.txt" )
			-- For the arm simply setting the path isn't enough, we need to kill it and load it again
			local plyrChildEnt = EntityGetAllChildren( player_entity )
			if ( plyrChildEnt ~= nil ) then
				for i,chldEntity in ipairs( plyrChildEnt ) do
					local childName = EntityGetName( chldEntity)
					if ( childName == "arm_r" ) then
						EntityKill( chldEntity )
						arm_entity = EntityLoad( "mods/Sun/files/entities/player_arm.xml")
						EntityAddChild( player_entity, arm_entity )
						break
					end
				end
			end
		end

		set_sprite_offsets( player_entity )
		remove_cape( player_entity )
		add_hair( player_entity )
		give_vampirism( player_entity )
	end
end
