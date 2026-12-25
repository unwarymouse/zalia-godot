GO_init_palidx(global.PI_MOB_ORG);
GO_depth_init(-248);
sprL = 207;
sprR = 206;
sprRXOff = 0;
projectile_OBJ = 238;
projectile_VER = 1;
projectile = projectile_OBJ;
projectile_ver = projectile_VER;
hspd_dir = byte_dir(hspd);
hspd_dir_reset = hspd_dir;
timer = 0;
RESET_Y = room_height - 107;
var _spawn_datakey = dk_spawn;
if (!is_undefined(dk_spawn))
{
    _spawn_datakey = val(ds_map_find_value(f.dm_rando, "_Randomize_Enemy_Spawn" + dk_spawn + "_Spawn" + "_Datakey" + "_Randomized"), dk_spawn);
}
var _DATAKEY = "_Reset_y";
if (!is_undefined(_spawn_datakey))
{
    for (var _i = 1; _i <= 15; _i++)
    {
        var _val = val(ds_map_find_value(g.dm_spawn, _spawn_datakey + "_Data" + hex_str(_i)));
        if (is_string(_val))
        {
            var _pos = string_pos(_DATAKEY, _val);
            if (_pos)
            {
                _pos += string_length(_DATAKEY);
                _val = string_copy(_val, _pos, string_length(_val) - (_pos - 1));
                RESET_Y = str_hex(_val);
                break;
            }
        }
    }
}
