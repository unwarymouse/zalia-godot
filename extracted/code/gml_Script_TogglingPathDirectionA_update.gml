update_EF11();
switch (sub_state)
{
    case SUB_STATE_1:
        var _COUNT = ds_grid_width(dg_doors);
        for (var i = 0; i < _COUNT; i++)
        {
            var _x = ds_grid_get(dg_doors, i, 1);
            var _y = ds_grid_get(dg_doors, i, 2);
            var _colliding = pointInRect(global.pc.x, global.pc.cp1Y, _x - (DOOR_HB_W >> 1), _y - 2, DOOR_HB_W, 4);
            if (!ds_grid_get(dg_doors, i, 0))
            {
                if (_colliding)
                {
                    continue;
                }
                else
                {
                    ds_grid_set(dg_doors, i, 0, 1);
                }
            }
            if (!_colliding)
            {
                continue;
            }
            if (Input.Up_held && !global.pc.ogr && !(Input.held_0 & Input.U) && _colliding)
            {
                _x = ds_grid_get(dg_doors, (i + path_dir) & 3, 1);
                _y = ds_grid_get(dg_doors, (i + path_dir) & 3, 2);
                set_xlyt(global.pc, _x - global.pc.ww_, _y - global.pc.hh);
                global.pc.hspd = 0;
                global.pc.vspd = 0;
                path_dir = -path_dir;
                ds_map_set(g.dm_spawn, dk_spawn + "_Direction", path_dir);
                for (i = 0; i < _COUNT; i++)
                {
                    ds_grid_set(dg_doors, i, 0, 0);
                }
                sub_state = SUB_STATE_2;
                break;
            }
        }
        break;
    case SUB_STATE_2:
        sub_state = SUB_STATE_3;
        break;
    case SUB_STATE_3:
        sub_state = SUB_STATE_1;
        break;
}
