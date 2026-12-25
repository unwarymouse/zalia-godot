if (Form3_can_draw && Form3_sprite_idx == 1)
{
    draw_skull_1a(x, y, 1, 1, global.PI_MOB_RED, 1);
}
if (Crystal_can_draw && Crystal_detatched)
{
    Crystal_can_draw = 0;
    draw_sprite_(Crystal_sprite, 0, Crystal_x, Crystal_y, Crystal_pi);
}
if (Form3_can_draw)
{
    var _idx = 1;
    switch (sub_state)
    {
        case sub_state_NextForm_FALL:
            _idx = 1;
            break;
        case sub_state_NextForm_LEAVE1:
            var _TIMING = 1 + (timer2 <= (Form3_DURATION1 >> 2));
            _TIMING = _TIMING << 3;
            _idx = !!(timer2 & _TIMING);
            break;
        case sub_state_NextForm_LEAVE2:
            _idx = 0;
            break;
        case sub_state_NextForm_LEAVE:
            _idx = !(g.counter1 & 16);
            break;
    }
    var _sprite = ds_grid_get(dg_Form3_SPRITES, Form3_sprite_idx, _idx);
    var _pi;
    if (Form3_sprite_idx == 1 && stun_timer)
    {
        _pi = ds_grid_get(p.dg_PI_SEQ, 0, (stun_timer >> 1) & 3) + p.PI_LIT1;
    }
    else
    {
        _pi = global.PI_BGR1;
    }
    draw_sprite_(_sprite, 0, x, y, _pi);
}
Form3_can_draw = 0;
if (can_draw_self)
{
    pal_swap_set(global.palette_image, palidx);
    draw_sprite_(sprite, 0, drawX, drawY);
    draw_sprite_(Face_SPRITE, 0, drawX, drawY);
    var _x = x + ds_grid_get(dg_Positions, 0, 0);
    var _y = y + ds_grid_get(dg_Positions, 0, 1);
    draw_sprite_(CrystalSlot_SPRITE, 0, _x, _y);
    pal_swap_reset();
}
if (Crystal_can_draw && Crystal_sprite_state)
{
    Crystal_can_draw = 0;
    var _x = x + ds_grid_get(dg_Positions, Crystal_position, 0);
    var _y = y + ds_grid_get(dg_Positions, Crystal_position, 1);
    if (Crystal_position && Crystal_fade_state != 1 && g.counter1 & 1)
    {
        draw_sprite_(CrystalAura_SPRITE, 0, _x, _y - 1, CrystalAura_pi);
    }
    draw_sprite_(Crystal_sprite, 0, _x, _y, Crystal_pi);
}
GameObjectB_debug_draw_1a();
GO_debug_draw_1a();
GOB_draw_hp();
