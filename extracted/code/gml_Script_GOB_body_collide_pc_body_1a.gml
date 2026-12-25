var _C1 = BodyHB_idx || BodyHB_idx == -2;
var _C2 = GO_can_collide_this_frame(update_idx) || is_ancestor(object_index, 135);
update_body_hb_1a();
BodyHB_can_draw = (_C1 && _C2) || (_C1 && react_sword && global.pc.SwordHB_collidable);
if (_C1 && _C2 && !stun_timer && ocsH2(id) && !(global.pc.ocs & 4) && state == state_NORMAL && collide_pc_body(BodyHB_xl, BodyHB_yt, BodyHB_w, BodyHB_h, BodyHB_r))
{
    cs |= 16;
}
else
{
    cs &= -17;
}
