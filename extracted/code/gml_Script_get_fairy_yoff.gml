var _yoff = 0;
var _VAL = g.counter1 >> argument0;
if (!(_VAL & 4))
{
    _yoff = -((_VAL & 3) + 1);
}
else
{
    _yoff = -((_VAL & 3) ^ 3);
}
return _yoff;
