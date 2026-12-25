var _c1 = argument0;
var _go_count = val(ds_map_find_value(g.dm_spawn, get_spawn_datakey(g.rm_name, "_PRXM", -1)));
if (_c1 && !g.encounter_type)
{
    _str = "// ------------ Room ID   $_";
    _str += hex_str(g.rm_num);
    show_debug_message(_str);
}
var _str = "_rm ";
if (g.encounter_type == g.ENC_STRG)
{
    _str += "+= STR_Enc_Strong";
}
else if (_c1)
{
    _str += " = _area + ";
    _str += ("'" + hex_str(g.rm_num) + "'");
}
else
{
    _str += " = rm_name";
}
_str += ";";
if (_go_count || _c1)
{
    show_debug_message(_str);
}
if (!_go_count && _c1)
{
    show_debug_message("");
}
for (var j = 0; j < _go_count; j++)
{
    var _key = get_spawn_datakey(g.rm_name, "_PRXM", j);
    var _oi_name = object_get_name(ds_map_find_value(g.dm_spawn, _key + "_obj_idx"));
    var _ver = ds_map_find_value(g.dm_spawn, _key + "_Version");
    var _spawn_x = ds_map_find_value(g.dm_spawn, _key + "_x" + "_Default");
    var _spawn_y = ds_map_find_value(g.dm_spawn, _key + "_y" + "_Default");
    var _go_id = ds_map_find_value(g.dm_go_prop, _oi_name + "_gob_id");
    var _go_full_name = ds_map_find_value(g.dm_go_prop, _oi_name + "_FullName");
    _str = "data_spawn_PRXM(_rm";
    _str += ", ";
    _str += _oi_name;
    _str += ", ";
    if (_ver < 10)
    {
        _str += " ";
    }
    _str += string(_ver);
    _str += ", ";
    if (_spawn_x < 4096)
    {
        _str += " ";
    }
    if (_spawn_x < 256)
    {
        _str += " ";
    }
    if (_spawn_x < 16)
    {
        _str += " ";
    }
    _str += "$";
    _str1 = hex_str(_spawn_x);
    if (string_char_at(_str1, 1) == "0")
    {
        _str1 = string_copy(_str1, 2, string_length(_str1) - 1);
    }
    _str += _str1;
    _str += ", ";
    if (_spawn_y < 4096)
    {
        _str += " ";
    }
    if (_spawn_y < 256)
    {
        _str += " ";
    }
    if (_spawn_y < 16)
    {
        _str += " ";
    }
    _str += "$";
    _str1 = hex_str(_spawn_y);
    if (string_char_at(_str1, 1) == "0")
    {
        _str1 = string_copy(_str1, 2, string_length(_str1) - 1);
    }
    _str += _str1;
    _str += ");";
    _str += " // $";
    _str += hex_str(_go_id);
    _str += ": ";
    _str += _go_full_name;
    _str += " ";
    if (_ver < 10)
    {
        _str += " ";
    }
    _str += string(_ver);
    show_debug_message(_str);
}
if (!g.encounter_type && !is_undefined(ds_map_find_value(g.dm_spawn, g.rm_name + "_eCount" + "_Enc_Strong")))
{
    g.encounter_type = g.ENC_STRG;
    db_spawnData_Automate_code_1b(_c1);
    if (_c1)
    {
        show_debug_message("");
    }
    exit;
}
else
{
    g.encounter_type = 0;
}
if ((_go_count && g.encounter_type != g.ENC_STRG) || _c1)
{
    show_debug_message("");
}
