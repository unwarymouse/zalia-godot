var _ROW0 = g.rm_rows - 32;
scr_step = 1289;
GO_sprite_init(626);
TILE_DEPTH = 224;
GO_depth_init(TILE_DEPTH - 1);
var _a = 1;
SUB_STATE_IDLE = _a++;
SUB_STATE_ACTV1 = _a++;
SUB_STATE_OPEN1 = _a++;
SUB_STATE_OPEN2 = _a++;
SUB_STATE_WALK = _a++;
SUB_STATE_DONE = _a++;
sub_state = SUB_STATE_IDLE;
spawn_xl = 232;
spawn_yt = (_ROW0 + 28) << 3;
set_xlyt(id, spawn_xl, spawn_yt);
PC_DEPTH = TILE_DEPTH + 1;
PC_DEPTH_DEF = global.pc.depth_def;
var _EXIT_NAME = g.rm_name + "00";
if (!is_undefined(dk_spawn))
{
    _EXIT_NAME = val(ds_map_find_value(g.dm_spawn, dk_spawn + "_Data" + "01"), _EXIT_NAME);
}
Exit_inst = -4;
with (Exit)
{
    if (exitName == _EXIT_NAME)
    {
        other.Exit_inst = id;
        break;
    }
}
opened = 0;
if (!is_undefined(dk_spawn))
{
    opened = val(ds_map_find_value(f.dm_quests, dk_spawn + "_Open"));
}
if (opened)
{
    if (Exit_inst)
    {
        Exit_inst.open = 1;
    }
    rows_up = ROWS;
    set_xlyt(id, xl, spawn_yt - hh);
    for (var _i = 0; _i < (ww >> 3); _i++)
    {
        var _x = xl + (_i << 3);
        for (var _j = 0; _j < ROWS; _j++)
        {
            var _y = yt + (_j << 3);
            tile_change_1a(TILE_DEPTH, _x, _y, 0, 0);
        }
    }
}
if (opened || Exit_inst != g.exit_enter)
{
    timer = 0;
    sub_state = SUB_STATE_DONE;
}
