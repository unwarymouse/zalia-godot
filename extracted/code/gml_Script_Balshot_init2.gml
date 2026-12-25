var _delay = 0;
if (!is_undefined(dk_spawn))
{
    facing_dir = val(ds_map_find_value(g.dm_spawn, dk_spawn + "_Direction"), facing_dir);
    facing_dir = sign_(facing_dir);
    projectile_hspd = val(ds_map_find_value(g.dm_spawn, dk_spawn + "_Speed"), projectile_hspd);
    for (var _i = 1; _i <= 16; _i++)
    {
        var _data = ds_map_find_value(g.dm_spawn, dk_spawn + "_Data" + hex_str(_i));
        if (is_undefined(_data))
        {
            break;
        }
        var _str = "_Cooldown";
        var _pos = string_pos(_str, _data);
        if (_pos)
        {
            _pos += string_length(_str);
            Shoot_cooldown = str_hex(string_copy(_data, _pos, string_length(_data) - (_pos - 1)));
        }
        _str = "_Delay";
        _pos = string_pos(_str, _data);
        if (_pos)
        {
            _pos += string_length(_str);
            _delay = str_hex(string_copy(_data, _pos, string_length(_data) - (_pos - 1)));
        }
        _str = "_Projectile_Object";
        _pos = string_pos(_str, _data);
        if (_pos)
        {
            _pos += string_length(_str);
            _data = string_copy(_data, _pos, string_length(_data) - (_pos - 1));
            projectile_obj = val(ds_map_find_value(g.dm_go_prop, _data + "_Object" + "_Idx"), projectile_obj);
        }
        _str = "_Projectile_Version";
        _pos = string_pos(_str, _data);
        if (_pos)
        {
            _pos += string_length(_str);
            projectile_ver = str_hex(string_copy(_data, _pos, string_length(_data) - (_pos - 1)));
        }
        _str = "_Projectile_Palette_Index";
        _pos = string_pos(_str, _data);
        if (_pos)
        {
            _pos += string_length(_str);
            projectile_pi = str_hex(string_copy(_data, _pos, string_length(_data) - (_pos - 1)));
        }
        _str = "_Projectile_Attack_Level";
        _pos = string_pos(_str, _data);
        if (_pos)
        {
            _pos += string_length(_str);
            projectile_attack_level = str_hex(string_copy(_data, _pos, string_length(_data) - (_pos - 1)));
        }
    }
}
Shoot_timer += _delay;
projectile_w = val(ds_map_find_value(g.dm_go_prop, object_get_name(projectile_obj) + "_Width"), projectile_w);
projectile_h = val(ds_map_find_value(g.dm_go_prop, object_get_name(projectile_obj) + "_Height"), projectile_h);
for (var _i = 0; _i < (ww >> 3); _i++)
{
    for (var _j = 0; _j < (hh >> 3); _j++)
    {
        tile_change_1a(0, xl + (_i << 3), yt + (_j << 3), -1, 0, 1);
    }
}
