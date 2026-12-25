var _BRIGHTNESS_PREV = g.rm_brightness;
var _SCENE_IS_RANDO = global.SceneRando_enabled && g.rm_name != val(ds_map_find_value(f.dm_rando, "_SceneRando_Scene_Randomized" + g.rm_name), g.rm_name);
if (pal_rm_dark_idx < 0 || (_SCENE_IS_RANDO && global.SceneRando_scene_brightness_control == 1))
{
    set_rm_brightness(g.RM_BRIGHTNESS_MAX);
}
else if (!g.EnterRoom_SpawnGO_timer)
{
    set_rm_brightness(0);
    if (f.items & 1)
    {
        set_rm_brightness(g.rm_brightness + 1);
    }
    if (g.rm_brightness < g.RM_BRIGHTNESS_MAX)
    {
        with (GameObject)
        {
            if (!state || !brightness)
            {
                continue;
            }
            set_rm_brightness(g.rm_brightness + brightness);
            if (g.rm_brightness >= g.RM_BRIGHTNESS_MAX)
            {
                break;
            }
        }
    }
}
if (g.rm_brightness != _BRIGHTNESS_PREV)
{
    tile_hidden_update_2a();
    if (g.rm_brightness < g.RM_BRIGHTNESS_MAX)
    {
        update_Pallete_1b();
    }
}
