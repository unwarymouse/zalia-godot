ds_list_add(dl_sprites, 193);
ds_list_add(dl_sprites, 194);
GO_init_palidx(global.PI_MOB_BLU);
GO_depth_init(259);
var _a = 1;
SUB_STATE_NEWXY = _a++;
SUB_STATE_SURFC = _a++;
SUB_STATE_MOVEX = _a++;
SUB_STATE_SBMRG = _a++;
sub_state = SUB_STATE_NEWXY;
IN_GROUND_YOFF = -4;
IN_GROUND_Y_DEF = (cam_yt_max() - 8) + 192 + IN_GROUND_YOFF;
IN_GROUND_ROW_MIN = max(cam_yt_min(), 24) >> 3;
var _YT = find_solid_point(xl, IN_GROUND_ROW_MIN << 3, 0, 1, 0, (IN_GROUND_Y_DEF - IN_GROUND_YOFF) << 12);
_YT = ((_YT >> 12) & 4088) + IN_GROUND_YOFF;
set_xlyt(id, xl, _YT);
var _val = ds_map_find_value(g.dm_rm, g.rm_name + "_Ground" + "_Row");
if (!is_undefined(_val))
{
    IN_GROUND_ROW_MIN = _val;
    set_xlyt(id, xl, (IN_GROUND_ROW_MIN << 3) + IN_GROUND_YOFF);
}
