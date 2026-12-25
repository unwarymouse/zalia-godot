NPC_draw_door();
if (!can_draw_self)
{
    exit;
}
if (global.RandoHints_enabled && RandoHint_hint_num)
{
    draw_text_(x - 4, yt + RandoHint_ytoff, "?");
}
if (sprite_datakey == "_Zant")
{
    var _WING_SPR;
    if (g.counter1 & 8 || CastSpellSprite_timer)
    {
        _WING_SPR = 15;
    }
    else
    {
        _WING_SPR = 14;
    }
    pal_swap_set(global.palette_image, palidx);
    draw_sprite_(_WING_SPR, 0, drawX, drawY, -1, 1);
    draw_sprite_(_WING_SPR, 0, drawX, drawY, -1, -1);
    GO_draw_sprite(sprite);
    pal_swap_reset();
    exit;
}
if (object_index == NPC_0 && ver == 2)
{
    var _SPRITE = 2;
    var _H = sprite_get_height(_SPRITE);
    var _ROWS = max((hh >> 3) - 1, 1);
    var _Y1 = drawY + hh_;
    _Y1 = (_Y1 >> 3) << 3;
    _Y1 -= (_ROWS << 3);
    _Y1 += (_H >> 1);
    for (var _i = 0; _i < _ROWS; _i++)
    {
        draw_sprite_(_SPRITE, 0, drawX, _Y1 + (_H * _i), palidx);
    }
    draw_sprite_(1, 0, drawX, _Y1, palidx);
    exit;
}
if (object_index == NPC_9 && ver == 5)
{
    Bot_draw();
    exit;
}
if (object_index == NPC_9 && ver == 1)
{
    var _DEPTH = depth;
    depth = 225;
    draw_sprite_(413, 0, ((drawX >> 3) << 3) + 48, ((drawY >> 3) << 3) - 24 - 4, global.PI_BGR4);
    depth = _DEPTH;
}
GameObject_draw_1a(sprite, palidx);
