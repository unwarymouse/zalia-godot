var _RAND = rand();
facing_dir = dir_to_pc(id);
if (behavior)
{
    var _behaviorCopy = behavior;
    if (!control)
    {
        behavior = (behavior + 1) & 255;
    }
    if (!control && _behaviorCopy != 2)
    {
        control = 16;
        if (avail_uidx_goc(32) != -1)
        {
            var _p = GOC1_create(xl, yt, facing_dir, projectile, projectile_ver);
            var _diff = goDist1();
            if (_diff & 128)
            {
                _diff ^= 255;
            }
            var _carry;
            if (_diff & 3)
            {
                _carry = 1;
            }
            else
            {
                _carry = 0;
            }
            _diff = _diff >> 2;
            if (!facing_dir)
            {
                _diff ^= 255;
            }
            _p.hspd = byte(_diff + global.pc.hspd + _carry);
            var _data = "DCE4ECF4F8000000";
            var _idx = (global.pc.yt >> 5) & 7;
            _p.vspd = str_hex(_data, _idx);
        }
    }
    else if (control)
    {
        control--;
    }
    else
    {
        behavior = 0;
    }
}
update_EF11();
switch (counter & 3)
{
    case 0:
        if (!timer)
        {
            switch (ver)
            {
                case 1:
                    var _x = _RAND >> 1;
                    var _carry = _RAND & 1;
                    _x += (64 + _carry);
                    _carry = _x > 255;
                    _x &= 255;
                    _x += (global.pc.hspd + _carry);
                    _carry = _x > 255;
                    _x &= 255;
                    _x += (global.pc.hspd + _carry);
                    _carry = _x > 255;
                    _x &= 255;
                    _x += (global.pc.hspd + _carry);
                    _carry = _x > 255;
                    _x &= 255;
                    _x += (g.view_xl_og + _carry);
                    set_xlyt(id, _x, yt);
                    timer = (_x & 31) + 36;
                    break;
                case 2:
                    if (!wINw(Wall_XL + 8, Wall_W - 16, viewXL(), viewW()))
                    {
                        break;
                    }
                    var _W = min(viewXR(), Wall_XR) - max(viewXL(), Wall_XL);
                    var _x = max(viewXL(), Wall_XL) + irandom(_W);
                    if (global.pc.hspd)
                    {
                        _x += (8 * sign_(global.pc.hspd < 128));
                    }
                    _x = clamp(_x, Wall_XL, Wall_XR);
                    set_xy(id, _x, y);
                    timer = (irandom(255) & 31) + 36;
                    break;
            }
            counter = (counter + 1) & 255;
        }
        break;
    case 1:
        if (timer)
        {
            if (yt >= (Wall_Y - 4))
            {
                set_xy(id, x, y - 1);
            }
        }
        else
        {
            counter = (counter + 1) & 255;
        }
        break;
    case 2:
        if (yt >= (Wall_Y - 11))
        {
            set_xy(id, x, y - 1);
        }
        else
        {
            timer = (_RAND >> 1) | 64;
            counter = (counter + 1) & 255;
        }
        break;
    case 3:
        if (timer)
        {
            if (timer >= 17)
            {
                if (!behavior)
                {
                    behavior = 1;
                    control = 16;
                }
            }
            else
            {
                set_xy(id, x, y + 1);
            }
        }
        else
        {
            timer |= 64;
            counter = (counter + 1) & 255;
        }
        break;
}
