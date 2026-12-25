var _return = global.pc.xl & 255;
_return += byte(~(xl & 255));
_return += (global.pc.xl >= 0 && global.pc.xl <= 7);
_return &= 255;
return _return;
