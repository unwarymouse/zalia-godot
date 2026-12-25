with (global.pc)
{
    if (x == argument0)
    {
        return 1;
    }
    var _DIR = -sign(x - argument0);
    xScale = _DIR;
    if (hspd != ((argument1 * _DIR) & 255))
    {
        var _HSPD_TARG = argument1 * _DIR;
        var _HSPD_CURR = abs8b(hspd) * byte_dir(hspd);
        hspd = (_HSPD_CURR + -sign(_HSPD_CURR - _HSPD_TARG)) & 255;
    }
    hspd_dir = byte_dir(hspd);
    updateX();
    if (_DIR != -sign(x - argument0))
    {
        set_xy(id, argument0, y);
    }
    PC_update_walk();
    return 0;
}
