projectile_OBJ = 245;
projectile_VER = 1;
projectile = projectile_OBJ;
projectile_ver = projectile_VER;
GO_init_palidx(global.PI_MOB_RED);
control = 0;
arm = 0;
Arm_xoff = 0;
Arm_yoff = 0;
armXScale = -1;
armYScale = 1;
rock = 0;
rockXOff = 0;
rockYOff = 0;
Wall_Y = spawn_yt;
Wall_XL = spawn_xl;
Wall_W = g.rm_w;
Wall_XR = Wall_XL + Wall_W;
switch (ver)
{
    case 1:
        GO_depth_init(227);
        Wall_XL = 0;
        Wall_W = g.rm_w;
        break;
    case 2:
        GO_depth_init(259);
        var _spawn_datakey = dk_spawn;
        if (!is_undefined(dk_spawn))
        {
            _spawn_datakey = val(ds_map_find_value(f.dm_rando, "_Randomize_Enemy_Spawn" + dk_spawn + "_Spawn" + "_Datakey" + "_Randomized"), dk_spawn);
        }
        if (!is_undefined(_spawn_datakey))
        {
            for (var _i = 1; _i <= 15; _i++)
            {
                var _val = val(ds_map_find_value(g.dm_spawn, _spawn_datakey + "_Data" + hex_str(_i)));
                if (is_string(_val))
                {
                    var _pos = string_pos("_Clms", _val);
                    if (_pos)
                    {
                        _pos += string_length("_Clms");
                        _val = string_copy(_val, _pos, string_length(_val) - (_pos - 1));
                        Wall_W = str_hex(_val) << 3;
                        break;
                    }
                }
            }
        }
        Wall_XR = Wall_XL + Wall_W;
        break;
}
Wall_XR = clamp(Wall_XR, Wall_XL, g.rm_w);
