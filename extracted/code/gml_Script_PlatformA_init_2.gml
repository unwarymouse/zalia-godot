BodyHB_idx = -1;
ds_grid_set(dg_path, 0, 1, x);
ds_grid_set(dg_path, 0, 2, y);
var _path = "00";
var _start = 0;
var _width = ww;
if (!is_undefined(dk_spawn))
{
    path_dir = sign(val(ds_map_find_value(g.dm_spawn, dk_spawn + "_Direction")));
    if (!is_undefined(ds_map_find_value(g.dm_spawn, dk_spawn + "_Path")))
    {
        _path = ds_map_find_value(g.dm_spawn, dk_spawn + "_Path");
    }
    if (!is_undefined(ds_map_find_value(g.dm_spawn, dk_spawn + "_Start")))
    {
        _start = val(ds_map_find_value(g.dm_spawn, dk_spawn + "_Start"));
    }
    if (!is_undefined(ds_map_find_value(g.dm_spawn, dk_spawn + "_HSPD")))
    {
        hspd1 = val(ds_map_find_value(g.dm_spawn, dk_spawn + "_HSPD"));
    }
    if (!is_undefined(ds_map_find_value(g.dm_spawn, dk_spawn + "_VSPD")))
    {
        vspd1 = val(ds_map_find_value(g.dm_spawn, dk_spawn + "_VSPD"));
    }
    if (!is_undefined(ds_map_find_value(g.dm_spawn, dk_spawn + "_Width")))
    {
        _width = val(ds_map_find_value(g.dm_spawn, dk_spawn + "_Width"));
    }
}
Body_mid_segments = _width >> 3;
Body_mid_segments -= 2;
Body_mid_segments = max(0, Body_mid_segments);
ww = 16 + (Body_mid_segments << 3);
ww_ = ww >> 1;
hh = 8;
hh_ = hh >> 1;
sprite_index_xoff = ww_;
sprite_index_yoff = hh_;
scr_init3 = 1136;
BodyHB_w = ww;
BodyHB_h = hh;
switch (ver)
{
    case 1:
        path_dir = sign_(path_dir);
        var _COUNT = string_length(_path) >> 3;
        ds_grid_resize(dg_path, _COUNT, ds_grid_height(dg_path));
        ds_grid_clear(dg_path, 0);
        var _i = _COUNT - 1;
        while (_i >= 0)
        {
            ds_grid_set(dg_path, _i, 1, str_hex(string_copy(_path, (_i << 3) + 5, 4)));
            ds_grid_set(dg_path, _i, 2, str_hex(string_copy(_path, (_i << 3) + 1, 4)));
            ds_grid_set(dg_path, _i, 1, ds_grid_get(dg_path, _i, 1) + ww_);
            ds_grid_set(dg_path, _i, 2, ds_grid_get(dg_path, _i, 2) + hh_);
            _i--;
        }
        _start = clamp(_start, -1, _COUNT - 1);
        if (_start + 1)
        {
            location_a = _start;
            location_b = location_a;
        }
        if (_COUNT > 1)
        {
            if (!inRange(location_a + path_dir, 0, _COUNT - 1))
            {
                path_dir = -path_dir;
            }
            location_b = location_a + path_dir;
        }
        set_xy(id, ds_grid_get(dg_path, location_a, 1), ds_grid_get(dg_path, location_a, 2));
        timer = DELAY1_DUR;
        break;
    case 2:
        ds_grid_resize(dg_path, 2, ds_grid_height(dg_path));
        ds_grid_clear(dg_path, 0);
        location_a = 0;
        location_b = location_a + 1;
        spawn_xl = (spawn_xl << 3) - (ww >> 1);
        spawn_yt = (spawn_yt << 3) - (hh >> 1);
        set_xlyt(id, spawn_xl, spawn_yt);
        ds_grid_set(dg_path, location_a, 1, x);
        ds_grid_set(dg_path, location_a, 2, y);
        radius = str_hex(_path) << 3;
        angle = _start % 360;
        set_xy_len_ang(id, ds_grid_get(dg_path, location_a, 1), ds_grid_get(dg_path, location_a, 2), radius, angle);
        ds_grid_set(dg_path, location_b, 1, x);
        ds_grid_set(dg_path, location_b, 2, y);
        REV_DUR = 3 * (radius >> 5);
        rev_dur = REV_DUR;
        SPEED1 = 360 / rev_dur / room_speed;
        speed1 = SPEED1;
        break;
}
BodyHB_xl = x - (BodyHB_w >> 1);
BodyHB_xr = BodyHB_xl + BodyHB_w;
BodyHB_yt = y - (BodyHB_h >> 1);
BodyHB_yb = BodyHB_yt + BodyHB_h;
