switch (ver)
{
    case 1:
        var _DIR = 1;
        var _X = viewXL();
        if (_DIR)
        {
            _X -= 8;
        }
        _X += (((g.counter0 >> 3) & 7) * _DIR);
        var _y = y;
        var _count = viewW() >> 3;
        _count += sign(abs(_DIR));
        pal_swap_set(global.palette_image, palidx);
        var _i = _count - 1;
        while (_i >= 0)
        {
            _x = _X + (_i << 3);
            draw_background_part(ts_Natural_1a_WRB, 0, 120, 8, 8, _x, _y);
            draw_background_part(ts_Natural_1a_WRB, 64, 120, 8, 8, _x, _y + 8);
            _i--;
        }
        pal_swap_reset();
        var _x = _X;
        _y = y;
        _y += 16;
        draw_sprite_(525, 0, _x, _y, -1, _count << 3, (viewYB() + 8) - _y, get_pal_color(p.pal_rm_curr, palidx, "R"));
        break;
    case 2:
        break;
}
