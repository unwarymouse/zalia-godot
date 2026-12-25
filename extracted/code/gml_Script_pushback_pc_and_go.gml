var _INST = argument[0];
var _PC_AMT = 4;
if (argument_count > 1 && argument[1] + 1)
{
    _PC_AMT = abs8b(abs(argument[1])) & 255;
}
var _GO_AMT = 12;
if (argument_count > 2 && argument[2] + 1)
{
    _GO_AMT = abs8b(abs(argument[2])) & 255;
}
if (_PC_AMT)
{
    g.control1_timer = global.pc.Pushback_DURATION;
    pushback_pc(_INST.x, _PC_AMT);
}
if (_GO_AMT != 0)
{
    var _AMOUNT = abs8b(_GO_AMT & 255);
    if (_INST.x >= global.pc.x)
    {
        set_go_hspd_pushbback(_INST, _AMOUNT & 255);
    }
    else
    {
        set_go_hspd_pushbback(_INST, -_AMOUNT & 255);
    }
}
