projectile_OBJ = 243;
projectile_VER = 1;
projectile = projectile_OBJ;
projectile_ver = projectile_VER;
var _YOFF = 0;
if (!is_undefined(dk_spawn))
{
    for (_i = 1; _i <= 15; _i++)
    {
        var _val = val(ds_map_find_value(g.dm_spawn, dk_spawn + "_Data" + hex_str(_i)));
        if (is_string(_val))
        {
            var _pos = string_pos("_YOFF", _val);
            if (_pos)
            {
                _pos += string_length("_YOFF");
                _val = string_copy(_val, _pos, string_length(_val) - (_pos - 1));
                _YOFF = string(_val);
                break;
            }
        }
    }
}
dl_YOFF = ds_list_create();
ds_list_add(dl_YOFF, 0);
ds_list_add(dl_YOFF, 16);
ds_list_add(dl_YOFF, -16);
ds_list_add(dl_YOFF, -32);
ds_list_add(dl_YOFF, -48);
ds_list_add(dl_YOFF, -64);
ds_list_add(dl_YOFF, 0);
ds_list_add(dl_YOFF, 16);
var _i = ds_list_size(dl_YOFF) - 1;
while (_i >= 0)
{
    ds_list_set(dl_YOFF, _i, ds_list_find_value(dl_YOFF, _i) + 3);
    ds_list_set(dl_YOFF, _i, ds_list_find_value(dl_YOFF, _i) + _YOFF);
    _i--;
}
