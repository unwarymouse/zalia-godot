var _IN_VIEW = ocsH1(id);
var _CAM_AT_EDGE = g.view_at_rm_edge & 3;
if (!_IN_VIEW)
{
    Ra_update_1a(_CAM_AT_EDGE);
}
if (_IN_VIEW || !_CAM_AT_EDGE)
{
    if (!stun_timer)
    {
        vspd = (vspd + vspd_change) & 255;
        if (vspd == ((VSPD_MAX * sign(vspd_change)) & 255))
        {
            vspd_change = -vspd_change;
        }
        updateY();
        updateX();
    }
    can_draw_self = ocsH1(id) && ocsV1(id);
    var _stun_timer_PREV = stun_timer;
    GOB_update_2();
    if (!_stun_timer_PREV && cs & 16)
    {
        enemy_collide_pc_body();
    }
}
