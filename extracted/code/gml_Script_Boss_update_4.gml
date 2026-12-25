var _GATE = -4;
with (ArenaGate)
{
    _GATE = id;
    break;
}
if (!_GATE || _GATE.sub_state == _GATE.SUB_STATE_DONE)
{
    g.pc_lock = 0;
    return 1;
}
return 0;
