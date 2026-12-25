var _arg = 0;
var _EXIT_NAME_DATA = argument[_arg++];
var _EXIT_TYPE = argument[_arg++];
var _OPEN = argument[_arg++];
var _exit_clm = argument[_arg++];
var _EXIT_ROW = argument[_arg++];
var _EXIT_W = argument[_arg++];
var _EXIT_H = argument[_arg++];
var _pc_clm = argument[_arg++];
var _PC_ROW = argument[_arg++];
var _VIEW_DATA = val(ds_map_find_value(g.dm_rm, rm_name + "_View" + "_Data"));
var _PAGES_X = rm_get_wh(rm_name, 0) >> 8;
var _PAGES_Y = rm_get_wh(rm_name, 1) >> 8;
var _EXIT_NAME = "_WestA_0000";
if (is_string(_EXIT_NAME_DATA))
{
    _EXIT_NAME = _EXIT_NAME_DATA;
}
else
{
    _EXIT_NAME = area + hex_str(rm_num) + hex_str(_EXIT_NAME_DATA);
}
var _RM_NAME = string_copy(_EXIT_NAME, 1, string_length("_WestA_") + 2);
var _EXIT_NUM = str_hex(string_copy(_EXIT_NAME, (string_length("_WestA_") + 2 + 2) - 1, 2));
if (_EXIT_NUM & g.EXIT_DIR_RIGHT)
{
    _exit_clm = (_exit_clm & 31) + (_PAGES_X << 5);
    _pc_clm = (_pc_clm & 31) + ((_PAGES_X - 1) << 5);
}
if (_PAGES_X == 2 && _EXIT_NUM & (g.EXIT_DIR_RIGHT | g.EXIT_DIR_LEFT))
{
    var _val = 2 * -sign_(_EXIT_NUM & g.EXIT_DIR_RIGHT);
    _exit_clm += _val;
    _pc_clm += _val;
}
if (is_undefined(ds_map_find_value(g.dm_rm, _EXIT_NAME + "_Num")))
{
    var _dk = _RM_NAME + "_Exit" + "_Count";
    var _count = val(ds_map_find_value(g.dm_rm, _dk)) + 1;
    ds_map_set(g.dm_rm, _dk, _count);
    ds_map_set(g.dm_rm, _RM_NAME + "_Exit" + hex_str(_count) + "_Name", _EXIT_NAME);
    ds_map_set(g.dm_rm, _EXIT_NAME + "_Exit" + "_Num" + "_Rm", _count);
    _dk = area + "_Exit" + "_Count";
    _count = val(ds_map_find_value(g.dm_rm, _dk)) + 1;
    ds_map_set(g.dm_rm, _dk, _count);
    ds_map_set(g.dm_rm, area + "_Exit" + hex_str(_count) + "_Name", _EXIT_NAME);
    ds_map_set(g.dm_rm, _EXIT_NAME + "_Exit" + "_Num" + "_Area", _count);
    _dk = "_Exit_Count";
    _count = val(ds_map_find_value(g.dm_rm, _dk)) + 1;
    ds_map_set(g.dm_rm, _dk, _count);
    ds_map_set(g.dm_rm, "_Exit" + hex_str(_count) + "_Name", _EXIT_NAME);
    ds_map_set(g.dm_rm, _EXIT_NAME + "_Exit" + "_Num" + "_Game", _count);
}
var _clm;
if (_EXIT_NUM & 192)
{
    _clm = _pc_clm;
}
else
{
    _clm = _exit_clm;
}
var _row = _PC_ROW;
var _PAGE_X = clamp(_clm >> 5, 0, _PAGES_X - 1);
var _PAGE_Y = clamp(_row >> 5, 0, _PAGES_Y - 1);
ds_map_set(g.dm_rm, _EXIT_NAME + "_Page" + "_x", _PAGE_X);
ds_map_set(g.dm_rm, _EXIT_NAME + "_Page" + "_y", _PAGE_Y);
ds_map_set(g.dm_rm, _EXIT_NAME + "_Page", (_PAGE_Y * _PAGES_X) + _PAGE_X);
ds_map_set(g.dm_rm, _EXIT_NAME + "_Num", _EXIT_NUM);
ds_map_set(g.dm_rm, _EXIT_NAME + "_Type", _EXIT_TYPE);
ds_map_set(g.dm_rm, _EXIT_NAME + "_Open", _OPEN);
ds_map_set(g.dm_rm, _EXIT_NAME + "_Exit_x", _exit_clm);
ds_map_set(g.dm_rm, _EXIT_NAME + "_Exit_y", _EXIT_ROW);
ds_map_set(g.dm_rm, _EXIT_NAME + "_Width", _EXIT_W);
ds_map_set(g.dm_rm, _EXIT_NAME + "_Height", _EXIT_H);
ds_map_set(g.dm_rm, _EXIT_NAME + "_Spawn_x", _pc_clm);
ds_map_set(g.dm_rm, _EXIT_NAME + "_Spawn_y", _PC_ROW);
var _GOTO_EXIT = argument[_arg++];
if (is_string(_GOTO_EXIT) && string_length(_GOTO_EXIT) == 4)
{
    _GOTO_EXIT = area + _GOTO_EXIT;
}
if (is_string(_GOTO_EXIT))
{
    ds_map_set(g.dm_rm, _EXIT_NAME + "_goto_reen", _GOTO_EXIT);
}
var _GOTO_AREA;
if (is_string(_GOTO_EXIT))
{
    _GOTO_AREA = string_copy(_GOTO_EXIT, 1, string_length("_WestA_"));
}
else
{
    _GOTO_AREA = "_OvrwA_";
}
if (!is_string(_GOTO_EXIT))
{
    if (val(ds_map_find_value(g.dm_rm, rm_name + "_Enc_Type")) || is_undefined(ds_map_find_value(g.dm_rm, _EXIT_NAME + "_goto_reen")))
    {
        var _OWRC = g.OWRC_NO_EXIT_DATA;
        ds_map_set(g.dm_rm, _EXIT_NAME + "_OWRC", _OWRC);
        ds_map_set(g.dm_rm, _EXIT_NAME + "_ow_dir", 1);
        ds_map_set(g.dm_rm, _EXIT_NAME + "_goto_reen", "_OvrwA_" + hex_str(_OWRC));
    }
}
if (!is_undefined(ds_map_find_value(g.dm_dungeon, "_Dungeon" + area + "_Name")) && _GOTO_AREA != area)
{
    var _dk = area + "_Entrance" + "_Count";
    ds_map_set(g.dm_rm, _dk, val(ds_map_find_value(g.dm_rm, _dk)) + 1);
    var _count = val(ds_map_find_value(g.dm_rm, _dk));
    ds_map_set(g.dm_rm, area + "_Entrance" + hex_str(_count), _EXIT_NAME);
}
var _DOOR_ID = -1;
if (argument_count > _arg)
{
    _DOOR_ID = argument[_arg++];
}
var _PAL_IDX = global.PI_BGR1;
if (argument_count > _arg)
{
    _PAL_IDX = argument[_arg++];
}
ds_map_set(g.dm_rm, _EXIT_NAME + "_Door" + "_ID", _DOOR_ID);
ds_map_set(g.dm_rm, _EXIT_NAME + "_Palette" + "_Idx", _PAL_IDX);
if (ds_list_find_index(dl_exit, _EXIT_NAME) == -1)
{
    ds_list_add(dl_exit, _EXIT_NAME);
}
return _EXIT_NAME;
