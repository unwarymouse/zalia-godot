show_debug_message("TitleScreen_Create()");
set_background_color(p.C_BLK1);
depth = 0;
HOME_X = viewXC() - 128;
HOME_Y = viewYB() - 240;
HOME_Y += 16;
x = HOME_X;
y = HOME_Y;
f.quest_num = 1;
g.game_end_state = 0;
var _a = 0;
var _W = _a++;
var _b = _a++;
var _B = _a++;
var _G = _a++;
dg_STAR_SKY = ds_grid_create(25, 3);
_a = 0;
ds_grid_set(dg_STAR_SKY, _a, 0, 80);
ds_grid_set(dg_STAR_SKY, _a, 1, 0);
ds_grid_set(dg_STAR_SKY, _a, 2, _b);
_a++;
ds_grid_set(dg_STAR_SKY, _a, 0, 160);
ds_grid_set(dg_STAR_SKY, _a, 1, ds_grid_get(dg_STAR_SKY, _a - 1, 1));
ds_grid_set(dg_STAR_SKY, _a, 2, _B);
_a++;
ds_grid_set(dg_STAR_SKY, _a, 0, 32);
ds_grid_set(dg_STAR_SKY, _a, 1, ds_grid_get(dg_STAR_SKY, _a - 1, 1) + 8);
ds_grid_set(dg_STAR_SKY, _a, 2, _G);
_a++;
ds_grid_set(dg_STAR_SKY, _a, 0, 120);
ds_grid_set(dg_STAR_SKY, _a, 1, ds_grid_get(dg_STAR_SKY, _a - 1, 1));
ds_grid_set(dg_STAR_SKY, _a, 2, _W);
_a++;
ds_grid_set(dg_STAR_SKY, _a, 0, 224);
ds_grid_set(dg_STAR_SKY, _a, 1, ds_grid_get(dg_STAR_SKY, _a - 1, 1) + 8);
ds_grid_set(dg_STAR_SKY, _a, 2, _B);
_a++;
ds_grid_set(dg_STAR_SKY, _a, 0, 16);
ds_grid_set(dg_STAR_SKY, _a, 1, ds_grid_get(dg_STAR_SKY, _a - 1, 1) + 8);
ds_grid_set(dg_STAR_SKY, _a, 2, _G);
_a++;
ds_grid_set(dg_STAR_SKY, _a, 0, 64);
ds_grid_set(dg_STAR_SKY, _a, 1, ds_grid_get(dg_STAR_SKY, _a - 1, 1));
ds_grid_set(dg_STAR_SKY, _a, 2, _W);
_a++;
ds_grid_set(dg_STAR_SKY, _a, 0, 160);
ds_grid_set(dg_STAR_SKY, _a, 1, ds_grid_get(dg_STAR_SKY, _a - 1, 1));
ds_grid_set(dg_STAR_SKY, _a, 2, _B);
_a++;
ds_grid_set(dg_STAR_SKY, _a, 0, 224);
ds_grid_set(dg_STAR_SKY, _a, 1, ds_grid_get(dg_STAR_SKY, _a - 1, 1));
ds_grid_set(dg_STAR_SKY, _a, 2, _W);
_a++;
ds_grid_set(dg_STAR_SKY, _a, 0, 232);
ds_grid_set(dg_STAR_SKY, _a, 1, ds_grid_get(dg_STAR_SKY, _a - 1, 1));
ds_grid_set(dg_STAR_SKY, _a, 2, _b);
_a++;
ds_grid_set(dg_STAR_SKY, _a, 0, 120);
ds_grid_set(dg_STAR_SKY, _a, 1, ds_grid_get(dg_STAR_SKY, _a - 1, 1) + 8);
ds_grid_set(dg_STAR_SKY, _a, 2, _B);
_a++;
ds_grid_set(dg_STAR_SKY, _a, 0, 200);
ds_grid_set(dg_STAR_SKY, _a, 1, ds_grid_get(dg_STAR_SKY, _a - 1, 1));
ds_grid_set(dg_STAR_SKY, _a, 2, _G);
_a++;
ds_grid_set(dg_STAR_SKY, _a, 0, 232);
ds_grid_set(dg_STAR_SKY, _a, 1, ds_grid_get(dg_STAR_SKY, _a - 1, 1));
ds_grid_set(dg_STAR_SKY, _a, 2, _W);
_a++;
ds_grid_set(dg_STAR_SKY, _a, 0, 40);
ds_grid_set(dg_STAR_SKY, _a, 1, ds_grid_get(dg_STAR_SKY, _a - 1, 1) + 8);
ds_grid_set(dg_STAR_SKY, _a, 2, _b);
_a++;
ds_grid_set(dg_STAR_SKY, _a, 0, 216);
ds_grid_set(dg_STAR_SKY, _a, 1, ds_grid_get(dg_STAR_SKY, _a - 1, 1));
ds_grid_set(dg_STAR_SKY, _a, 2, _B);
_a++;
ds_grid_set(dg_STAR_SKY, _a, 0, 16);
ds_grid_set(dg_STAR_SKY, _a, 1, ds_grid_get(dg_STAR_SKY, _a - 1, 1) + 8);
ds_grid_set(dg_STAR_SKY, _a, 2, _G);
_a++;
ds_grid_set(dg_STAR_SKY, _a, 0, 200);
ds_grid_set(dg_STAR_SKY, _a, 1, ds_grid_get(dg_STAR_SKY, _a - 1, 1));
ds_grid_set(dg_STAR_SKY, _a, 2, _W);
_a++;
ds_grid_set(dg_STAR_SKY, _a, 0, 24);
ds_grid_set(dg_STAR_SKY, _a, 1, ds_grid_get(dg_STAR_SKY, _a - 1, 1) + 8);
ds_grid_set(dg_STAR_SKY, _a, 2, _B);
_a++;
ds_grid_set(dg_STAR_SKY, _a, 0, 168);
ds_grid_set(dg_STAR_SKY, _a, 1, ds_grid_get(dg_STAR_SKY, _a - 1, 1));
ds_grid_set(dg_STAR_SKY, _a, 2, _b);
_a++;
ds_grid_set(dg_STAR_SKY, _a, 0, 8);
ds_grid_set(dg_STAR_SKY, _a, 1, ds_grid_get(dg_STAR_SKY, _a - 1, 1) + 8);
ds_grid_set(dg_STAR_SKY, _a, 2, _G);
_a++;
ds_grid_set(dg_STAR_SKY, _a, 0, 72);
ds_grid_set(dg_STAR_SKY, _a, 1, ds_grid_get(dg_STAR_SKY, _a - 1, 1));
ds_grid_set(dg_STAR_SKY, _a, 2, _W);
_a++;
ds_grid_set(dg_STAR_SKY, _a, 0, 128);
ds_grid_set(dg_STAR_SKY, _a, 1, ds_grid_get(dg_STAR_SKY, _a - 1, 1) + 8);
ds_grid_set(dg_STAR_SKY, _a, 2, _G);
_a++;
ds_grid_set(dg_STAR_SKY, _a, 0, 160);
ds_grid_set(dg_STAR_SKY, _a, 1, ds_grid_get(dg_STAR_SKY, _a - 1, 1));
ds_grid_set(dg_STAR_SKY, _a, 2, _b);
_a++;
ds_grid_set(dg_STAR_SKY, _a, 0, 64);
ds_grid_set(dg_STAR_SKY, _a, 1, ds_grid_get(dg_STAR_SKY, _a - 1, 1) + 8);
ds_grid_set(dg_STAR_SKY, _a, 2, _b);
_a++;
ds_grid_set(dg_STAR_SKY, _a, 0, 96);
ds_grid_set(dg_STAR_SKY, _a, 1, ds_grid_get(dg_STAR_SKY, _a - 1, 1));
ds_grid_set(dg_STAR_SKY, _a, 2, _b);
dl_STAR_SKY = ds_list_create();
for (var _i = 3; _i >= 0; _i--)
{
    ds_list_set(dl_STAR_SKY, _i, -1);
}
sstar_can_draw = 1;
sstar_is_first_cycle = 1;
SSTAR_VISIBLE_DELAY = 108;
SSTAR_VISIBLE_DELAY = 364;
SSTAR_BASEX = x + 43;
SSTAR_BASEY = y + 3;
SSTAR_MOVEX = 3;
SSTAR_MOVEY = 2;
SSTAR_MAX_MOVES = 24;
sstar_moveNum = 0;
TITLE_SPR = 718;
TITLE_SPR_W = sprite_get_width(TITLE_SPR);
TITLE_SPR_H = sprite_get_height(TITLE_SPR);
TITLE_Y_START = HOME_Y + 96;
TITLE_Y_RESET = TITLE_Y_START;
title_y = TITLE_Y_START;
SCROLL1_DELAY_COUNT = 3;
SCROLL2_DELAY_COUNT = 8;
SCROLL2_DELAY = 8;
RESET_COUNT = 14;
COUNTER_START = -SCROLL1_DELAY_COUNT;
COUNTER_START = -1;
counter = COUNTER_START;
counter = 256;
cycle_num = 0;
Story_srf = 0;
Story_W = 256;
Story_H = 224;
STORY_YOFF = HOME_Y + 144;
story_y = TITLE_Y_START + STORY_YOFF;
title_y = -(story_y + Story_H);
SWORD_SPR = 719;
SWORD_SPR_X = g.rm_w_;
SWORD_SPR_Y = g.rm_h - (sprite_get_height(SWORD_SPR) >> 1) - 56;
SWORD_SPR_Y -= 4;
_a = 0;
_W = _a++;
_b = _a++;
_B = _a++;
_G = _a++;
dg_SeaSparkle = ds_grid_create(11, 3);
ds_grid_set(dg_SeaSparkle, 0, 0, 1);
ds_grid_set(dg_SeaSparkle, 0, 1, 112);
ds_grid_set(dg_SeaSparkle, 0, 2, viewYB() - 80 - 3);
ds_grid_set(dg_SeaSparkle, 1, 0, _b);
ds_grid_set(dg_SeaSparkle, 1, 1, 147);
ds_grid_set(dg_SeaSparkle, 1, 2, 3);
ds_grid_set(dg_SeaSparkle, 2, 0, _G);
ds_grid_set(dg_SeaSparkle, 2, 1, 115);
ds_grid_set(dg_SeaSparkle, 2, 2, 6);
ds_grid_set(dg_SeaSparkle, 3, 0, _b);
ds_grid_set(dg_SeaSparkle, 3, 1, 145);
ds_grid_set(dg_SeaSparkle, 3, 2, 7);
ds_grid_set(dg_SeaSparkle, 4, 0, _W);
ds_grid_set(dg_SeaSparkle, 4, 1, 139);
ds_grid_set(dg_SeaSparkle, 4, 2, 9);
ds_grid_set(dg_SeaSparkle, 5, 0, _B);
ds_grid_set(dg_SeaSparkle, 5, 1, 179);
ds_grid_set(dg_SeaSparkle, 5, 2, 9);
ds_grid_set(dg_SeaSparkle, 6, 0, _G);
ds_grid_set(dg_SeaSparkle, 6, 1, 141);
ds_grid_set(dg_SeaSparkle, 6, 2, 12);
ds_grid_set(dg_SeaSparkle, 7, 0, _b);
ds_grid_set(dg_SeaSparkle, 7, 1, 91);
ds_grid_set(dg_SeaSparkle, 7, 2, 19);
ds_grid_set(dg_SeaSparkle, 8, 0, _B);
ds_grid_set(dg_SeaSparkle, 8, 1, 75);
ds_grid_set(dg_SeaSparkle, 8, 2, 33);
ds_grid_set(dg_SeaSparkle, 9, 0, _G);
ds_grid_set(dg_SeaSparkle, 9, 1, 75);
ds_grid_set(dg_SeaSparkle, 9, 2, 36);
ds_grid_set(dg_SeaSparkle, 10, 0, _W);
ds_grid_set(dg_SeaSparkle, 10, 1, 35);
ds_grid_set(dg_SeaSparkle, 10, 2, 40);
cover_can_draw = 1;
dg_terrain_H = 4;
dg_terrain = ds_grid_create(0, dg_terrain_H);
dl_tile_layer_data = 0;
tile_clms = 0;
if (is_undefined(g.dm_tile_file) || g.dm_tile_file == -1)
{
    var _DATA = rm_get_file_data("_Title_00");
    if (!is_undefined(_DATA))
    {
        g.dm_tile_file = json_decode(_DATA);
    }
}
if (!is_undefined(g.dm_tile_file) && g.dm_tile_file != -1)
{
    var _terrain_idx = 0;
    tile_clms = val(ds_map_find_value(g.dm_tile_file, "width"));
    dl_tile_layer_data = val(ds_map_find_value(g.dm_tile_file, "layers"));
    if (dl_tile_layer_data != 0)
    {
        var _layer_count = ds_list_size(dl_tile_layer_data);
        for (var _i = 0; _i < _layer_count; _i++)
        {
            var _dm_layer_data = ds_list_find_value(dl_tile_layer_data, _i);
            var _layer_name = ds_map_find_value(_dm_layer_data, "name");
            _layer_name = string(_layer_name);
            if (string_pos("BG0", _layer_name) || string_pos("FG0", _layer_name))
            {
                _terrain_idx = ds_grid_width(dg_terrain);
                ds_grid_resize(dg_terrain, _terrain_idx + 1, dg_terrain_H);
                var _pos;
                if (string_pos("BG0", _layer_name))
                {
                    _pos = string_pos("BG0", _layer_name);
                }
                else
                {
                    _pos = string_pos("FG0", _layer_name);
                }
                var _name = string_copy(_layer_name, _pos, 4);
                var _pi = string_copy(_layer_name, _pos + string_length(_name), 2);
                _pi = str_hex(_pi);
                _pi -= (_pi > 5);
                _pi = global.PI_BGR1 + (_pi - 1);
                ds_grid_set(dg_terrain, _terrain_idx, 0, -1);
                ds_grid_set(dg_terrain, _terrain_idx, 1, _pi);
                ds_grid_set(dg_terrain, _terrain_idx, 2, _i);
            }
        }
    }
}
dg_terrain_W = ds_grid_width(dg_terrain);
set_rm_brightness(g.RM_BRIGHTNESS_MAX);
var _y = g.rm_h - viewH() - 3;
rm_set_cam_1a(g.rm_w_, _y);
set_camera_xy(g.rm_w_ - viewW_(), _y);
