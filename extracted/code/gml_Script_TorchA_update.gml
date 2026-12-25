if (!is_lit)
{
    GOB_update_2();
    var _HB_X = BodyHB_xl;
    var _HB_Y = BodyHB_yt;
    var _HB_W = BodyHB_w;
    var _HB_H = BodyHB_h;
    var _C1 = cs & 64 || (cs & 32 && f.items & 1);
    if (!_C1 && f.items & 1 && g.torch_lighting_method == 1)
    {
        var _W = 6;
        var _H = _W;
        if (rectInRect(_HB_X, _HB_Y, _HB_W, _HB_H, global.pc.x - (_W >> 1), global.pc.y - 4, _W, _H))
        {
            _C1 = 1;
        }
    }
    if (!_C1)
    {
        with (ProjectileHostile)
        {
            if (state == state_NORMAL && is_ancestor_(object_index, 236, 237, 238, 239) && rectInRect(_HB_X, _HB_Y, _HB_W, _HB_H, BodyHB_xl, BodyHB_yt, BodyHB_w, BodyHB_h))
            {
                other.cs |= 64;
                _C1 = 1;
                break;
            }
        }
    }
    if (!_C1)
    {
        with (FiRoA)
        {
            if (state == state_NORMAL && colliding_FireRope(id, _HB_X, _HB_Y, _HB_W, _HB_H))
            {
                _C1 = 1;
                break;
            }
        }
    }
    if (!_C1)
    {
        with (GameObjectB)
        {
            if (state == state_NORMAL && is_ancestor(object_index, 48) && rectInRect(_HB_X, _HB_Y, _HB_W, _HB_H, BodyHB_xl, BodyHB_yt, BodyHB_w, BodyHB_h))
            {
                _C1 = 1;
                break;
            }
        }
    }
    if (_C1)
    {
        Torch_ignite();
        aud_play_fire(1);
        FireSound_tmr = FireSound_DUR;
    }
}
else
{
    if (FireSound_tmr)
    {
        FireSound_tmr--;
        aud_play_fire(sign(FireSound_tmr));
    }
    GO_update_cam_vars();
    update_EF11();
}
