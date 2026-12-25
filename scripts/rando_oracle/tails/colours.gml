var _f = file_text_open_write("world_log.txt"); var _i, _r, _g, _b, _c, _h, _s, _v;
random_set_seed(99);
for (_i = 0; _i < 9000; _i++) {
 _r = irandom(255); _g = irandom(255); _b = irandom(255); if (_i % 5 == 0) { _g = _r; } if (_i % 7 == 0) { _b = _g; } if (_i % 11 == 0) { _r = 255; }
 _c = make_colour_rgb(_r, _g, _b);
 file_text_write_string(_f, "G " + string(_r) + " " + string(_g) + " " + string(_b) + " " + string_format(colour_get_hue(_c), 1, 4) + " " + string_format(colour_get_saturation(_c), 1, 4) + " " + string_format(colour_get_value(_c), 1, 4)); file_text_writeln(_f); }
for (_i = 0; _i < 9000; _i++) {
 _h = irandom(255); _s = irandom(255); _v = irandom(255); _c = make_colour_hsv(_h, _s, _v);
 file_text_write_string(_f, "M " + string(_h) + " " + string(_s) + " " + string(_v) + " " + string(colour_get_red(_c)) + " " + string(colour_get_green(_c)) + " " + string(colour_get_blue(_c))); file_text_writeln(_f); }
file_text_close(_f); game_end();
