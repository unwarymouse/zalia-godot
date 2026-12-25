Geldarm_udp();
for (var _i = 0; _i < EYE_CNT; _i++)
{
    if (state != state_NORMAL)
    {
        ds_list_set(dl_eye_spr, _i, 0);
    }
    else if (ds_list_find_value(dl_tmr_revive, _i))
    {
        ds_list_set(dl_eye_spr, _i, EYE_CLSD_SPR);
    }
    else
    {
        ds_list_set(dl_eye_spr, _i, EYE_OPEN_SPR);
    }
    if (stun_timer)
    {
        ds_list_set(dl_pal_idx, _i, GO_update_pal_flash(g.counter1, 2));
    }
    else
    {
        ds_list_set(dl_pal_idx, _i, palidx_def);
    }
}
if (state == state_NORMAL && inRange(stun_timer, 1, DELAY_EXPL))
{
    var _time = 0;
    for (var _i = 0; _i < EYE_CNT; _i++)
    {
        _time = _i << 3;
        if (inRange(stun_timer, _time, DELAY_EXPL))
        {
            if (inRange(stun_timer, _time + 4, DELAY_EXPL))
            {
                ds_list_set(dl_eye_spr, _i, EYE_CLSD_SPR);
            }
            else
            {
                ds_list_set(dl_eye_spr, _i, EYE_OPEN_SPR);
                ds_list_set(dl_pal_idx, _i, palidx_def);
            }
        }
        else
        {
            ds_list_set(dl_eye_spr, _i, 0);
        }
    }
}
