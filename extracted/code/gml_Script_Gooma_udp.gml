can_draw_self = 1;
palidx = palidx_def;
if (g.view_lock_boss && (hspd || attack_state))
{
    if ((counter & 7) >= 3 && (counter & 7) <= 5)
    {
        GO_set_sprite(id, 326);
    }
    else
    {
        GO_set_sprite(id, 325);
    }
    if (!pending_death && attack_state)
    {
        if (attack_state == attack_state_SWING)
        {
            GO_set_sprite(id, 327);
        }
        else if (g.counter1 & 8)
        {
            GO_set_sprite(id, 324);
        }
        else
        {
            GO_set_sprite(id, 323);
        }
    }
}
else
{
    GO_set_sprite(id, 323);
}
Weapon_Ball_sprite = 0;
Weapon_Chain_sprite = 0;
if (!pending_death && attack_state)
{
    switch (attack_state)
    {
        case attack_state_DRAWBACK:
            Weapon_Ball_sprite = 303;
            var _idx = timer >> 1;
            _idx &= 7;
            if (facing_dir)
            {
                _idx ^= 7;
            }
            var _data = "04FCF8FC040C100C";
            SwordHB_xoff = str_hex(_data, _idx);
            SwordHB_xoff -= ((SwordHB_xoff & 128) << 1);
            _data = "080C141C201C140C";
            SwordHB_yoff = str_hex(_data, _idx);
            SwordHB_xoff += g.HB_ADJ_X;
            SwordHB_yoff += g.HB_ADJ_Y;
            break;
        case attack_state_SWING:
            if (wINwAll(x - ww_ - 8, ww + 8, viewXL(), viewW()))
            {
                var _DATA = "24282C3034382C20";
                _DATA += "E4E0DCD8D4D0DCE8";
                var _DIFF = str_hex(_DATA, ((g.counter1 >> 1) & 7) + (!facing_dir << 3));
                _DIFF -= ((_DIFF & 128) << 1);
                if ((xl + _DIFF) >= viewXL() && (xl + _DIFF) <= viewXR())
                {
                    Weapon_Ball_sprite = 303;
                    Weapon_Chain_sprite = 304;
                    SwordHB_xoff = _DIFF;
                    SwordHB_yoff = 18;
                    var _XOFF = 16;
                    if (facing_dir)
                    {
                        _XOFF = -24;
                    }
                    Weapon_Chain_x = xl + SwordHB_xoff + _XOFF;
                    Weapon_Chain_x += ((g.counter1 & 1) << 3);
                    Weapon_Chain_x += 4;
                }
            }
            break;
    }
    if (SwordHB_yoff != 0)
    {
        SwordHB_yoff += 9;
    }
    Weapon_Ball_x = xl + SwordHB_xoff + 8;
    Weapon_Ball_y = (yt + SwordHB_yoff) - 1;
}
