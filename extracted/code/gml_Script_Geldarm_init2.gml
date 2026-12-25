if (!is_undefined(dk_spawn) && !is_undefined(ds_map_find_value(f.dm_rando, "_Randomize_Enemy_Spawn" + dk_spawn + "_Spawn" + "_Datakey" + "_Randomized")))
{
    GO_depth_init(177);
}
else
{
    GO_depth_init(241);
}
if (g.dungeon_num)
{
    var _i = ds_list_size(g.dl_TILE_DEPTH_NAMES) - 1;
    while (_i >= 0)
    {
        var _dk = ds_list_find_value(g.dl_TILE_DEPTH_NAMES, _i);
        var _depth = ds_map_find_value(g.dm_TILE_DEPTH, _dk);
        var _layer_name = ds_map_find_value(g.dm_tile_file, _dk + "_Depth" + "_Layer" + "_Name");
        if (!is_undefined(_depth) && !is_undefined(_layer_name) && string_pos("PILLAR", _layer_name))
        {
            GO_depth_init(_depth - 1);
            break;
        }
        _i--;
    }
}
SEGMENT_SPR = 162;
HEAD_SPR = 160;
ds_list_set(dl_sprites, 0, 529);
var _val = color_str(p.C_BLK1);
var _pos = string_pos("B", global.PAL_BASE_COLOR_ORDER) - 1;
_pos *= global.PAL_CHAR_PER_COLOR;
_pos += get_pal_pos(palidx_def);
change_pal(strReplaceAt(p.pal_rm_new, _pos, string_length(_val), _val));
SEGMENTS = 5;
SEGMENTS = 4 + (rand() & 3) + (update_idx & 1);
HEAD_DRAW_YOFF = 0;
SEGMENT_OVERLAP = 3;
var _SEGMENT_H = sprite_get_height(SEGMENT_SPR);
var _HEIGHT_MAX = (SEGMENTS * _SEGMENT_H) + _SEGMENT_H;
_HEIGHT_MAX -= (SEGMENTS * SEGMENT_OVERLAP);
_HEIGHT_MAX--;
GROUND_Y = spawn_yt + hh;
GROUND_Y = get_ground_y(x, GROUND_Y - 8, 1, GROUND_Y, 3);
set_xlyt(id, xl, GROUND_Y - _HEIGHT_MAX);
facing_dir = dir_to_pc_1();
isIdle = 1;
MIN_Y = yt;
MAX_Y = MIN_Y + (_HEIGHT_MAX - _SEGMENT_H);
DIFF_DW = 1;
DIFF_UP = -2;
scrunch_dir = 0;
sway_dir = -1;
xScale = -1;
addOneY_cnt = 0;
segmentYOff = 0;
canDraw_segments = 1;
canDrawScrunchHB = 1;
SCRUNCH_W = 8;
scrunch_h = 0;
scrunchX1 = 0;
scrunchY1 = 0;
Geldarm_update_scrunchHB();
