if (!can_draw_self)
{
    exit;
}
pal_swap_set(global.palette_image, PI_MENU1);
if (MeterFill_can_draw_MP)
{
    draw_sprite_(525, 0, MeterFill_xl_MP, MeterFill_yt_MP, -1, MeterFill_w_MP, METER_H, MeterFill_COLOR_MP);
}
var _i = MeterContainer_count_MP - 1;
while (_i >= 0)
{
    draw_sprite_(MeterCont_SPRITE_MP, 0, MeterCont_xl_MP + (_i << 3), MeterCont_yt_MP);
    _i--;
}
draw_sprite_(MeterHead_SPRITE_MP, 0, MeterHead_xl_MP, MeterHead_yt_MP);
if (MeterFill_can_draw_HP)
{
    draw_sprite_(525, 0, MeterFill_xl_HP, MeterFill_yt_HP, -1, MeterFill_w_HP, METER_H, MeterFill_COLOR_HP);
}
_i = MeterContainer_count_HP - 1;
while (_i >= 0)
{
    draw_sprite_(MeterCont_SPRITE_HP, 0, MeterCont_xl_HP + (_i << 3), MeterCont_yt_HP);
    _i--;
}
draw_sprite_(MeterHead_SPRITE_HP, 0, MeterHead_xl_HP, MeterHead_yt_HP);
draw_spr_aligned(global.SPR_ICON_ATK, Level_ATK_xl, Levels_yt, -1, -1);
draw_text_(Level_ATK_xl + 8, Levels_yt, string(f.level_atk), -1, -1);
draw_spr_aligned(global.SPR_ICON_MAG, Level_MAG_xl, Levels_yt, -1, -1);
draw_text_(Level_MAG_xl + 8, Levels_yt, string(f.level_mag), -1, -1);
draw_spr_aligned(global.SPR_ICON_LIF, Level_LIF_xl, Levels_yt, -1, -1);
draw_text_(Level_LIF_xl + 8, Levels_yt, string(f.level_lif), -1, -1);
draw_text_(XP_xl, XP_yt, XP_text, -1, -1);
if (NextLevel_can_draw)
{
    draw_sprite_(NextLevel_sprite, 0, NextLevel_x, NextLevel_y, -1, NextLevel_xscale);
}
if (Lives_can_draw)
{
    draw_spr_aligned(672, Lives_xl, Lives_yt, -1, -1, -1, -1);
    draw_text_(Lives_xl + 8, Lives_yt, Lives_text, -1, -1);
}
if (Keys_can_draw)
{
    draw_spr_aligned(673, Keys_xl, Keys_yt, -1, -1);
    draw_text_(Keys_xl + 8, Keys_yt, Keys_text, -1, -1);
}
pal_swap_reset();
if (SpellQueued_can_draw)
{
    draw_spr_aligned(SpellQueued_ICON_SPR, SpellQueuedIcon_xl, SpellQueuedIcon_yt, -1, -1, PI_MENU1);
    draw_text_(SpellQueued_xl, SpellQueued_yt, SpellQueued_text, -1, SpellQueued_palidx);
}
