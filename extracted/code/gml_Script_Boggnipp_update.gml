if (stun_timer)
{
    GOB_update_2();
    exit;
}
GO_update_cs();
GOB_update_2();
if (cs & 16)
{
    enemy_collide_pc_body();
}
var _C1 = !wINwAll(xl - RM_PAD, ww + (RM_PAD << 1), 0, g.rm_w) && hspd_impel == sign_(x > g.rm_w_);
var _C2 = 0;
if (!_C1)
{
    _C2 = collide_solid_grid(csRgt1X, csRgt1Y) & 1 || collide_solid_grid(csRgt2X, csRgt2Y) & 1 || collide_solid_grid(csLft1X, csLft1Y) & 1 || collide_solid_grid(csLft2X, csLft2Y) & 1;
}
if (_C1 || _C2)
{
    hspd_impel = -hspd_impel;
    hspd = (min(abs8b(hspd), HSPD_PACE) * hspd_impel) & 255;
    counter = 0;
}
var _YT_PREV = yt;
updateX();
updateY();
facing_dir = hspd_impel;
switch (sub_state)
{
    case sub_state_IDLE:
        counter++;
        if (!(counter & 255))
        {
            hspd_impel = -hspd_impel;
        }
        if (hspd != ((HSPD_PACE * hspd_impel) & 255))
        {
            hspd += sign_(byte_to_int(hspd) < (HSPD_PACE * hspd_impel));
            hspd &= 255;
            hspd_dir = sign_(hspd < 128);
        }
        var _DIST = abs(x - global.pc.x);
        if (_DIST <= AGRO_DIST && abs(y - global.pc.y) <= ((global.pc.hh - hh_) + 16))
        {
            counter = 0;
            hspd_impel = dir_to_pc_(id);
            sub_state = sub_state_CHARGE;
        }
        break;
    case sub_state_CHARGE:
        if (hspd != ((HSPD_CHARGE * hspd_impel) & 255))
        {
            hspd += sign_(byte_to_int(hspd) < (HSPD_CHARGE * hspd_impel));
            hspd &= 255;
            hspd_dir = sign_(hspd < 128);
        }
        var _DIST = ATTACK_DIST;
        if ((instance_exists(PlatformRaft) && sign_(PlatformRaft.hspd < 128) == hspd_dir) || (global.pc.hspd && sign_(global.pc.hspd < 128) == hspd_dir))
        {
            _DIST = ATTACK_DIST >> 1;
        }
        if (abs(x - global.pc.x) <= _DIST)
        {
            if (abs8b(hspd) >= (HSPD_CHARGE >> 1))
            {
                set_xlyt(id, xl, YT_IDLE - 1);
                vspd = VSPD_JUMP;
                sub_state = sub_state_JUMP;
            }
            else
            {
                sub_state = sub_state_RESET;
            }
        }
        break;
    case sub_state_JUMP:
        if (yt != YT_IDLE)
        {
            if (sign_(YT_IDLE - _YT_PREV) != sign_(YT_IDLE - yt))
            {
                set_xlyt(id, xl, YT_IDLE);
                vspd = 0;
                sub_state = sub_state_RESET;
            }
            else
            {
                vspd += sign_(yt < YT_IDLE);
                vspd &= 255;
            }
        }
        break;
    case sub_state_RESET:
        if (hspd != ((HSPD_CHARGE * hspd_impel) & 255))
        {
            hspd += sign_(byte_to_int(hspd) < (HSPD_CHARGE * hspd_impel));
            hspd &= 255;
            hspd_dir = sign_(hspd < 128);
        }
        if (abs(x - global.pc.x) >= RESET_DIST)
        {
            hspd_impel = dir_to_pc_(id);
            sub_state = sub_state_CHARGE;
        }
        break;
}
if (!is_undefined(cs_btm_inst) && instance_exists(cs_btm_inst) && is_ancestor(cs_btm_inst.object_index, 253))
{
    cs_btm_inst = -4;
}
