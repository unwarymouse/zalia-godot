var _TIMING = 1 << argument[0];
if (g.counter1 & (_TIMING - 1))
{
    exit;
}
var _DIR = sign_(argument[1]);
var _END_PAD = argument[2];
var _ts = CURTAIN_TS;
var _tsrc = 0;
curtain_frame += _DIR;
if (!curtain_frame)
{
    curtain_frame = CURTAIN_FRAMES;
}
else if (curtain_frame > CURTAIN_FRAMES)
{
    curtain_frame = 1;
}
var _C1 = (_DIR && curtain_frame == 1) || (!_DIR && curtain_frame == CURTAIN_FRAMES);
var _complete = 1;
var _i = (CURTAIN_CLMS >> 1) - 1;
for (; _i >= 0; _i--)
{
    var _idx = _i << 1;
    if (!ds_grid_get(dg_curtain, _idx, 0) || ds_grid_get(dg_curtain, _idx, 1))
    {
        continue;
    }
    if (!_DIR && ds_grid_get(dg_curtain, _idx, 2) < curtain_lowest_row)
    {
        continue;
    }
    if (_DIR && curtain_frame == 1 && ds_grid_get(dg_curtain, _idx, 2) >= ds_grid_get(dg_curtain, _idx, 4))
    {
        ds_grid_set(dg_curtain, _idx, 1, 1);
        ds_grid_set(dg_curtain, _idx + 1, 1, 1);
    }
    else
    {
        var _depth = ds_grid_get(dg_curtain, _idx, 5);
        var _x = (CURTAIN_CLM + _idx) << 3;
        if (_C1)
        {
            if (_DIR)
            {
                _ts = CURTAIN_TS;
            }
            else
            {
                _ts = 0;
            }
            _tsrc = ds_list_find_value(dl_curtain_tsrc, 0);
            _y = ds_grid_get(dg_curtain, _idx, 2);
            _y--;
            _y = _y << 3;
            tile_change_1a(_depth, _x, _y, _ts, _tsrc);
            tile_change_1a(_depth, _x + 8, _y, _ts, _tsrc + 1);
            ds_grid_set(dg_curtain, _idx, 2, ds_grid_get(dg_curtain, _idx, 2) + _DIR);
            ds_grid_set(dg_curtain, _idx + 1, 2, ds_grid_get(dg_curtain, _idx + 1, 2) + _DIR);
        }
        _ts = CURTAIN_TS;
        _tsrc = ds_list_find_value(dl_curtain_tsrc, curtain_frame);
        var _y = ds_grid_get(dg_curtain, _idx, 2);
        _y--;
        _y = _y << 3;
        tile_change_1a(_depth, _x, _y, _ts, _tsrc);
        tile_change_1a(_depth, _x + 8, _y, _ts, _tsrc + 1);
        if (curtain_frame == CURTAIN_FRAMES)
        {
            if (_DIR)
            {
                _y = ds_grid_get(dg_curtain, _idx, 2);
                if (_y >= ds_grid_get(dg_curtain, _idx, 4) || _y >= ((GROUND_Y >> 3) - _END_PAD))
                {
                    ds_grid_set(dg_curtain, _idx, 1, 1);
                    ds_grid_set(dg_curtain, _idx + 1, 1, 1);
                    continue;
                }
            }
            else
            {
                _y = ds_grid_get(dg_curtain, _idx, 2);
                if (_y <= (ds_grid_get(dg_curtain, _idx, 3) + 4) || _y <= ((CEILNG_Y >> 3) + _END_PAD))
                {
                    ds_grid_set(dg_curtain, _idx, 1, 1);
                    ds_grid_set(dg_curtain, _idx + 1, 1, 1);
                    continue;
                }
            }
        }
        _complete = 0;
    }
}
if (_complete)
{
    for (_i = 0; _i < CURTAIN_CLMS; _i++)
    {
        ds_grid_set(dg_curtain, _i, 1, 0);
    }
}
if (_C1)
{
    curtain_lowest_row = 0;
    _i = (CURTAIN_CLMS >> 1) - 1;
    while (_i >= 0)
    {
        var _idx = _i << 1;
        if (ds_grid_get(dg_curtain, _idx, 0) && !ds_grid_get(dg_curtain, _idx, 1))
        {
            if (curtain_lowest_row < ds_grid_get(dg_curtain, _idx, 2))
            {
                curtain_lowest_row = ds_grid_get(dg_curtain, _idx, 2);
            }
        }
        _i--;
    }
}
return _complete;
