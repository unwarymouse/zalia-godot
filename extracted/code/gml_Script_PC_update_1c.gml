GO_update_cs();
control = 0;
if (ds_grid_width(g.dg_RmTile_Liquid))
{
    var _clm = cp1X >> 3;
    var _row = cp1Y >> 3;
    if (is_in_grid(_clm, _row, ds_grid_width(g.dg_RmTile_Liquid), ds_grid_height(g.dg_RmTile_Liquid)) && (ds_grid_get(g.dg_RmTile_Liquid, _clm, _row) & 255) == 172 && !(cs & 4))
    {
        aud_play_sound(get_audio_theme_track("_PC_Damage"));
        var _damage = get_stat_max("_Heart");
        var _FAIRY1 = f.items & 256;
        if (_FAIRY1)
        {
            _damage = 64;
        }
        if (g.DevTools_state && g.dev_invState & 3)
        {
            _damage = 0;
        }
        adjust_stat(-_damage, 0);
        if (_FAIRY1 && f.hp)
        {
            RescueFairy_sprite = ds_list_find_value(g.dl_Fairy_SPRITES, sign(g.counter1 & 4));
        }
        DrownLiquid_y = _row << 3;
        DrownLiquid_depth = (ds_grid_get(g.dg_RmTile_Liquid, _clm, _row) >> 8) & 255;
        DrownLiquid_depth = ds_list_find_value(g.dl_TILE_DEPTHS, DrownLiquid_depth);
        stun_timer = 16;
        state = state_DROWN;
        exit;
    }
}
if (!iframes_timer && ds_grid_width(g.dg_RmTile_Spike))
{
    if (!g.DevTools_state || (g.dev_invState & 3) != 2)
    {
        var _SPIKE_CLMS = ds_grid_width(g.dg_RmTile_Spike);
        var _SPIKE_ROWS = ds_grid_height(g.dg_RmTile_Spike);
        var _HB_CLMS = ((csTop2X - csTop1X) >> 3) + 2;
        var _HB_ROWS = ((csBtm1Y - csTop1Y) >> 3) + 2;
        for (var _i = 0; _i < _HB_CLMS; _i++)
        {
            for (var _j = 0; _j < _HB_ROWS; _j++)
            {
                var _hb_clm = min(csTop2X - 1, csTop1X + (_i << 3)) >> 3;
                var _hb_row = min(csBtm1Y, csTop1Y + (_j << 3)) >> 3;
                if (is_in_grid(_hb_clm, _hb_row, _SPIKE_CLMS, _SPIKE_ROWS))
                {
                    if ((ds_grid_get(g.dg_RmTile_Spike, _hb_clm, _hb_row) & 255) == 208 || (ds_grid_get(g.dg_RmTile_Spike, _hb_clm, _hb_row) & 255) == 209)
                    {
                        var _damage = 16;
                        if (g.DevTools_state && g.dev_invState & 3)
                        {
                            _damage = 0;
                        }
                        PC_take_damage(-4, _damage);
                        exit;
                    }
                }
            }
        }
    }
}
if (ds_grid_width(g.dg_RmTile_Break))
{
    var _clm, _row;
    if (g.mod_CRUMBLE_TILES == 1)
    {
        _clm = csBtm1X >> 3;
        _row = csBtm1Y >> 3;
        if (!is_in_grid(_clm, _row, ds_grid_width(g.dg_RmTile_Break), ds_grid_height(g.dg_RmTile_Break)) || !isVal(ds_grid_get(g.dg_RmTile_Break, _clm, _row) & 255, 163, 171))
        {
            _clm = csBtm2X >> 3;
            _row = csBtm2Y >> 3;
        }
    }
    if (is_in_grid(_clm, _row, ds_grid_width(g.dg_RmTile_Break), ds_grid_height(g.dg_RmTile_Break)) && isVal(ds_grid_get(g.dg_RmTile_Break, _clm, _row) & 255, 163, 171))
    {
        var _COUNT = ds_grid_width(g.dg_tile_anim);
        for (var _i = 0; _i < _COUNT; _i++)
        {
            if (isVal(ds_grid_get(g.dg_tile_anim, _i, 0), 163, 171) && !ds_grid_get(g.dg_tile_anim, _i, 1))
            {
                var _clm2 = 0;
                var _row2 = 0;
                if (_clm)
                {
                    _clm2 = _clm - 1;
                    while (is_in_grid(_clm2, _row, ds_grid_width(g.dg_RmTile_Break), ds_grid_height(g.dg_RmTile_Break)) && isVal(ds_grid_get(g.dg_RmTile_Break, _clm2, _row) & 255, 163, 171))
                    {
                        _clm2--;
                        if (!(_clm2 + 1))
                        {
                            break;
                        }
                    }
                    _clm2++;
                    _clm -= ((_clm & 1) != (_clm2 & 1));
                }
                if (_row)
                {
                    _row2 = _row - 1;
                    while (is_in_grid(_clm, _row2, ds_grid_width(g.dg_RmTile_Break), ds_grid_height(g.dg_RmTile_Break)) && isVal(ds_grid_get(g.dg_RmTile_Break, _clm, _row2) & 255, 163, 171))
                    {
                        _row2--;
                        if (!(_row2 + 1))
                        {
                            break;
                        }
                    }
                    _row2++;
                    _row -= ((_row & 1) != (_row2 & 1));
                }
                ds_grid_set(g.dg_tile_anim, _i, 0, ds_grid_get(g.dg_RmTile_Break, _clm, _row) & 255);
                ds_grid_set(g.dg_tile_anim, _i, 1, 1);
                ds_grid_set(g.dg_tile_anim, _i, 3, 1);
                ds_grid_set(g.dg_tile_anim, _i, 5, (_row << 8) | _clm);
                ds_grid_set(g.dg_tile_anim, _i, 6, ds_list_find_value(g.dl_TILE_DEPTHS, ds_grid_get(g.dg_RmTile_Break, _clm, _row) >> 8));
                if ((ds_grid_get(g.dg_RmTile_Break, _clm, _row) & 255) == 171)
                {
                    ds_grid_set(g.dg_tile_anim, _i, 8, 1);
                }
                for (var _j = 0; _j < 4; _j++)
                {
                    _clm2 = _clm + (_j & 1);
                    _row2 = _row + (_j > 1);
                    if (is_in_grid(_clm2, _row2, ds_grid_width(g.dg_RmTile_Break), ds_grid_height(g.dg_RmTile_Break)))
                    {
                        ds_grid_set(g.dg_RmTile_Break, _clm2, _row2, 0);
                        aud_play_sound(get_audio_theme_track("_BridgeCrumble"));
                    }
                }
                break;
            }
        }
    }
}
if (ds_grid_width(g.dg_RmTile_Liquid))
{
    var _clm = cp1X >> 3;
    var _row = (cp1Y - 4) >> 3;
    if (is_in_grid(_clm, _row, ds_grid_width(g.dg_RmTile_Liquid), ds_grid_height(g.dg_RmTile_Liquid)) && (ds_grid_get(g.dg_RmTile_Liquid, _clm, _row) & 255) == 173)
    {
        control |= (control_MOVE1 | control_DRAW1 | control_SOUND1);
    }
}
if (state != state_NORMAL)
{
    exit;
}
if (g.exit_leave)
{
    exit;
}
var _exit = -4;
var _CARRY = is_undefined(colliding_elevator) || !instance_exists(colliding_elevator);
var _W = 16;
var _H = hh + _CARRY;
var _XL = x - (_W >> 1);
var _YT = yt;
with (Exit)
{
    if (open && rectInRect(BodyHB_xl, BodyHB_yt, BodyHB_w, BodyHB_h, _XL, _YT, _W, _H))
    {
        _exit = id;
        break;
    }
}
if (!_exit && g.in_safe_encounter && (g.exit_enter.exitNum & 240) == g.EXIT_DIR_MID)
{
    var _DIST = 160;
    if (x < (g.exit_enter.xc - _DIST) || x >= (g.exit_enter.xc + _DIST))
    {
        with (Exit)
        {
            if (exitNum & (g.EXIT_DIR_LEFT | g.EXIT_DIR_RIGHT))
            {
                _exit = id;
                break;
            }
        }
        if (_exit)
        {
            hspd = 0;
            g.exit_leave = _exit;
            show_debug_message("exit side");
            exit;
        }
    }
}
if (!_exit && !g.exit_leave && g.exit_leave_pending && g.exit_leave_pending.open && g.exit_leave_pending.side & 4)
{
    if (yb < (cam_yb_max() - 8))
    {
        g.exit_leave_pending = -4;
    }
    else if ((pc_is_fairy() && yb >= (cam_yb_max() + 28)) || (!pc_is_fairy() && yb >= (cam_yb_max() + 56)))
    {
        _exit = g.exit_leave_pending;
        g.exit_leave = _exit;
        show_debug_message("exit down");
        exit;
    }
}
if (_exit)
{
    updateCSPoints();
    switch (_exit.exit_type & 240)
    {
        case g.EXIT_TYPE_ELEVATOR:
            if (colliding_elevator && !g.EnterRoom_control_timer)
            {
                var _DIST = ((hh >> 2) * 3) - 1;
                if ((_exit.side & Input.vHeld && !inRange(yb, cam_yt_min(), cam_yb_max() + _DIST)) || (_exit.side & Input.hHeld && !ocsH4(id)))
                {
                    set_xy(id, 120, y);
                    g.exit_leave = _exit;
                    show_debug_message("exit elevator");
                }
            }
            break;
        case g.EXIT_TYPE_PIPE:
            if (Input.dHeld && !(Input.held_0 & Input.D) && !ogr && wINwAll(x - 8, 16, _exit.xl, _exit.ww))
            {
                pipe_sink_timer = 37;
                g.exit_leave = _exit;
                show_debug_message("exit pipe");
            }
            break;
        case g.EXIT_TYPE_DOOR:
            if (Input.Up_held && !ogr && !(Input.held_0 & Input.U) && (cp1Y >> 3) == ((_exit.yt + _exit.hh) >> 3) && inRange(x, _exit.xl + 3, (_exit.xl + _exit.ww) - 3))
            {
                g.exit_leave = _exit;
                show_debug_message("exit door");
            }
            break;
        case g.EXIT_TYPE_STANDARD:
            if (_exit.side & 3)
            {
                if (!(g.view_lock_boss & (_exit.side & 3)) && !g.EnterRoom_control_timer)
                {
                    if (!ocsH4(id) || !inRange(x, 0, g.rm_w - 1))
                    {
                        hspd = 0;
                        g.exit_leave = _exit;
                        show_debug_message("exit side");
                    }
                }
                break;
            }
            if (_exit.side & 4)
            {
                if (!g.exit_leave_pending)
                {
                    g.exit_leave_pending = _exit;
                }
                if ((pc_is_fairy() && yb >= (cam_yb_max() + 28)) || (!pc_is_fairy() && yb >= (cam_yb_max() + 56)))
                {
                    if (g.exit_leave_pending)
                    {
                        g.exit_leave = g.exit_leave_pending;
                    }
                    else
                    {
                        g.exit_leave = _exit;
                    }
                    show_debug_message("exit down");
                }
                break;
            }
            break;
    }
}
