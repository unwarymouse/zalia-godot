if (!g.exit_enter)
{
    exit;
}
with (global.pc)
{
    var _scene_name = g.rm_name;
    if (global.SceneRando_enabled)
    {
        _scene_name = val(ds_map_find_value(f.dm_rando, "_SceneRando_Scene_Randomized" + g.rm_name), g.rm_name);
    }
    var _EXIT_NAME = _scene_name + strR(f.reen, string_length("_WestA_") + 2 + 1);
    spawn_xl = val(ds_map_find_value(g.dm_rm, _EXIT_NAME + "_Spawn_x")) << 3;
    spawn_yt = val(ds_map_find_value(g.dm_rm, _EXIT_NAME + "_Spawn_y")) << 3;
    if (g.mod_PC_CUCCO_1 && g.CuccoSpell2_Active && g.CuccoSpell2_Option)
    {
        spawn_yt += 16;
    }
    spawn_xl = clamp(spawn_xl, cam_xl_min() - 40, cam_xr_max() + 24);
    spawn_yt = clamp(spawn_yt, cam_yt_min() - 24, cam_yb_max() - 24);
    if (g.exit_enter.exit_type & g.EXIT_BIT_VERT1)
    {
        spawn_xl = (g.leave_rm_x >> 4) << 4;
        spawn_xl = clamp(spawn_xl, g.exit_enter.xl, g.exit_enter.xr - min(ww, sprite_get_width(spr_Placement_16x32)));
    }
    if (g.exit_enter.side & 15 && is_exit_type(g.exit_enter.exit_type, g.EXIT_TYPE_ELEVATOR))
    {
        with (Elevator)
        {
            if (ds_list_find_index(dl_exit, g.exit_enter) != -1)
            {
                set_xlyt(id, spawn_xl, spawn_yt);
                other.spawn_xl = x - (sprite_get_width(spr_Placement_16x32) >> 1);
                other.spawn_yt = yb - 8 - other.hh;
                Input.vHeld = 0;
                break;
            }
        }
    }
}
