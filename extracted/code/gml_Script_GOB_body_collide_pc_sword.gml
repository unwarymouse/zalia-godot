if (!global.pc.SwordHB_collidable || !react_sword || state != state_NORMAL)
{
    cs &= -33;
    global.pc.SwordHB2_colliding = -4;
    exit;
}
var _react_sword = react_sword;
update_body_hb_1a();
PC_update_sword_hb();
if (cs & 4 && !vspd && !global.pc.ogr && global.pc.SwordHB2_collidable && rectInRect(BodyHB_xl, BodyHB_yt, BodyHB_w, BodyHB_h, global.pc.SwordHB2_xl, global.pc.SwordHB2_yt, global.pc.SwordHB2_w, global.pc.SwordHB2_h))
{
    global.pc.SwordHB2_colliding = id;
}
else
{
    global.pc.SwordHB2_colliding = -4;
}
var _HB1_COLLIDING = collide_pc_sword(BodyHB_xl, BodyHB_yt, BodyHB_w, BodyHB_h, BodyHB_r);
if (!_HB1_COLLIDING && global.pc.SwordHB2_colliding != id)
{
    cs &= -33;
    exit;
}
var _ATK_BITS = global.pc.attack_bits;
if ((_react_sword >> 8) & _ATK_BITS)
{
    if (f.items & 32768 && (!pc_is_cucco() || g.CuccoSpell2_Active) && !is_ancestor(object_index, 205))
    {
        _react_sword |= ((_react_sword >> 8) & _ATK_BITS);
    }
    else
    {
        pc_sword_collided_solid_body = 1;
        pc_sword_colliding_solid_body();
        exit;
    }
}
var _REACT_BITS = _react_sword & _ATK_BITS;
if (!_REACT_BITS)
{
    cs &= -33;
    global.pc.SwordHB2_colliding = -4;
    exit;
}
if (is_ancestor(object_index, 151) && stun_timer)
{
    global.pc.SwordHB2_colliding = -4;
    exit;
}
if (global.pc.behavior == global.pc.behavior_STAB_UP && global.pc.yt < yt)
{
    cs &= -33;
    global.pc.SwordHB2_colliding = -4;
    exit;
}
if (!_HB1_COLLIDING)
{
    cs &= -33;
    exit;
}
if (global.pc.behavior == global.pc.behavior_STAB_UP)
{
    global.pc.vspd = 0;
}
if (!(cs & 32))
{
    cs |= 32;
    if (global.pc.behavior == global.pc.behavior_STAB_DOWN)
    {
        PC_set_bounce();
    }
    if (!((_react_sword >> 24) & _REACT_BITS))
    {
        damage_gob(id, get_pc_attack_damage(), 0);
    }
}
