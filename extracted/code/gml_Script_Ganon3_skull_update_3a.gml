var _colliding_sides = 0;
if (Skull_hspd)
{
    if (Skull_hspd < 128)
    {
        var _x = Skull_x + SkullCS_OFFSET1;
        if (collide_solid_grid(_x, Skull_y) || _x > arena_xr)
        {
            _colliding_sides |= 1;
        }
    }
    else
    {
        var _x = Skull_x - SkullCS_OFFSET1;
        if (collide_solid_grid(_x, Skull_y) || _x < arena_xl)
        {
            _colliding_sides |= 2;
        }
    }
}
if (Skull_vspd)
{
    if (Skull_vspd < 128)
    {
        var _y = Skull_y + SkullCS_OFFSET1;
        if (collide_solid_grid(Skull_x, _y) || _y > arena_yb)
        {
            _colliding_sides |= 4;
        }
    }
    else
    {
        var _y = Skull_y - SkullCS_OFFSET1;
        if (collide_solid_grid(Skull_x, _y) || _y < viewYT())
        {
            _colliding_sides |= 8;
        }
    }
}
if (_colliding_sides)
{
    var _hspd = Skull_hspd;
    var _vspd = Skull_vspd;
    if (Attack_round == 3 && !irandom(3))
    {
        if (_colliding_sides & 3)
        {
            _hspd = byte(Skull_SPEED2 * -sign_(_colliding_sides & 1));
        }
        if (_colliding_sides & 12)
        {
            _vspd = byte(Skull_SPEED2 * -sign_(_colliding_sides & 4));
        }
    }
    else
    {
        if (_colliding_sides & 3)
        {
            _hspd = byte(abs8b(_hspd) * -sign_(_colliding_sides & 1));
        }
        if (_colliding_sides & 12)
        {
            _vspd = byte(abs8b(_vspd) * -sign_(_colliding_sides & 4));
        }
    }
    Skull_hspd = byte(_hspd);
    Skull_vspd = byte(_vspd);
}
return _colliding_sides;
