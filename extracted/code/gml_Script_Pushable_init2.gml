can_draw_self_exception = 1;
switch (ver)
{
    default:
        GO_sprite_init(g.Pushable_SPR1);
        break;
    case 1:
        GO_sprite_init(g.Pushable_SPR1);
        break;
    case 2:
        GO_sprite_init(g.Pushable_SPR1);
        break;
    case 3:
        GO_sprite_init(g.Pushable_SPR2);
        break;
}
var _pi = global.PI_BGR4;
if (!is_undefined(dk_spawn))
{
    var _val = val(ds_map_find_value(g.dm_spawn, dk_spawn + "_pal_idx"), -1);
    if (_val)
    {
        _pi = _val;
    }
}
GO_init_palidx(_pi);
var _PAL = build_pal(16569540, 6579300, p.C_BLK1, p.C_BLK1, -2, -2, -2, -2);
var _LEN = string_length(_PAL);
change_pal(strReplaceAt(p.pal_rm_new, get_pal_pos(palidx + 1) - _LEN, _LEN, _PAL));
spawn_xl = (spawn_xl >> 3) << 3;
set_xlyt(id, spawn_xl, spawn_yt);
if (!is_undefined(dk_spawn))
{
    var _XL = ds_map_find_value(f.dm_quests, dk_spawn + "_XL");
    var _YT = ds_map_find_value(f.dm_quests, dk_spawn + "_YT");
    if (!is_undefined(_XL) && !is_undefined(_YT))
    {
        _XL = (_XL >> 3) << 3;
        ds_map_set(f.dm_quests, dk_spawn + "_XL", _XL);
        ds_map_set(f.dm_quests, dk_spawn + "_YT", _YT);
        set_xlyt(id, _XL, _YT);
    }
}
if (!is_undefined(dk_spawn))
{
    ds_map_set(f.dm_quests, dk_spawn + "_Rm", g.rm_name);
    ds_map_set(f.dm_quests, dk_spawn + "_XL", xl);
    ds_map_set(f.dm_quests, dk_spawn + "_YT", yt);
}
Y_DESPAWN = cam_yb_max() + 24;
switch (ver)
{
    case 1:
        break;
    case 2:
        if (yt >= Y_DESPAWN)
        {
            instance_destroy();
            exit;
        }
        break;
    case 3:
        break;
}
switch (hh >> 3)
{
    case 4:
        CS_OFF_IDX = 8;
        break;
    case 5:
        CS_OFF_IDX = 24;
        break;
    case 6:
        CS_OFF_IDX = 23;
        break;
}
cs_off_idx = CS_OFF_IDX;
facing_dir = 1;
BodyHB_w = ww;
BodyHB_h = hh;
BodyHB_xoff = -sprite_index_xoff;
BodyHB_yoff = -sprite_index_yoff;
if (isVal(sprite_index, 594, 595, 598, 599, 601, 602))
{
    if (sprite_index == spr_Statue_5a)
    {
        BodyHB_yoff += 1;
    }
    else
    {
        BodyHB_yoff += 3;
    }
}
solid_type = 1;
add_to_solid_inst_list(id);
vspd_grav = 4;
VSPD_MAX = 112;
TERMINAL_VELOCITY = 112;
PUSH_DUR = 22;
push_counter = 0;
moving_dir = 0;
MOVE_DIST1 = 16;
HSPD1 = 8;
home_xl = xl;
