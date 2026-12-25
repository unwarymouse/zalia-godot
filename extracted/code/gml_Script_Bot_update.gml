if (stun_timer)
{
    GOB_update_2();
    exit;
}
var _RAND = rand();
var _VER3 = object_index == Bot_A && ver == 3;
if (abilities & 8 && cs & 4)
{
    var _C1 = !(_RAND & 127);
    if (_VER3)
    {
        _C1 = _RAND & 8 && abs(x - global.pc.x) <= (24 + irandom(12)) && inRange(y, viewYT(), global.pc.yb + 24);
    }
    if (_C1)
    {
        if (is_hostile || g.counter1 & 64)
        {
            facing_dir = dir_to_pc(id);
            hspd = (hspd_jump * facing_dir) & 255;
            vspd = INIT_VEL_DEF;
            ogr = 1;
            if (_VER3)
            {
                abilities |= 2;
            }
        }
    }
}
var _VSPD = vspd;
updateY();
if (_VSPD < 128)
{
    vspd = min(vspd, term_vel);
}
GO_update_cs();
GOB_update_2();
if (cs & 16 && is_hostile)
{
    enemy_collide_pc_body();
}
if (cs & 4)
{
    solid_clip_correction(vspd && vspd < 128);
    vspd = 0;
}
GO_vspd_update1();
if (cs & 8 && cs & 4 && cs & 3)
{
    if (hspd < 128)
    {
        set_xy(id, (x >> 3) << 3, y);
    }
    else
    {
        set_xy(id, ((x >> 3) + 1) << 3, y);
    }
}
if (cs & 4)
{
    ogr = 0;
}
else if (!ogr)
{
    ogr = 2;
}
if (_VER3 && ogr == 1 && depth != depth_def)
{
    if (vspd == 0 || (vspd < 128 && _VSPD & 128))
    {
        depth = depth_def;
    }
}
if (cs & 4)
{
    if (abilities & 2)
    {
        if (!is_idle)
        {
            if ((counter & 15) == 15 || (counter & 15) == 3)
            {
                var _C1 = object_index == Bot_A && ver == 4;
                if (!_C1 && abilities & 4)
                {
                    if (object_index == Bot_A && ver == 2)
                    {
                        _C1 = (g.counter1 - ((ver2_inst << 5) & 192)) & 255;
                    }
                    else
                    {
                        _C1 = g.counter1;
                    }
                    _C1 = _C1 < 128;
                }
                if (_C1)
                {
                    hspd = (HSPD_WALK2 * walk_dir) & 255;
                }
                else
                {
                    hspd = (HSPD_WALK1 * walk_dir) & 255;
                }
                if (!(cs & 3))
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
                timer = 192 | (_RAND & 63);
            }
            else
            {
                timer = 64 | (_RAND & 63);
            }
            walk_dir = sign_(~_RAND & 1);
        }
    }
}
else if (!(cs & 3))
{
    updateX();
}
