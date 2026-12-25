GO_update_cs();
if (isVal(sub_state, SUB_STATE_IDLE1, SUB_STATE_LAUNCH_COUNTDOWN))
{
    if ((ds_grid_get(g.dg_RmTile_Break, xl >> 3, yt >> 3) & 255) != UNIQUE)
    {
        timer = 0;
        sub_state = SUB_STATE_DONE1;
        exit;
    }
}
else if (isVal(sub_state, SUB_STATE_ATK1, SUB_STATE_ATK2))
{
    GOB_update_2();
    if (state != state_NORMAL || !rectInRect(xl, yt, ww, hh, cam_xl_min(), cam_yt_min(), cam_x_range(), cam_y_range()))
    {
        sub_state = SUB_STATE_DONE1;
        exit;
    }
    else if (cs & 112)
    {
        if (cs & 16)
        {
            enemy_collide_pc_body();
        }
        stun_timer = 0;
        audio_stop_sound(get_audio_theme_track("_StrikeEnemy"));
        aud_play_sound(get_audio_theme_track("_BlockBreak"));
        anim_frame = 0;
        timer = ds_grid_get(dg_anim, anim_frame, 0);
        sub_state = SUB_STATE_BREAK;
        exit;
    }
    else if (sub_state == SUB_STATE_ATK2)
    {
        var _CLMS = global.dg_solid_w;
        var _ROWS = global.dg_solid_h;
        for (var _i = 0; _i < 9; _i++)
        {
            var _x = _i % 3;
            var _y = _i div 3;
            _x = (xl + (_x << 3)) - (_x == 2);
            _y = (yt + (_y << 3)) - (_y == 2);
            _x = _x >> 3;
            _y = _y >> 3;
            if (!_x || _x >= _CLMS || !_y || _y >= _ROWS)
            {
                continue;
            }
            if (ds_grid_get(global.dg_solid, _x, _y) && !ds_grid_get(g.dg_RmTile_Break, _x, _y))
            {
                aud_play_sound(get_audio_theme_track("_BlockBreak"));
                anim_frame = 0;
                timer = ds_grid_get(dg_anim, anim_frame, 0);
                sub_state = SUB_STATE_BREAK;
                exit;
            }
        }
    }
}
else if (sub_state == SUB_STATE_BREAK)
{
    update_EF11();
}
switch (sub_state)
{
    case SUB_STATE_IDLE1:
        if (timer)
        {
            break;
        }
        break;
    case SUB_STATE_LAUNCH_COUNTDOWN:
        if (timer)
        {
            break;
        }
        if (point_distance(x, y, global.pc.x, global.pc.y) > AGRO_DIST)
        {
            break;
        }
        if (LaunchCountdown_timer)
        {
            LaunchCountdown_timer--;
            break;
        }
        hspd = 0;
        vspd = 0;
        switch (ver)
        {
            case 1:
                vspd = (AIM_SPD * -sign_(y - global.pc.y)) & 255;
                break;
            case 2:
                hspd = (AIM_SPD * -sign_(x - global.pc.x)) & 255;
                break;
            case 3:
                vspd = (AIM_SPD * -sign_(y - global.pc.y)) & 255;
                break;
                hspd = (AIM_SPD * -sign_(x - global.pc.x)) & 255;
                break;
        }
        Tyell_update_1();
        can_draw_self = 1;
        timer = AGRO_DUR;
        sub_state = SUB_STATE_ATK1;
        break;
    case SUB_STATE_ATK1:
        if (timer)
        {
            break;
        }
        if (hspd)
        {
            updateX();
            if (!((global.pc.x - x) * sign8b(hspd)))
            {
                set_xy(id, global.pc.x, y);
                hspd = 0;
                vspd = (ATCK_SPD * -sign_(y - global.pc.y)) & 255;
                timer = ATK_DELAY1_DUR;
                sub_state = SUB_STATE_ATK2;
            }
        }
        else if (vspd)
        {
            var _PC_Y = global.pc.y - 8;
            if (ATK_LEVEL)
            {
                _PC_Y += 16;
            }
            if (!((_PC_Y - y) * sign8b(vspd)))
            {
                hspd = (ATCK_SPD * -sign_(x - global.pc.x)) & 255;
                vspd = 0;
                timer = ATK_DELAY1_DUR;
                sub_state = SUB_STATE_ATK2;
            }
            else
            {
                updateY();
            }
        }
        break;
    case SUB_STATE_ATK2:
        if (timer)
        {
            break;
        }
        if (hspd)
        {
            updateX();
        }
        if (vspd)
        {
            updateY();
        }
        break;
    case SUB_STATE_BREAK:
        if (timer)
        {
            break;
        }
        anim_frame++;
        if (anim_frame >= ds_grid_width(dg_anim))
        {
            timer = 32;
            sub_state = SUB_STATE_DONE1;
        }
        else
        {
            timer = ds_grid_get(dg_anim, anim_frame, 0);
        }
        break;
    case SUB_STATE_DONE1:
        if (timer)
        {
            break;
        }
        can_draw_self = 0;
        GOB_update_data_defeated(id);
        sub_state = SUB_STATE_DONE;
        break;
    case SUB_STATE_DONE:
        if (timer)
        {
            break;
        }
        can_draw_self = 0;
        Tyell_update_1();
        state = 0;
        if (g.mod_destroy_go_on_death)
        {
            GO_destroy_1a();
        }
        break;
}
