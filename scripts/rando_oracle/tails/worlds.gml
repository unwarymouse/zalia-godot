var _wo_f = file_text_open_read("cases.txt");
var _wo_log = file_text_open_write("world_log.txt");
while (!file_text_eof(_wo_f))
{
    var _wo_line = file_text_read_string(_wo_f); file_text_readln(_wo_f);
    if (string_length(_wo_line) > 3)
    {
        var _wo_p1 = string_pos("|", _wo_line); var _wo_name = string_copy(_wo_line, 1, _wo_p1 - 1); _wo_line = string_delete(_wo_line, 1, _wo_p1);
        _wo_p1 = string_pos("|", _wo_line); var _wo_q = real(string_copy(_wo_line, 1, _wo_p1 - 1)); _wo_line = string_delete(_wo_line, 1, _wo_p1);
        _wo_p1 = string_pos("|", _wo_line); var _wo_seed = real(string_copy(_wo_line, 1, _wo_p1 - 1)); _wo_line = string_delete(_wo_line, 1, _wo_p1);
        var _wo_t = current_time;
        var _wo_pre = ds_list_find_value(f.dl_FILE_NAME_PREFIX, 0);
        if (file_exists(_wo_pre + "_Rando_Data.txt")) file_delete(_wo_pre + "_Rando_Data.txt");
        with (instance_create(0, 0, Rando))
        {
            Rando_randomize_file(1, _wo_q, _wo_seed, _wo_line);
            instance_destroy();
        }
        file_copy(_wo_pre + "_Rando_Data.txt", "out_" + _wo_name + "_data.txt");
        file_copy(_wo_pre + "_RandoDungeonTilesetData.txt", "out_" + _wo_name + "_tiles.txt");
        file_copy(_wo_pre + "_Rando_Spoiler.txt", "out_" + _wo_name + "_spoiler.txt");
        file_text_write_string(_wo_log, _wo_name + " ms=" + string(current_time - _wo_t) + " next=" + string_format(irandom(2147483646), 1, 0)); file_text_writeln(_wo_log);
    }
}
file_text_write_string(_wo_log, "END"); file_text_writeln(_wo_log);
file_text_close(_wo_log); file_text_close(_wo_f);
game_end();
