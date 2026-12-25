var _rotation = 0;
var _sprite = 0;
var _shine = 0;
var _PI;
if (stun_timer)
{
    _PI = ds_grid_get(p.dg_PI_SEQ, 0, (stun_timer >> 1) & 3) + p.PI_LIT1;
}
else if (p.SpellFlash_GOB_timer)
{
    _PI = ds_grid_get(p.dg_PI_SEQ, 4, max(0, p.SpellFlash_GOB_timer - 1) & 3);
}
else
{
    _PI = 0;
}
var _pi = global.PI_MOB_RED;
if (SkullAura_can_draw)
{
    SkullAura_can_draw = 0;
    _pi = ds_grid_get(p.dg_PI_SEQ, 0, (g.counter1 >> 1) & 3) + p.PI_LIT1;
    draw_sprite_(SkullAura_SPRITE, 0, Skull_x, Skull_y, _pi);
}
if (Skull_can_draw)
{
    Skull_can_draw = 0;
    if (_PI)
    {
        _pi = _PI;
    }
    else
    {
        _pi = Skull_PI;
    }
    var _val;
    if (audio_is_playing(Audio.SND_BOSS_ROAR) || !hp || (stun_timer && SkullClingState == SkullClingState_FREE))
    {
        _val = 3;
    }
    else
    {
        _val = 1 + (SkullClingState == SkullClingState_FREE);
    }
    draw_skull_1a(Skull_x, Skull_y, 1, 1, _pi, _val);
}
if (Crystal_can_draw)
{
    Crystal_can_draw = 0;
    Crystal_pi = global.PI_MOB_ORG + ((g.counter1 >> 1) & 3);
    Crystal_x = Skull_x;
    Crystal_y = Skull_y - 5;
    draw_sprite_(Crystal_sprite, 0, Crystal_x, Crystal_y, Crystal_pi);
}
if (can_draw_self)
{
    var _x = drawX;
    var _y = drawY;
    var _idx;
    if (Tell1_timer)
    {
        if (Tell1_timer >= (Tell1_DURATION1 - 4))
        {
            _idx = 1;
        }
        else if (Tell1_timer >= (Tell1_DURATION1 - 8))
        {
            _idx = 0;
        }
        else
        {
            _idx = 2;
        }
    }
    else if (SkullClingState == SkullClingState_FREE)
    {
        _idx = 0;
    }
    else
    {
        _idx = !(g.counter1 & 16);
    }
    _sprite = ds_grid_get(dg_SPRITES, SPRITES_idx, _idx);
    _shine = ds_grid_get(dg_SPRITES, SPRITES_idx, dg_SPRITES_H - 1);
    if (sub_state == sub_state_PHASE2)
    {
        _pi = Slime_PI1;
    }
    else if (_PI && Attack_id != Attack1_ID)
    {
        _pi = _PI;
    }
    else
    {
        _pi = Slime_PI2;
    }
    var _XSCALE = 1;
    if (BattleState == BattleState_Attack4_JUMP_DELAY)
    {
        _rotation = 3 >> (x > arena_x);
        _rotation *= 90;
        _XSCALE = sign_(_rotation != 90);
    }
    else
    {
        _rotation = 0;
    }
    draw_sprite_(_sprite, 0, _x, _y, _pi, xScale, yScale, 16777215, 1, _rotation);
    draw_sprite_(_shine, 0, _x, _y, -1, _XSCALE, yScale, p.C_WHT1, 1, _rotation);
}
pal_swap_set(global.palette_image, ProjRain_PI);
var _i = ds_grid_width(dg_ProjRain) - 1;
while (_i >= 0)
{
    if (!ds_grid_get(dg_ProjRain, _i, 4))
    {
    }
    else
    {
        var _x = ds_grid_get(dg_ProjRain, _i, 0);
        var _y = ds_grid_get(dg_ProjRain, _i, 1);
        if (ds_grid_get(dg_ProjRain, _i, 5))
        {
            if (ds_grid_get(dg_ProjRain, _i, 5) & 8)
            {
                _sprite = 362;
            }
            else
            {
                _sprite = 361;
            }
        }
        else
        {
            _sprite = 357;
        }
        var _val = g.counter1 + (_i << 1);
        _val = ((_val >> 1) & 3) ^ 3;
        draw_sprite_(_sprite, 0, _x, _y, -1, sign_(_val & 1), sign_(_val & 2));
    }
    _i--;
}
pal_swap_reset();
if (SkullHB_can_draw)
{
    SkullHB_can_draw = 0;
    if (g.DevTools_state && g.can_draw_hb)
    {
        if (SkullHB_R)
        {
            draw_circ_(BodyHB_color, SkullHB_x, SkullHB_y, SkullHB_R, 1, 1);
        }
        else
        {
            draw_rect_(BodyHB_color, SkullHB_x, SkullHB_y, SkullHB_W, SkullHB_H, 1, 1);
        }
    }
}
