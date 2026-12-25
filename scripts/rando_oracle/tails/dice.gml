var _f = file_text_open_write("rng_out.txt");
var _seeds = ds_list_create();
ds_list_add(_seeds, 0, 1, 2, 777, 12345, 65535, 65536, 1764976071, -1764976072, 2147483647, -1, -2147483648, 4294967295, 2529991224);
var _i, _j, _k, _s;
for (_i = 0; _i < ds_list_size(_seeds); _i++)
{
    _s = ds_list_find_value(_seeds, _i);
    random_set_seed(_s);
    file_text_write_string(_f, "SEED " + string_format(_s, 1, 0) + " get=" + string_format(random_get_seed(), 1, 0)); file_text_writeln(_f);
    file_text_write_string(_f, "random1"); for (_j = 0; _j < 40; _j++) file_text_write_string(_f, " " + string_format(random(1), 1, 17)); file_text_writeln(_f);
    random_set_seed(_s);
    file_text_write_string(_f, "irandom255"); for (_j = 0; _j < 60; _j++) file_text_write_string(_f, " " + string_format(irandom(255), 1, 0)); file_text_writeln(_f);
    random_set_seed(_s);
    file_text_write_string(_f, "irandomN"); for (_j = 0; _j < 60; _j++) file_text_write_string(_f, " " + string_format(irandom(_j), 1, 0)); file_text_writeln(_f);
    random_set_seed(_s);
    file_text_write_string(_f, "irandom_big"); for (_j = 0; _j < 20; _j++) file_text_write_string(_f, " " + string_format(irandom(2147483646), 1, 0)); file_text_writeln(_f);
    random_set_seed(_s);
    file_text_write_string(_f, "irandom_range"); for (_j = 0; _j < 40; _j++) file_text_write_string(_f, " " + string_format(irandom_range(-5, 9), 1, 0)); file_text_writeln(_f);
    random_set_seed(_s);
    file_text_write_string(_f, "random_range"); for (_j = 0; _j < 20; _j++) file_text_write_string(_f, " " + string_format(random_range(3, 11), 1, 17)); file_text_writeln(_f);
    random_set_seed(_s);
    file_text_write_string(_f, "choose5"); for (_j = 0; _j < 40; _j++) file_text_write_string(_f, " " + string_format(choose(0, 1, 2, 3, 4), 1, 0)); file_text_writeln(_f);
    random_set_seed(_s);
    file_text_write_string(_f, "choose2"); for (_j = 0; _j < 40; _j++) file_text_write_string(_f, " " + string_format(choose(1, -1), 1, 0)); file_text_writeln(_f);
    for (_k = 0; _k < 24; _k++)
    {
        var _l = ds_list_create();
        for (_j = 0; _j < _k; _j++) ds_list_add(_l, _j);
        random_set_seed(_s);
        ds_list_shuffle(_l);
        file_text_write_string(_f, "shuffle" + string(_k)); for (_j = 0; _j < _k; _j++) file_text_write_string(_f, " " + string_format(ds_list_find_value(_l, _j), 1, 0));
        file_text_write_string(_f, " | next " + string_format(irandom(2147483646), 1, 0)); file_text_writeln(_f);
        ds_list_destroy(_l);
    }
    random_set_seed(_s);
    file_text_write_string(_f, "mixed"); 
    for (_j = 0; _j < 20; _j++) file_text_write_string(_f, " " + string_format(irandom(0), 1, 0) + "," + string_format(irandom(6), 1, 0) + "," + string_format(choose(7), 1, 0) + "," + string_format(irandom(-3), 1, 0) + "," + string_format(irandom(2.7), 1, 0)); file_text_writeln(_f);
}
file_text_write_string(_f, "END"); file_text_writeln(_f);
file_text_close(_f);
game_end();
