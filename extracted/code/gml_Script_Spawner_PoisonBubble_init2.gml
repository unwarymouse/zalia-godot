projectile_OBJ = 242;
projectile_VER = 1;
projectile = projectile_OBJ;
projectile_ver = projectile_VER;
SpawnArea_w = viewW() - 16;
SpawnArea_x = g.rm_w_;
SpawnArea_xl = SpawnArea_x - (SpawnArea_w >> 1);
SpawnDir_OPTIONS = 4;
if (val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Enemy_Spawner")))
{
    SpawnDir_OPTIONS = choose(4, 8, 12);
}
