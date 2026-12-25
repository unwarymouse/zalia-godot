is_active = 1;
var _i = ds_grid_width(g.dg_spawn_prio) - 1;
while (_i >= 0)
{
    if (ds_grid_get(g.dg_spawn_prio, _i, 1) == 115)
    {
        is_active = 0;
        break;
    }
    _i--;
}
SPAWN_OBJ = 203;
SPAWNED_MAX = 6;
switch (ver)
{
    case 1:
        CLMS = 10;
        GRID_XL = (((xl >> 4) << 4) - 176) + (256 - (CLMS << 4));
        break;
    case 2:
        CLMS = 10;
        if (!is_undefined(dk_spawn))
        {
            for (_i = 1; _i <= 15; _i++)
            {
                var _val = val(ds_map_find_value(g.dm_spawn, dk_spawn + "_Data" + hex_str(_i)));
                if (is_string(_val))
                {
                    var _pos = string_pos("_Clms", _val);
                    if (_pos)
                    {
                        _pos += string_length("_Clms");
                        _val = string_copy(_val, _pos, string_length(_val) - (_pos - 1));
                        CLMS = str_hex(_val);
                        break;
                    }
                }
            }
        }
        CLMS = clamp(CLMS, 1, (g.rm_w >> 4) - 1);
        var _XL = xl >> 4;
        _XL = clamp(_XL, 0, (g.rm_w >> 4) - CLMS);
        _XL = _XL << 4;
        GRID_XL = _XL;
        set_xlyt(id, GRID_XL, yt);
        GO_set_sprite_index(527);
        xScale = CLMS << 4;
        yScale = 16;
        var _PAD = 2;
        if (CLMS > (_PAD << 1))
        {
            set_xlyt(id, GRID_XL + (_PAD << 4), yt);
            xScale -= (_PAD << 1 << 4);
        }
        else if (CLMS > _PAD)
        {
            set_xlyt(id, GRID_XL + 16, yt);
            xScale = (CLMS >> 1) << 4;
        }
        image_xscale = xScale;
        image_yscale = yScale;
        ww = sprite_width;
        hh = sprite_height;
        ww_ = ww >> 1;
        hh_ = hh >> 1;
        break;
}
