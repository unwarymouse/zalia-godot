if (is_dormant)
{
    updateX();
    updateY();
    GO_update_cs();
    if (cs & 3)
    {
        hspd = 0;
    }
    if (cs & 8 && vspd & 128)
    {
        vspd = 0;
    }
    if (cs & 4)
    {
        solid_clip_correction(vspd && vspd < 128);
        vspd = 0;
    }
    GOB_update_2();
    update_body_hb_1a();
    with (Flame1)
    {
        if (rectInRect(BodyHB_xl, BodyHB_yt, BodyHB_w, BodyHB_h, other.BodyHB_xl, other.BodyHB_yt, other.BodyHB_w, other.BodyHB_h))
        {
            state = 0;
            with (other.id)
            {
                is_dormant = 0;
                hspd = (spdBase * sign_(irandom(1))) & 255;
                vspd = -spdBase & 255;
                vspd_grav = 0;
                react_sword = REACT_SWORD;
                react_proj = REACT_PROJ;
                react_thunder = REACT_THUNDER;
                react_spell = REACT_SPELL;
                xp_drain = XP_DRAIN;
                cs_off_idx = CS_OFF_IDX;
            }
            break;
        }
    }
    exit;
}
if (stun_timer)
{
    GOB_update_2();
    exit;
}
updateX();
updateY();
GO_update_cs();
if (ver & VER_BIT_CLNG)
{
    Bubble_cling_update_1a();
}
GOB_update_2();
if (cs & 16)
{
    enemy_collide_pc_body();
    mp_drain_counter++;
    if (!(mp_drain_counter & 1))
    {
        adjust_stat(0, -2);
    }
}
if (ver & VER_BIT_CLNG)
{
    exit;
}
if (ver & VER_BIT_GIAN && hp < ds_list_find_value(g.dl_HP, 27))
{
    state = 0;
    var _DIR_H = byte_dir(hspd);
    var _DIR_V = byte_dir(vspd);
    var _SPEED = SPEED2;
    var _VER = (ver & VER_BIT_STAB) | VER_BIT_FAST;
    var _x = x - 16;
    var _y = y - 16;
    with (GameObject_create(_x, _y, 55, _VER))
    {
        hspd = byte(_SPEED * _DIR_H);
        vspd = byte(_SPEED * _DIR_V);
    }
    _x = x;
    _y = y + (vspd >= 128);
    with (GameObject_create(_x, _y, 55, _VER))
    {
        hspd = byte(_SPEED * _DIR_H);
        vspd = byte((_SPEED * _DIR_V) ^ 255);
    }
}
if (ver & VER_BIT_STAB && cs & 96)
{
    if (!stab_changed_dir)
    {
        stun_timer = 0;
        if (isVal(global.pc.behavior, global.pc.behavior_STAB_UP, global.pc.behavior_STAB_DOWN))
        {
            if (global.pc.behavior == global.pc.behavior_STAB_UP)
            {
                vspd = -abs8b(vspd) & 255;
            }
            else
            {
                vspd = abs8b(vspd) & 255;
            }
            updateY();
        }
        else
        {
            if (global.pc.xScale)
            {
                hspd = abs8b(hspd) & 255;
            }
            else
            {
                hspd = -abs8b(hspd) & 255;
            }
            hspd_dir = byte_dir(hspd);
            facing_dir = hspd_dir;
            updateX();
        }
        stab_changed_dir = 15;
    }
}
else
{
    stab_changed_dir = 0;
}
var _OCS = ocs & 4;
if (ver & VER_BIT_GIAN)
{
    _OCS = ocs & 31;
}
if (_OCS || cs & 3)
{
    hspd = byte_negate(hspd);
    hspd_dir = byte_dir(hspd);
    facing_dir = hspd_dir;
    updateX();
}
if (!ocsV1(id) || cs & 12)
{
    vspd = byte_negate(vspd);
    updateY();
}
