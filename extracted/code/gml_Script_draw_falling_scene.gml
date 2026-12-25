if (surface_exists(val(ds_map_find_value(global.FallScene_dm, "_Current_Image"), -1)))
{
    var _x = viewXC();
    _x -= (val(ds_map_find_value(global.FallScene_dm, "_Current_Image_Width")) >> 1);
    var _y = viewYC();
    _y -= (val(ds_map_find_value(global.FallScene_dm, "_Current_Image_Height")) >> 1);
    var _pi = val(ds_map_find_value(global.FallScene_dm, "_Current_PI"), global.PI_BGR1);
    pal_swap_set(global.palette_image, _pi);
    draw_surface(ds_map_find_value(global.FallScene_dm, "_Current_Image"), _x, _y);
    pal_swap_reset();
    var _AMT1 = 8;
    switch (val(ds_map_find_value(global.FallScene_dm, "_Current_Type")))
    {
        case "1":
            var _W = _AMT1 << 1;
            var _H = val(ds_map_find_value(global.FallScene_dm, "_Current_Image_Height")) + (_AMT1 << 1);
            draw_sprite_(525, 0, _x - _AMT1, _y - _AMT1, -1, _W, _H, global.FallScene_BACKGROUND_COLOR);
            _x += val(ds_map_find_value(global.FallScene_dm, "_Current_Image_Width"));
            draw_sprite_(525, 0, _x - _AMT1, _y - _AMT1, -1, _W, _H, global.FallScene_BACKGROUND_COLOR);
            break;
        case "2":
            var _W = val(ds_map_find_value(global.FallScene_dm, "_Current_Image_Width")) + (_AMT1 << 1);
            var _H = _AMT1 << 1;
            draw_sprite_(525, 0, _x - _AMT1, _y - _AMT1, -1, _W, _H, global.FallScene_BACKGROUND_COLOR);
            _y += val(ds_map_find_value(global.FallScene_dm, "_Current_Image_Height"));
            draw_sprite_(525, 0, _x - _AMT1, _y - _AMT1, -1, _W, _H, global.FallScene_BACKGROUND_COLOR);
            break;
    }
}
if (val(ds_map_find_value(global.FallScene_dm, "_PC_can_draw")))
{
    ds_map_set(global.FallScene_dm, "_PC_can_draw", 0);
    var _X_SCALE = val(ds_map_find_value(global.FallScene_dm, "_Current_ScaleX"), -1);
    var _x = val(ds_map_find_value(global.FallScene_dm, "_Current_x"));
    var _y = val(ds_map_find_value(global.FallScene_dm, "_Current_y"));
    var _pi = val(ds_map_find_value(global.FallScene_dm, "_PC_PI"), global.PI_PC1);
    if (pc_is_cucco())
    {
        _y += 8;
        draw_sprite_(global.pc.CuccoFallScene_SPRITE_BODY, 0, _x + 4, _y - 5, -1, _X_SCALE, 1, p.C_BLK1);
        draw_sprite_(global.pc.CuccoFallScene_SPRITE_LEGS, 0, _x + 4, _y - 5, -1, _X_SCALE, 1, p.C_BLK1);
        draw_sprite_(global.pc.CuccoFallScene_SPRITE_WING, 0, _x + 4, _y - 5, -1, _X_SCALE, 1, p.C_BLK1);
        pal_swap_set(global.palette_image, _pi);
        draw_sprite_(global.pc.CuccoFallScene_SPRITE_BODY, 0, _x, _y, -1, _X_SCALE);
        draw_sprite_(global.pc.CuccoFallScene_SPRITE_LEGS, 0, _x, _y, -1, _X_SCALE);
        draw_sprite_(global.pc.CuccoFallScene_SPRITE_WING, 0, _x, _y, -1, _X_SCALE);
        pal_swap_reset();
        _x += ((_X_SCALE * 2) - !_X_SCALE);
        _y -= 5;
        draw_sprite_(525, 0, _x, _y, -1, 1, 1, global.pc.Cucco_eye_color);
    }
    else
    {
        draw_pc_skin(_x + 8, _y - 9, _X_SCALE, 1, global.pc.behavior_DAMAGE, 0, -1, -1, -1, p.C_BLK1);
        draw_pc_skin(_x, _y, _X_SCALE, 1, global.pc.behavior_DAMAGE, 0, -1, -1, _pi);
    }
}
