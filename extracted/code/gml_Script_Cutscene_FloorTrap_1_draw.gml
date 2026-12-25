if (sub_state != sub_state_DONE)
{
    var _DIST = Trigger_DIST + 24;
    var _SPR;
    if (inRange(global.pc.x, Zelda_X - _DIST, Zelda_X + _DIST))
    {
        _SPR = Zelda_SPR1;
    }
    else
    {
        _SPR = Zelda_SPR2;
    }
    draw_sprite_(_SPR, 0, Zelda_X, Zelda_Y, Zelda_PI, Zelda_XSCALE);
}
if (sub_state != sub_state_ACTIVE)
{
    exit;
}
if (CrumbleGround_state == 2 || CrumbleGround_state == 3)
{
    depth = CrumbleGround_DEPTH;
    var _IDX = CrumbleGround_state == 3;
    var _ts;
    if (CrumbleGround_state == 2)
    {
        _ts = CrumbleGround1_TS;
    }
    else
    {
        _ts = CrumbleGround2_TS;
    }
    pal_swap_set(global.palette_image, global.PI_BGR1);
    var _count = CrumbleGround_Block_CLMS * CrumbleGround_Block_ROWS;
    for (var _i = 0; _i < _count; _i++)
    {
        var _clm = CrumbleGround_CLM + ((_i % CrumbleGround_Block_CLMS) << 1);
        var _row = CrumbleGround_ROW + ((_i div CrumbleGround_Block_CLMS) << 1);
        for (var _j = 0; _j < 4; _j++)
        {
            var _x = _clm + (_j & 1);
            _x = _x << 3;
            var _y = _row + (_j > 1);
            _y = _y << 3;
            var _idx;
            if (CrumbleGround_state == 3 && timer <= (CrumbleGround2_DUR >> 1))
            {
                _idx = (_j ^ 1) | (_j & 2);
            }
            else
            {
                _idx = _j;
            }
            var _tsrc = ds_grid_get(dg_TSRC, _IDX, _idx);
            var _ts_x = ((_tsrc >> 0) & 15) << 3;
            var _ts_y = ((_tsrc >> 4) & 15) << 3;
            draw_background_part(_ts, _ts_x, _ts_y, 8, 8, _x, _y);
        }
    }
    pal_swap_reset();
    pal_swap_set(global.palette_image, global.PI_BGR2);
    for (var _i = 0; _i < MetalBlock_COUNT; _i++)
    {
        var _clm = MetalBlock_CLM + (_i << 1);
        var _row = MetalBlock_ROW;
        if (_clm > (g.rm_clms - 2))
        {
            break;
        }
        for (var _j = 0; _j < 4; _j++)
        {
            var _x = (_clm + (_j & 1)) << 3;
            var _y = (_row + (_j > 1)) << 3;
            var _idx;
            if (CrumbleGround_state == 3 && timer <= (CrumbleGround2_DUR >> 1))
            {
                _idx = (_j ^ 1) | (_j & 2);
            }
            else
            {
                _idx = _j;
            }
            var _tsrc = ds_grid_get(dg_TSRC, _IDX, _idx);
            var _ts_x = ((_tsrc >> 0) & 15) << 3;
            var _ts_y = ((_tsrc >> 4) & 15) << 3;
            draw_background_part(_ts, _ts_x, _ts_y, 8, 8, _x, _y);
        }
    }
    pal_swap_reset();
}
