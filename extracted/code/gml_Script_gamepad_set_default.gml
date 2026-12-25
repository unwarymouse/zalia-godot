with (Input)
{
    GP_right = GP_right_DEFAULT;
    GP_left = GP_left_DEFAULT;
    GP_down = GP_down_DEFAULT;
    GP_up = GP_up_DEFAULT;
    GP_magic = GP_magic_DEFAULT;
    GP_pause = GP_pause_DEFAULT;
    GP_jump = GP_jump_DEFAULT;
    GP_attack = GP_attack_DEFAULT;
    GP_other1 = GP_other1_DEFAULT;
    GP_other2 = GP_other2_DEFAULT;
    GP_other3 = GP_other3_DEFAULT;
    GP_other4 = GP_other4_DEFAULT;
    GP_other5 = GP_other5_DEFAULT;
    GP_other6 = GP_other6_DEFAULT;
    if (gamepad_slot)
    {
        var _GP_NAME = gamepad_get_description(gamepad_slot);
        var _GP_NUM = ds_map_find_value(dm_UserInputConfig, _GP_NAME + "_gamepad_num");
        if (!is_undefined(_GP_NUM))
        {
            var _DATAKEY = "gamepad" + hex_str(_GP_NUM) + "_gp_";
            ds_map_set(dm_UserInputConfig, _DATAKEY + "right", GP_right);
            ds_map_set(dm_UserInputConfig, _DATAKEY + "left", GP_left);
            ds_map_set(dm_UserInputConfig, _DATAKEY + "down", GP_down);
            ds_map_set(dm_UserInputConfig, _DATAKEY + "up", GP_up);
            ds_map_set(dm_UserInputConfig, _DATAKEY + "magic", GP_magic);
            ds_map_set(dm_UserInputConfig, _DATAKEY + "pause", GP_pause);
            ds_map_set(dm_UserInputConfig, _DATAKEY + "jump", GP_jump);
            ds_map_set(dm_UserInputConfig, _DATAKEY + "attack", GP_attack);
            ds_map_set(dm_UserInputConfig, _DATAKEY + "other1", GP_other1);
            ds_map_set(dm_UserInputConfig, _DATAKEY + "other2", GP_other2);
            ds_map_set(dm_UserInputConfig, _DATAKEY + "other3", GP_other3);
            ds_map_set(dm_UserInputConfig, _DATAKEY + "other4", GP_other4);
            ds_map_set(dm_UserInputConfig, _DATAKEY + "other5", GP_other5);
            ds_map_set(dm_UserInputConfig, _DATAKEY + "other6", GP_other6);
            save_game_pref();
        }
    }
}
