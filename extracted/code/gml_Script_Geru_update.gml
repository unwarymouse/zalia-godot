if (ver == 3)
{
    attack_dist = 64;
}
else
{
    attack_dist = 24;
}
var _RAND = rand();
update_EF11();
if (behavior)
{
    if (ver == 1)
    {
        if (behavior == 2 || behavior == 5)
        {
            if (!GOB_sword_collision_2a())
            {
                GOB_sword_collision_1a();
            }
        }
        if (!timer)
        {
            behavior++;
            if (behavior == 4 || behavior >= 7)
            {
                behavior = 0;
            }
            else
            {
                timer = 12;
            }
        }
    }
    else if (!timer)
    {
        behavior++;
        if (behavior == 4)
        {
            behavior = 0;
        }
        else if (behavior == 2)
        {
            update_EF11();
            if ((!(g.spells_active & 32) && !(f.items & 4096)) || !GOB_sword_collision_2a())
            {
                GOB_sword_collision_1a();
            }
            if (ver == 3 && avail_uidx_goc(32) != -1)
            {
                if (inRange(x, g.view_xl_og, g.view_xr_og) || abs(x - global.pc.x) < attack_dist)
                {
                    var _XL = xl;
                    if (facing_dir)
                    {
                        _XL += 16;
                    }
                    else
                    {
                        _XL += -8;
                    }
                    GOC1_create(_XL, yt, facing_dir, projectile, projectile_ver, id, palidx_def);
                }
                behavior = 0;
            }
        }
        if (behavior)
        {
            timer = 5;
        }
    }
}
if (Input.Attack_pressed && _RAND & 3)
{
    ShieldHB_idx = ShieldHB_IDX_LOW + !Input.dHeld;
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
GOB_update_2a();
if (pc_sword_collided_solid_body)
{
    exit;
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
var _hspdPB_COPY = hspd_pushback;
GOB_update_1(1);
if (!(cs & 3))
{
    updateX();
}
if (_hspdPB_COPY)
{
    exit;
}
facing_dir = dir_to_pc(id);
var _IN_DIST_ATCK = abs(x - global.pc.x) < attack_dist;
var _IN_DIST_AGRO = abs(x - global.pc.x) < 80;
if (_IN_DIST_ATCK || _IN_DIST_AGRO)
{
    if (!behavior && global.pc.ogr)
    {
        ShieldHB_idx = ShieldHB_IDX_LOW + ((global.pc.yt + 10) < yt);
    }
    if (!behavior)
    {
        counter = (counter + 1) & 255;
        if (ver == 1)
        {
            _val = 31;
        }
        else
        {
            _val = 63;
        }
        if (!(counter & _val))
        {
            behavior = 1;
            if (ver == 1)
            {
                if (_RAND & 1 || Input.dHeld)
                {
                    behavior = 4;
                }
            }
            timer = 24;
        }
        if (!(counter & _val) && !(_RAND & 3))
        {
            counter = 192;
        }
    }
    if (global.pc.cs & 3)
    {
        hspd = 0;
    }
    else if (global.pc.hspd && Input.hHeld)
    {
        hspd = global.pc.hspd;
    }
    else
    {
        hspd = (4 * sign_(g.counter1 & 64)) & 255;
    }
    hspd = (hspd >> 1) | (hspd & 128);
}
if (!_IN_DIST_ATCK)
{
    if (_IN_DIST_AGRO)
    {
        facing_dir = dir_to_pc(id);
    }
    hspd = (16 * facing_dir) & 255;
}
