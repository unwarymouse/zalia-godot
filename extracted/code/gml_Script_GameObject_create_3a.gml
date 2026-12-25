var _OBJ_NAME = object_get_name(object_index);
if (!is_undefined(ds_map_find_value(g.dm_go_prop, _OBJ_NAME + "_Placement_spr")))
{
    GO_sprite_init(ds_map_find_value(g.dm_go_prop, _OBJ_NAME + "_Placement_spr"));
}
var _spawn_datakey = dk_spawn;
if (!is_undefined(dk_spawn))
{
    _spawn_datakey = val(ds_map_find_value(f.dm_rando, "_Randomize_Enemy_Spawn" + dk_spawn + "_Spawn" + "_Datakey" + "_Randomized"), dk_spawn);
}
if (!is_undefined(_spawn_datakey) && !is_undefined(ds_map_find_value(g.dm_spawn, _spawn_datakey + "_pal_idx")))
{
    GO_init_palidx(ds_map_find_value(g.dm_spawn, _spawn_datakey + "_pal_idx"));
    exit;
}
if (!is_undefined(ds_map_find_value(g.dm_go_prop, argument0 + "_pal_idx")))
{
    GO_init_palidx(ds_map_find_value(g.dm_go_prop, argument0 + "_pal_idx"));
}
