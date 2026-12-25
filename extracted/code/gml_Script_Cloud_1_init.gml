GO_depth_init(g.DEPTH_CLOUD);
GO_init_palidx(global.PI_CLOUD_1);
var _SCENE_BGR_COLOR = p.C_BLK1;
if (g.room_type == "A")
{
    _SCENE_BGR_COLOR = val(ds_map_find_value(g.dm_rm, g.rm_name + "_BackgroundColor"), _SCENE_BGR_COLOR);
}
if (get_color_brightness(_SCENE_BGR_COLOR) < 64)
{
    palidx_permut = 5;
}
if (!is_undefined(dk_spawn))
{
    if (!is_undefined(ds_map_find_value(g.dm_rm, dk_spawn + "_Data" + "01")))
    {
        palidx_permut = ds_map_find_value(g.dm_rm, dk_spawn + "_Data" + "01");
    }
}
if (palidx_permut)
{
    var _pi = palidx_def;
    switch (palidx_permut)
    {
        case 1:
            _pi = add_pi_permut(_pi, "WBRGYKMC", "cloud permut WBRGYKMC");
            break;
        case 2:
            _pi = add_pi_permut(_pi, "RWBGMYKC", "cloud permut RWBGMYKC");
            break;
        case 3:
            _pi = add_pi_permut(_pi, "RBWGMKYC", "cloud permut RBWGMKYC");
            break;
        case 4:
            _pi = add_pi_permut(_pi, "BWRGKYMC", "cloud permut BWRGKYMC");
            break;
        case 5:
            _pi = add_pi_permut(_pi, "BRWGKMYC", "cloud permut BRWGKMYC");
            break;
    }
    GO_init_palidx(_pi);
}
scr_update = 1325;
scr_draw = 1326;
scr_inst_end = 1323;
var _val = val(ds_map_find_value(g.dm_rm, dk_spawn + "_xy"), 0);
xl = ((_val >> 0) & 255) << 3;
yt = ((_val >> 8) & 255) << 3;
DRAW_XOFF += xl;
DRAW_YOFF += yt;
DIST1 = 512;
DIST2 = 256;
DIST3 = 24;
can_move = !!g.mod_CLOUD_MOVEMENT;
hspd = -1;
COPY_COUNT = g.rm_pages_x + (g.rm_pages_x & 1);
var _DELAY_MOVE_1 = 2;
var _DELAY_MOVE_2 = 3;
var _DELAY_MOVE_3 = 4;
var _DELAY_MOVE_4 = 5;
var _DELAY_MOVE_5 = 6;
SPR_1A = 618;
SPR_2A = 619;
CLOUD_COUNT = 6;
dg_cloud = ds_grid_create(CLOUD_COUNT, 9);
var _a = 0;
ds_grid_set(dg_cloud, _a, 0, 0);
ds_grid_set(dg_cloud, _a, 1, 0);
ds_grid_set(dg_cloud, _a, 2, _DELAY_MOVE_2);
ds_grid_set(dg_cloud, _a, 3, ds_grid_get(dg_cloud, _a, 2));
ds_grid_set(dg_cloud, _a, 4, SPR_2A);
ds_grid_set(dg_cloud, _a, 5, sprite_get_width(ds_grid_get(dg_cloud, _a, 4)));
ds_grid_set(dg_cloud, _a, 6, sprite_get_height(ds_grid_get(dg_cloud, _a, 4)));
ds_grid_set(dg_cloud, _a, 7, ds_grid_get(dg_cloud, _a, 0));
ds_grid_set(dg_cloud, _a, 8, ds_grid_get(dg_cloud, _a, 1));
_a++;
ds_grid_set(dg_cloud, _a, 0, 64);
ds_grid_set(dg_cloud, _a, 1, 48);
ds_grid_set(dg_cloud, _a, 2, _DELAY_MOVE_3);
ds_grid_set(dg_cloud, _a, 3, ds_grid_get(dg_cloud, _a, 2));
ds_grid_set(dg_cloud, _a, 4, SPR_2A);
ds_grid_set(dg_cloud, _a, 5, sprite_get_width(ds_grid_get(dg_cloud, _a, 4)));
ds_grid_set(dg_cloud, _a, 6, sprite_get_height(ds_grid_get(dg_cloud, _a, 4)));
ds_grid_set(dg_cloud, _a, 7, ds_grid_get(dg_cloud, _a, 0));
ds_grid_set(dg_cloud, _a, 8, ds_grid_get(dg_cloud, _a, 1));
_a++;
ds_grid_set(dg_cloud, _a, 0, 96);
ds_grid_set(dg_cloud, _a, 1, 80);
ds_grid_set(dg_cloud, _a, 2, _DELAY_MOVE_2);
ds_grid_set(dg_cloud, _a, 3, ds_grid_get(dg_cloud, _a, 2));
ds_grid_set(dg_cloud, _a, 4, SPR_1A);
ds_grid_set(dg_cloud, _a, 5, sprite_get_width(ds_grid_get(dg_cloud, _a, 4)));
ds_grid_set(dg_cloud, _a, 6, sprite_get_height(ds_grid_get(dg_cloud, _a, 4)));
ds_grid_set(dg_cloud, _a, 7, ds_grid_get(dg_cloud, _a, 0));
ds_grid_set(dg_cloud, _a, 8, ds_grid_get(dg_cloud, _a, 1));
_a++;
ds_grid_set(dg_cloud, _a, 0, 224);
ds_grid_set(dg_cloud, _a, 1, 64);
ds_grid_set(dg_cloud, _a, 2, _DELAY_MOVE_1);
ds_grid_set(dg_cloud, _a, 3, ds_grid_get(dg_cloud, _a, 2));
ds_grid_set(dg_cloud, _a, 4, SPR_2A);
ds_grid_set(dg_cloud, _a, 5, sprite_get_width(ds_grid_get(dg_cloud, _a, 4)));
ds_grid_set(dg_cloud, _a, 6, sprite_get_height(ds_grid_get(dg_cloud, _a, 4)));
ds_grid_set(dg_cloud, _a, 7, ds_grid_get(dg_cloud, _a, 0));
ds_grid_set(dg_cloud, _a, 8, ds_grid_get(dg_cloud, _a, 1));
_a++;
ds_grid_set(dg_cloud, _a, 0, 320);
ds_grid_set(dg_cloud, _a, 1, 32);
ds_grid_set(dg_cloud, _a, 2, _DELAY_MOVE_3);
ds_grid_set(dg_cloud, _a, 3, ds_grid_get(dg_cloud, _a, 2));
ds_grid_set(dg_cloud, _a, 4, SPR_1A);
ds_grid_set(dg_cloud, _a, 5, sprite_get_width(ds_grid_get(dg_cloud, _a, 4)));
ds_grid_set(dg_cloud, _a, 6, sprite_get_height(ds_grid_get(dg_cloud, _a, 4)));
ds_grid_set(dg_cloud, _a, 7, ds_grid_get(dg_cloud, _a, 0));
ds_grid_set(dg_cloud, _a, 8, ds_grid_get(dg_cloud, _a, 1));
_a++;
ds_grid_set(dg_cloud, _a, 0, 448);
ds_grid_set(dg_cloud, _a, 1, 96);
ds_grid_set(dg_cloud, _a, 2, _DELAY_MOVE_1);
ds_grid_set(dg_cloud, _a, 3, ds_grid_get(dg_cloud, _a, 2));
ds_grid_set(dg_cloud, _a, 4, SPR_2A);
ds_grid_set(dg_cloud, _a, 5, sprite_get_width(ds_grid_get(dg_cloud, _a, 4)));
ds_grid_set(dg_cloud, _a, 6, sprite_get_height(ds_grid_get(dg_cloud, _a, 4)));
ds_grid_set(dg_cloud, _a, 7, ds_grid_get(dg_cloud, _a, 0));
ds_grid_set(dg_cloud, _a, 8, ds_grid_get(dg_cloud, _a, 1));
CloudArea_W = DIST1;
CloudArea_H = 0;
CloudArea_XL = 0;
CloudArea_XR = CloudArea_XL + CloudArea_W;
CloudArea_YT = g.rm_h;
CloudArea_YB = 0;
for (var _i = 0; _i < CLOUD_COUNT; _i++)
{
    if (CloudArea_YT > ds_grid_get(dg_cloud, _i, 1))
    {
        CloudArea_YT = ds_grid_get(dg_cloud, _i, 1);
    }
    if (CloudArea_YB < (ds_grid_get(dg_cloud, _i, 1) + ds_grid_get(dg_cloud, _i, 6)))
    {
        CloudArea_YB = ds_grid_get(dg_cloud, _i, 1) + ds_grid_get(dg_cloud, _i, 6);
    }
}
CloudArea_H = CloudArea_YB - CloudArea_YT;
CloudArea_YT = ((g.rm_pages_y - 1) << 8) + (CloudArea_YT & 255);
CloudArea_YB = CloudArea_YT + CloudArea_H;
