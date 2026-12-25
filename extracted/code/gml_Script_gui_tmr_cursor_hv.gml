var _HELD = 0;
if (argument0)
{
    _HELD = Input.heldV;
}
else
{
    _HELD = Input.heldH;
}
if (!_HELD)
{
    return 0;
}
var _C1 = 0;
if (argument0)
{
    _C1 = _HELD != (Input.heldPrev & (Input.D | Input.U));
}
else
{
    _C1 = _HELD != (Input.heldPrev & (Input.R | Input.L));
}
if (!_C1)
{
    if (argument0)
    {
        g.gui_timer1--;
    }
    else
    {
        g.gui_timer2--;
    }
}
if (argument0)
{
    if (_C1 || !g.gui_timer1)
    {
        if (_C1)
        {
            g.gui_timer1 = 16;
        }
        else
        {
            g.gui_timer1 = 7;
        }
        return _HELD;
    }
}
else if (_C1 || !g.gui_timer2)
{
    if (_C1)
    {
        g.gui_timer2 = 16;
    }
    else
    {
        g.gui_timer2 = 7;
    }
    return _HELD;
}
return 0;
