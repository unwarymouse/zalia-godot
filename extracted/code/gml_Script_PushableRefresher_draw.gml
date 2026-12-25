draw_sprite_(sprite, 0, x, y, palidx);
var _YOFF = 4;
switch (sub_state)
{
    case sub_state_IDLE:
        var _ROT = (g.counter0 >> 1) & 3;
        _ROT ^= 3;
        _ROT *= 90;
        draw_sprite_(364, 0, x, y + _YOFF, global.PI_MOB_ORG, 1, 1, 16777215, 1, _ROT);
        break;
    case sub_state_TRIGGERED:
        var _COUNT = 3;
        var _DURATION1 = 4;
        var _DURATION2 = _DURATION1 * _COUNT;
        var _CUE = DURATION1 - _DURATION2;
        var _TIME = timer - _CUE;
        if (_TIME)
        {
            var _SPRITE;
            if (_TIME <= (_DURATION2 - (_DURATION1 * 2)))
            {
                _SPRITE = 622;
            }
            else if (_TIME <= (_DURATION2 - (_DURATION1 * 1)))
            {
                _SPRITE = 621;
            }
            else
            {
                _SPRITE = 620;
            }
            var _XSCALE = 1;
            if ((_TIME - (1 % _DURATION1)) < (_DURATION1 >> 1))
            {
                _XSCALE = -1;
            }
            draw_sprite_(_SPRITE, 0, x, y + _YOFF, global.PI_MOB_ORG, _XSCALE);
        }
        break;
    case sub_state_SPAWNING:
        break;
    case sub_state_COOLDOWN:
        if (timer < 16)
        {
            if (timer < 8 || timer & 1)
            {
                var _XSCALE;
                if (timer < 8)
                {
                    _XSCALE = sign_(timer & 1);
                }
                else
                {
                    _XSCALE = sign_(timer & 2);
                }
                draw_sprite_(592, 0, x, y + _YOFF, global.PI_MOB_ORG, _XSCALE);
            }
        }
        break;
}
