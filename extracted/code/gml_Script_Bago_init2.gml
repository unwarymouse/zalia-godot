switch (ver)
{
    case 1:
        projectile_OBJ = 244;
        projectile_VER = 1;
        break;
    case 2:
        projectile_OBJ = 236;
        projectile_VER = 1;
        break;
}
projectile = projectile_OBJ;
projectile_ver = projectile_VER;
ds_list_add(dl_sprites, 92);
ds_list_add(dl_sprites, 93);
GO_init_palidx(global.PI_MOB_BLU);
GO_depth_init(-248);
HSPD1 = 16;
HSPD2 = 32;
hspd = HSPD1;
VSPD_GRAV = 1;
vspd_grav = VSPD_GRAV;
VSPD1 = 192 + vspd_grav;
has_landed = 0;
is_from_spawner = 0;
switch (g.area_name)
{
    case "_WestA_":
        ATTACK_LEVEL = 2;
        attack_level = ATTACK_LEVEL;
        break;
}
switch (g.area_name)
{
    case "_WestA_":
        XP_IDX = 3;
        xp = ds_list_find_value(g.dl_XP, XP_IDX);
        break;
}
