var _type = 0;
var _ts_nums = 0;
dg_XY_TS = ds_grid_create(4, 2);
var _dk = "_Drop_Spawner" + g.rm_name;
var _tileset = ds_map_find_value(global.DropSpawner_dm, _dk + "_Tileset_");
if (!is_undefined(_tileset))
{
    TILESET = _tileset;
    var _tsrc = val(ds_map_find_value(global.DropSpawner_dm, _dk + "_TSRC" + "A"));
    ds_grid_set(dg_XY_TS, 0, 0, ((_tsrc >> 0) & 15) << 3);
    ds_grid_set(dg_XY_TS, 0, 1, ((_tsrc >> 4) & 15) << 3);
    _tsrc = val(ds_map_find_value(global.DropSpawner_dm, _dk + "_TSRC" + "9"));
    ds_grid_set(dg_XY_TS, 1, 0, ((_tsrc >> 0) & 15) << 3);
    ds_grid_set(dg_XY_TS, 1, 1, ((_tsrc >> 4) & 15) << 3);
    _tsrc = val(ds_map_find_value(global.DropSpawner_dm, _dk + "_TSRC" + "6"));
    ds_grid_set(dg_XY_TS, 2, 0, ((_tsrc >> 0) & 15) << 3);
    ds_grid_set(dg_XY_TS, 2, 1, ((_tsrc >> 4) & 15) << 3);
    _tsrc = val(ds_map_find_value(global.DropSpawner_dm, _dk + "_TSRC" + "5"));
    ds_grid_set(dg_XY_TS, 3, 0, ((_tsrc >> 0) & 15) << 3);
    ds_grid_set(dg_XY_TS, 3, 1, ((_tsrc >> 4) & 15) << 3);
}
else
{
    _ts_nums = 3772903665;
    if (ds_grid_get(global.dg_solid, xl >> 3, (yt >> 3) - 1) || ds_grid_get(global.dg_solid, (xl >> 3) + 1, (yt >> 3) - 1))
    {
        _ts_nums &= 65535;
        _ts_nums |= 3806527488;
    }
    if (g.dungeon_num && g.dungeon_num < 8)
    {
        var _DUNGEON_NUM = val(ds_map_find_value(f.dm_rando, g.rm_name + "_Dungeon" + "_Num"), g.dungeon_num);
        switch (_DUNGEON_NUM)
        {
            default:
                _tileset = 15;
                break;
            case 1:
                _tileset = 15;
                break;
            case 2:
                _tileset = 16;
                break;
            case 3:
                _tileset = 17;
                break;
            case 4:
                _tileset = 18;
                break;
            case 5:
                _tileset = 19;
                break;
            case 6:
                _tileset = 20;
                break;
            case 7:
                _tileset = 21;
                break;
        }
        if (global.RandoDungeonTilesets_enabled)
        {
            _tileset = val(ds_map_find_value(f.dm_rando, "_Rando_Tileset_" + background_get_name(_tileset)), _tileset);
        }
    }
    else
    {
        _type = undefined;
        if (!is_undefined(dk_spawn))
        {
            for (var _i = 1; _i <= 15; _i++)
            {
                var _val = ds_map_find_value(g.dm_spawn, dk_spawn + "_Data" + hex_str(_i));
                if (!is_undefined(_val))
                {
                    var _pos = string_pos("_Type", _val);
                    if (_pos)
                    {
                        _pos += string_length("_Type");
                        _val = string_copy(_val, _pos, string_length(_val) - (_pos - 1));
                        _type = str_hex(_val);
                    }
                    else
                    {
                    }
                }
            }
        }
        if (!is_undefined(_type))
        {
            _type = clamp(_type, 0, 4);
            switch (_type)
            {
                default:
                    _tileset = 15;
                    break;
                case 0:
                    _tileset = 21;
                    break;
                case 1:
                    _tileset = 15;
                    break;
                case 2:
                    _tileset = 16;
                    break;
                case 3:
                    _tileset = 17;
                    break;
                case 4:
                    _tileset = 22;
                    break;
            }
        }
    }
    TILESET = val(_tileset, 15);
    ds_grid_set(dg_XY_TS, 0, 0, ((_ts_nums >> 24) & 15) << 3);
    ds_grid_set(dg_XY_TS, 0, 1, ((_ts_nums >> 24) & 240) >> 1);
    ds_grid_set(dg_XY_TS, 1, 0, ((_ts_nums >> 16) & 15) << 3);
    ds_grid_set(dg_XY_TS, 1, 1, ((_ts_nums >> 16) & 240) >> 1);
    ds_grid_set(dg_XY_TS, 2, 0, ((_ts_nums >> 8) & 15) << 3);
    ds_grid_set(dg_XY_TS, 2, 1, ((_ts_nums >> 8) & 240) >> 1);
    ds_grid_set(dg_XY_TS, 3, 0, ((_ts_nums >> 0) & 15) << 3);
    ds_grid_set(dg_XY_TS, 3, 1, ((_ts_nums >> 0) & 240) >> 1);
}
luck = 0;
if (!is_undefined(dk_spawn))
{
    for (var _i = 1; _i <= 15; _i++)
    {
        var _val = val(ds_map_find_value(g.dm_spawn, dk_spawn + "_Data" + hex_str(_i)));
        if (is_string(_val))
        {
            var _pos = string_pos("_Luck", _val);
            if (_pos)
            {
                _pos += string_length("_Luck");
                _val = string_copy(_val, _pos, string_length(_val) - (_pos - 1));
                luck = str_hex(_val);
            }
            else
            {
            }
        }
    }
}
luck = clamp(luck, 0, 1);
if (!is_undefined(dk_spawn))
{
    palidx = val(ds_map_find_value(g.dm_spawn, dk_spawn + "_pal_idx"), global.PI_MOB_RED);
}
else
{
    palidx = global.PI_MOB_RED;
}
GO_init_palidx(palidx);
GO_depth_init(-24);
Projectile_DEPTH = depth;
Projectile_DEPTH -= 1;
switch (ver)
{
    default:
        projectile_OBJ = 235;
        projectile_VER = 1;
        break;
    case 2:
        projectile_OBJ = 238;
        projectile_VER = 1;
        break;
}
projectile = projectile_OBJ;
projectile_ver = projectile_VER;
draw_yoff = 0;
update_draw_xy();
DROP_YOFF = 2;
dg_XY_RM = ds_grid_create(4, 2);
ds_grid_set(dg_XY_RM, 0, 0, xl);
ds_grid_set(dg_XY_RM, 0, 1, yt);
ds_grid_set(dg_XY_RM, 1, 0, xl + 8);
ds_grid_set(dg_XY_RM, 1, 1, yt);
ds_grid_set(dg_XY_RM, 2, 0, xl);
ds_grid_set(dg_XY_RM, 2, 1, yt + 8);
ds_grid_set(dg_XY_RM, 3, 0, xl + 8);
ds_grid_set(dg_XY_RM, 3, 1, yt + 8);
TIMING = 64;
if (ver == 2)
{
    TIMING = 256;
}
if (ver == 2)
{
    counter = max(0, TIMING - 64);
}
active = 0;
if (!is_undefined(dk_spawn))
{
    active = string_pos(dk_spawn, "_PRIO");
}
if (!active)
{
    var _DIST_X = g.SPAWN_DIST1_X + ww_;
    var _DIST_Y = g.SPAWN_DIST1_Y + hh_;
    var _XL = viewXL() - _DIST_X;
    var _YT = viewYT() - _DIST_Y;
    var _W = viewW() + (_DIST_X << 1);
    var _H = viewH() + (_DIST_Y << 1);
    active = pointInRect(spawn_xl + ww_, spawn_yt + hh_, _XL, _YT, _W, _H);
}
if (!active)
{
    active = qual_spawn_3a(spawn_xl, ww_, spawn_yt, hh_);
}
