behavior = 0;
facing_dir = dir_to_pc(id);
counter = (counter - 1) & 255;
if (counter >= 192)
{
    if (counter & 1)
    {
        update_EF11();
    }
    exit;
}
if (counter == 176 && !ocs && avail_uidx_goc(32) != -1)
{
    var _XX = xl + 13;
    if (!facing_dir)
    {
        _XX = xl + -6;
    }
    var _YY = yt + 16;
    with (GOC1_create(_XX, _YY, facing_dir, projectile, projectile_ver, id))
    {
        counter = 1 + !facing_dir;
    }
}
if (counter & 128)
{
    behavior = 1;
    GOB_body_collide_pc_body_1a();
    if (cs & 16)
    {
        enemy_collide_pc_body();
    }
    update_EF11();
}
else if (counter >= 64)
{
    if (!(counter & 1))
    {
        update_EF11();
    }
}
else if (counter < 64)
{
    stun_timer = 0;
    counter = 0;
    switch (g.mod_Wizard_TELEPORT_AREA)
    {
        case 0:
            var _xl = rand();
            if (_xl >= 224)
            {
                _xl = _xl >> 1;
            }
            _xl += 256;
            set_xy(id, _xl + sprite_index_xoff, yt);
            break;
        case 1:
            var _x = g.view_xl_og + irandom(256);
            _x = clamp(_x, cam_xl_min() + sprite_index_xoff, cam_xr_max() - sprite_index_xoff);
            set_xy(id, _x, y);
            prevent_spawn_in_pc(id);
            _x = clamp(_x, cam_xl_min() + sprite_index_xoff, cam_xr_max() - sprite_index_xoff);
            set_xy(id, _x, y);
            break;
        case 2:
            var _PAD = 64;
            var _x = max(cam_xl_min() + _PAD, g.view_xl_og);
            var _W = min(_x + 256, cam_xr_max() - _PAD) - _x;
            _x += irandom(_W);
            set_xy(id, _x, y);
            prevent_spawn_in_pc(id);
            break;
    }
}
