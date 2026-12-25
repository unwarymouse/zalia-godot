GO_depth_init(min(global.pc.depth_def, -15) - 3);
GO_init_palidx(global.PI_SPELL_PC1 + 1);
GO_sprite_init(SPRITE1);
Headstone_x = spawn_xl + 8;
Headstone_y = spawn_yt + 8;
Ghost_HOME_X = Headstone_x - 88;
Ghost_HOME_Y = spawn_yt + hh_;
set_xy(id, Ghost_HOME_X, Ghost_HOME_Y);
var _COUNT1 = 4;
var _DIST1 = 160;
var _DIST2 = _DIST1 div _COUNT1;
var _DIST3 = 16;
dl_MOVE_TO_X = ds_list_create();
var _x = Ghost_HOME_X;
for (var _i = 0; _i < _COUNT1; _i++)
{
    var _val = _DIST2;
    _val += (irandom(_DIST3) * choose(1, -1));
    _x += _val;
    ds_list_add(dl_MOVE_TO_X, _x);
}
ds_list_set(dl_MOVE_TO_X, ds_list_size(dl_MOVE_TO_X) - 1, Ghost_HOME_X + _DIST1);
dl_MOVE_TO_X_idx = 0;
NPC_SPAWN_DATAKEY = undefined;
if (!is_undefined(dk_spawn))
{
    var _val0 = "_NPC_Spawn_Datakey";
    var _i = 0;
    while (1)
    {
        var _val = ds_map_find_value(g.dm_spawn, dk_spawn + "_Data" + hex_str(++_i));
        if (!is_undefined(_val) && _i <= 16)
        {
            if (is_string(_val) && string_pos(_val0, _val))
            {
                NPC_SPAWN_DATAKEY = strR(_val, string_length(_val0) + 1);
                break;
            }
        }
        else
        {
            break;
        }
    }
}
