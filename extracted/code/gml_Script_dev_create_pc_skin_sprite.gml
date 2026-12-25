var _SKIN_COUNT = val(ds_map_find_value(dm_skins, "_Set_Count"));
if (keyboard_check_pressed(vk_f7) && _SKIN_COUNT)
{
    var _dm2 = ds_map_create();
    var _pixel_found = 0;
    var _W1 = Spritesheet_W;
    var _H1 = Spritesheet_H;
    var _xl_min = _W1;
    var _yt_min = _H1;
    var _xr_max = 0;
    var _yb_max = 0;
    var _max_shield1_frame = 0;
    var _max_shield2_frame = 0;
    var _max_sword1_frame = 0;
    var _max_sword2_frame = 0;
    var _dl1 = ds_list_create();
    ds_list_add(_dl1, "_Shield01", "_Shield02", "_Body01", "_Disguise", "_Sword01", "_Sword02", "_Overworld");
    var _COUNT2 = ds_list_size(_dl1);
    var _COUNT3 = 16;
    var _dl_h = ds_list_create();
    var _dm1 = ds_map_create();
    dev_create_pc_skin_sprite_1();
    var _surf = surface_create(_W1, _H1);
    for (var _i = 0; _i < _SKIN_COUNT; _i++)
    {
        var _dk1 = ds_map_find_value(dm_skins, hex_str(_i) + "_Datakey");
        if (!is_undefined(_dk1))
        {
            var _sprite = ds_map_find_value(dm_skins, _dk1 + "_Sprite");
            if (!is_undefined(_sprite))
            {
                for (var _j = 0; _j < _COUNT2; _j++)
                {
                    var _dka = ds_list_find_value(_dl1, _j);
                    for (var _k = 0; _k < _COUNT3; _k++)
                    {
                        if (_dka == "_Disguise" && _k == (_COUNT3 - 1))
                        {
                            continue;
                        }
                        var _dkb = _dka;
                        var _dkc;
                        if (_dka == "_Disguise")
                        {
                            if (_k < 5)
                            {
                                _dkb += "_Body";
                            }
                            else
                            {
                                _dkb += ("_Head" + hex_str(_k div 5));
                            }
                            _dkc = hex_str(_k % 5);
                        }
                        else
                        {
                            _dkc = hex_str(_k);
                        }
                        var _dk2 = _dk1;
                        _dk2 += _dkb;
                        _dk2 += _dkc;
                        if (is_undefined(ds_map_find_value(dm_skins, _dk2 + "_xoff")))
                        {
                            continue;
                        }
                        _xl = _W1;
                        _xr = -1;
                        _yt = _H1;
                        _yb = -1;
                        surface_set_target(_surf);
                        draw_clear_alpha(c_black, 0);
                        var _sub_idx = (_j * _COUNT3) + _k;
                        draw_sprite_(_sprite, _sub_idx, _W1 >> 1, _H1 >> 1);
                        _pixel_found = 0;
                        if (!is_undefined(ds_map_find_value(dm_skins, _dk2 + "_xoff")))
                        {
                            _pixel_found = 1;
                            _xl = val(ds_map_find_value(dm_skins, _dk2 + "_xoff"));
                            _yt = val(ds_map_find_value(dm_skins, _dk2 + "_yoff"));
                            var _w = val(ds_map_find_value(dm_skins, _dk2 + "_w"));
                            var _h = val(ds_map_find_value(dm_skins, _dk2 + "_h"));
                            _xr = _xl + _w;
                            _yb = _yt + _h;
                        }
                        else
                        {
                            for (_m = 8; _m < _H1; _m++)
                            {
                                for (var _p = 4; _p < _W1; _p++)
                                {
                                    var _color1 = draw_getpixel_ext(_p, _m);
                                    var _alpha = (_color1 >> 24) & 255;
                                    if (_alpha)
                                    {
                                        _pixel_found = 1;
                                        _xl = min(_xl, _p);
                                        if (_yt >= _H1)
                                        {
                                            _yt = _m;
                                        }
                                        break;
                                    }
                                }
                            }
                            var _m = _H1 - 1;
                            while (_m >= 8)
                            {
                                var _p = _W1 - 1;
                                while (_p >= 4)
                                {
                                    var _color1 = draw_getpixel_ext(_p, _m);
                                    var _alpha = (_color1 >> 24) & 255;
                                    if (_alpha)
                                    {
                                        _pixel_found = 1;
                                        _xr = max(_xr, _p + 1);
                                        if (!_yb)
                                        {
                                            _yb = _m + 1;
                                        }
                                        break;
                                    }
                                    _p--;
                                }
                                _m--;
                            }
                        }
                        if (_pixel_found && _xl < _W1 && _xr && _yt < _H1 && _yb)
                        {
                            var _dk = _dk1 + "_Sprite";
                            var _num = val(ds_map_find_value(_dm1, _dk + "_Count")) + 1;
                            ds_map_set(_dm1, _dk + "_Count", _num);
                            ds_map_set(_dm1, _dk + hex_str(_num) + "_Datakey" + "A", _dk2);
                            ds_map_set(_dm1, _dk + hex_str(_num) + "_Datakey" + "B", _dkb + _dkc);
                            _dk = "_Sprite";
                            _num = val(ds_map_find_value(_dm1, _dk + "_Count")) + 1;
                            ds_map_set(_dm1, _dk + "_Count", _num);
                            var _dk3 = "_Sprite" + hex_str(_num);
                            ds_map_set(_dm1, _dk3 + "_Datakey", _dk2);
                            ds_map_set(_dm1, _dk2 + "_Datakey", _dk3);
                            ds_map_set(_dm1, _dk2 + "_Sprite", _sprite);
                            ds_map_set(_dm1, _dk2 + "_Sprite" + "_subidx", _sub_idx);
                            ds_map_set(_dm1, _dk3 + "_Sprite", _sprite);
                            ds_map_set(_dm1, _dk3 + "_Sprite" + "_subidx", _sub_idx);
                            var _w = _xr - _xl;
                            var _h = _yb - _yt;
                            ds_map_set(_dm1, _dk2 + "_xoff", _xl);
                            ds_map_set(_dm1, _dk2 + "_yoff", _yt);
                            ds_map_set(_dm1, _dk2 + "_w", _w);
                            ds_map_set(_dm1, _dk2 + "_h", _h);
                            _xl_min = min(_xl_min, _xl);
                            _yt_min = min(_yt_min, _yt);
                            _xr_max = max(_xr_max, _xr);
                            _yb_max = max(_yb_max, _yb);
                            switch (_dka)
                            {
                                case "_Shield01":
                                    _max_shield1_frame = max(_max_shield1_frame, _k);
                                    break;
                                case "_Shield02":
                                    _max_shield2_frame = max(_max_shield2_frame, _k);
                                    break;
                                case "_Sword01":
                                    _max_sword1_frame = max(_max_sword1_frame, _k);
                                    break;
                                case "_Sword02":
                                    _max_sword2_frame = max(_max_sword2_frame, _k);
                                    break;
                            }
                            _dk = "_h" + hex_str(_h);
                            _num = val(ds_map_find_value(_dm1, _dk + "_Count")) + 1;
                            ds_map_set(_dm1, _dk + "_Count", _num);
                            var _dk4 = _dk + hex_str(_num);
                            ds_map_set(_dm1, _dk4 + "_Datakey", _dk2);
                            if (ds_list_find_index(_dl_h, _h) == -1)
                            {
                                ds_list_add(_dl_h, _h);
                                _dk = "_h";
                                _num = val(ds_map_find_value(_dm1, _dk + "_Count")) + 1;
                                ds_map_set(_dm1, _dk + "_Count", _num);
                                _dk4 = "_h" + hex_str(_num);
                                ds_map_set(_dm1, _dk4 + "_h", _h);
                                ds_map_set(_dm1, _dk4 + "_Datakey", _dk2);
                            }
                        }
                        surface_reset_target();
                    }
                }
            }
        }
    }
    var _Area_W = 2048;
    var _Area_H = 2048;
    var _PAD1 = 1;
    var _SPRITE_COUNT = val(ds_map_find_value(_dm1, "_Sprite_Count"));
    var _xl = _PAD1;
    var _xr = _xl;
    var _yt = _PAD1;
    var _yb = _yt;
    ds_list_sort(_dl_h, 0);
    surface_resize(_surf, _Area_W, _Area_H);
    surface_set_target(_surf);
    draw_clear_alpha(c_black, 0);
    var _H_COUNT = ds_list_size(_dl_h);
    for (var _i = 0; _i < _H_COUNT; _i++)
    {
        var _h = ds_list_find_value(_dl_h, _i);
        for (var _j = 0; _j < _SPRITE_COUNT; _j++)
        {
            var _dk2 = ds_map_find_value(_dm1, "_Sprite" + hex_str(_j + 1) + "_Datakey");
            if (!is_undefined(_dk2) && !val(ds_map_find_value(_dm1, _dk2 + "_Placed")) && val(ds_map_find_value(_dm1, _dk2 + "_h")) == _h)
            {
                var _w = val(ds_map_find_value(_dm1, _dk2 + "_w"));
                var _sprite = val(ds_map_find_value(_dm1, _dk2 + "_Sprite"));
                if (_w && _sprite)
                {
                    _xr += _w;
                    _xl = _xr - _w;
                    if (_xl <= _PAD1 || _xr > (_Area_W - _PAD1))
                    {
                        _yb += _h;
                        _yb += _PAD1;
                        _xl = _PAD1;
                        _xr = _xl + _w;
                    }
                    _yt = _yb - _h;
                    var _sub_idx = val(ds_map_find_value(_dm1, _dk2 + "_Sprite" + "_subidx"));
                    var _xoff = val(ds_map_find_value(_dm1, _dk2 + "_xoff"));
                    var _yoff = val(ds_map_find_value(_dm1, _dk2 + "_yoff"));
                    draw_sprite_part_(_sprite, _sub_idx, _xoff, _yoff, _w, _h, _xl, _yt);
                    ds_map_set(_dm1, _dk2 + "_Placed", 1);
                    ds_map_set(_dm1, _dk2 + "_Placed" + "_xl", _xl);
                    ds_map_set(_dm1, _dk2 + "_Placed" + "_yt", _yt);
                    _xr += _PAD1;
                }
            }
        }
    }
    surface_reset_target();
    surface_free(_surf);
    sdm("");
    for (var _i = 0; _i < _SKIN_COUNT; _i++)
    {
        var _dk1 = ds_map_find_value(dm_skins, hex_str(_i) + "_Datakey");
        if (!is_undefined(_dk1))
        {
            var _str = "_dk1 = '";
            _str += _dk1;
            _str += "';";
            _str += " // ------------------------------------";
            sdm(_str);
            sdm("_skin_idx++;");
            sdm("dm_skins[?hex_str(_skin_idx)+STR_Datakey] = _dk1;");
            sdm("dm_skins[?hex_str(_skin_idx)+STR_Name]    = '" + val(ds_map_find_value(dm_skins, hex_str(_i) + "_Name")) + "';");
            sdm("dm_skins[?hex_str(_skin_idx)+STR_Creator] = '" + val(ds_map_find_value(dm_skins, hex_str(_i) + "_Creator")) + "';");
            var _val = val(ds_map_find_value(dm_skins, hex_str(_i) + "_Palette"), "0D362A180D3616180D36112D");
            _str = "dm_skins[?hex_str(_skin_idx)+STR_Palette] = ";
            var _count1 = string_length(_val) >> 3;
            for (var _j = 0; _j < _count1; _j++)
            {
                _str += ("'" + string_copy(_val, (_j << 3) + 1, 8) + "'");
                if (_j < (_count1 - 1))
                {
                    _str += "+";
                }
            }
            _str += ";";
            sdm(_str);
            _count1 = val(ds_map_find_value(_dm1, _dk1 + "_Sprite" + "_Count"));
            for (var _j = 0; _j < _count1; _j++)
            {
                var _dk = _dk1 + "_Sprite" + hex_str(_j + 1) + "_Datakey";
                var _dk2 = ds_map_find_value(_dm1, _dk + "A");
                var _dk3 = ds_map_find_value(_dm1, _dk + "B");
                if (!is_undefined(_dk2) && !is_undefined(_dk3) && val(ds_map_find_value(_dm1, _dk2 + "_Placed")))
                {
                    sdm("          _dk2 = _dk1+'" + _dk3 + "';");
                    sdm("dm_skins[?_dk2+STR_Placed+'_xl'] = $" + hex_str(val(ds_map_find_value(_dm1, _dk2 + "_Placed" + "_xl"))) + ";");
                    sdm("dm_skins[?_dk2+STR_Placed+'_yt'] = $" + hex_str(val(ds_map_find_value(_dm1, _dk2 + "_Placed" + "_yt"))) + ";");
                    sdm("dm_skins[?_dk2+'_xoff']          = $" + hex_str(val(ds_map_find_value(_dm1, _dk2 + "_xoff"))) + ";");
                    sdm("dm_skins[?_dk2+'_yoff']          = $" + hex_str(val(ds_map_find_value(_dm1, _dk2 + "_yoff"))) + ";");
                    sdm("dm_skins[?_dk2+'_w']             = $" + hex_str(val(ds_map_find_value(_dm1, _dk2 + "_w"))) + ";");
                    sdm("dm_skins[?_dk2+'_h']             = $" + hex_str(val(ds_map_find_value(_dm1, _dk2 + "_h"))) + ";");
                }
            }
        }
        sdm("");
    }
    ds_list_destroy(_dl1);
    _dl1 = undefined;
    ds_list_destroy(_dl_h);
    _dl_h = undefined;
    ds_map_destroy(_dm1);
    _dm1 = undefined;
    ds_map_destroy(_dm2);
    _dm2 = undefined;
}
