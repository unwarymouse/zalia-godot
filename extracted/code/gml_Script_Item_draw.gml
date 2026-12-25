if (!can_draw_self)
{
    exit;
}
if (object_index == ItmB1 || (object_index == val(ds_map_find_value(g.dm_ITEM, hex_str(524288) + "_Object")) && !g.mod_MedicinePlantItem))
{
    var _SPR = 0;
    if (object_index != ItmB1)
    {
        switch (get_bottle_bubbling_frame())
        {
            case 0:
                _SPR = 506;
                break;
            case 1:
                _SPR = 507;
                break;
            case 2:
                _SPR = 508;
                break;
        }
    }
    else if (sub_state != sub_state_HELD)
    {
        switch (get_bottle_bubbling_frame())
        {
            case 0:
                _SPR = 502;
                break;
            case 1:
                _SPR = 503;
                break;
            case 2:
                _SPR = 504;
                break;
        }
    }
    if (_SPR)
    {
        draw_sprite_(_SPR, 0, drawX, drawY, palidx, xScale, yScale);
    }
}
else if (object_index == ItmD0 && !is_undefined(ITEM_ID) && val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Key_Locations")))
{
    var _TEXT = string_copy(ITEM_ID, string_length(ITEM_ID) - 2, 1);
    var _XL = drawX - ((string_length(_TEXT) << 3) >> 1);
    var _YT = drawY - hh_ - 8;
    draw_text_(_XL, _YT, _TEXT, -1, global.PI_GUI1);
}
GameObject_draw_1a(sprite, palidx);
