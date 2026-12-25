if (!(f.items & 4))
{
    instance_destroy();
    exit;
}
var _PATH = 0;
var _START = 0;
GO_depth_init(-34);
Raft_TS = 7;
Raft_TSRC1 = 160;
Raft_TS_X = ((Raft_TSRC1 >> 0) & 15) << 3;
Raft_TS_Y = ((Raft_TSRC1 >> 4) & 15) << 3;
Tile_COUNT = ww >> 3;
USE_SURF = 1;
Raft_SURF = surface_create(1, 8);
dock_state = dock_state_FREE0;
if (!is_undefined(dk_spawn))
{
    if (!is_undefined(ds_map_find_value(g.dm_spawn, dk_spawn + "_pal_idx")))
    {
        var _val = ds_map_find_value(g.dm_spawn, dk_spawn + "_pal_idx");
        if (_val + 1)
        {
            GO_init_palidx(_val);
        }
    }
    hspd_dir = sign(val(ds_map_find_value(g.dm_spawn, dk_spawn + "_Direction")));
    if (!is_undefined(ds_map_find_value(g.dm_spawn, dk_spawn + "_Start")))
    {
        _START = val(ds_map_find_value(g.dm_spawn, dk_spawn + "_Start"));
    }
    if (!is_undefined(ds_map_find_value(g.dm_spawn, dk_spawn + "_Path")))
    {
        _PATH = ds_map_find_value(g.dm_spawn, dk_spawn + "_Path");
    }
    if (_PATH == "_Dock")
    {
        if (g.exit_enter && g.exit_enter.side & 3 && (g.exit_enter.side & 3) != dir8b(hspd_dir))
        {
            dock_state = dock_state_DOCKED0;
        }
        else
        {
            dock_state = dock_state_FREE1;
        }
        dock_xc = x;
    }
}
hspd1 = 8;
hspd = (hspd1 * hspd_dir) & 255;
switch (ver)
{
    case 1:
        if (isVal(dock_state, dock_state_FREE0, dock_state_FREE1))
        {
            set_xy(id, global.pc.x, y);
        }
        if (g.exit_enter && g.exit_enter.side & 3)
        {
            hspd_dir = -sign_(g.exit_enter.side & 1);
        }
        var _SPEED = 3;
        hspd1 = 12;
        hspd = (hspd1 * hspd_dir) & 255;
        WaterUndulate_DUR1 = 48;
        WaterUndulate_DUR2 = 20;
        WaterUndulate_DUR3 = 12;
        WaterUndulate_dur = WaterUndulate_DUR1;
        WaterUndulate_timer = WaterUndulate_dur;
        WaterUndulate_yoff_MAX = 2;
        WaterUndulate_yoff = WaterUndulate_yoff_MAX;
        WaterUndulate_dir = -sign_(WaterUndulate_yoff);
        DistantWater_DEPTH = 256;
        DistantWater_xoff = 0;
        DistantWater_undulate = ds_list_find_index(g.dl_pal_swap_depths, DistantWater_DEPTH) + 1;
        DistantWater_undulate = 0;
        if (DistantWater_undulate)
        {
            tile_layer_shift(DistantWater_DEPTH, 0, -4);
        }
        break;
}
