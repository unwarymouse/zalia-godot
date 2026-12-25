if (MainItems_can_draw)
{
    var _i = ds_grid_width(dg_items) - 1;
    while (_i >= 0)
    {
        if (ds_grid_get(dg_items, _i, 5))
        {
            var _x = Window_xl0 + ds_grid_get(dg_items, _i, 1);
            var _y = drawY + ds_grid_get(dg_items, _i, 2);
            var _sprite = ds_grid_get(dg_items, _i, 3);
            var _pi = ds_grid_get(dg_items, _i, 4);
            draw_sprite_(_sprite, 0, _x, _y, _pi);
        }
        _i--;
    }
}
if (Feather_can_draw)
{
    draw_sprite_(Feather_SPRITE, 0, Feather_x, Feather_y, Feather_pi, -1, -1, 16777215, 1, 90);
}
if (Crystals_can_draw)
{
    pal_swap_set(global.palette_image, PI_MENU1);
    for (var _i = 0; _i < global.DungeonCrystals_COUNT; _i++)
    {
        var _sprite;
        if (f.crystals & (1 << _i))
        {
            _sprite = SPR_CRYSTAL2;
        }
        else
        {
            _sprite = SPR_CRYSTAL1;
        }
        var _x = Crystals_x + (Crystals_PAD1 * _i);
        draw_sprite_(_sprite, 0, _x, Crystals_y);
    }
    pal_swap_reset();
}
if (Icons_can_draw)
{
    var _x_scale = 1;
    for (var _i = 0; _i < Icons_COUNT; _i++)
    {
        if (ds_grid_get(dg_icons1, _i, 5))
        {
            _text = ds_grid_get(dg_icons1, _i, 1);
            var _x = Icons_x + 8;
            var _y = Icons_y + (Icons_PAD * _i);
            draw_text_(_x, _y, _text);
            _x = Icons_x + ds_grid_get(dg_icons1, _i, 2);
            _y += ds_grid_get(dg_icons1, _i, 3);
            var _sprite = ds_grid_get(dg_icons1, _i, 0);
            var _pi = ds_grid_get(dg_icons1, _i, 4);
            _x_scale = ds_grid_get(dg_icons1, _i, 6);
            draw_spr_aligned(_sprite, _x, _y, -1, -1, _pi, _x_scale);
        }
    }
}
if (LifeDolls_can_draw)
{
    pal_swap_set(global.palette_image, LifeDolls_pi);
    for (var _i = 0; _i < LifeDolls_count; _i++)
    {
        var _x = LifeDolls_x + (Dolls_PAD * _i);
        draw_sprite_(LifeDolls_SPRITE, 0, _x, LifeDolls_y);
    }
    pal_swap_reset();
}
if (AllKey_can_draw)
{
    draw_sprite_(AllKey_SPRITE, 0, AllKey_x, AllKey_y, global.PI_MOB_ORG);
}
if (TreasureMap1_can_draw || TreasureMap2_can_draw)
{
    pal_swap_set(global.palette_image, global.PI_MOB_ORG);
    if (TreasureMap1_can_draw)
    {
        draw_sprite_(TreasureMap1_SPRITE, 0, TreasureMap1_x, TreasureMap1_y);
    }
    if (TreasureMap2_can_draw)
    {
        draw_sprite_(TreasureMap2_SPRITE, 0, TreasureMap2_x, TreasureMap2_y);
    }
    pal_swap_reset();
}
if (ContainerHP_can_draw)
{
    draw_sprite_(ContainerHP_sprite, 0, ContainerHP_x, ContainerHP_y, global.PI_MOB_RED);
}
if (ContainerMP_can_draw)
{
    draw_sprite_(ContainerMP_sprite, 0, ContainerMP_x, ContainerMP_y, global.PI_MOB_ORG);
}
