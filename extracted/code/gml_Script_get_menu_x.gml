var _return = viewXC() - 8;
_return = (_return >> 4) << 4;
if (g.rm_pages_x >= 2)
{
    _return += 56;
}
return _return;
