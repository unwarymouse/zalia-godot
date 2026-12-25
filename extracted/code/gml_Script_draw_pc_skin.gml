with (global.pc)
{
    var _arg = 0;
    var _X = argument[_arg++];
    var _Y = argument[_arg++];
    var _X_SCALE = argument[_arg++];
    var _Y_SCALE = argument[_arg++];
    var _BEHAVIOR = behavior;
    if (argument_count > _arg && argument[_arg++] >= 0)
    {
        _BEHAVIOR = argument[_arg - 1];
    }
    _BEHAVIOR = val(ds_map_find_value(dm_skins, "_Clm" + hex_str(_BEHAVIOR)));
    var _USE_DISGUISE = Disguise_enabled;
    if (argument_count > _arg && argument[_arg++] >= 0)
    {
        _USE_DISGUISE = argument[_arg - 1];
    }
    var _SHIELD_LEVEL = 1 + sign(f.items & 4096);
    if (argument_count > _arg && argument[_arg++])
    {
        _SHIELD_LEVEL = argument[_arg - 1];
    }
    var _SWORD_LEVEL = 1 + sign(f.items & 32768);
    if (argument_count > _arg && argument[_arg++])
    {
        _SWORD_LEVEL = argument[_arg - 1];
    }
    var _PALIDX = Draw_palidx;
    if (argument_count > _arg && argument[_arg++] >= 0)
    {
        _PALIDX = argument[_arg - 1];
    }
    var _COLOR = 16777215;
    if (argument_count > _arg && argument[_arg++] >= 0)
    {
        _COLOR = argument[_arg - 1];
    }
    var _ROTATION = 0;
    if (argument_count > _arg && argument[_arg++] >= 0)
    {
        _ROTATION = argument[_arg - 1];
    }
    if (!val(ds_map_find_value(dm_skins, hex_str(val(ds_map_find_value(dm_skins, "_Current_Idx"))) + "_source_is_file")))
    {
        pal_swap_set(global.palette_image, _PALIDX);
        if (!_USE_DISGUISE)
        {
            _val = _SHIELD_LEVEL;
            _sub_image_index = (val(ds_map_find_value(dm_skins, "_Row_Shield" + hex_str(_val))) * 16) + _BEHAVIOR;
            draw_sprite_(Skin_image, _sub_image_index, _X, _Y, -1, _X_SCALE, _Y_SCALE, _COLOR, 1, _ROTATION);
        }
        var _val = 1 + sign(_USE_DISGUISE);
        var _sub_image_index = (val(ds_map_find_value(dm_skins, "_Row_Body" + hex_str(_val))) * 16) + _BEHAVIOR;
        draw_sprite_(Skin_image, _sub_image_index, _X, _Y, -1, _X_SCALE, _Y_SCALE, _COLOR, 1, _ROTATION);
        if (_USE_DISGUISE)
        {
            _val = 5 + (Disguise_Head_idx * 5);
            _sub_image_index = (val(ds_map_find_value(dm_skins, "_Row_Body02")) * 16) + _val + _BEHAVIOR;
            draw_sprite_(Skin_image, _sub_image_index, _X, _Y, -1, _X_SCALE, _Y_SCALE, _COLOR, 1, _ROTATION);
        }
        _val = _SWORD_LEVEL;
        _sub_image_index = (val(ds_map_find_value(dm_skins, "_Row_Sword" + hex_str(_val))) * 16) + _BEHAVIOR;
        draw_sprite_(Skin_image, _sub_image_index, _X, _Y, -1, _X_SCALE, _Y_SCALE, _COLOR, 1, _ROTATION);
        pal_swap_reset();
    }
    else
    {
        var _Sheet_X = _BEHAVIOR * Spritesheet_W;
        var _Sheet_y = 0;
        var _x = _X;
        _x -= (Spritesheet_W >> 1);
        _x += (Spritesheet_W * sign(!_X_SCALE));
        var _y = _Y;
        _y -= (Spritesheet_H >> 1);
        _y += (Spritesheet_H * sign(!_Y_SCALE));
        pal_swap_set(global.palette_image, _PALIDX);
        if (!_USE_DISGUISE)
        {
            _val = 0 + (_SHIELD_LEVEL > 1);
            _Sheet_y = _val * Spritesheet_H;
            draw_sprite_part_(Skin_image, 0, _Sheet_X, _Sheet_y, Spritesheet_W, Spritesheet_H, _x, _y, -1, _X_SCALE, _Y_SCALE, _COLOR);
        }
        var _val = 2 + sign(_USE_DISGUISE);
        _Sheet_y = _val * Spritesheet_H;
        draw_sprite_part_(Skin_image, 0, _Sheet_X, _Sheet_y, Spritesheet_W, Spritesheet_H, _x, _y, -1, _X_SCALE, _Y_SCALE, _COLOR);
        _val = 4;
        if (_USE_DISGUISE)
        {
            _val = 5 + Disguise_Head_idx;
        }
        _Sheet_y = _val * Spritesheet_H;
        draw_sprite_part_(Skin_image, 0, _Sheet_X, _Sheet_y, Spritesheet_W, Spritesheet_H, _x, _y, -1, _X_SCALE, _Y_SCALE, _COLOR);
        pal_swap_reset();
        _val = 8 + (_SWORD_LEVEL > 1);
        _Sheet_y = _val * Spritesheet_H;
        draw_sprite_part_(Skin_image, 0, _Sheet_X, _Sheet_y, Spritesheet_W, Spritesheet_H, _x, _y, -1, _X_SCALE, _Y_SCALE, _COLOR);
        pal_swap_reset();
    }
}
