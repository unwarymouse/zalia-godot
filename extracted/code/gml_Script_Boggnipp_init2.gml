var _spawn_datakey = dk_spawn;
if (!is_undefined(dk_spawn))
{
    _spawn_datakey = val(ds_map_find_value(f.dm_rando, "_Randomize_Enemy_Spawn" + dk_spawn + "_Spawn" + "_Datakey" + "_Randomized"), dk_spawn);
}
GO_depth_init(128);
YT_IDLE = spawn_yt + YT_IDLE;
set_xlyt(id, xl, YT_IDLE);
hspd_impel = dir_to_pc_(id);
hspd = (HSPD_PACE * hspd_impel) & 255;
hspd_dir = sign_(hspd < 128);
