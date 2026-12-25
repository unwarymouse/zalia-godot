if (ver == 1 || ver == 3)
{
    aud_play_fire(1);
}
var _can_expl = 0;
if (ver == 3)
{
    if (timer)
    {
        timer--;
    }
    _can_expl = !timer;
    if (!_can_expl)
    {
        var _EXTRA = 2;
        var _off = ((abs8b(hspd) >> 4) + _EXTRA) * byte_dir(hspd);
        if (collisionProjCS(_off, 0))
        {
            hspd = byte_negate(hspd);
            hspd_dir = byte_dir(hspd);
        }
        _off = ((abs8b(vspd) >> 4) + _EXTRA) * byte_dir(vspd);
        if (collisionProjCS(0, _off))
        {
            vspd = byte_negate(vspd);
        }
    }
}
else
{
    _can_expl = collisionProjCS(0, 0);
}
if (_can_expl)
{
    disintegrate_counter = 242;
    switch (ver)
    {
        case 1:
            disintegrate_counter = 242;
            break;
        case 2:
            disintegrate_counter = 244;
            break;
        case 3:
            disintegrate_counter = 242;
            break;
    }
    state = state_EXPLODE;
}
else
{
    Projectile_update_3a(despawn_offscreen_hor);
}
