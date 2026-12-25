if (counter & 64)
{
    exit;
}
if (!(counter & 63))
{
    var _C1 = 24;
    if (!facing_dir)
    {
        _C1 += 16;
    }
    _C1 = wINwAll(x - _C1, 48, 0, cam_x_range());
    if (counter & 128 && _C1)
    {
        frwd_bkwd = -facing_dir;
    }
    else
    {
        frwd_bkwd = facing_dir;
    }
}
if (frwd_bkwd)
{
    hspd = (8 * facing_dir) & 255;
}
else
{
    hspd = ((16 * facing_dir) & 255) ^ 255;
}
