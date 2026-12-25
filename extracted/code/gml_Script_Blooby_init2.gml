DRAW_YOFF = 0;
hspd = 0;
hspd_dir = 1;
if (!is_undefined(dk_spawn))
{
    var _a = 1;
    hspd_dir = sign_(val(ds_map_find_value(g.dm_spawn, dk_spawn + "_Data" + hex_str(_a++)), hspd_dir));
    hspd = val(ds_map_find_value(g.dm_spawn, dk_spawn + "_Data" + hex_str(_a++)), hspd);
}
hspd = clamp(hspd, 0, 32);
hspd = (hspd * hspd_dir) & 255;
vspd = 0;
vspd_dir = -1;
if (!is_undefined(dk_spawn))
{
    var _a = 3;
    vspd_dir = sign_(val(ds_map_find_value(g.dm_spawn, dk_spawn + "_Data" + hex_str(_a++)), vspd_dir));
    vspd = val(ds_map_find_value(g.dm_spawn, dk_spawn + "_Data" + hex_str(_a++)), vspd);
}
vspd = clamp(vspd, 0, 32);
vspd = (vspd * vspd_dir) & 255;
if (!is_undefined(dk_spawn))
{
    var _a = 5;
    if (!is_undefined(ds_map_find_value(g.dm_spawn, dk_spawn + "_Data" + hex_str(_a++))))
    {
        XC_MIN = ds_map_find_value(g.dm_spawn, dk_spawn + "_Data" + hex_str(_a - 1));
    }
    if (!is_undefined(ds_map_find_value(g.dm_spawn, dk_spawn + "_Data" + hex_str(_a++))))
    {
        XC_MAX = ds_map_find_value(g.dm_spawn, dk_spawn + "_Data" + hex_str(_a - 1));
    }
    if (!is_undefined(ds_map_find_value(g.dm_spawn, dk_spawn + "_Data" + hex_str(_a++))))
    {
        YC_MIN = ds_map_find_value(g.dm_spawn, dk_spawn + "_Data" + hex_str(_a - 1));
    }
    if (!is_undefined(ds_map_find_value(g.dm_spawn, dk_spawn + "_Data" + hex_str(_a++))))
    {
        YC_MAX = ds_map_find_value(g.dm_spawn, dk_spawn + "_Data" + hex_str(_a - 1));
    }
}
facing_dir = hspd_dir;
set_xy(id, clamp(x, XC_MIN, XC_MAX), clamp(y, YC_MIN, YC_MAX));
switch (ver)
{
    case 1:
        GO_init_palidx(global.PI_MOB_PUR);
        break;
    case 2:
        GO_init_palidx(global.PI_MOB_RED);
        break;
}
change_pal(strReplaceAt(p.pal_rm_new, get_pal_col_pos(palidx, "W"), global.PAL_CHAR_PER_COLOR, color_str(p.C_WHT1)));
change_pal(strReplaceAt(p.pal_rm_new, get_pal_col_pos(palidx, "Y"), global.PAL_CHAR_PER_COLOR, color_str(p.C_WHT1)));
change_pal(strReplaceAt(p.pal_rm_new, get_pal_col_pos(palidx, "B"), global.PAL_CHAR_PER_COLOR, color_str(p.C_BLK1)));
change_pal(strReplaceAt(p.pal_rm_new, get_pal_col_pos(palidx, "K"), global.PAL_CHAR_PER_COLOR, color_str(p.C_BLK1)));
