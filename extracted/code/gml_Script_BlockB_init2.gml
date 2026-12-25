set_xlyt(id, round8(xl), round8(yt));
GO_sprite_init(555);
can_draw_self_exception = 1;
Chain_hang = 0;
Chain_connected = 1;
Chain_connected_prev = Chain_connected;
Chain_can_draw = 0;
Chain_PI = global.PI_BGR4;
ChainLink_W = 8;
ChainLink_H = 8;
Chain_XL = x - (ChainLink_W >> 1);
var _val = (cam_yt_min() div 8) - 1;
_val = find_row_solid(3, x >> 3, yt >> 3, -1, 0, _val);
Chain_YT = _val * 8;
ChainLink_COUNT = max(0, (yt - Chain_YT) div ChainLink_H);
ChainLink_surf = -1;
GO_init_palidx(global.PI_BGR4);
if (!is_undefined(dk_spawn))
{
    GO_init_palidx(val(ds_map_find_value(g.dm_spawn, dk_spawn + "_pal_idx"), palidx));
    for (var _i = 1; _i <= 16; _i++)
    {
        var _data = ds_map_find_value(g.dm_spawn, dk_spawn + "_Data" + hex_str(_i));
        if (is_undefined(_data))
        {
            break;
        }
        if (string_pos("_ChainHang", _data))
        {
            Chain_hang = ChainLink_COUNT > 0;
        }
    }
}
GO_depth_init(127);
facing_dir = 1;
hspd = 0;
VSPD_MAX = 80;
vspd_grav = 2;
vspd = 0;
BODY_HB_IDX1 = 1;
BODY_HB_IDX2 = 102;
BodyHB_idx = BODY_HB_IDX2;
Fall_delay_DURATION = 3;
Fall_delay_timer = 0;
solid_type = 1;
add_to_solid_inst_list(id);
TID_HIDDEN = 1;
for (var _i = 0; _i < 4; _i++)
{
    var _x = xl + ((_i & 1) << 3);
    var _y = yt + ((_i > 1) << 3);
    tile_change_1a(0, _x, _y, -1, 0, 1);
}
