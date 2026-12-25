ds_list_set(dl_sprites, 0, 203);
GO_init_palidx(global.PI_MOB_RED);
GO_depth_init(-248);
facing_dir = dir_to_pc_(id);
counter = 255;
projectile_OBJ = 233;
projectile_VER = 2;
projectile = projectile_OBJ;
projectile_ver = projectile_VER;
var _SPEED = 8;
HSPD1 = _SPEED;
VSPD1 = _SPEED;
if (ver == 2)
{
    hspd = (HSPD1 * facing_dir) & 255;
    MIN_DIST = 24;
}
