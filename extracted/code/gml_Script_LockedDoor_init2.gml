GO_init_palidx(global.PI_MOB_ORG);
SPR_1A = 712;
SPR_1B = 713;
SPR_2A = 711;
SPR_3A = 714;
facing_dir = 1;
YOFF = 16;
DRAW_YOFF += YOFF;
openYOff = 0;
SWITCH_XOFF = 12;
can_draw_self_exception = 1;
counter = 0;
GROUND_Y = spawn_yt + hh;
GROUND_Y = get_ground_y(x, GROUND_Y - 8, 1, GROUND_Y);
spawn_yt = GROUND_Y - 48;
set_xy(id, x, spawn_yt + 8);
switch_side = 0;
respawn_type = 0;
if (!is_undefined(dk_spawn))
{
    for (var _i = 1; _i <= 15; _i++)
    {
        var _val = val(ds_map_find_value(g.dm_spawn, dk_spawn + "_Data" + hex_str(_i)));
        if (is_string(_val))
        {
            var _pos = string_pos("_Side", _val);
            if (_pos)
            {
                _pos += string_length("_Side");
                _val = string_copy(_val, _pos, string_length(_val) - (_pos - 1));
                switch_side = str_hex(_val);
            }
            _pos = string_pos("_Respawn", _val);
            if (_pos)
            {
                _pos += string_length("_Respawn");
                _val = string_copy(_val, _pos, string_length(_val) - (_pos - 1));
                respawn_type = str_hex(_val);
            }
        }
    }
}
switch_side &= 3;
if (!is_undefined(dk_spawn) && !is_undefined(ds_map_find_value(f.dm_openedLocks, dk_spawn)))
{
    state = 0;
    exit;
}
