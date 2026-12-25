var _CLM1, _CLMS1, _CLMS2;
if (x)
{
    _CLMS1 = 10;
    _CLMS2 = 23;
    _CLM1 = 50;
}
else
{
    _CLMS1 = 10;
    _CLMS2 = 29;
    _CLM1 = 47;
}
var _CLM2 = _CLM1 + _CLMS1;
var _CLM3 = _CLM2 + _CLMS2;
var _CLM4 = _CLM3 + _CLMS1;
var _ROW0 = g.rm_rows - 32;
var _ROWS1 = 7;
scr_step = 1285;
var _MAX_KAKUSU = val(ds_map_find_value(g.dm_spawn, "_Kakusu_Count"), 12);
DEFEATED_GOAL = val(ds_map_find_value(global.dm_save_file_settings, "_Kakusu_Required_Count"), _MAX_KAKUSU);
DEFEATED_COUNT = 0;
TurnedIn_count = 0;
TurnedIn_DATAKEY = "_Turned_In_Count";
dg_TurnedIn = ds_grid_create(_MAX_KAKUSU, 5);
var _row = _ROW0 + 24;
ds_grid_set(dg_TurnedIn, 0, 1, irandom(2));
ds_grid_set(dg_TurnedIn, 0, 3, _CLM1 << 3);
ds_grid_set(dg_TurnedIn, 0, 4, _row << 3);
ds_grid_set(dg_TurnedIn, 1, 1, irandom(2));
ds_grid_set(dg_TurnedIn, 1, 3, _CLM2 << 3);
ds_grid_set(dg_TurnedIn, 1, 4, _row << 3);
ds_grid_set(dg_TurnedIn, 2, 1, irandom(2));
ds_grid_set(dg_TurnedIn, 2, 3, _CLM3 << 3);
ds_grid_set(dg_TurnedIn, 2, 4, _row << 3);
ds_grid_set(dg_TurnedIn, 3, 1, irandom(2));
ds_grid_set(dg_TurnedIn, 3, 3, _CLM4 << 3);
ds_grid_set(dg_TurnedIn, 3, 4, _row << 3);
_row -= _ROWS1;
ds_grid_set(dg_TurnedIn, 4, 1, irandom(2));
ds_grid_set(dg_TurnedIn, 4, 3, _CLM1 << 3);
ds_grid_set(dg_TurnedIn, 4, 4, _row << 3);
ds_grid_set(dg_TurnedIn, 5, 1, irandom(2));
ds_grid_set(dg_TurnedIn, 5, 3, _CLM2 << 3);
ds_grid_set(dg_TurnedIn, 5, 4, _row << 3);
ds_grid_set(dg_TurnedIn, 6, 1, irandom(2));
ds_grid_set(dg_TurnedIn, 6, 3, _CLM3 << 3);
ds_grid_set(dg_TurnedIn, 6, 4, _row << 3);
ds_grid_set(dg_TurnedIn, 7, 1, irandom(2));
ds_grid_set(dg_TurnedIn, 7, 3, _CLM4 << 3);
ds_grid_set(dg_TurnedIn, 7, 4, _row << 3);
_row -= _ROWS1;
ds_grid_set(dg_TurnedIn, 8, 1, irandom(2));
ds_grid_set(dg_TurnedIn, 8, 3, _CLM1 << 3);
ds_grid_set(dg_TurnedIn, 8, 4, _row << 3);
ds_grid_set(dg_TurnedIn, 9, 1, irandom(2));
ds_grid_set(dg_TurnedIn, 9, 3, _CLM2 << 3);
ds_grid_set(dg_TurnedIn, 9, 4, _row << 3);
ds_grid_set(dg_TurnedIn, 10, 1, irandom(2));
ds_grid_set(dg_TurnedIn, 10, 3, _CLM3 << 3);
ds_grid_set(dg_TurnedIn, 10, 4, _row << 3);
ds_grid_set(dg_TurnedIn, 11, 1, irandom(2));
ds_grid_set(dg_TurnedIn, 11, 3, _CLM4 << 3);
ds_grid_set(dg_TurnedIn, 11, 4, _row << 3);
var _count = ds_grid_width(dg_TurnedIn);
for (var _i = 0; _i < _count; _i++)
{
    ds_grid_set(dg_TurnedIn, _i, 1, val(ds_map_find_value(f.dm_kakusu, hex_str(_i + 1) + "_Sprite" + "_Type"), ds_grid_get(dg_TurnedIn, _i, 1)));
}
if (!is_undefined(dk_spawn))
{
    TurnedIn_count = val(ds_map_find_value(f.dm_quests, dk_spawn + TurnedIn_DATAKEY));
}
DEFEATED_COUNT = get_kakusu_count();
spawn_xl = 572 - ww_;
spawn_yt = (_ROW0 + 27) << 3;
set_xlyt(id, spawn_xl, spawn_yt);
if (TurnedIn_count >= DEFEATED_GOAL)
{
    with (Exit)
    {
        if ((exitNum & 255) == g.EXIT_DIR_MID)
        {
            open = 1;
            break;
        }
    }
    rows_up = ROWS;
    set_xlyt(id, xl, spawn_yt - hh);
    sub_state = SUB_STATE_DONE;
}
for (var _i = 0; _i < TurnedIn_count; _i++)
{
    ds_grid_set(dg_TurnedIn, _i, 0, 1);
}
if (TurnedIn_count >= DEFEATED_COUNT)
{
    timer = 0;
    sub_state = SUB_STATE_DONE;
}
