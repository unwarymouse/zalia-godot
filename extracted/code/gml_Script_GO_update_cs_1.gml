var _IS_PC = id == global.pc;
var _HSPD_DIR = -sign_(hspd & 128);
if (_IS_PC)
{
    _HSPD_DIR = hspd_dir;
}
cs &= 240;
if (_IS_PC)
{
    cs = 0;
}
if (csTopColliding() & 1)
{
    cs |= 8;
}
if (csBtmColliding_1a())
{
    cs |= 4;
}
if (_HSPD_DIR)
{
    if (csRgtColliding() & 1)
    {
        cs |= 1;
    }
}
else if (csLftColliding() & 1)
{
    cs |= 2;
}
