GO_update_cs();
if (can_leave_kid)
{
    var _i = ds_grid_width(dg_kids) - 1;
    while (_i >= 0)
    {
        if (ds_grid_get(dg_kids, _i, 0))
        {
            ds_grid_set_post(dg_kids, _i, 0, ds_grid_get(dg_kids, _i, 0) - 1);
        }
        if (!ds_grid_get(dg_kids, _i, 0))
        {
        }
        else if (!global.pc.ogr && rectInRect(ds_grid_get(dg_kids, _i, 1) - 2, ds_grid_get(dg_kids, _i, 2) - 2, 4, 4, global.pc.x - 6, global.pc.yt, 12, global.pc.hh))
        {
            ds_grid_set(dg_kids, _i, 0, 0);
        }
        _i--;
    }
}
if (ver == 1 || ver == 2)
{
    GOB_update_2();
    if (cs & 4)
    {
        solid_clip_correction(vspd && vspd < 128);
        if (vspd > 14)
        {
            if (abs8b(hspd) == hspd_jump)
            {
                hspd = (hspd >> 1) | (hspd & 128);
            }
            set_xy(id, x, y - 1);
            if (vspd > 48)
            {
                vspd = 241;
            }
            else
            {
                vspd = 248;
            }
        }
        else
        {
            hspd = 0;
            vspd = 0;
            if (abilities & 8 && !timer && !ogr)
            {
                hspd = (hspd_jump * dir_to_pc_(id)) & 255;
                vspd = vspd_jump;
                if (can_leave_kid)
                {
                    var _i = ds_grid_width(dg_kids) - 1;
                    while (_i >= 0)
                    {
                        if (ds_grid_get(dg_kids, _i, 0))
                        {
                        }
                        else
                        {
                            ds_grid_set(dg_kids, _i, 0, DUR_KID);
                            ds_grid_set(dg_kids, _i, 1, x);
                            ds_grid_set(dg_kids, _i, 2, (yt + hh) - 2);
                            break;
                        }
                        _i--;
                    }
                }
                ogr = 1;
            }
            else
            {
                if (abilities & 8 && ogr)
                {
                    timer = DUR_DELAY_JUMP;
                    if (ogr == 2)
                    {
                        timer -= 32;
                    }
                    else if (!(rand() & 3))
                    {
                        timer += (32 * sign_(g.counter1 & 1));
                    }
                }
                ogr = 0;
            }
        }
    }
    else
    {
        if (!ogr)
        {
            ogr = 2;
        }
        vspd = (vspd + 1) & 255;
        if ((abs8b(vspd) & 127) >= vspd_MAX)
        {
            vspd = byte(vspd_MAX * sign_(vspd < 128));
        }
    }
    if (cs & 3 && vspd < 128)
    {
        hspd = 0;
    }
    if (!(cs & 3))
    {
        updateX();
    }
    updateY();
    if (cs & 16)
    {
        enemy_collide_pc_body();
    }
    GO_vspd_update1();
}
if (ver == 3 || ver == 4 || ver == 5)
{
    if (timer)
    {
        update_EF11();
        if (timer == 1)
        {
            hp = 0;
            state = 0;
        }
    }
    else
    {
        var _PC_REACT = 2;
        var _PC_VSPD = global.pc.vspd;
        GOB_update_2();
        stun_timer = 0;
        if (cs & 112)
        {
            timer = DUR_FADE1;
        }
        if (isVal(ver, 3, 4) && cs & 96)
        {
            aud_play_sound(get_audio_theme_track("_StrikeEnemy"));
        }
        if (isVal(ver, 3, 4) && cs & 16)
        {
            enemy_collide_pc_body();
        }
        if (_PC_REACT == 2 || (_PC_REACT == 1 && ver == 5))
        {
            if (cs & 32 && isVal(global.pc.behavior, global.pc.behavior_STAB_UP, global.pc.behavior_STAB_DOWN))
            {
                global.pc.vspd = _PC_VSPD;
            }
        }
    }
    hp = 255;
}
if (ver == 6)
{
    if (size != 1)
    {
        GOB_update_2();
    }
    else
    {
        update_EF11();
    }
    hspd = 0;
    if (cs & 16)
    {
        if (size == 1)
        {
            state = 0;
        }
        else
        {
            enemy_collide_pc_body();
        }
    }
}
