var _TYPE = ds_map_find_value(async_load, "event_type");
var _SLOT = ds_map_find_value(async_load, "pad_index");
if (!is_undefined(_TYPE) && !is_undefined(_SLOT))
{
    switch (_TYPE)
    {
        case "gamepad discovered":
            if (gamepad_slot == -1)
            {
                gamepad_slot = _SLOT;
            }
            var gamepad_name = gamepad_get_description(_SLOT);
            show_debug_message("gamepad discovered, slot: " + string(_SLOT) + ", gamepad name: " + gamepad_name);
            gamepad_set_axis_deadzone(_SLOT, 0.5);
            gamepad_set_button_threshold(_SLOT, 0.1);
            var _num = ds_map_find_value(dm_UserInputConfig, gamepad_name + "_gamepad_num");
            if (!is_undefined(_num))
            {
                var _DATAKEY = "gamepad" + hex_str(_num) + "_gp_";
                GP_right = val(ds_map_find_value(dm_UserInputConfig, _DATAKEY + "right"), GP_right_DEFAULT);
                GP_left = val(ds_map_find_value(dm_UserInputConfig, _DATAKEY + "left"), GP_left_DEFAULT);
                GP_down = val(ds_map_find_value(dm_UserInputConfig, _DATAKEY + "down"), GP_down_DEFAULT);
                GP_up = val(ds_map_find_value(dm_UserInputConfig, _DATAKEY + "up"), GP_up_DEFAULT);
                GP_magic = val(ds_map_find_value(dm_UserInputConfig, _DATAKEY + "magic"), GP_magic_DEFAULT);
                GP_pause = val(ds_map_find_value(dm_UserInputConfig, _DATAKEY + "pause"), GP_pause_DEFAULT);
                GP_jump = val(ds_map_find_value(dm_UserInputConfig, _DATAKEY + "jump"), GP_jump_DEFAULT);
                GP_attack = val(ds_map_find_value(dm_UserInputConfig, _DATAKEY + "attack"), GP_attack_DEFAULT);
                GP_other1 = val(ds_map_find_value(dm_UserInputConfig, _DATAKEY + "other1"), GP_other1_DEFAULT);
                GP_other2 = val(ds_map_find_value(dm_UserInputConfig, _DATAKEY + "other2"), GP_other2_DEFAULT);
                GP_other3 = val(ds_map_find_value(dm_UserInputConfig, _DATAKEY + "other3"), GP_other3_DEFAULT);
                GP_other4 = val(ds_map_find_value(dm_UserInputConfig, _DATAKEY + "other4"), GP_other4_DEFAULT);
                GP_other5 = val(ds_map_find_value(dm_UserInputConfig, _DATAKEY + "other5"), GP_other5_DEFAULT);
                GP_other6 = val(ds_map_find_value(dm_UserInputConfig, _DATAKEY + "other6"), GP_other6_DEFAULT);
            }
            else
            {
                gamepad_set_default();
            }
            break;
        case "gamepad lost":
            var gamepad_name = gamepad_get_description(_SLOT);
            show_debug_message("gamepad lost, slot: " + string(_SLOT) + ", gamepad name: " + gamepad_name);
            if (gamepad_slot == _SLOT)
            {
                gamepad_slot = -1;
            }
            break;
    }
}
