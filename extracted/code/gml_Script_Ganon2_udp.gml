can_draw_self = 1;
if (stun_timer)
{
    _val = stun_timer;
}
else
{
    _val = g.counter1;
}
var _val = _val >> 2;
_val &= 3;
if (stun_timer)
{
    _val ^= 3;
}
CrystalAura_pi = _val + CrystalAura_PI;
switch (Crystal_sprite_state)
{
    case 1:
        Crystal_sprite = Crystal_SPRITE1;
        Crystal_pi = global.PI_MOB_BLU;
        break;
    case 2:
        Crystal_sprite = Crystal_SPRITE2;
        Crystal_pi = global.PI_MOB_RED;
        break;
    case 3:
        Crystal_sprite = Crystal_SPRITE2;
        Crystal_pi = global.PI_MOB_ORG + ((g.counter1 >> 1) & 3);
        break;
}
