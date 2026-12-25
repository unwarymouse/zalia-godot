ds_list_add(dl_sprites, 228);
ds_list_add(dl_sprites, 229);
switch (ver)
{
    case 1:
        break;
    case 2:
        GO_init_palidx(global.PI_MOB_ORG);
        vspd_grav = 1;
        break;
    case 3:
        break;
}
