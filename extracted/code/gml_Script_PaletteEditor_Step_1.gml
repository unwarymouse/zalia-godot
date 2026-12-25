if (state == state_EDIT1A || state == state_EDIT1B || state == state_BGR_COLOR)
{
    PalView_enabled = 0;
}
else if (PP0)
{
    PalView_enabled = !PalView_enabled;
}
else if (state == state_IDLE)
{
    if ((PP && CTL && SHF) || (Input.GP_Other6_held && Input.GP_Other1_held && Input.GP_Other2_pressed))
    {
        var _palette = p.pal_rm_curr;
        for (var _i = 0; _i < PalEdit_PAL_COUNT; _i++)
        {
            var _pi = val(ds_map_find_value(PalEdit_dm, "_Palette" + hex_str(_i + 1) + "_Palette" + "_Index"));
            _palette = strReplaceAt(_palette, get_pal_pos(_pi), global.PAL_CHAR_PER_PAL, get_random_palette2(-1));
        }
        change_pal(_palette);
    }
}
