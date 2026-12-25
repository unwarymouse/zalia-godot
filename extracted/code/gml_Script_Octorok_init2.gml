switch (ver)
{
    case 1:
        ds_list_add(dl_sprites, 234);
        ds_list_add(dl_sprites, 235);
        break;
    case 2:
        ds_list_add(dl_sprites, 234);
        ds_list_add(dl_sprites, 235);
        break;
    case 3:
        ds_list_add(dl_sprites, 236);
        ds_list_add(dl_sprites, 237);
        break;
}
VSPD_GRAV = 2;
vspd_grav = VSPD_GRAV;
abilities |= 8;
abilities |= 32;
if (ver == 2)
{
    abilities |= 2;
}
projectile_OBJ = 244;
projectile_VER = 1;
projectile = projectile_OBJ;
projectile_ver = projectile_VER;
if (ver == 3)
{
    GO_init_palidx(global.PI_MOB_PUR);
}
else if (g.area_name == "_EastA_")
{
    GO_init_palidx(global.PI_MOB_BLU);
    HP_IDX = 8;
    hp = ds_list_find_value(g.dl_HP, HP_IDX);
    XP_IDX = 12;
    xp = ds_list_find_value(g.dl_XP, XP_IDX);
}
