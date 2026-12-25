GO_depth_init(-26);
other_objects_can_press = 0;
var _pi = global.PI_BGR4;
if (!is_undefined(dk_spawn))
{
    _pi = val(ds_map_find_value(g.dm_spawn, dk_spawn + "_pal_idx"), _pi);
    for (var _i = 1; _i <= 16; _i++)
    {
        var _data = ds_map_find_value(g.dm_spawn, dk_spawn + "_Data" + hex_str(_i));
        if (is_undefined(_data))
        {
            break;
        }
        if (string_pos("_Other_Objects_Can_Press", _data) != 0)
        {
            other_objects_can_press = 1;
        }
    }
}
GO_init_palidx(_pi);
facing_dir = 1;
SPR_UP = 641;
SPR_DW = 642;
pressed = 0;
complete = 0;
pressed_count = 0;
GROUND_Y = yt + 8;
GROUND_Y = get_ground_y(x, GROUND_Y, -1, GROUND_Y);
BodyHB_IDX = -1;
BodyHB_idx = BodyHB_IDX;
BodyHB_w = 12;
BodyHB_h = 3;
BodyHB_xoff = (ww - BodyHB_w) >> 1;
BodyHB_yoff = GROUND_Y - yt;
tile_change_1a(0, xl + 0, yt + 8, -1, 0, 1);
tile_change_1a(0, xl + 8, yt + 8, -1, 0, 1);
