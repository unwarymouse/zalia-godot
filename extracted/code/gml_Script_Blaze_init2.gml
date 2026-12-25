switch (ver)
{
    case 1:
        GO_sprite_init(365);
        HostileFire_init_1(global.PI_MOB_RED);
        hspd = 0;
        break;
    case 2:
        GO_sprite_init(365);
        HostileFire_init_1(global.PI_MOB_ORG);
        abilities |= 8;
        SPR_KID = 592;
        DUR_KID = 64;
        KID_CUE1 = (DUR_KID >> 3) * 3;
        dg_kids = ds_grid_create(3, 3);
        break;
    case 3:
        GO_sprite_init(566);
        break;
    case 4:
        GO_sprite_init(365);
        break;
    case 5:
        GO_sprite_init(593);
        break;
    case 6:
        size = 2;
        var _spawn_datakey = dk_spawn;
        if (!is_undefined(dk_spawn))
        {
            _spawn_datakey = val(ds_map_find_value(f.dm_rando, "_Randomize_Enemy_Spawn" + dk_spawn + "_Spawn" + "_Datakey" + "_Randomized"), dk_spawn);
        }
        if (!is_undefined(_spawn_datakey))
        {
            for (var _i = 1; _i <= 15; _i++)
            {
                var _val = val(ds_map_find_value(g.dm_spawn, _spawn_datakey + "_Data" + hex_str(_i)));
                if (is_string(_val))
                {
                    var _pos = string_pos("_Size", _val);
                    if (_pos)
                    {
                        _pos += string_length("_Size");
                        _val = string_copy(_val, _pos, string_length(_val) - (_pos - 1));
                        size = str_hex(_val);
                        break;
                    }
                }
            }
        }
        size = clamp(size, 1, 3);
        switch (size)
        {
            case 1:
                GO_sprite_init(593);
                BodyHB_IDX = 86;
                break;
            case 2:
                GO_sprite_init(365);
                BodyHB_IDX = 48;
                break;
            case 3:
                GO_sprite_init(566);
                BodyHB_IDX = 1;
                break;
        }
        set_xlyt(id, spawn_xl, spawn_yt);
        GO_depth_init(177);
        BodyHB_idx = BodyHB_IDX;
        hspd = 0;
        ATTACK_LEVEL = 0;
        attack_level = ATTACK_LEVEL;
        break;
}
if (ver == 3 || ver == 4 || ver == 5)
{
    ANIM_SPEED = 8;
    hspd = 0;
    vspd = 0;
    set_xlyt(id, spawn_xl, spawn_yt);
}
DRAW_YOFF = 0;
DRAW_CUE1 = (DUR_FADE1 >> 3) * 3;
can_leave_kid = variable_instance_exists(id, "dg_kids");
