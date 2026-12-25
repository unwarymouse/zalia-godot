GO_depth_init(-248);
BG_YOFF = 2;
sprBG = 250;
projectile_OBJ = 233;
projectile_VER = 2;
projectile = projectile_OBJ;
projectile_ver = projectile_VER;
hspd_impel = 0;
HSPD_TO_HOME = 6;
HSPD_MAX_TWRD = global.pc.HSPD_MAX - 2;
HSPD_MAX_AWAY = HSPD_MAX_TWRD - 2;
HSPD_PACE = 8;
DUR_PACE = 80;
hover_type = 1;
vspd = 0;
VSPD_MAX = 20;
vspd_add_dir = 1;
if (hover_type == 2)
{
    set_xlyt(id, xl, yt - 8);
}
DIST_ATK = 96;
is_aggro = 0;
SPAWN_HP = hp;
