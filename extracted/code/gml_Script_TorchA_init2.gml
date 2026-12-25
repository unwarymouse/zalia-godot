var _OBJVER = object_get_name(object_index) + hex_str(ver);
GO_depth_init(-12);
facing_dir = 1;
brightness = 0;
BRIGHTNESS = val(ds_map_find_value(g.dm_go_prop, _OBJVER + "_Brightness"), 1);
if (!is_undefined(dk_spawn))
{
    BRIGHTNESS = val(ds_map_find_value(g.dm_spawn, dk_spawn + "_Brightness"), BRIGHTNESS);
}
BRIGHTNESS = clamp(BRIGHTNESS, 1, 2);
is_lit = 0;
if (!is_undefined(dk_spawn))
{
    is_lit = val(ds_map_find_value(g.dm_spawn, dk_spawn + "_Lit"), is_lit);
}
if (global.SceneRando_enabled && global.SceneRando_scene_brightness_control == 1 && g.rm_name != val(ds_map_find_value(f.dm_rando, "_SceneRando_Scene_Randomized" + g.rm_name), g.rm_name))
{
    is_lit = 1;
}
if (is_lit)
{
    Torch_ignite();
}
if (ver == 3)
{
    GO_sprite_init(563);
    FIRE_YOFF = -5;
    FIRE_YOFF -= ((sprite_get_height(FIRE_SPR) >> 1) - hh_);
    FIRE_YOFF--;
}
