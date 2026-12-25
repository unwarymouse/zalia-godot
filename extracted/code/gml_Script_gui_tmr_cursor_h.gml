if (!Input.heldH)
{
    return 0;
}
var _C1 = Input.heldH != (Input.heldPrev & (Input.R | Input.L));
if (!_C1)
{
    g.gui_timer2--;
}
if (_C1 || !g.gui_timer2)
{
    if (_C1)
    {
        g.gui_timer2 = 16;
    }
    else
    {
        g.gui_timer2 = 7;
    }
    return Input.heldH;
}
return 0;
