var _spawn_datakey = dk_spawn;
if (!is_undefined(dk_spawn))
{
    _spawn_datakey = val(ds_map_find_value(f.dm_rando, "_Randomize_Enemy_Spawn" + dk_spawn + "_Spawn" + "_Datakey" + "_Randomized"), dk_spawn);
}
GO_depth_init(129);
ds_list_add(dl_sprites, 90);
ds_list_add(dl_sprites, 91);
GO_sprite_init(ds_list_find_value(dl_sprites, 0));
VSPD1 = 192;
TERMINAL_VELOCITY = 5;
if (ver == 2)
{
    projectile_OBJ = 242;
    projectile_VER = 1;
    projectile = projectile_OBJ;
    projectile_ver = projectile_VER;
}
var _i = 0;
ST_SUB1_IDLE = _i++;
ST_SUB1_JUMP = _i++;
ST_SUB1_RESF = _i++;
sub_state = ST_SUB1_IDLE;
DIST_ATK = 40;
y_idle = spawn_yt - 2;
y_dive = y_idle + 16;
y_off_float = 0;
counter = 96;
DUR_COOLDOWN_ATK = 64;
atk_cooldown_timer = 0;
