if (stun_timer)
{
    GOB_update_2();
    exit;
}
if (cs & 16)
{
    enemy_collide_pc_body();
}
var _RAND = rand();
if (counter < 128)
{
    facing_dir = dir_to_pc(id);
    var _IN_DIST_ATK = (abs(global.pc.x - x) + DC91_carry(id)) < (64 + ww_);
    var _C1 = _IN_DIST_ATK && !(_RAND & 31) && !ocs;
    if (counter || _C1)
    {
        if (!counter)
        {
            counter = 1;
        }
        var _targetY = targetY_dw;
        if (counter == 2)
        {
            _targetY = targetY_up;
        }
        if (yt == _targetY && counter == 2)
        {
            counter = 0;
        }
        else
        {
            var _qual_drop = 0;
            if (yt == _targetY || cs & 4)
            {
                counter = 2;
                _qual_drop = 1;
            }
            if (ver == 2 && _qual_drop)
            {
                counter = 128;
                hspd = 0;
                vspd = 32;
                timer = 32;
            }
            else
            {
                if (counter == 2)
                {
                    vspd = 240;
                }
                else
                {
                    vspd = 32;
                }
                if (!(cs & 4) || counter == 2)
                {
                    updateY();
                }
            }
        }
    }
    else
    {
        hspd = (8 * facing_dir) & 255;
        if (!(cs & 3))
        {
            updateX();
        }
    }
    GO_update_cs();
    GOB_update_2();
}
if (counter & 128)
{
    if (!timer)
    {
        timer = 64 | (_RAND & 63);
        facing_dir = dir_to_pc(id);
        hspd = (32 * facing_dir) & 255;
        vspd = 232 | (_RAND & 7);
    }
    if (!(cs & 3))
    {
        updateX();
    }
    updateY();
    vspd = (vspd + 1) & 255;
    GO_update_cs();
    if (cs & 8)
    {
        vspd = 1;
    }
    GOB_update_2();
    if (cs & 4)
    {
        solid_clip_correction(0);
        vspd = 0;
        hspd = 0;
    }
}
