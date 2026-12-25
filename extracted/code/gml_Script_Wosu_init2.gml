ds_list_set(dl_sprites, 1, 283);
ds_list_set(dl_sprites, 0, 282);
GO_init_palidx(global.PI_MOB_ORG);
if (!is_undefined(dk_spawn))
{
    var _PC_X = val(ds_map_find_value(g.dm_rm, f.reen + "_Spawn_x")) << 3;
    _PC_X += (sprite_get_width(spr_Placement_16x32) >> 1);
    facing_dir = sign_(x < _PC_X);
    var _spawn_datakey = dk_spawn;
    if (!is_undefined(dk_spawn))
    {
        _spawn_datakey = val(ds_map_find_value(f.dm_rando, "_Randomize_Enemy_Spawn" + dk_spawn + "_Spawn" + "_Datakey" + "_Randomized"), dk_spawn);
    }
    if (!is_undefined(_spawn_datakey))
    {
        var _val = val(ds_map_find_value(g.dm_spawn, _spawn_datakey + "_Direction"));
        if (!is_string(_val) && _val != 0)
        {
            facing_dir = _val;
        }
    }
}
facing_dir = sign_(facing_dir);
HSPD1 = 16;
hspd = (HSPD1 * facing_dir) & 255;
VSPD_GRAV = 2;
vspd_grav = VSPD_GRAV;
projectile_OBJ = 238;
projectile_VER = 1;
projectile = projectile_OBJ;
projectile_ver = projectile_VER;
