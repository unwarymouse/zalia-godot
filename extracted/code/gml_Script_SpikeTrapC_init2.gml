DRAW_YOFF = 0;
facing_dir = 1;
if (!is_undefined(dk_spawn))
{
    if (!is_undefined(ds_map_find_value(g.dm_spawn, dk_spawn + "_Length")))
    {
        CHAIN_LENGTH = ds_map_find_value(g.dm_spawn, dk_spawn + "_Length");
    }
    chain_length = CHAIN_LENGTH;
    if (!is_undefined(ds_map_find_value(g.dm_spawn, dk_spawn + "_MoveDir")))
    {
        SPIN_DIR = ds_map_find_value(g.dm_spawn, dk_spawn + "_MoveDir");
    }
    SPIN_DIR = sign(SPIN_DIR);
    spin_dir = SPIN_DIR;
    if (!is_undefined(ds_map_find_value(g.dm_spawn, dk_spawn + "_Duration")))
    {
        REV_DUR = ds_map_find_value(g.dm_spawn, dk_spawn + "_Duration");
    }
    rev_dur = REV_DUR;
    if (!is_undefined(ds_map_find_value(g.dm_spawn, dk_spawn + "_Angle")))
    {
        ANGLE = ds_map_find_value(g.dm_spawn, dk_spawn + "_Angle");
    }
    angle = ANGLE;
}
SPEED1 = 360 / rev_dur / room_speed;
speed1 = SPEED1;
set_xy_len_ang(id, spawn_xl, spawn_yt, (chain_length << 3) + LEN_OFF, angle);
