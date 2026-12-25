if (!audio_is_playing(get_audio_theme_track("_ItemDrop")) && isVal(ITEM_TYPE, "_KEY", "_JAR", "_PBAG", "_1UP") && rectInView(xl, yt, ww, hh) && !(ds_grid_get(global.dg_solid, x >> 3, (yb + 1) >> 3) & 255))
{
    aud_play_sound(get_audio_theme_track("_ItemDrop"));
}
if (ITEM_TYPE == "_PBAG")
{
    DRAW_YOFF = 0;
}
if (ITEM_TYPE == "_HEART")
{
    var _PAL = build_pal(p.C_WHT1, p.C_RED3, p.C_ORG4, p.C_BLK1, -2, -2, -2, -2);
    change_pal(strReplaceAt(p.pal_rm_new, get_pal_pos(global.PI_MOB_RED), string_length(_PAL), _PAL));
}
if (ITEM_TYPE == "_RFAIRY")
{
    GROUND_Y = get_ground_y(x, y, 1, yb, 3);
    set_xy(id, x, GROUND_Y - 16 - hh_);
}
if (g.CuccoSpell2_Active && ITEM_TYPE == "_KEY" && !is_undefined(dk_spawn) && dk_spawn == val(ds_map_find_value(g.dm_spawn, "FallingKey1_SpawnDatakey")))
{
    set_xy(id, x, y - 40);
}
