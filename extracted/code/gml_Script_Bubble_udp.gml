can_draw_self = 1;
if (is_dormant)
{
    spr_aura = 0;
    spr_skul = SPR_SKUL_2;
    xScale = 1;
}
else
{
    palidx_base = GO_update_pal_flash(g.counter1, 1 << sign(ver & VER_BIT_GIAN));
    if (ver & VER_BIT_STAB)
    {
        spr_aura = SPR_AURA_1B;
    }
    else
    {
        spr_aura = SPR_AURA_1A;
    }
    spr_skul = SPR_SKUL_1;
}
