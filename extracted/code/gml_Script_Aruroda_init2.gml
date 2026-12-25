GO_init_palidx(global.PI_MOB_BLU);
SPR_WALK = 82;
SPR_IDLE = 81;
Head_sprite = 83;
tail_spr = 85;
VSPD_GRAV = 2;
vspd_grav = VSPD_GRAV;
projectile_OBJ = 236;
projectile_VER = 2;
projectile = projectile_OBJ;
projectile_ver = projectile_VER;
ShieldHB_IDX = 255;
ShieldHB_idx = ShieldHB_IDX;
DUR_EYE_OPEN = 32;
tmr_eye_open = 0;
DUR_TAIL_FORWARD = 16;
tmr_tail_forward = 0;
frwd_bkwd = facing_dir;
if (!is_undefined(dk_spawn))
{
    var _obj = val(ds_map_find_value(g.dm_spawn, dk_spawn + "_obj_idx"));
    var _ver = val(ds_map_find_value(g.dm_spawn, dk_spawn + "_Version"));
    if (_obj && _ver)
    {
        if ((object_get_name(_obj) + hex_str(_ver)) != (object_get_name(object_index) + hex_str(ver)))
        {
            var _y = ((yb >> 3) - 1) << 3;
            if (collide_solid_grid(x, _y))
            {
                _y = find_row_solid(0, x >> 3, _y >> 3, -1, 0, 0);
                _y = (_y + 1) << 3;
                _y -= hh_;
                set_xy(id, x, _y);
            }
        }
    }
}
