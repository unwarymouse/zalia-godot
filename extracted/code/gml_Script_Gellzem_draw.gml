if (!can_draw_self)
{
    exit;
}
Geldarm_draw();
for (var _i = 0; _i < EYE_CNT; _i++)
{
    if (!ds_list_find_value(dl_eye_spr, _i))
    {
        continue;
    }
    draw_sprite_(ds_list_find_value(dl_eye_spr, _i), 0, ds_list_find_value(dl_xx, _i) + EYE_SPR_XOFF, ds_list_find_value(dl_yy, _i) + EYE_SPR_YOFF, ds_list_find_value(dl_pal_idx, _i), ds_list_find_value(dl_xscale, _i));
}
if (g.DevTools_state && state && g.can_draw_hb && canDraw_eye_hb)
{
    for (var _i = 0; _i < EYE_CNT; _i++)
    {
        if (ds_list_find_value(dl_tmr_revive, _i))
        {
            continue;
        }
        draw_rect_(EYE_HB_COLOR, ds_list_find_value(dl_hb_x, _i), ds_list_find_value(dl_hb_y, _i), EYE_HB_W, EYE_HB_H, 1, 1);
    }
}
