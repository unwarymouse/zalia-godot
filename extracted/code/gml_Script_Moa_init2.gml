switch (ver)
{
    case 1:
        GO_init_palidx(global.PI_MOB_RED);
        break;
    case 2:
        GO_init_palidx(global.PI_MOB_PUR);
        break;
}
GO_depth_init(-248);
sprL = 207;
sprR = 206;
sprRXOff = 0;
hspd_dir = byte_dir(hspd);
hspd_impel_dir = hspd_dir;
hDir = 0;
timer = 0;
NEED_CROSS = ver == 2;
if (ver == 2 && g.area_name == "_TownA_")
{
    GO_init_palidx(global.PI_MOB_PUR);
    XP_IDX = 14;
    xp = ds_list_find_value(g.dl_XP, XP_IDX);
    DROP_BITS = 0;
    drop_bits = DROP_BITS;
}
if (ver == 3)
{
    DEPTH1 = 275;
    DEPTH2 = -275;
    GO_depth_init(DEPTH1);
    var _PI = global.PI_MOB_BLU;
    GO_init_palidx(_PI);
    var _PAL = build_pal(p.C_WHT1, p.C_WHT1, p.C_BLU2);
    change_pal(strReplaceAt(p.pal_rm_curr, get_pal_pos(_PI), string_length(_PAL), _PAL));
    HSPD1 = 20;
    hspd_dir = -sign_(x > g.rm_w_);
    hspd = (HSPD1 * hspd_dir) & 255;
    hspd_impel_dir = hspd_dir;
    counter = 0;
}
