var _dir = 0;
var _ELEVB = TYPE == "B";
global.pc.ogr = 0;
global.pc.vspd = 0;
if (_ELEVB)
{
    global.pc.hspd = 0;
}
var _DIR_RQST = Input.vHeld;
if (_ELEVB)
{
    _DIR_RQST = moving_dir;
}
if (g.EnterRoom_control_timer)
{
    if (g.exit_enter.side & 3)
    {
        _DIR_RQST = (g.exit_enter.side & 3) ^ 3;
    }
    if (g.exit_enter.side & 12)
    {
        _DIR_RQST = (g.exit_enter.side & 12) ^ 12;
    }
}
var _PC_CS = global.pc.cs & 15;
var _i = (ww >> 3) - 1;
while (_i >= 0)
{
    var _x = xl + 4 + (_i << 3);
    if ((collide_solid_grid(_x, yt + 8) & 255) == 1)
    {
        _PC_CS |= 8;
        break;
    }
    _i--;
}
var _DIR_MOVE = 0;
if (_DIR_RQST & 3)
{
    _DIR_MOVE |= ((_DIR_RQST & 3) ^ (_PC_CS & 3 & (_DIR_RQST & 3)));
}
if (_DIR_RQST & 12)
{
    _DIR_MOVE |= ((_DIR_RQST & 12) ^ (_PC_CS & 12 & (_DIR_RQST & 12)));
}
hspd = (abs8b(hspd1) * bit_dir(_DIR_MOVE & 3)) & 255;
vspd = (abs8b(vspd1) * bit_dir(_DIR_MOVE & 12)) & 255;
if (!hspd && !vspd)
{
    _DIR_MOVE = 0;
}
var _X_PREV = x;
var _Y_PREV = y;
if (_DIR_MOVE)
{
    if (_DIR_MOVE & 3 && hspd)
    {
        updateX();
    }
    if (_DIR_MOVE & 12 && vspd)
    {
        updateY();
    }
    if (g.rm_name != "_MazIs_F8")
    {
        if (!audio_is_playing(get_audio_theme_track("_ElevatorMove")))
        {
            aud_play_sound(get_audio_theme_track("_ElevatorMove"));
        }
    }
}
var _C1 = _DIR_MOVE || !_DIR_RQST;
var _C2 = _ELEVB && g.pc_lock & 1;
if (_C1)
{
    _dir = 0;
    var _DIFF = (x + pc_xoff) - global.pc.x;
    if (_DIFF != 0 && _C2)
    {
        global.pc.x_change = _DIFF;
        _dir = sign(_DIFF);
    }
    _DIFF = (yt + hh) - 8 - (global.pc.yt + global.pc.hh);
    if (_DIFF != 0)
    {
        global.pc.y_change = _DIFF;
        _dir = sign(_DIFF);
    }
    if (_dir != 0 && (x != _X_PREV || y != _Y_PREV))
    {
        var _TIMING = (4 << CHAIN_TIMING) - 1;
        chain_yoff_1 = (chain_yoff_1 - _dir) & _TIMING;
        chain_yoff_2 = chain_yoff_1 ^ _TIMING;
    }
}
var _X = global.pc.x;
if (_C2)
{
    _X = x + pc_xoff;
}
var _Y = (yt + hh) - 8 - global.pc.hh_;
set_xy(global.pc, _X, _Y);
if (g.EnterRoom_control_timer)
{
    var _C3 = 0;
    if (!_C1)
    {
        switch (g.exit_enter.side & 15)
        {
            case 1:
                _C3 = _PC_CS & 2;
                break;
            case 2:
                _C3 = _PC_CS & 1;
                break;
            case 4:
                _C3 = _PC_CS & 8;
                break;
            case 8:
                _C3 = _PC_CS & 4;
                break;
        }
    }
    else
    {
        var _OFFSET = 8;
        switch (g.exit_enter.side & 15)
        {
            case 1:
                _C3 = xr <= (cam_xr_max() - _OFFSET);
                break;
            case 2:
                _C3 = xl >= (cam_xl_min() + _OFFSET);
                break;
            case 4:
                _C3 = yb <= (cam_yb_max() - _OFFSET);
                break;
            case 8:
                _C3 = yt >= (cam_yt_min() + _OFFSET);
                break;
        }
    }
    if (_C3)
    {
        g.EnterRoom_control_timer = 0;
    }
}
