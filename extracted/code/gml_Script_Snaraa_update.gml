BodyHB_idx = 0;
if (stun_timer)
{
    Snaraa_update_4();
    exit;
}
switch (sub_state)
{
    case SUB_STATE_IDLE:
        hspd = 0;
        if (timer || !ocsHV4(id) || !ocsHV4(global.pc) || !is_facing_pc_(id) || abs(x - global.pc.x) > agro_distance || !inRange(y, global.pc.yt, global.pc.yt + global.pc.hh))
        {
            break;
        }
        timer = AGRO_DUR;
        sub_state = SUB_STATE_AGRO;
        break;
    case SUB_STATE_AGRO:
        if (timer)
        {
            break;
        }
        hspd = (HSPD_MIN * bit_dir(path_dir & 3)) & 255;
        timer = 16;
        sub_state = SUB_STATE_ATK1;
        break;
    case SUB_STATE_ATK1:
        BodyHB_idx = BodyHB_IDX;
        var _x = 0;
        var _DIR = bit_dir(path_dir & 3);
        hspd = clamp(abs8b(hspd) + 1, HSPD_MIN, HSPD_MAX);
        hspd = (hspd * _DIR) & 255;
        if (byte(ds_grid_get(global.dg_solid, rc_b2 & 255, rc_b2 >> 8)) != 1)
        {
            _x = (rc_a & 255) << 3;
            path_dist = Snaraa_update_1(_x >> 3);
            _x += (path_dist * _DIR);
            rc_b = (rc_b & 65280) | (_x >> 3);
            rc_b2 = (rc_b + _DIR) - !_DIR;
        }
        var _DIST = path_dist >> 2;
        _x = ((rc_b & 255) << 3) + (_DIST * -_DIR);
        if (!((_x - x) * _DIR))
        {
            dist_remain_landing_start = abs(x - ((rc_b & 255) << 3));
            hspd_landing_start = abs8b(hspd);
            sub_state = SUB_STATE_LNDG;
        }
        break;
    case SUB_STATE_LNDG:
        BodyHB_idx = BodyHB_IDX;
        var _DIR = bit_dir(path_dir & 3);
        var _dist_remain = Snaraa_update_3();
        var _dist_target = 32 * (facing_dir == _DIR);
        var _MIN = 4;
        var _hspd = _MIN;
        if (_dist_remain)
        {
            _hspd = (hspd_landing_start - _MIN) * (_dist_remain / dist_remain_landing_start);
            _hspd = min(round(_MIN + _hspd), HSPD_MAX);
        }
        hspd = (_hspd * _DIR) & 255;
        if (_dist_remain <= _dist_target)
        {
            facing_dir = -_DIR;
            if (!_dist_target)
            {
                set_xy(id, (rc_b & 255) << 3, y);
                vspd = 0;
                hspd = 0;
                hspd_landing_start = 0;
                dist_remain_landing_start = 0;
                path_dir ^= 3;
                path_dist = Snaraa_update_1(x >> 3);
                Snaraa_update_2();
                _DIR = bit_dir(path_dir & 3);
                if (byte(ds_grid_get(global.dg_solid, rc_a2 & 255, rc_a2 >> 8)) != 1)
                {
                    timer = 64;
                    sub_state = SUB_STATE_ATK1;
                }
                else
                {
                    timer = SETTLE_DUR;
                    sub_state = SUB_STATE_SETL;
                }
            }
        }
        break;
    case SUB_STATE_SETL:
        if (timer)
        {
            break;
        }
        timer = COOLDOWN_DUR;
        sub_state = SUB_STATE_IDLE;
        break;
}
Snaraa_update_4();
if (sub_state != SUB_STATE_IDLE && cs & 16)
{
    enemy_collide_pc_body();
}
if (hspd)
{
    updateX();
}
if (vspd)
{
    updateY();
}
