if (g.encounter_type & g.ENC_FARY)
{
    exit;
}
var _GO_COUNT = ds_grid_width(g.dg_spawn_prxm);
if (!_GO_COUNT)
{
    exit;
}
if (available_update_idx_gob(32) == -1)
{
    exit;
}
var _ENTER_RM_SPAWN = argument0;
var _respawn_type = 0;
var _defeated_count = 0;
var _defeated_DK = get_defeated_dk();
var _SpawnArea_XL, _SpawnArea_YT, _SpawnArea_W, _SpawnArea_H;
if (_ENTER_RM_SPAWN)
{
    _SpawnArea_XL = viewXL() - g.SPAWN_DIST1_X;
    var _SpawnArea_xl = _SpawnArea_XL;
    _SpawnArea_YT = viewYT() - g.SPAWN_DIST1_Y;
    var _SpawnArea_yt = _SpawnArea_YT;
    _SpawnArea_W = viewW() + (g.SPAWN_DIST1_X << 1);
    var _SpawnArea_w = _SpawnArea_W;
    _SpawnArea_H = viewH() + (g.SPAWN_DIST1_Y << 1);
    var _SpawnArea_h = _SpawnArea_H;
}
for (var _i = 0; _i < _GO_COUNT; _i++)
{
    var _a = 0;
    var _spawn_dk = ds_grid_get(g.dg_spawn_prxm, _i, _a++);
    if (val(ds_map_find_value(g.dm_spawn, _spawn_dk + "_Spawn_Permission")) != 1)
    {
        continue;
    }
    if (g.encounter_type)
    {
        var _val = !!val(ds_map_find_value(g.dm_spawn, _spawn_dk + "_Strong" + "_Encounter"));
        if (_val != !!(g.encounter_type & g.ENC_STRG))
        {
            continue;
        }
    }
    var _obj = ds_grid_get(g.dg_spawn_prxm, _i, _a++);
    var _obj_name = ds_grid_get(g.dg_spawn_prxm, _i, _a++);
    var _ver = ds_grid_get(g.dg_spawn_prxm, _i, _a++);
    var _spawn_xl = ds_grid_get(g.dg_spawn_prxm, _i, _a++);
    var _spawn_xc = ds_grid_get(g.dg_spawn_prxm, _i, _a++);
    var _spawn_yt = ds_grid_get(g.dg_spawn_prxm, _i, _a++);
    var _spawn_yc = ds_grid_get(g.dg_spawn_prxm, _i, _a++);
    var _w = ds_grid_get(g.dg_spawn_prxm, _i, _a++);
    var _w_ = ds_grid_get(g.dg_spawn_prxm, _i, _a++);
    var _h = ds_grid_get(g.dg_spawn_prxm, _i, _a++);
    var _h_ = ds_grid_get(g.dg_spawn_prxm, _i, _a++);
    _respawn_type = ds_grid_get(g.dg_spawn_prxm, _i, _a++);
    _defeated_count = ds_grid_get(g.dg_spawn_prxm, _i, _a);
    if (!_defeated_count)
    {
        ds_grid_set(g.dg_spawn_prxm, _i, _a, val(ds_map_find_value(f.dm_quests, _defeated_DK + _spawn_dk)));
    }
    _defeated_count = ds_grid_get(g.dg_spawn_prxm, _i, _a++);
    if (!_respawn_type && _defeated_count)
    {
        continue;
    }
    if (_ENTER_RM_SPAWN)
    {
        var _SpawnArea_xl = _SpawnArea_XL - _w_;
        var _SpawnArea_yt = _SpawnArea_YT - _h_;
        var _SpawnArea_w = _SpawnArea_W + _w;
        var _SpawnArea_h = _SpawnArea_H + _h;
        if (_respawn_type == 1)
        {
            _SpawnArea_xl -= g.SPAWN_DIST2_X;
            _SpawnArea_yt -= g.SPAWN_DIST2_Y;
            _SpawnArea_w += (g.SPAWN_DIST2_X << 1);
            _SpawnArea_h += (g.SPAWN_DIST2_Y << 1);
        }
        if (!pointInRect(_spawn_xc, _spawn_yc, _SpawnArea_xl, _SpawnArea_yt, _SpawnArea_w, _SpawnArea_h))
        {
            continue;
        }
    }
    else if (!qual_spawn_3a(_spawn_xl, _w_, _spawn_yt, _h_, _respawn_type))
    {
        continue;
    }
    var _inst = GameObject_create(_spawn_xl, _spawn_yt, _obj, _ver, _spawn_dk);
    if (_inst != -4)
    {
        if (!is_undefined(ds_map_find_value(g.dm_spawn, _spawn_dk + "_Spawn_Permission")))
        {
            ds_map_set(g.dm_spawn, _spawn_dk + "_Spawn_Permission", 0);
        }
        if (!_ENTER_RM_SPAWN)
        {
        }
    }
}
