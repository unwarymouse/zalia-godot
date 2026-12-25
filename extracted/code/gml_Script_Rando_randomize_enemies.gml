if (EnemyChars_WILL_RANDOMIZE)
{
    global.EnemyRando_enabled = 1;
    save_game_pref();
    random_set_seed(Rando_SEED);
    ds_list_clear(dl_list1);
    ds_list_clear(dl_list2);
    var _datakey = "_Randomize_Enemy";
    ds_map_set(dm_save_data, _datakey + "_Method", EnemyChars_WILL_RANDOMIZE);
    ds_map_set(dm_save_data, _datakey + "_Difficulty", Enemy_DIFFICULTY);
    switch (EnemyChars_WILL_RANDOMIZE)
    {
        case 1:
            var _datakey1 = _datakey + "_Spawn";
            var _count = val(ds_map_find_value(g.dm_RandoEnemy, _datakey1 + "_Count"));
            if (_count < 2)
            {
                break;
            }
            var _DEBUG1 = 0;
            var _dl1, _dl2, _dl3;
            if (_DEBUG1)
            {
                _dl1 = ds_list_create();
                _dl2 = ds_list_create();
                _dl3 = ds_list_create();
            }
            var _dl_SPAWN_DATAKEY_A1 = ds_list_create();
            var _dl_SPAWN_DATAKEY_A2 = ds_list_create();
            var _dl_SPAWN_DATAKEY_A3 = ds_list_create();
            var _dl_SPAWN_DATAKEY_b1 = ds_list_create();
            var _dl_SPAWN_DATAKEY_b2 = ds_list_create();
            for (var _i = 0; _i < _count; _i++)
            {
                var _spawn_datakey1 = val(ds_map_find_value(g.dm_RandoEnemy, _datakey1 + hex_str(_i + 1) + "_Spawn" + "_Datakey"));
                _spawn_datakey1 = string(_spawn_datakey1);
                var _objver1 = ds_map_find_value(g.dm_spawn, _spawn_datakey1 + "_OBJVER");
                var _scene_name = ds_map_find_value(g.dm_spawn, _spawn_datakey1 + "_Rm" + "_Name");
                if (!is_undefined(_objver1) && is_string(_objver1) && !is_undefined(_scene_name) && is_string(_scene_name) && is_undefined(ds_map_find_value(g.dm_rm, _scene_name + "_EnemyRandoOmit")) && is_undefined(ds_map_find_value(g.dm_spawn, _spawn_datakey1 + "_EnemyRandoOmit")))
                {
                    if (string_copy(_scene_name, 1, string_length("_WestA_")) != "_MazIs_" || str_hex(string_copy(_scene_name, string_length("_WestA_") + 2, 2)) < 64)
                    {
                        var _difficulty = val(ds_map_find_value(g.dm_RandoEnemy, _objver1 + "_Difficulty"), 1);
                        if (_difficulty <= Enemy_DIFFICULTY)
                        {
                            if (ds_list_find_index(g.dl_RandoEnemy_OBJVER1, _objver1) != -1)
                            {
                                ds_list_add(_dl_SPAWN_DATAKEY_A1, _spawn_datakey1);
                            }
                            else if (ds_list_find_index(g.dl_RandoEnemy_OBJVER2, _objver1) != -1)
                            {
                                ds_list_add(_dl_SPAWN_DATAKEY_A2, _spawn_datakey1);
                            }
                            else if (ds_list_find_index(g.dl_RandoEnemy_OBJVER3, _objver1) != -1)
                            {
                                ds_list_add(_dl_SPAWN_DATAKEY_A3, _spawn_datakey1);
                            }
                            else
                            {
                            }
                        }
                    }
                }
            }
            for (var _i = 1; _i <= 3; _i++)
            {
                switch (_i)
                {
                    case 1:
                        ds_list_copy(_dl_SPAWN_DATAKEY_b1, _dl_SPAWN_DATAKEY_A1);
                        break;
                    case 2:
                        ds_list_copy(_dl_SPAWN_DATAKEY_b1, _dl_SPAWN_DATAKEY_A2);
                        break;
                    case 3:
                        ds_list_copy(_dl_SPAWN_DATAKEY_b1, _dl_SPAWN_DATAKEY_A3);
                        break;
                }
                if (ds_list_find_value(_dl_SPAWN_DATAKEY_b1, 0) == ds_list_find_value(_dl_SPAWN_DATAKEY_A3, 0) && !EnemySpawners_WILL_RANDOMIZE)
                {
                    continue;
                }
                ds_list_copy(_dl_SPAWN_DATAKEY_b2, _dl_SPAWN_DATAKEY_b1);
                ds_list_shuffle(_dl_SPAWN_DATAKEY_b2);
                _count = ds_list_size(_dl_SPAWN_DATAKEY_b2);
                for (var _j = 0; _j < _count; _j++)
                {
                    var _spawn_datakey1 = string(ds_list_find_value(_dl_SPAWN_DATAKEY_b1, _j));
                    var _spawn_datakey2 = string(ds_list_find_value(_dl_SPAWN_DATAKEY_b2, _j));
                    var _objver1 = ds_map_find_value(g.dm_spawn, _spawn_datakey1 + "_OBJVER");
                    var _objver2 = ds_map_find_value(g.dm_spawn, _spawn_datakey2 + "_OBJVER");
                    if (!is_undefined(_objver1) && is_string(_objver1) && !is_undefined(_objver2) && is_string(_objver2))
                    {
                        ds_map_set(dm_save_data, _datakey1 + _spawn_datakey1 + "_Spawn" + "_Datakey" + "_Randomized", _spawn_datakey2);
                        ds_map_set(dm_save_data, _datakey1 + _spawn_datakey1 + "_OBJVER" + "_Randomized", _objver2);
                        if (_DEBUG1)
                        {
                            ds_list_add(_dl1, _spawn_datakey1);
                            ds_list_add(_dl2, _objver1);
                        }
                    }
                }
            }
            ds_list_destroy(_dl_SPAWN_DATAKEY_A1);
            _dl_SPAWN_DATAKEY_A1 = undefined;
            ds_list_destroy(_dl_SPAWN_DATAKEY_A2);
            _dl_SPAWN_DATAKEY_A2 = undefined;
            ds_list_destroy(_dl_SPAWN_DATAKEY_A3);
            _dl_SPAWN_DATAKEY_A3 = undefined;
            ds_list_destroy(_dl_SPAWN_DATAKEY_b1);
            _dl_SPAWN_DATAKEY_b1 = undefined;
            ds_list_destroy(_dl_SPAWN_DATAKEY_b2);
            _dl_SPAWN_DATAKEY_b2 = undefined;
            if (_DEBUG1)
            {
                ds_list_sort(_dl2, 1);
                sdm("");
                var _i = ds_list_size(_dl1) - 1;
                while (_i >= 0)
                {
                    ds_list_add(_dl3, ds_map_find_value(dm_save_data, _datakey1 + ds_list_find_value(_dl1, _i) + "_OBJVER" + "_Randomized"));
                    _i--;
                }
                ds_list_sort(_dl3, 1);
                var _val = ds_list_find_value(_dl2, 0);
                _count = ds_list_size(_dl2);
                for (_i = 0; _i < _count; _i++)
                {
                    if (_val != ds_list_find_value(_dl2, _i))
                    {
                        _val = ds_list_find_value(_dl2, _i);
                        sdm("");
                    }
                    sdm(ds_list_find_value(_dl2, _i) + "  -  " + ds_list_find_value(_dl3, _i));
                }
                sdm("");
                ds_list_destroy(_dl1);
                _dl1 = undefined;
                ds_list_destroy(_dl2);
                _dl2 = undefined;
                ds_list_destroy(_dl3);
                _dl3 = undefined;
            }
            break;
        case 2:
            var _datakey1 = _datakey + "_Type";
            for (var _i = 1; _i <= 3; _i++)
            {
                ds_list_clear(dl_list1);
                switch (_i)
                {
                    default:
                        ds_list_copy(dl_list2, g.dl_RandoEnemy_OBJVER1);
                        break;
                    case 2:
                        ds_list_copy(dl_list2, g.dl_RandoEnemy_OBJVER2);
                        break;
                    case 3:
                        ds_list_copy(dl_list2, g.dl_RandoEnemy_OBJVER3);
                        break;
                }
                if (ds_list_find_value(dl_list2, 0) == ds_list_find_value(g.dl_RandoEnemy_OBJVER3, 0) && !EnemySpawners_WILL_RANDOMIZE)
                {
                    continue;
                }
                var _count = ds_list_size(dl_list2);
                for (var _j = 0; _j < _count; _j++)
                {
                    var _objver1 = ds_list_find_value(dl_list2, _j);
                    if (!is_undefined(_objver1) && is_string(_objver1))
                    {
                        var _difficulty = val(ds_map_find_value(g.dm_RandoEnemy, _objver1 + "_Difficulty"), 1);
                        if (_difficulty <= Enemy_DIFFICULTY && ds_list_find_index(dl_list1, _objver1) == -1)
                        {
                            ds_list_add(dl_list1, _objver1);
                        }
                    }
                }
                if (ds_list_size(dl_list1) >= 2)
                {
                    ds_list_copy(dl_list2, dl_list1);
                    ds_list_shuffle(dl_list2);
                    var _j = ds_list_size(dl_list2) - 1;
                    while (_j >= 0)
                    {
                        var _objver1 = ds_list_find_value(dl_list1, _j);
                        var _objver2 = ds_list_find_value(dl_list2, _j);
                        if (!is_undefined(_objver1) && is_string(_objver1) && !is_undefined(_objver2) && is_string(_objver2))
                        {
                            ds_map_set(dm_save_data, _datakey + "_Type" + _objver1 + "_OBJVER" + "_Randomized", _objver2);
                            ds_map_set(dm_save_data, _datakey + "_Type" + _objver2 + "_OBJVER" + "_Randomized", _objver1);
                        }
                        _j--;
                    }
                }
            }
            break;
    }
}
if (EnemyHP_WILL_RANDOMIZE)
{
    random_set_seed(Rando_SEED);
    var _datakey = "_Enemy_HP";
    var _count = ds_list_size(g.dl_HP);
    for (var _i = 0; _i < _count; _i++)
    {
        var _val = ds_list_find_value(g.dl_HP, _i);
        if (_val)
        {
            var _val0 = max(round(_val * 0.25), 1);
            var _max = _val + _val0;
            var _min = _val - _val0;
            _val = _min + irandom(_max - _min);
            _val = max(_val, 1);
        }
        ds_map_set(dm_save_data, _datakey + hex_str(_i), _val);
    }
}
if (EnemyDamage_WILL_RANDOMIZE)
{
    random_set_seed(Rando_SEED);
    var _datakey = "_Enemy_Damage";
    var _EnemyDamage_level_COUNT = ds_grid_height(g.dg_enemy_damage);
    var _i = ds_grid_width(g.dg_enemy_damage) - 1;
    while (_i >= 0)
    {
        var _j = _EnemyDamage_level_COUNT - 1;
        while (_j >= 0)
        {
            var _val = ds_grid_get(g.dg_enemy_damage, _i, _j);
            if (_val)
            {
                var _val0 = max(round(_val * 0.1), 1);
                var _max = _val + _val0;
                var _min = _val - _val0;
                _val = _min + irandom(_max - _min);
                _val = max(_val, 1);
            }
            ds_map_set(dm_save_data, _datakey + hex_str(_i) + hex_str(_j), _val);
            _j--;
        }
        _i--;
    }
}
