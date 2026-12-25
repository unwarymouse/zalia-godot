DRAW_YOFF = 0;
facing_dir = 1;
ds_list_add(dl_sprites, 232);
ds_list_add(dl_sprites, 233);
GO_set_sprite(id, ds_list_find_value(dl_sprites, 0));
SPEED1 = 16;
speed1 = SPEED1 >> 3;
hspd_dir = 1;
if (!is_undefined(dk_spawn))
{
    hspd_dir = val(ds_map_find_value(g.dm_spawn, dk_spawn + "_Direction"), hspd_dir);
    hspd_dir = sign_(hspd_dir);
    speed1 = val(ds_map_find_value(g.dm_spawn, dk_spawn + "_Speed"), speed1);
}
speed1 = clamp(speed1, 1, 4);
speed1 = speed1 << 3;
hspd_dir = sign_(hspd_dir);
hspd = (speed1 * hspd_dir) & 255;
VSPD_GRAV = 2;
vspd_grav = VSPD_GRAV;
vspd = 0;
