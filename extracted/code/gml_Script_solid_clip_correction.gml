var _y_PREV = y;
if (!is_undefined(cs_btm_inst) && instance_exists(cs_btm_inst))
{
    var _y = y;
    switch (3)
    {
        case 1:
            _y = cs_btm_inst.BodyHB_yt - hh_;
            break;
        case 2:
            _y = csBtm1Y - cs_btm_inst.yt;
            _y = (_y >> 3) << 3;
            _y = cs_btm_inst.yt + _y;
            _y = max(_y, cs_btm_inst.BodyHB_yt);
            _y -= hh_;
            break;
        case 3:
            if (csBtm1Y < (cs_btm_inst.BodyHB_yt + 8))
            {
                _y = cs_btm_inst.BodyHB_yt - hh_;
            }
            break;
    }
    set_xy(id, x, _y);
    updateCSPoints();
    return y - _y_PREV;
}
updateCSPoints();
var _CS_Y = csBtm1Y;
var _Y1 = _CS_Y - 1;
if (!(_Y1 + 1))
{
    return y - _y_PREV;
}
var _X0 = (global.dg_solid_w << 3) - 1;
var _X1 = clamp(csBtm1X, 0, _X0);
var _X2 = clamp(csBtm2X, 0, _X0);
if (!(ds_grid_get(global.dg_solid, _X1 >> 3, _Y1 >> 3) & 255) && !(ds_grid_get(global.dg_solid, _X2 >> 3, _Y1 >> 3) & 255))
{
    return y - _y_PREV;
}
if ((csBtm1Y >> 3) >= 0 && (csBtm1Y >> 3) < global.dg_solid_h)
{
    var _C1 = csBtm1Y & 7;
    if (_C1 || csBtm1Y)
    {
        if (!_C1 && !argument0)
        {
            return y - _y_PREV;
        }
        var _C2 = is_ancestor_(object_index, 189, 190, 191);
        var _c3 = 0;
        if (_C2)
        {
            _c3 = isVal(ds_grid_get(g.dg_RmTile_Break, _X1 >> 3, _Y1 >> 3) & 255, 160, 163, 168, 171) || isVal(ds_grid_get(g.dg_RmTile_Break, _X2 >> 3, _Y1 >> 3) & 255, 160, 163, 168, 171);
        }
        if (_c3 && !_C1)
        {
            return y - _y_PREV;
        }
        var _yt = (csBtm1Y >> 3) << 3;
        _yt -= (!(csBtm1Y & 7) << 3);
        _yt -= (csBtm1Y - yt);
        set_xlyt(id, xl, _yt);
        updateCSPoints();
        if (argument0)
        {
            _c3 = 0;
            if (_C2)
            {
                _c3 = isVal(ds_grid_get(g.dg_RmTile_Break, _X1 >> 3, (csBtm1Y - 1) >> 3) & 255, 160, 163, 168, 171) || isVal(ds_grid_get(g.dg_RmTile_Break, _X2 >> 3, (csBtm2Y - 1) >> 3) & 255, 160, 163, 168, 171);
            }
            if (!_c3)
            {
                csBtm1Y--;
                csBtm2Y--;
                if (csBtmColliding_1a())
                {
                    set_xy(id, x, y - 8);
                }
                updateCSPoints();
            }
        }
    }
}
return y - _y_PREV;
