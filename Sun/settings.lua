dofile("data/scripts/lib/mod_settings.lua") -- see this file for documentation on some of the features.

-- Use ModSettingGet() in the game to query settings.
-- MOD_SETTING_SCOPE_NEW_GAME: a change takes effect when the next run starts.

local mod_id = "Sun" -- This should match the name of your mod's folder.
mod_settings_version = 1
mod_settings =
{
	{
		id = "VAMPIRISM_START",
		ui_name = "Start with Vampirism",
		ui_description = "Sun starts every new run with the Vampirism perk.",
		value_default = true,
		scope = MOD_SETTING_SCOPE_NEW_GAME,
	},
}

function ModSettingsUpdate( init_scope )
	local old_version = mod_settings_get_version( mod_id )
	mod_settings_update( mod_id, mod_settings, init_scope )
end

function ModSettingsGuiCount()
	return mod_settings_gui_count( mod_id, mod_settings )
end

function ModSettingsGui( gui, in_main_menu )
	mod_settings_gui( mod_id, mod_settings, gui, in_main_menu )
end
