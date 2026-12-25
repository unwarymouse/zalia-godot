random_set_seed(Rando_SEED);
var _datakey = "_Spell_Cost";
var _LEVEL_COUNT = ds_grid_height(g.dg_spell_cost);
switch (3)
{
    case 1:
        var _i = ds_grid_width(g.dg_spell_cost) - 1;
        while (_i >= 0)
        {
            var _val0 = -1;
            var _val2 = 1;
            var _j = _LEVEL_COUNT - 1;
            while (_j >= 0)
            {
                var _val1 = ds_grid_get(g.dg_spell_cost, _i, _j);
                if (_val0 == -1)
                {
                    _val2 = _val1;
                }
                if (_val0 == -1 || _val1 != _val0)
                {
                    _val0 = _val1;
                    var _max = _val0 + round(_val0 * 0.1);
                    var _min = _val0 - round(_val0 * 0.25);
                    var _val = _min + irandom(_max - _min);
                    _min = _val2 + 2;
                    _min = (_min >> 1) << 1;
                    _max = 240 - (_j << 1);
                    _val = clamp(_val, _min, _max);
                    _val = (_val >> 1) << 1;
                    _val2 = _val;
                }
                ds_map_set(dm_save_data, _datakey + hex_str(_i) + hex_str(_j), _val2);
                if (0 && DEBUG)
                {
                    if (!_j)
                    {
                        sdm("");
                        ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), "");
                    }
                    debug_str = _datakey + "_" + hex_str(_i) + hex_str(_j);
                    debug_str += (" " + string(_val2) + " $" + hex_str(_val2));
                    sdm(debug_str);
                    ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), debug_str);
                }
                _j--;
            }
            _i--;
        }
        break;
    case 2:
        var _i = ds_grid_width(g.dg_spell_cost) - 1;
        while (_i >= 1)
        {
            var _spell_bit = 1 << (_i - 1);
            var _max_cost = val(ds_map_find_value(g.dm_Spell, hex_str(_spell_bit) + "_Rando" + "_Cost" + "_Max"), 96);
            var _j = _LEVEL_COUNT - 1;
            while (_j >= 0)
            {
                var _val1 = ds_grid_get(g.dg_spell_cost, _i, _j);
                _val1 = min(_val1, _max_cost);
                var _max = _val1 + round(_val1 * 0.1);
                var _min = _val1 - round(_val1 * 0.25);
                var _val = _min + irandom(_max - _min);
                _val = clamp(_val, 2, _max_cost);
                _val = (_val >> 1) << 1;
                var _val2 = _val;
                ds_map_set(dm_save_data, _datakey + hex_str(_i) + hex_str(_j), _val);
                if (0 && DEBUG)
                {
                    if (!_j)
                    {
                        sdm("");
                        ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), "");
                    }
                    debug_str = _datakey + "_" + hex_str(_i) + hex_str(_j);
                    debug_str += (" " + string(_val2) + " $" + hex_str(_val2));
                    sdm(debug_str);
                    ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), debug_str);
                }
                _j--;
            }
            _i--;
        }
        break;
    case 3:
        var _COUNT1 = 8;
        var _i = ds_grid_width(g.dg_spell_cost) - 1;
        while (_i >= 1)
        {
            var _spell_bit = 1 << (_i - 1);
            var _max_cost = val(ds_map_find_value(g.dm_Spell, hex_str(_spell_bit) + "_Rando" + "_Cost" + "_Max"), 96);
            _max_cost = min(_max_cost, ds_grid_get(g.dg_spell_cost, _i, 0));
            var _val0 = _max_cost;
            for (var _j = 0; _j < _LEVEL_COUNT; _j++)
            {
                var _val1 = ds_grid_get(g.dg_spell_cost, _i, _j);
                _val1 = min(_val1, _max_cost);
                var _max = _val1 + round(_val1 * 0.1);
                var _min = _val1 - round(_val1 * 0.25);
                var _val = _min + irandom(_max - _min);
                _val = min(_val, _val0 - (2 * (_j > 0)));
                _val = clamp(_val, 2, _max_cost);
                _val = (_val >> 1) << 1;
                _val0 = _val;
                ds_map_set(dm_save_data, _datakey + hex_str(_i) + hex_str(_j), _val);
                if (0 && DEBUG)
                {
                    if (!_j)
                    {
                        sdm("");
                        ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), "");
                    }
                    var _val2 = val(ds_map_find_value(g.dm_Spell, hex_str(_spell_bit) + "_Name"), string_repeat("?", _COUNT1));
                    _val2 = string(_val2) + string_repeat(" ", _COUNT1 - string_length(_val2));
                    debug_str = _datakey + " " + _val2 + " ";
                    debug_str += (hex_str(_i) + hex_str(_j) + ". ");
                    debug_str += ("$" + hex_str(min(ds_grid_get(g.dg_spell_cost, _i, _j), _max_cost)) + " ---> ");
                    debug_str += ("$" + hex_str(_val0) + "(" + string(_val0) + ")");
                    sdm(debug_str);
                    ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), debug_str);
                }
            }
            _i--;
        }
        break;
}
