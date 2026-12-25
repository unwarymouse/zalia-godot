if (argument0)
{
    var _PI = val(ds_map_find_value(PalEdit_dm, "_Palette" + hex_str(PalEdit_Cursor_clm + 1) + "_Palette" + "_Index"));
    var _COLOR_CHAR = string_char_at(global.PAL_BASE_COLOR_ORDER, PalEdit_Cursor_row + 1);
    return get_pal_color(pal_during_edit, _PI, _COLOR_CHAR);
}
else
{
    var _IDX = (ColorGrid_Cursor_row * ColorGrid_CLMS) + ColorGrid_Cursor_clm;
    return ds_list_find_value(ColorGrid_dl_colors, _IDX);
}
