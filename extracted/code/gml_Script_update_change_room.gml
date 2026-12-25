var _EXITING_RM = is_exiting_rm();
var _EXITING_OW = is_exiting_ow();
var _RETURN = ChangeRoom_timer > 0 || _EXITING_RM || _EXITING_OW;
if (ChangeRoom_timer <= 0)
{
    if (_EXITING_RM)
    {
        leave_rm_x = global.pc.xl;
        leave_rm_y = global.pc.yt;
        set_go_can_draw_self(0);
    }
    if (_EXITING_RM || _EXITING_OW)
    {
        var _C1 = qual_fall_scene();
        if (_C1)
        {
            ChangeRoom_timer = ChangeRoom_LEAVE_DURATION2;
        }
        else
        {
            ChangeRoom_timer = ChangeRoom_LEAVE_DURATION1;
        }
        if (!_C1)
        {
            if (_EXITING_OW)
            {
                if (!is_undefined(global.OVERWORLD.enc_reen) || !is_undefined(ds_map_find_value(global.OVERWORLD.dm, hex_str(global.OVERWORLD.pcrc) + "_Special" + "_Encounter")))
                {
                    Audio.encounter_sound_inst = aud_play_sound(get_audio_theme_track("_Encounter_Enter"));
                }
            }
            else if (_EXITING_RM)
            {
                if (rm_get_encounter_types(rm_name))
                {
                    Audio.encounter_sound_inst = aud_play_sound(get_audio_theme_track("_Encounter_Leave"));
                }
            }
        }
    }
}
if (ChangeRoom_timer <= 0)
{
    ChangeRoom_timer = 0;
    return _RETURN;
}
if (FallScene_timer)
{
    FallScene_timer--;
}
ChangeRoom_timer -= (1 * global.delta_multiplier);
if (ChangeRoom_timer <= 0)
{
    ChangeRoom_timer = 0;
    if (_EXITING_RM || _EXITING_OW)
    {
        if (qual_fall_scene())
        {
            ChangeRoom_timer = FallScene_DURATION1;
            FallScene_timer = floor(ChangeRoom_timer) + 1;
            var _FALL_DIR = get_fall_scene_type();
            var _DIR = sign_(_FALL_DIR & 5);
            var _TYPE_ = string(1 + ((_FALL_DIR & 3) != 0));
            var _FALL_SPEED = val(ds_map_find_value(global.FallScene_dm, "_Current_Fall_Speed"), 1) * _DIR;
            var _Image_W = val(ds_map_find_value(global.FallScene_dm, _TYPE_ + "_Image" + "_Width"));
            var _Image_H = val(ds_map_find_value(global.FallScene_dm, _TYPE_ + "_Image" + "_Height"));
            ds_map_set(global.FallScene_dm, "_Counter", 1);
            ds_map_set(global.FallScene_dm, "_Current_Type", _TYPE_);
            ds_map_set(global.FallScene_dm, "_Current_Fall_Direction", _FALL_DIR);
            ds_map_set(global.FallScene_dm, "_Current_Fall_Speed", _FALL_SPEED);
            ds_map_set(global.FallScene_dm, "_Current_x", viewXC());
            ds_map_set(global.FallScene_dm, "_Current_y", viewYC());
            if (_FALL_DIR & 3)
            {
                if (_DIR)
                {
                    ds_map_set(global.FallScene_dm, "_Current_x", viewXL());
                }
                else
                {
                    ds_map_set(global.FallScene_dm, "_Current_x", viewXR());
                }
                ds_map_set(global.FallScene_dm, "_Current_x", ds_map_find_value(global.FallScene_dm, "_Current_x") + (val(ds_map_find_value(global.FallScene_dm, "_Base_X")) * _DIR));
                ds_map_set(global.FallScene_dm, "_Current_x", ds_map_find_value(global.FallScene_dm, "_Current_x") - _FALL_SPEED);
            }
            else if (_FALL_DIR & 12)
            {
                if (_DIR)
                {
                    ds_map_set(global.FallScene_dm, "_Current_y", viewYT());
                }
                else
                {
                    ds_map_set(global.FallScene_dm, "_Current_y", viewYB());
                }
                ds_map_set(global.FallScene_dm, "_Current_y", ds_map_find_value(global.FallScene_dm, "_Current_y") + (val(ds_map_find_value(global.FallScene_dm, "_Base_Y")) * _DIR));
                ds_map_set(global.FallScene_dm, "_Current_y", ds_map_find_value(global.FallScene_dm, "_Current_y") - _FALL_SPEED);
            }
            var _dk0 = "_Current_Image";
            var _dk1 = _TYPE_ + "_Image";
            if (!surface_exists(val(ds_map_find_value(global.FallScene_dm, _dk0), -1)))
            {
                ds_map_set(global.FallScene_dm, _dk0, surface_create(_Image_W, _Image_H));
            }
            if (surface_exists(val(ds_map_find_value(global.FallScene_dm, _dk1), -1)))
            {
                surface_copy(ds_map_find_value(global.FallScene_dm, _dk0), 0, 0, ds_map_find_value(global.FallScene_dm, _dk1));
            }
            ds_map_set(global.FallScene_dm, "_Current_Image_Width", surface_get_width(ds_map_find_value(global.FallScene_dm, _dk0)));
            ds_map_set(global.FallScene_dm, "_Current_Image_Height", surface_get_height(ds_map_find_value(global.FallScene_dm, _dk0)));
            _dk0 = _TYPE_ + "_PI";
            _dk0 += hex_str(val(ds_map_find_value(global.FallScene_dm, "_PI_Sequence_Index")) + 1);
            ds_map_set(global.FallScene_dm, "_Current_PI", val(ds_map_find_value(global.FallScene_dm, _dk0), global.PI_GUI2));
            var _PARENT_PI = val(ds_map_find_value(global.FallScene_dm, _dk0 + "_Parent"), global.PI_GUI2);
            var _PALETTE = val(ds_map_find_value(global.FallScene_dm, _TYPE_ + "_Palette"), p.PAL_GUI2);
            change_pal(strReplaceAt(p.pal_rm_new, get_pal_pos(_PARENT_PI), string_length(_PALETTE), _PALETTE));
            global.BackgroundColor_scene = p.C_BLK1;
            tile_delete_all();
            audio_group_stop_all(1);
            Audio.can_play_mus_rm_body = 0;
            Audio.can_play_boss_music = 0;
            aud_play_sound(get_audio_theme_track("_FallScene_Sound"));
        }
        else
        {
            ChangeRoom_timer = ChangeRoom_ENTER_DURATION1;
            update_change_room_1a();
        }
    }
    else
    {
        FallScene_timer = FallScene_INACTIVE;
        ChangeRoom_timer = 0;
        if (room_type == "A")
        {
            counter1 = 38;
        }
        Audio.can_play_mus_rm_body = 1;
        show_debug_message("update_change_room(). FINISHED CHANGING ROOMS");
    }
}
return _RETURN;
