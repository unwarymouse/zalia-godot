switch (g.mod_IronKnuckle_ShieldAI)
{
    case 0:
        if (yt != global.pc.yt)
        {
            if ((global.pc.yt + 10) >= yt)
            {
                ShieldHB_idx = ShieldHB_IDX_LOW;
            }
            else
            {
                ShieldHB_idx = ShieldHB_IDX_HGH;
            }
        }
        else if (Input.Attack_pressed && rand() & (3 >> is_ver(id, 71, 1)))
        {
            if (Input.dHeld)
            {
                ShieldHB_idx = ShieldHB_IDX_LOW;
            }
            else
            {
                ShieldHB_idx = ShieldHB_IDX_HGH;
            }
        }
        break;
    case 1:
        if (stun_timer)
        {
            delay_shield_chance = -1;
        }
        if (tmr_delay_shield)
        {
            tmr_delay_shield--;
            if (!tmr_delay_shield && _IN_DIST_ATK)
            {
                delay_shield_chance = -1;
            }
        }
        if (_IN_DIST_ATK)
        {
            if (global.pc.ogr)
            {
                if ((global.pc.yt + 10) >= yt)
                {
                    ShieldHB_idx = ShieldHB_IDX_LOW;
                }
                else
                {
                    ShieldHB_idx = ShieldHB_IDX_HGH;
                }
                delay_shield_chance = -1;
                tmr_delay_shield = 0;
            }
            else if ((Input.dHeld && ShieldHB_idx == ShieldHB_IDX_HGH) || (!Input.dHeld && ShieldHB_idx == ShieldHB_IDX_LOW))
            {
                if (!tmr_delay_shield && _QUAL_ATCK)
                {
                    var _dl_chances = ds_list_create();
                    ds_list_add(_dl_chances, 32);
                    ds_list_add(_dl_chances, 64);
                    ds_list_add(_dl_chances, 128);
                    ds_list_add(_dl_chances, 240);
                    var _chance = 0;
                    if (delay_shield_chance < 0)
                    {
                        delay_shield_chance = 0;
                    }
                    else
                    {
                        _chance = ds_list_find_value(_dl_chances, delay_shield_chance);
                    }
                    if (behavior)
                    {
                        _chance = 128;
                    }
                    if (rand() < _chance)
                    {
                        delay_shield_chance = -1;
                        tmr_delay_shield = DUR_DELAY_SHIELD1;
                    }
                    else
                    {
                        if (Input.dHeld)
                        {
                            ShieldHB_idx = ShieldHB_IDX_LOW;
                        }
                        else
                        {
                            ShieldHB_idx = ShieldHB_IDX_HGH;
                        }
                        delay_shield_chance += (delay_shield_chance < (ds_list_size(_dl_chances) - 1));
                        tmr_delay_shield = 0;
                    }
                    ds_list_destroy(_dl_chances);
                    _dl_chances = undefined;
                }
            }
            else if (tmr_delay_shield)
            {
                delay_shield_chance = 1;
                tmr_delay_shield = 0;
            }
            else
            {
            }
        }
        break;
}
