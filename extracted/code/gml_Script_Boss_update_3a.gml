var _DIST = goDist1();
if (_DIST & 128)
{
    _DIST ^= 255;
}
if (_DIST >= 96 || _DIST >= argument0)
{
    if (_DIST >= 96 || (!(g.counter1 & 63) && rand() & 3))
    {
        counter = (counter & 127) | 16;
    }
    return 0;
}
var _RAND = rand();
if (!(_RAND & 7))
{
    if (!(counter & 127))
    {
        counter = 16 | (_RAND & 128);
    }
    return !attack_state;
}
return 0;
