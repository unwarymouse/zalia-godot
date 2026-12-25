var _RM_SPAWN_COUNT_PRIO = ds_grid_width(g.dg_spawn_prio);
var _SCENE_USED;
if (global.SceneRando_enabled)
{
    _SCENE_USED = val(ds_map_find_value(f.dm_rando, "_SceneRando_Scene_Randomized" + g.rm_name), g.rm_name);
}
else
{
    _SCENE_USED = g.rm_name;
}
for (var _i = 0; _i < _RM_SPAWN_COUNT_PRIO; _i++)
{
    _dk_spawn = ds_grid_get(g.dg_spawn_prio, _i, 0);
    _obj = ds_map_find_value(g.dm_spawn, _dk_spawn + "_obj_idx");
    if (is_undefined(_obj) || !is_ancestor(_obj, 151))
    {
        continue;
    }
    var _item_id = undefined;
    _obj = ds_grid_get(g.dg_spawn_prio, _i, 1);
    var _ver = ds_grid_get(g.dg_spawn_prio, _i, 3);
    var _xl = ds_grid_get(g.dg_spawn_prio, _i, 4);
    var _yt = ds_grid_get(g.dg_spawn_prio, _i, 6);
    _obj_name = object_get_name(_obj);
    var _objver = _obj_name + hex_str(_ver);
    var _obj_prefix = string_copy(_obj_name, 1, string_length(_obj_name) - 1);
    _item_id = ds_map_find_value(g.dm_spawn, _dk_spawn + "_Item" + "_ID" + "_Randomized");
    if (is_undefined(_item_id))
    {
        _item_id = ds_map_find_value(g.dm_spawn, _dk_spawn + "_Item" + "_ID");
        if (is_undefined(_item_id))
        {
            continue;
        }
    }
    var _item_type = ds_map_find_value(g.dm_spawn, _dk_spawn + "_Item" + "_Type");
    if (is_undefined(_item_type))
    {
        _item_type = ds_map_find_value(g.dm_ITEM, _obj_name + "_Item" + "_Type");
        if (is_undefined(_item_type))
        {
            continue;
        }
    }
    if (!item_acquired(_item_id))
    {
        with (GameObject_create(_xl, _yt, _obj, _ver, _dk_spawn))
        {
            vspd = 1;
            if (!is_undefined(_item_id))
            {
                ITEM_ID = _item_id;
                show_debug_message("go_spawn_priorities(). Item `" + object_get_name(object_index) + "` spawned. ITEM_ID: " + ITEM_ID + ", _item_id: " + _item_id);
            }
        }
    }
}
for (var _i = 0; _i < _RM_SPAWN_COUNT_PRIO; _i++)
{
    _dk_spawn = ds_grid_get(g.dg_spawn_prio, _i, 0);
    if (!val(ds_map_find_value(g.dm_spawn, _dk_spawn + "_Spawn_Permission")))
    {
        continue;
    }
    if (rm_get_encounter_types(_SCENE_USED) && sign(g.encounter_type & g.ENC_STRG) != sign(val(ds_map_find_value(g.dm_spawn, _dk_spawn + "_Strong" + "_Encounter"))))
    {
        continue;
    }
    _obj = ds_grid_get(g.dg_spawn_prio, _i, 1);
    var _ver = ds_grid_get(g.dg_spawn_prio, _i, 3);
    var _xl = ds_grid_get(g.dg_spawn_prio, _i, 4);
    var _yt = ds_grid_get(g.dg_spawn_prio, _i, 6);
    if (is_ancestor_(_obj, 151, 213))
    {
        continue;
    }
    if (update_go_spawn_1d(_obj, _ver, _dk_spawn))
    {
        continue;
    }
    with (GameObject_create(_xl, _yt, _obj, _ver, _dk_spawn))
    {
    }
    if (!is_undefined(ds_map_find_value(g.dm_spawn, _dk_spawn + "_Spawn_Permission")))
    {
        ds_map_set(g.dm_spawn, _dk_spawn + "_Spawn_Permission", 0);
    }
}
var _obj = 213;
var _obj_name = object_get_name(_obj);
var _count = val(ds_map_find_value(g.dm_spawn, _obj_name + "_Count"));
for (var _i = 1; _i <= _count; _i++)
{
    var _datakey1 = _obj_name + hex_str(_i);
    _dk_spawn = ds_map_find_value(g.dm_spawn, _datakey1 + "_Spawn" + "_Datakey");
    if (!is_undefined(_dk_spawn))
    {
        if (!val(ds_map_find_value(g.dm_spawn, _dk_spawn + "_Spawn_Permission")))
        {
        }
        else
        {
            var _qual = 0;
            var _scene_name = val(ds_map_find_value(g.dm_spawn, _datakey1 + "_Rm" + "_Name"));
            var _val = ds_map_find_value(f.dm_quests, _dk_spawn + "_Rm");
            if (_SCENE_USED == _scene_name)
            {
                if (is_undefined(_val) || _SCENE_USED == _val)
                {
                    _qual = 1;
                }
            }
            else if (!is_undefined(_val) && _SCENE_USED == _val)
            {
                _qual = 1;
            }
            if (_qual)
            {
                var _xl = val(ds_map_find_value(g.dm_spawn, _dk_spawn + "_x"));
                _xl = val(ds_map_find_value(f.dm_quests, _dk_spawn + "_XL"), _xl);
                _xl = (_xl >> 3) << 3;
                var _yt = val(ds_map_find_value(g.dm_spawn, _dk_spawn + "_y"));
                _yt = val(ds_map_find_value(f.dm_quests, _dk_spawn + "_YT"), _yt);
                var _ver = val(ds_map_find_value(g.dm_spawn, _dk_spawn + "_Version"), 1);
                with (GameObject_create(_xl, _yt, _obj, _ver, _dk_spawn))
                {
                }
                if (!is_undefined(ds_map_find_value(g.dm_spawn, _dk_spawn + "_Spawn_Permission")))
                {
                    ds_map_set(g.dm_spawn, _dk_spawn + "_Spawn_Permission", 0);
                }
            }
        }
    }
}
if (g.encounter_type & g.ENC_FARY)
{
    var _xl = g.rm_w_ - 4;
    var _yt = g.rm_row0 << 3;
    _yt = get_ground_y(g.rm_w_, _yt, 1, (g.rm_row0 + 18) << 3);
    with (GameObject_create(_xl, _yt, 199, 1))
    {
        set_xy(id, g.rm_w_, y);
    }
}
_count = 1;
var _dk_spawn = _SCENE_USED + "_Platform" + hex_str(_count++);
while (!is_undefined(ds_map_find_value(g.dm_spawn, _dk_spawn + "_obj_idx")))
{
    _obj = ds_map_find_value(g.dm_spawn, _dk_spawn + "_obj_idx");
    var _ver = ds_map_find_value(g.dm_spawn, _dk_spawn + "_version");
    var _xl = ds_map_find_value(g.dm_spawn, _dk_spawn + "_x");
    var _yt = ds_map_find_value(g.dm_spawn, _dk_spawn + "_y");
    with (GameObject_create(_xl, _yt, _obj, _ver, _dk_spawn))
    {
    }
    _dk_spawn = _SCENE_USED + "_Platform" + hex_str(_count++);
}
