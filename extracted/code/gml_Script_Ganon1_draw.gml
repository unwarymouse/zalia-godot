if (can_draw_self)
{
    GameObject_draw_1a(sprite, palidx);
}
if (Blood_can_draw)
{
    draw_sprite_(525, 0, Blood_x - 1, Blood_yt, -1, 1, Blood_h, Blood_COLOR);
    draw_sprite_(525, 0, Blood_x, Blood_yt - 1, -1, 1, Blood_h, Blood_COLOR);
}
if (Crystal_can_draw)
{
    Crystal_can_draw = 0;
    switch (Crystal_sprite_state)
    {
        case 1:
            Crystal_sprite = Crystal_SPRITE1;
            Crystal_pi = global.PI_MOB_BLU;
            break;
        case 2:
            Crystal_sprite = Crystal_SPRITE2;
            Crystal_pi = global.PI_MOB_RED;
            break;
        case 3:
            Crystal_sprite = Crystal_SPRITE2;
            Crystal_pi = global.PI_MOB_ORG + ((g.counter1 >> 1) & 3);
            break;
    }
    draw_sprite_(Crystal_sprite, 0, Crystal_x, Crystal_y, Crystal_pi);
}
pal_swap_set(global.palette_image, global.PI_MOB_RED);
if (BottleLiquid_can_draw && BottleLiquid_level)
{
    draw_sprite_(ds_list_find_value(dl_BottleLiquid_SPRITES, BottleLiquid_level - 1), 0, Bottle_x, Bottle_y);
}
if (Bottle_can_draw)
{
    draw_sprite_(Bottle_sprite, 0, Bottle_x, Bottle_y, -1, 1, Bottle_yscale);
}
pal_swap_reset();
GameObjectB_debug_draw_1a();
GO_debug_draw_1a();
GOB_draw_hp();
