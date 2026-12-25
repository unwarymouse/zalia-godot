var _wf = file_text_open_write("world_log.txt"); var _seeds = ds_list_create();
ds_list_add(_seeds, 0, 1, 77, 777, 12648430, 1764976071, -735284893, -778, -1);
for (var _wq = 1; _wq <= 2; _wq++) for (var _ws = 0; _ws < ds_list_size(_seeds); _ws++) for (var _wc = 3; _wc <= 4; _wc++)
{
    var _wseed = ds_list_find_value(_seeds, _ws);
    ds_map_clear(f.dm_quests);
    random_set_seed(_wseed);
    new_quest_init_puzzles(_wc);
    var _dlo = ds_list_create();
    if (_wq == 1) ds_list_add(_dlo, 2, 6, 9, 9, 10, 11, 11, 4, 5, 8); else ds_list_add(_dlo, 4, 4, 5, 5, 8, 8, 8, 3, 7, 13);
    var _wo = "";
    for (var _wi = 0; _wi < 8; _wi++) { ds_list_shuffle(_dlo); for (var _wj = 0; _wj < 10; _wj++) _wo += hex_str(ds_list_find_value(_dlo, _wj)); }
    var _wl = string(_wq) + "|" + string(_wseed) + "|" + string(_wc) + "|" + _wo + "|";
    for (var _wi = 1; _wi <= 8; _wi++) _wl += string(ds_map_find_value(f.dm_quests, "_Boulder_Circle_Order" + hex_str(_wi))) + ",";
    for (var _wi = 1; _wi <= 3; _wi++) _wl += "|" + string(ds_map_find_value(f.dm_quests, "_Spell_Sequence" + hex_str(_wi))) + ":" + string_replace_all(string(ds_map_find_value(f.dm_quests, "_Spell_Sequence" + hex_str(_wi) + "_Dialogue_Hylian")), g.CHAR_END_LINE1, " ");
    file_text_write_string(_wf, _wl); file_text_writeln(_wf); ds_list_destroy(_dlo);
}
file_text_close(_wf); game_end();
