var _Skin_IDX = argument[0];
var _PALETTE_COUNT = val(ds_map_find_value(global.dm_pi, "PC_Count"));
var _return;
if (argument_count > 1)
{
    _return = argument[1];
}
else
{
    _return = string_copy(p.PAL_SET_PC_1, 1, global.PAL_CHAR_PER_PAL * _PALETTE_COUNT);
    if (!is_undefined(p.pal_rm_curr) && string_length(p.pal_rm_curr))
    {
        _return = string_copy(p.pal_rm_curr, get_pal_pos(global.PI_PC1), string_length(_return));
    }
}
if (_Skin_IDX >= 0)
{
    var _Skin_COUNT = val(ds_map_find_value(global.pc.dm_skins, "_Set_Count"));
    if (_Skin_COUNT && _Skin_IDX < _Skin_COUNT)
    {
        var _DATAKEY = ds_map_find_value(global.pc.dm_skins, hex_str(_Skin_IDX) + "_Datakey");
        if (!is_undefined(_DATAKEY))
        {
            var _Skin_palette = p.PAL_SET_PC_1;
            _Skin_palette = val(ds_map_find_value(global.pc.dm_skins, string(_DATAKEY) + "_Palette"), _Skin_palette);
            _Skin_palette = val(ds_map_find_value(global.pc.dm_skins, hex_str(_Skin_IDX) + "_Palette"), _Skin_palette);
            if (g.RandoPalette_state)
            {
                var _PC_RANDO_PALETTE = ds_map_find_value(f.dm_rando, "_Palette_PC01");
                if (!is_undefined(_PC_RANDO_PALETTE))
                {
                    var _pos = max(1, string_pos("R", global.PAL_BASE_COLOR_ORDER));
                    _pos--;
                    _pos *= global.PAL_CHAR_PER_COLOR;
                    _pos++;
                    var _POS = _pos;
                    for (var _i = 0; _i < _PALETTE_COUNT; _i++)
                    {
                        _pos = _POS;
                        _pos += (global.PAL_CHAR_PER_PAL * _i);
                        var _color = string_copy(_PC_RANDO_PALETTE, _pos, global.PAL_CHAR_PER_COLOR);
                        _Skin_palette = strReplaceAt(_Skin_palette, _pos, string_length(_color), _color);
                    }
                }
            }
            _return = _Skin_palette;
        }
    }
}
return _return;
