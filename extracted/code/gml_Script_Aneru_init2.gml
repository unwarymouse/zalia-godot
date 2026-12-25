ds_list_add(dl_sprites, 79);
ds_list_add(dl_sprites, 80);
VSPD_GRAV = 2;
vspd_grav = VSPD_GRAV;
switch (ver)
{
    case 1:
        abilities |= 8;
        abilities |= 32;
        projectile_OBJ = 244;
        projectile_VER = 1;
        break;
    case 2:
        abilities |= 8;
        abilities |= 32;
        abilities |= 2;
        projectile_OBJ = 244;
        projectile_VER = 1;
        break;
    case 3:
        abilities |= 8;
        abilities |= 32;
        projectile_OBJ = 236;
        projectile_VER = 1;
        break;
}
projectile = projectile_OBJ;
projectile_ver = projectile_VER;
