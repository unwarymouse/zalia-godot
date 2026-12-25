if (g.app_paused)
{
    var _W = 4;
    var _H = 16;
    var _X = viewXR() - (_W << 2) - 4;
    var _Y = viewYB() - _H - 16;
    var _x = _X;
    draw_rect(0, _x - 1, _Y + 1, _W, _H);
    draw_rect(255, _x, _Y, _W, _H);
    _x = _X + (_W << 1);
    draw_rect(0, _x - 1, _Y + 1, _W, _H);
    draw_rect(255, _x, _Y, _W, _H);
}
