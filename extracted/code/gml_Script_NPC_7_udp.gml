NPC_udp_2();
can_draw_self = 1;
palidx = palidx_def;
draw_yoff = 0;
if (sprite_datakey == "_Zant")
{
    xScale = -1;
}
if (CastSpellSprite_timer)
{
    CastSpellSprite_timer--;
    is_talking = 0;
    if (sprite_datakey == "_Zant")
    {
        GO_set_sprite(id, 426);
    }
    else
    {
        drawY -= 4;
        GO_set_sprite(id, 403);
    }
}
else if (!is_undefined(sprite_datakey))
{
    var _SUB = !(g.counter1 & 16);
    _SUB = hex_str(_SUB + 1);
    var _SPR = val(ds_map_find_value(g.dm_NPC, "_Sprite" + sprite_datakey + _SUB), sprite);
    GO_set_sprite(id, _SPR);
    if (sprite_datakey == "_Zant")
    {
        draw_yoff = get_fairy_yoff(3);
    }
}
