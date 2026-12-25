for (var _i = 0; _i < 5; _i++)
{
    var _xOff;
    if (isVal(_i, 4))
    {
        _xOff = 8;
    }
    else if (isVal(_i, 3, 2))
    {
        _xOff = -8;
    }
    else if (isVal(_i, 1, 0))
    {
        _xOff = -24;
    }
    var _x = xl + _xOff + 1;
    var _carry = (byte(xl) + byte(_xOff)) > 255;
    _carry = ((xl >> 8) + byte(255 + (_i < 4)) + _carry) > 255;
    var _yOff;
    if (isVal(_i, 2))
    {
        _yOff = 0;
    }
    else if (isVal(_i, 0, 4))
    {
        _yOff = 4;
    }
    else if (isVal(_i, 1, 3))
    {
        _yOff = 8;
    }
    var _y = yt + _yOff + _carry;
    with (GameObject_create(_x, _y, 52, 1))
    {
        hspd = ((ds_list_find_value(g.dl_RandomOG, 2 + update_idx) & 31) + 240) & 255;
        vspd = 208;
        HP_IDX = 28;
        hp = ds_list_find_value(g.dl_HP, HP_IDX);
        stun_timer = 1;
    }
}
