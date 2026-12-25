ds_list_set(dl_sprites, 1, 173);
ds_list_set(dl_sprites, 0, 172);
GO_init_palidx(global.PI_MOB_RED);
GO_depth_init(-248);
ShieldHB_IDX = 6;
ShieldHB_idx = ShieldHB_IDX;
var _spawn_datakey = dk_spawn;
if (!is_undefined(dk_spawn))
{
    _spawn_datakey = val(ds_map_find_value(f.dm_rando, "_Randomize_Enemy_Spawn" + dk_spawn + "_Spawn" + "_Datakey" + "_Randomized"), dk_spawn);
}
