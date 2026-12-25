_i = (ww >> 3) - 1;
while (_i >= 0)
{
    if (collide_solid_grid(xl + 3 + (_i << 3), yb) & 1)
    {
        return 1;
    }
    _i--;
}
return 0;
