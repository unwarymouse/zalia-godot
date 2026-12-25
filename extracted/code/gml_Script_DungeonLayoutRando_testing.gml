if (keyboard_check_pressed(vk_f9))
{
    global.DungeonLayoutRandoTesting_enabled = !global.DungeonLayoutRandoTesting_enabled;
}
if (global.DungeonLayoutRandoTesting_enabled)
{
    if (keyboard_check_pressed(vk_f10))
    {
        ds_map_clear(global.DungeonLayoutRandoTesting_dm);
        DungeonLayoutRando_testing_1();
    }
    var _XL0 = viewXC() - (global.DungeonLayoutRandoTesting_Background_W >> 1);
    var _YT0 = viewYC() - (global.DungeonLayoutRandoTesting_Background_H >> 1);
    draw_sprite_(525, 0, _XL0, _YT0, -1, global.DungeonLayoutRandoTesting_Background_W, global.DungeonLayoutRandoTesting_Background_H, 0);
    if (ds_map_size(global.DungeonLayoutRandoTesting_dm))
    {
        var _SCENE_COUNT = val(ds_map_find_value(global.DungeonLayoutRandoTesting_dm, "_Scene_Count"));
        if (_SCENE_COUNT)
        {
            var _BGR_PAD_X = 32;
            var _BGR_PAD_Y = 32;
            var _XL1 = _XL0 + _BGR_PAD_X;
            var _YT1 = _YT0 + _BGR_PAD_Y;
            for (var _i = 0; _i < _SCENE_COUNT; _i++)
            {
                var _section_count_x = val(ds_map_find_value(global.DungeonLayoutRandoTesting_dm, "_Scene" + hex_str(_i) + "_Section" + "_Count" + "_X"));
                var _section_count_y = val(ds_map_find_value(global.DungeonLayoutRandoTesting_dm, "_Scene" + hex_str(_i) + "_Section" + "_Count" + "_Y"));
                var _map_clm0 = val(ds_map_find_value(global.DungeonLayoutRandoTesting_dm, "_Scene" + hex_str(_i) + "_Section" + "00" + "00" + "_Map" + "_Clm"));
                var _map_row0 = val(ds_map_find_value(global.DungeonLayoutRandoTesting_dm, "_Scene" + hex_str(_i) + "_Section" + "00" + "00" + "_Map" + "_Row"));
                var _xl = _XL1 + (_map_clm0 << 3);
                var _yt = _YT1 + (_map_row0 << 3);
                draw_sprite_(525, 0, _xl, _yt, -1, _section_count_x << 3, _section_count_y << 3, 255);
            }
        }
    }
}
