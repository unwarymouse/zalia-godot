if (!counter && !wINwAll(xl, ww, g.view_xl_og, 256))
{
    update_EF11();
    set_xlyt(id, xl, spawn_yt);
    hspd = 0;
    exit;
}
counter = 1;
facing_dir = dir_to_pc(id);
update_EF11();
if (GOB_shield_collision_1a())
{
    exit;
}
var _behavior_COPY = behavior;
var _timer_COPY = timer;
if (!_timer_COPY)
{
    if (behavior)
    {
        if (behavior == 1)
        {
            behavior = 2;
        }
        else
        {
            behavior = 0;
        }
        timer = 15;
    }
    if (_behavior_COPY & 1)
    {
        facing_dir = dir_to_pc(id);
        update_EF11();
        if (!GOB_sword_collision_2a())
        {
            GOB_sword_collision_1a();
        }
    }
    if (_behavior_COPY == 2)
    {
        exit;
    }
}
if (!g.mod_STALFOS_CONTROL1)
{
    with (global.pc)
    {
        if (behavior == behavior_STAB_UP)
        {
            SwordHB_collidable = 0;
        }
    }
}
GO_update_cam_vars();
if (GOB_is_out_of_bounds_y(id))
{
    GOB_despawn(id);
    exit;
}
GOB_update_2a();
updateY();
GO_update_cs();
if (cs & 16)
{
    enemy_collide_pc_body();
}
facing_dir = dir_to_pc(id);
var _cs4_COPY = cs & 4;
var _hspdPB_COPY = hspd_pushback;
var _PC_DIST = goDist1();
if (cs & 8)
{
    vspd = 2;
}
if (cs & 4)
{
    hasDroppedFromSpawn = 4;
    GOB_update_1(1);
    if (_hspdPB_COPY)
    {
        GO_update_cs();
    }
}
if (!(cs & 3))
{
    updateX();
}
if (_cs4_COPY)
{
    solid_clip_correction(vspd && vspd < 128);
    vspd = 0;
    hspd = 0;
    var _DIST = 30;
    var _val = _PC_DIST;
    if (_hspdPB_COPY)
    {
        _val = 96;
    }
    if (((_val + _DIST) & 255) >= (_DIST << 1))
    {
        if (facing_dir)
        {
            hspd = 10;
        }
        else
        {
            hspd = 242;
        }
    }
    else if (!timer && !vspd && !behavior)
    {
        _val = rand() & 3;
        if (_val || ver == 1)
        {
            behavior = _val < 3;
            timer = 15;
        }
        else
        {
            vspd = 205;
            if (facing_dir)
            {
                hspd = 10;
            }
            else
            {
                hspd = 242;
            }
        }
    }
}
