if (ver == 2)
{
    var _new_pi = 0;
    flash_pal_indices = 0;
    var _dl_color_order = ds_list_create();
    ds_list_add(_dl_color_order, global.PAL_BASE_COLOR_ORDER);
    ds_list_add(_dl_color_order, "RBWGMKYC");
    ds_list_add(_dl_color_order, "BWRGKYMC");
    ds_list_add(_dl_color_order, "RBWGMKYC");
    var _count1 = ds_list_size(_dl_color_order);
    for (var _i = 0; _i < _count1; _i++)
    {
        _new_pi = add_pi_permut(palidx, ds_list_find_value(_dl_color_order, _i), "SpikeBall1 ver2 flash " + string(_i + 1));
        flash_pal_indices |= (_new_pi << (_i << 3));
    }
    ds_list_destroy(_dl_color_order);
    _dl_color_order = undefined;
}
