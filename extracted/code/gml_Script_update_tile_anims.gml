var _COUNT = ds_grid_width(g.dg_tile_anim);
for (var _i = 0; _i < _COUNT; _i++)
{
    var _counter = ds_grid_get(g.dg_tile_anim, _i, 1);
    if (!_counter)
    {
        continue;
    }
    var _datakey1 = "_Anim" + hex_str(ds_grid_get(g.dg_tile_anim, _i, 0));
    var _cues = ds_map_find_value(g.dm_tile, _datakey1 + "_Sequence");
    var _anim_frame = ds_grid_get(g.dg_tile_anim, _i, 3);
    var _anim_dir = ds_grid_get(g.dg_tile_anim, _i, 7);
    var _val = ds_grid_get(g.dg_tile_anim, _i, 8);
    _counter += _anim_dir;
    ds_grid_set(g.dg_tile_anim, _i, 1, _counter);
    var _CUE_END = str_hex(string_copy(_cues, string_length(_cues) - 1, 2));
    var _cue;
    if (_anim_dir)
    {
        _cue = _CUE_END;
    }
    else
    {
        _cue = 0;
    }
    if (_counter == _cue)
    {
        if (ds_grid_get(g.dg_tile_anim, _i, 4) == 254 || _val == 1)
        {
            if (_val == 1)
            {
                _anim_dir = -_anim_dir;
            }
            if (_anim_dir)
            {
                _counter = 1;
            }
            else
            {
                _counter = _CUE_END;
            }
            if (_anim_dir)
            {
                _anim_frame = 1;
            }
            else
            {
                _anim_frame = (string_length(_cues) >> 1) - 1;
            }
            if (_val != 1 && _val != 2)
            {
                var _clm = (ds_grid_get(g.dg_tile_anim, _i, 5) >> 0) & 255;
                var _row = (ds_grid_get(g.dg_tile_anim, _i, 5) >> 8) & 255;
                _datakey1 += ("_frame" + hex_str(_anim_frame));
                tile_anim_change_frame(_i, _datakey1, _clm, _row);
            }
            if (_val == 1)
            {
                ds_grid_set(g.dg_tile_anim, _i, 8, 0);
            }
        }
        else
        {
            _counter = 0;
            _anim_frame = 0;
            _anim_dir = 1;
        }
        ds_grid_set(g.dg_tile_anim, _i, 1, _counter);
        ds_grid_set(g.dg_tile_anim, _i, 3, _anim_frame);
        ds_grid_set(g.dg_tile_anim, _i, 7, _anim_dir);
    }
    else if (_anim_dir || _anim_frame - 1)
    {
        _cue = _anim_frame - !_anim_dir;
        _cue = str_hex(string_copy(_cues, (_cue << 1) + 1, 2));
        if (_cue == _counter)
        {
            _anim_frame += _anim_dir;
            ds_grid_set(g.dg_tile_anim, _i, 3, _anim_frame);
            var _clm = (ds_grid_get(g.dg_tile_anim, _i, 5) >> 0) & 255;
            var _row = (ds_grid_get(g.dg_tile_anim, _i, 5) >> 8) & 255;
            _datakey1 += ("_frame" + hex_str(_anim_frame));
            tile_anim_change_frame(_i, _datakey1, _clm, _row);
        }
    }
}
if (g.mod_ANIMATE_LIQUID)
{
    var _i = ds_grid_width(g.dg_anim_liquid) - 1;
    while (_i >= 0)
    {
        if (g.counter1 & ds_grid_get(g.dg_anim_liquid, _i, 1))
        {
        }
        else
        {
            var _dir = ds_grid_get(g.dg_anim_liquid, _i, 2);
            if (_dir & 3)
            {
                ds_grid_set_post(g.dg_anim_liquid, _i, 3, ds_grid_get(g.dg_anim_liquid, _i, 3) + 1);
                ds_grid_set(g.dg_anim_liquid, _i, 3, ds_grid_get(g.dg_anim_liquid, _i, 3) & 7);
                var _val = bit_dir(_dir & 3);
                if (!(ds_grid_get(g.dg_anim_liquid, _i, 3) & 7))
                {
                    _val *= -7;
                }
                tile_layer_shift(ds_grid_get(g.dg_anim_liquid, _i, 0), _val, 0);
            }
            if (_dir & 12)
            {
                ds_grid_set_post(g.dg_anim_liquid, _i, 4, ds_grid_get(g.dg_anim_liquid, _i, 4) + 1);
                ds_grid_set(g.dg_anim_liquid, _i, 4, ds_grid_get(g.dg_anim_liquid, _i, 4) & 7);
                var _val = bit_dir(_dir & 12);
                if (!(ds_grid_get(g.dg_anim_liquid, _i, 4) & 7))
                {
                    _val *= -7;
                }
                tile_layer_shift(ds_grid_get(g.dg_anim_liquid, _i, 0), 0, _val);
            }
        }
        _i--;
    }
}
if (g.mod_CLOUD_MOVEMENT)
{
    var _i = ds_grid_width(g.dg_anim_clouds) - 1;
    while (_i >= 0)
    {
        if (g.counter1 & ds_grid_get(g.dg_anim_clouds, _i, 1))
        {
        }
        else
        {
            var _dir = ds_grid_get(g.dg_anim_clouds, _i, 2);
            if (_dir & 3)
            {
                ds_grid_set_post(g.dg_anim_clouds, _i, 3, ds_grid_get(g.dg_anim_clouds, _i, 3) + 1);
                ds_grid_set(g.dg_anim_clouds, _i, 3, ds_grid_get(g.dg_anim_clouds, _i, 3) & 7);
                var _val = bit_dir(_dir & 3);
                if (!(ds_grid_get(g.dg_anim_clouds, _i, 3) & 7))
                {
                    _val *= -7;
                }
                tile_layer_shift(ds_grid_get(g.dg_anim_clouds, _i, 0), _val, 0);
            }
            if (_dir & 12)
            {
                ds_grid_set_post(g.dg_anim_clouds, _i, 4, ds_grid_get(g.dg_anim_clouds, _i, 4) + 1);
                ds_grid_set(g.dg_anim_clouds, _i, 4, ds_grid_get(g.dg_anim_clouds, _i, 4) & 7);
                var _val = bit_dir(_dir & 12);
                if (!(ds_grid_get(g.dg_anim_clouds, _i, 4) & 7))
                {
                    _val *= -7;
                }
                tile_layer_shift(ds_grid_get(g.dg_anim_clouds, _i, 0), 0, _val);
            }
        }
        _i--;
    }
}
if (BackgroundTileAnimations_VER)
{
    var _count = ds_list_size(dl_scene_anims);
    if (_count)
    {
        for (var _i = 0; _i < _count; _i++)
        {
            var _datakey1 = ds_list_find_value(dl_scene_anims, _i);
            var _ts1 = ds_map_find_value(dm_TILE_ANIM, _datakey1 + "_Tileset_");
            if (!is_undefined(_ts1) && background_exists(_ts1))
            {
                var _anim_duration = val(ds_map_find_value(dm_TILE_ANIM, _datakey1 + "_Duration"));
                if (_anim_duration)
                {
                    var _game_frame = counter1 % _anim_duration;
                    var _datakey2 = ds_map_find_value(dm_TILE_ANIM, _datakey1 + "_Cue" + hex_str(_game_frame) + "_Frame" + "_Datakey");
                    if (!is_undefined(_datakey2))
                    {
                        var _ts2 = ds_map_find_value(dm_TILE_ANIM, _datakey2 + "_Tileset_");
                        if (!is_undefined(_ts2) && background_exists(_ts2))
                        {
                            background_assign(_ts1, _ts2);
                        }
                    }
                }
            }
        }
    }
}
