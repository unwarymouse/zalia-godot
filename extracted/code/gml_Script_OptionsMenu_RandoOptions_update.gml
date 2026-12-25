var _InputConfirm_pressed = a_button_pressed || start_button_pressed;
var _InputConfirm_pressed2 = _InputConfirm_pressed || Input.pressedH;
var _SOUND1 = CURSOR_SOUND1;
var _SOUND2 = CONFIRM_SOUND1;
if (!timer)
{
    if (Backout_requested || (Rando_cursor == Rando_BACK && _InputConfirm_pressed))
    {
        aud_play_sound(BACK_SOUND1);
        timer = DURATION1;
        menu_state = menu_state_MAIN;
        exit;
    }
}
if (!timer2)
{
    if (select_button_pressed || Input.pressedV)
    {
        var _COUNT0 = val(ds_map_find_value(dm_options, "Rando_Count"));
        var _DIR = sign_(select_button_pressed || Input.Down_pressed);
        for (var _i = 0; _i < _COUNT0; _i++)
        {
            Rando_cursor += _DIR;
            Rando_cursor += _COUNT0;
            Rando_cursor %= _COUNT0;
            if (OptionsMenu_option_is_avail(menu_state_RANDO, Rando_cursor))
            {
                aud_play_sound(_SOUND1);
                break;
            }
        }
        timer2 = DURATION2;
        exit;
    }
}
switch (Rando_cursor)
{
    case Rando_MARK_ACQUIRED:
        if (timer)
        {
            break;
        }
        if (_InputConfirm_pressed2)
        {
            var _DIR = sign_(_InputConfirm_pressed || Input.Right_pressed);
            global.MarkItemLocations_state += global.MarkItemLocations_state_COUNT;
            global.MarkItemLocations_state += _DIR;
            global.MarkItemLocations_state = global.MarkItemLocations_state % global.MarkItemLocations_state_COUNT;
            save_game_pref();
            aud_play_sound(_SOUND2);
            timer = DURATION1;
        }
        break;
    case Rando_HINTS:
        if (timer)
        {
            break;
        }
        if (_InputConfirm_pressed2)
        {
            global.RandoHints_enabled = !global.RandoHints_enabled;
            save_game_pref();
            aud_play_sound(_SOUND2);
            timer = DURATION1;
        }
        break;
    case Rando_MAPS_SHOW_KEYS:
        if (timer)
        {
            break;
        }
        if (_InputConfirm_pressed2)
        {
            g.RandoKeys_MAP_items_show_keys = !g.RandoKeys_MAP_items_show_keys;
            save_game_pref();
            aud_play_sound(_SOUND2);
            timer = DURATION1;
        }
        break;
    case Rando_ENEMY_RANDO:
        if (timer)
        {
            break;
        }
        if (_InputConfirm_pressed2)
        {
            global.EnemyRando_enabled = !global.EnemyRando_enabled;
            save_game_pref();
            aud_play_sound(_SOUND2);
            timer = DURATION1;
        }
        break;
    case Rando_DUNGEON_TILESETS:
        if (timer)
        {
            break;
        }
        if (_InputConfirm_pressed2)
        {
            global.RandoDungeonTilesets_enabled = !global.RandoDungeonTilesets_enabled;
            save_game_pref();
            aud_play_sound(_SOUND2);
            timer = DURATION1;
        }
        break;
    case Rando_OW_BIOMES:
        if (timer)
        {
            break;
        }
        if (_InputConfirm_pressed2)
        {
            global.can_rando_ow_tsrc = !global.can_rando_ow_tsrc;
            save_game_pref();
            aud_play_sound(_SOUND2);
            timer = DURATION1;
        }
        break;
    case Rando_SCENES:
        if (timer)
        {
            break;
        }
        if (_InputConfirm_pressed2)
        {
            global.SceneRando_enabled = !global.SceneRando_enabled;
            save_game_pref();
            aud_play_sound(_SOUND2);
            timer = DURATION1;
        }
        break;
    case Rando_PALETTE:
        if (_InputConfirm_pressed2)
        {
            var _DIR = sign_(_InputConfirm_pressed || Input.Right_pressed);
            g.RandoPalette_state = (g.RandoPalette_state + _DIR + g.RandoPalette_STATE_COUNT) % g.RandoPalette_STATE_COUNT;
            save_game_pref();
            aud_play_sound(_SOUND2);
            timer = DURATION1;
        }
        break;
    case Rando_DUNGEONS_REQUIREMENT:
        if (_InputConfirm_pressed2)
        {
            var _val = val(ds_map_find_value(global.dm_save_file_settings, "_Crystal_Required_Count"), global.RandoDungeonRequirement_MAX);
            _val += sign_(_InputConfirm_pressed || Input.Right_pressed);
            if (_val < global.RandoDungeonRequirement_MIN)
            {
                _val = global.RandoDungeonRequirement_MAX;
            }
            else if (_val > global.RandoDungeonRequirement_MAX)
            {
                _val = global.RandoDungeonRequirement_MIN;
            }
            ds_map_set(global.dm_save_file_settings, "_Crystal_Required_Count", _val);
            set_saved_value(f.file_num, "_Save_File_Settings", json_encode(global.dm_save_file_settings));
            aud_play_sound(_SOUND2);
            timer = DURATION1;
        }
        break;
    case Rando_BACK:
        if (timer)
        {
            break;
        }
        if (_InputConfirm_pressed)
        {
            aud_play_sound(BACK_SOUND1);
            timer = DURATION1;
            menu_state = menu_state_MAIN;
        }
        break;
}
