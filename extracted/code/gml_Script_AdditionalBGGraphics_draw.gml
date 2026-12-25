if (!can_draw_self)
{
    exit;
}
if (!state)
{
    exit;
}
if (sprite == g.SPR_ITEM_TROPHY && !val(ds_map_find_value(f.dm_quests, "_Ruto_Quest_Complete")))
{
    exit;
}
if (rm_pal_qual_lit())
{
    palidx_base = palidx_LIT;
}
else
{
    palidx_base = palidx_DARK;
}
palidx = palidx_base;
pal_swap_set(global.palette_image, palidx);
for (var _i = 0; _i < Sprite_COUNT; _i++)
{
    draw_sprite_(sprite, 0, ds_grid_get(dg_xy, _i, 0), ds_grid_get(dg_xy, _i, 1));
}
pal_swap_reset();
