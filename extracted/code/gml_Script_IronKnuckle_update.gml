var _RAND = rand();
var _REBO = is_ancestor(object_index, 30);
var _VER3 = is_ver(id, 71, 3) || _REBO;
update_EF11();
if (behavior)
{
    if (behavior == BVR_ATKH || behavior == BVR_ATKL)
    {
        if (abilities & 32 && avail_uidx_goc(32) != -1)
        {
            var _XL = xl;
            var _YT = yt + (10 * (behavior == BVR_ATKL));
            GOC1_create(_XL, _YT, facing_dir, projectile, projectile_ver);
            behavior = 0;
        }
        else if (!GOB_sword_collision_2a())
        {
            GOB_sword_collision_1a();
        }
    }
    if (!timer)
    {
        if (behavior == BVR_DRWH)
        {
            behavior = BVR_ATKH;
        }
        else if (behavior == BVR_DRWL)
        {
            behavior = BVR_ATKL;
        }
        else
        {
            behavior = 0;
        }
        if (behavior)
        {
            timer = DUR_ATK_STAB;
        }
    }
}
if (GOB_shield_collision_1a())
{
    exit;
}
GO_update_cs();
GO_update_cam_vars();
if (yt >= (cam_yb_max() + 24))
{
    GOB_despawn(id);
    exit;
}
if (ocsH3(id) || _REBO)
{
    GOB_update_2a();
}
if (pc_sword_collided_solid_body)
{
    exit;
}
if (!is_cucco_aware && cs & 32 && pc_is_cucco())
{
    is_cucco_aware = 1;
}
if (cs & 16)
{
    enemy_collide_pc_body();
}
updateY();
if (cs & 4)
{
    solid_clip_correction(vspd && vspd < 128);
    vspd = 0;
}
GOB_update_1(1);
GO_update_cs();
if (!(cs & 3))
{
    updateX();
}
if (stun_timer == 2)
{
    attack_tokens = 4 | (_RAND & 3);
}
var _MAX = 41;
if (g.mod_IronKnuckle_AggroAI2)
{
    _MAX = 47;
}
var _MIN = 0;
if (g.mod_IronKnuckle_AggroAI3)
{
    _MIN = -7;
}
var _QUAL_ATTACK, _QUAL_AGGRO, _IN_DIST_ATTACK;
switch (g.mod_IronKnuckle_AggroAI)
{
    case 0:
        var _ATTACK_DIST = 28;
        if (abilities & 32)
        {
            _ATTACK_DIST = 96;
        }
        var _IN_DIST_Y = inRange(yt - global.pc.yt, _MIN, _MAX);
        _IN_DIST_ATTACK = byte(goDist1() + _ATTACK_DIST + !facing_dir) < byte(_ATTACK_DIST << 1);
        _QUAL_ATTACK = _IN_DIST_Y && _IN_DIST_ATTACK;
        _QUAL_AGGRO = _IN_DIST_Y;
        break;
    case 1:
        var _ATTACK_DIST = 28;
        if (abilities & 32)
        {
            _ATTACK_DIST = 96;
        }
        var _IN_DIST_Y = inRange(yt - global.pc.yt, _MIN, _MAX);
        _IN_DIST_ATTACK = abs(x - global.pc.x) <= _ATTACK_DIST;
        _QUAL_ATTACK = _IN_DIST_Y && _IN_DIST_ATTACK;
        _QUAL_AGGRO = ocsH2(id) && (is_aggro || (_IN_DIST_Y && is_facing_pc_(id)));
        break;
    case 2:
        var _C1 = !pc_is_cucco() || is_cucco_aware;
        var _ATTACK_DIST = 28;
        if (abilities & 32)
        {
            _ATTACK_DIST = 96;
        }
        var _IN_DIST_X1 = wINw(x, 1, g.view_xl_og, 256);
        var _IN_DIST_Y = inRange(yt - global.pc.yt, _MIN, _MAX);
        _IN_DIST_ATTACK = abs(x - global.pc.x) <= _ATTACK_DIST;
        var _IN_DIST_ATTACK_OG = byte(goDist1() + _ATTACK_DIST + !facing_dir) < byte(_ATTACK_DIST << 1);
        _QUAL_ATTACK = _IN_DIST_Y && _IN_DIST_ATTACK && (_C1 || _REBO);
        if (_REBO)
        {
            _QUAL_AGGRO = 1;
        }
        else
        {
            _QUAL_AGGRO = _C1 && _IN_DIST_Y && ocsH2(id);
            if (_QUAL_AGGRO)
            {
                _QUAL_AGGRO &= (is_facing_pc_(id) || _IN_DIST_X1);
            }
        }
        break;
    case 3:
        var _ATTACK_DIST = 28;
        if (abilities & 32)
        {
            _ATTACK_DIST = 96;
        }
        var _IN_DIST_X1 = wINw(x, 1, g.view_xl_og, 256);
        var _IN_DIST_Y = inRange(yt - global.pc.yt, _MIN, _MAX);
        _IN_DIST_ATTACK = abs(x - global.pc.x) <= _ATTACK_DIST;
        var _IN_DIST_ATTACK_OG = byte(goDist1() + _ATTACK_DIST + !facing_dir) < byte(_ATTACK_DIST << 1);
        _QUAL_ATTACK = _IN_DIST_Y && _IN_DIST_ATTACK;
        if (_REBO)
        {
            _QUAL_AGGRO = 1;
        }
        else
        {
            _QUAL_AGGRO = _IN_DIST_Y && ocsH2(id);
            if (_QUAL_AGGRO)
            {
                _QUAL_AGGRO &= (is_facing_pc_(id) || _IN_DIST_X1);
            }
        }
        break;
}
if (!_QUAL_ATTACK)
{
    delay_shield_chance = -1;
    tmr_delay_shield = 0;
}
is_aggro = _REBO;
if (_QUAL_AGGRO || _QUAL_ATTACK)
{
    IronKnuckle_update_ShieldHB_idx();
    facing_dir = dir_to_pc(id);
    hspd = (HSPD_CHASE * facing_dir) & 255;
    is_aggro = is_aggro || _QUAL_AGGRO;
    if (_IN_DIST_ATTACK)
    {
        if (global.pc.hspd)
        {
            hspd = global.pc.hspd;
        }
        else if (g.counter1 & 64)
        {
            hspd = HSPD_PACE & 255;
        }
        else
        {
            hspd = -HSPD_PACE & 255;
        }
        if (abilities & 32 || !global.pc.ogr)
        {
            hspd = (hspd >> 1) | (hspd & 128);
        }
        if (behavior == BVR_IDLE && !(ocs & 4))
        {
            var _can_attack = 0;
            switch (g.mod_IronKnuckle_AttackAI)
            {
                case 0:
                    if (!attack_tokens)
                    {
                        counter = (counter + 1) & 255;
                    }
                    if (attack_tokens || !(counter & 63))
                    {
                        if (attack_tokens)
                        {
                            attack_tokens--;
                        }
                        else if (!(_RAND & 15))
                        {
                            counter = 32;
                        }
                        _can_attack = 1;
                    }
                    break;
                case 1:
                    if (!attack_tokens && AttackCooldown_timer)
                    {
                        AttackCooldown_timer--;
                    }
                    if (attack_tokens || !AttackCooldown_timer)
                    {
                        if (attack_tokens)
                        {
                            attack_tokens--;
                        }
                        else if (!(_RAND & 15))
                        {
                            AttackCooldown_timer = DUR_ATK_COOLDOWN2;
                        }
                        else
                        {
                            AttackCooldown_timer = DUR_ATK_COOLDOWN1;
                        }
                        _can_attack = 1;
                    }
                    break;
            }
            if (_can_attack)
            {
                if (!(_RAND & 1))
                {
                    if (_RAND & 4)
                    {
                        behavior = BVR_DRWL;
                    }
                    else
                    {
                        behavior = BVR_DRWH;
                    }
                }
                else if (Input.dHeld)
                {
                    behavior = BVR_DRWL;
                }
                else
                {
                    behavior = BVR_DRWH;
                }
                timer = DUR_ATK_DRAW;
            }
        }
    }
}
else
{
    if (counter & 1)
    {
        hspd = 0;
    }
    else
    {
        hspd = (HSPD_PACE * facing_dir) & 255;
    }
    if (!timer)
    {
        timer = DUR_PACE;
        if (counter & 1)
        {
            facing_dir = -facing_dir;
        }
        counter = (counter + 1) & 255;
    }
}
