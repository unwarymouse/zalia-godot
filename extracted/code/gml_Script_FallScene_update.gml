if (g.FallScene_timer)
{
    var _ANIM_SPEED = 3;
    var _TYPE_ = val(ds_map_find_value(global.FallScene_dm, "_Current_Type"), "1");
    var _FALL_DIR = val(ds_map_find_value(global.FallScene_dm, "_Current_Fall_Direction"), 1 << (2 * (_TYPE_ == "1")));
    var _FALL_SPEED = val(ds_map_find_value(global.FallScene_dm, "_Current_Fall_Speed"), sign_(_FALL_DIR & 5));
    if (_FALL_DIR & 3)
    {
        ds_map_set(global.FallScene_dm, "_Current_x", val(ds_map_find_value(global.FallScene_dm, "_Current_x")) + _FALL_SPEED);
    }
    if (_FALL_DIR & 12)
    {
        ds_map_set(global.FallScene_dm, "_Current_y", val(ds_map_find_value(global.FallScene_dm, "_Current_y")) + _FALL_SPEED);
    }
    var _FALL_X = val(ds_map_find_value(global.FallScene_dm, "_Current_x"));
    var _FALL_Y = val(ds_map_find_value(global.FallScene_dm, "_Current_y"));
    if (!(val(ds_map_find_value(global.FallScene_dm, "_Counter")) % _ANIM_SPEED))
    {
        var _ANIM_DIR = sign_(_FALL_DIR & 5);
        var _COUNT = val(ds_map_find_value(global.FallScene_dm, _TYPE_ + "_PI" + "_Count"), 3);
        var _idx = val(ds_map_find_value(global.FallScene_dm, "_PI_Sequence_Index"));
        _idx = (_idx + _ANIM_DIR + _COUNT) % _COUNT;
        ds_map_set(global.FallScene_dm, "_PI_Sequence_Index", _idx);
        ds_map_set(global.FallScene_dm, "_Current_PI", val(ds_map_find_value(global.FallScene_dm, _TYPE_ + "_PI" + hex_str(_idx + 1)), global.PI_GUI2));
    }
    ds_map_set(global.FallScene_dm, "_Counter", val(ds_map_find_value(global.FallScene_dm, "_Counter")) + 1);
    ds_map_set(global.FallScene_dm, "_Current_ScaleX", 1);
    if (_FALL_DIR & 12)
    {
        if (g.room_type == "A")
        {
            ds_map_set(global.FallScene_dm, "_Current_ScaleX", global.pc.xScale);
        }
        else
        {
            ds_map_set(global.FallScene_dm, "_Current_ScaleX", 1);
        }
    }
    else if (_FALL_DIR & 3)
    {
        ds_map_set(global.FallScene_dm, "_Current_ScaleX", -sign_(_FALL_SPEED));
    }
    ds_map_set(global.FallScene_dm, "_PC_can_draw", 0);
    if ((_FALL_DIR & 4 && _FALL_Y > (viewYT() + val(ds_map_find_value(global.FallScene_dm, "_Base_Y")))) || (_FALL_DIR & 1 && _FALL_X > (viewXL() + val(ds_map_find_value(global.FallScene_dm, "_Base_X")))) || (_FALL_DIR & 2 && _FALL_X < (viewXR() - val(ds_map_find_value(global.FallScene_dm, "_Base_X")))) || (_FALL_DIR & 8 && _FALL_Y < (viewYB() - val(ds_map_find_value(global.FallScene_dm, "_Base_Y")))))
    {
        ds_map_set(global.FallScene_dm, "_PC_can_draw", 1);
        var _pi = global.PI_PC1;
        if (pc_is_cucco())
        {
            switch (sign(g.spells_active & 1) + sign(f.items & 8192))
            {
                default:
                    _pi = global.PI_CUCCO1;
                    break;
                case 1:
                    _pi = global.PI_CUCCO2;
                    break;
                case 2:
                    _pi = global.PI_CUCCO3;
                    break;
            }
        }
        else
        {
            switch (sign(g.spells_active & 1) + sign(f.items & 8192))
            {
                default:
                    _pi = global.PI_PC1;
                    break;
                case 1:
                    _pi = global.PI_PC2;
                    break;
                case 2:
                    _pi = global.PI_PC3;
                    break;
            }
        }
        ds_map_set(global.FallScene_dm, "_PC_PI", _pi);
    }
}
