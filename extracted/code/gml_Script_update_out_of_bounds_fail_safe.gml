if (global.pc.state != global.pc.state_NORMAL)
{
    exit;
}
var _DIST = 128;
if (!wINw(global.pc.xl, global.pc.ww, -_DIST, rm_w + (_DIST << 1)) || global.pc.yt > (rm_h + 256))
{
    rm_restart();
}
