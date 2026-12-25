if (!Input.heldV)
{
    return 0;
}
var _C1 = Input.heldV != (Input.heldPrev & (Input.D | Input.U));
if (!_C1)
{
    g.gui_timer1--;
}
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
    return Input.heldV;
}
return 0;
