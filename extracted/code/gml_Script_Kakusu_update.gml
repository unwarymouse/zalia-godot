var _RAND = irandom(255);
if (object_index == Kakusu009)
{
    if (stun_timer)
    {
        react_sword = 0;
        react_proj = 0;
        react_thunder = 0;
    }
    else
    {
        react_sword = REACT_SWORD;
        react_proj = REACT_PROJ;
        react_thunder = REACT_THUNDER;
    }
    if (stun_timer == 1)
    {
        stun_timer = 0;
        var _clm = 0;
        var _row = 0;
        with (BlckB)
        {
            _clm = xl >> 3;
            _row = yt >> 3;
            break;
        }
        var _COUNT = ds_grid_width(dg_sequence);
        sequence_idx = (sequence_idx + 1 + _COUNT) % _COUNT;
        _x = ds_grid_get(dg_sequence, sequence_idx, 1);
        _y = ds_grid_get(dg_sequence, sequence_idx, 2);
        set_xy(id, _x, _y);
    }
}
if (abilities & 8 && cs & 4 && !(_RAND & (jump_chance - 1)))
{
    facing_dir = dir_to_pc_(id);
    hspd = byte(hspd_jump * facing_dir);
    vspd = byte(vspd_jump + ((_RAND < 16) << 4));
    ogr = 1;
}
var _VSPD = vspd;
updateY();
if (_VSPD < 128)
{
    vspd = min(vspd, term_vel);
}
GO_update_cs();
GOB_update_2();
if (cs & 16)
{
    enemy_collide_pc_body();
}
if (object_index == Kakusu009)
{
    if (hp < ds_list_find_value(g.dl_HP, HP_IDX))
    {
        if (cs & 96 || spell_last_used() & 128)
        {
            hp = ds_list_find_value(g.dl_HP, HP_IDX);
            stun_timer = STUN_DURATION1 >> 1;
            state = state_NORMAL;
        }
    }
    with (BlckB)
    {
        if (vspd && body_collide_body(id, other.id))
        {
            with (other.id)
            {
                damage_gob(id, max(hp, 0), 0);
                Kakusu_update_defeated();
            }
            exit;
        }
    }
}
if (cs & 4)
{
    solid_clip_correction(vspd && vspd < 128);
    vspd = 0;
}
if (cs & 8 && vspd & 128)
{
    vspd = 0;
}
if (cs & 8 && cs & 4 && cs & 3)
{
    var _XL = ((xl >> 3) + (hspd < 128)) << 3;
    set_xlyt(id, _XL, yt);
}
if (cs & 4)
{
    ogr = 0;
}
else if (!ogr)
{
    ogr = 2;
}
if (abilities & 32 && projectile && !(cs & 4) && ocsH3(id) && ogr == 1 && vspd >= 240 && vspd < (240 + vspd_grav) && avail_uidx_goc(32) != -1)
{
    var _XL = x - 4;
    _XL += (6 * byte_dir(hspd));
    with (GOC1_create(_XL, yt + 4, 1, projectile, projectile_ver))
    {
        GO_depth_init(other.depth + 1);
        hspd = 0;
        vspd = 16;
    }
}
if (cs & 4)
{
    if (abilities & 2)
    {
        if (!is_idle)
        {
            if (!(cs & 3) && isVal(counter & 15, 15, 3))
            {
                if (abilities & 4 && ((g.counter1 - RPB) & 255) < 128)
                {
                    hspd = (HSPD_WALK2 * walk_dir) & 255;
                }
                else
                {
                    hspd = (HSPD_WALK1 * walk_dir) & 255;
                }
                if ((hspd < 128 && !(csRgtColliding() & 1)) || (hspd & 128 && !(csLftColliding() & 1)))
                {
                    updateX();
                }
            }
            counter = (counter + 1) & 255;
        }
        if (!timer)
        {
            is_idle = !is_idle;
            if (is_idle)
            {
                timer = MIN_DUR_IDLE | (_RAND & 63);
            }
            else
            {
                timer = MIN_DUR_WALK | (_RAND & 63);
            }
            walk_dir = sign_(_RAND & 1);
        }
    }
}
else if (!(cs & 3))
{
    updateX();
}
else
{
    hspd = 0;
}
if (object_index == Kakusu003)
{
    stun_timer = 0;
    hspd = 0;
    hp = ds_list_find_value(g.dl_HP, hp_idx);
    if (cs & 32 && global.pc.behavior == global.pc.behavior_STAB_DOWN && (global.pc.y - global.pc.drop_y) >= drop_dist)
    {
        damage_gob(id, max(hp, 0), 0);
    }
}
Kakusu_update_defeated();
