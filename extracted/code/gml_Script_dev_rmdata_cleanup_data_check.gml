var _dm_rm_data_COPY = ds_map_create();
ds_map_copy(_dm_rm_data_COPY, g.dm_rm);
ds_map_clear(g.dm_rm);
var _dm_spawn_COPY = ds_map_create();
ds_map_copy(_dm_spawn_COPY, g.dm_spawn);
ds_map_clear(g.dm_spawn);
var _dm_keys_DEFAULT_COPY = ds_map_create();
ds_map_copy(_dm_keys_DEFAULT_COPY, f.dm_keys_DEFAULT);
ds_map_clear(f.dm_keys_DEFAULT);
var _dm_1up_doll_DEFAULT_COPY = ds_map_create();
ds_map_copy(_dm_1up_doll_DEFAULT_COPY, f.dm_1up_doll_DEFAULT);
ds_map_clear(f.dm_1up_doll_DEFAULT);
var _dm_PBags_DEFAULT_COPY = ds_map_create();
ds_map_copy(_dm_PBags_DEFAULT_COPY, f.dm_PBags_DEFAULT);
ds_map_clear(f.dm_PBags_DEFAULT);
var _dm_Jars_DEFAULT_COPY = ds_map_create();
ds_map_copy(_dm_Jars_DEFAULT_COPY, f.dm_jars_DEFAULT);
ds_map_clear(f.dm_jars_DEFAULT);
cont_piece_count_hp = cont_piece_cnt_hp();
cont_piece_count_mp = cont_piece_cnt_mp();
RoomData_Create_1a();
var _mismatch = 0;
var _AREA_COUNT = ds_list_size(g.dl_AREA_NAME);
for (var _i = 0; _i < _AREA_COUNT; _i++)
{
    var _area = ds_list_find_value(g.dl_AREA_NAME, _i);
    if (!isVal(_area, "_WestA_", "_EastA_"))
    {
        continue;
    }
    for (var _j = 0; _j <= 255; _j++)
    {
        if (_mismatch)
        {
            sdm("");
        }
        _mismatch = 0;
        var _rm_name = _area + hex_str(_j);
        var _music1 = val(ds_map_find_value(_dm_rm_data_COPY, _rm_name + "_Music"));
        var _music2 = val(ds_map_find_value(g.dm_rm, _rm_name + "_Music"));
        if (_music1 != _music2)
        {
            _mismatch = 1;
            sdm(_rm_name + ": " + "_Music" + " Data Mismatch.  " + "_music1=" + string(_music1) + ", " + "_music2=" + string(_music2));
        }
        var _color1 = val(ds_map_find_value(_dm_rm_data_COPY, _rm_name + "_BackgroundColor"), -1);
        var _color2 = val(ds_map_find_value(g.dm_rm, _rm_name + "_BackgroundColor"), -1);
        if (_color1 + 1 && _color1 != _color2)
        {
            _mismatch = 1;
            sdm(_rm_name + ": " + "_BackgroundColor" + " Data Mismatch.  " + "_color1=" + color_str(_color1) + ", " + "_color2=" + color_str(_color2));
        }
        var _dark_idx1 = val(ds_map_find_value(_dm_rm_data_COPY, _rm_name + "_DarkRoom"), -1);
        var _dark_idx2 = val(ds_map_find_value(g.dm_rm, _rm_name + "_DarkRoom"), -1);
        if (_dark_idx1 + 1 && _dark_idx1 != _dark_idx2)
        {
            _mismatch = 1;
            sdm(_rm_name + ": " + "_DarkRoom" + " Data Mismatch.  " + "_dark_idx1=" + string(_dark_idx1) + ", " + "_dark_idx2=" + string(_dark_idx2));
        }
        var _show_ow_pos1 = val(ds_map_find_value(_dm_rm_data_COPY, _rm_name + "_show_ow_pos"), -1);
        var _show_ow_pos2 = val(ds_map_find_value(g.dm_rm, _rm_name + "_show_ow_pos"), -1);
        if (_show_ow_pos1 != _show_ow_pos2)
        {
            _mismatch = 1;
            sdm(_rm_name + ": " + "_show_ow_pos" + " Data Mismatch.  " + "_show_ow_pos1=" + string(_show_ow_pos1) + ", " + "_show_ow_pos2=" + string(_show_ow_pos2));
        }
        var _ow_axis1 = val(ds_map_find_value(_dm_rm_data_COPY, _rm_name + "_ow_axis"), -1);
        var _ow_axis2 = val(ds_map_find_value(g.dm_rm, _rm_name + "_ow_axis"), -1);
        if (_ow_axis1 != _ow_axis2)
        {
            _mismatch = 1;
            sdm(_rm_name + ": " + "_ow_axis" + " Data Mismatch.  " + "_ow_axis1=" + string(_ow_axis1) + ", " + "_ow_axis2=" + string(_ow_axis2));
        }
        var _owrc1 = val(ds_map_find_value(_dm_rm_data_COPY, _rm_name + "_OWRC"), -1);
        var _owrc2 = val(ds_map_find_value(g.dm_rm, _rm_name + "_OWRC"), -1);
        var _encounter1 = val(ds_map_find_value(_dm_rm_data_COPY, _rm_name + "_Enc_Type"));
        var _encounter2 = val(ds_map_find_value(g.dm_rm, _rm_name + "_Enc_Type"));
        if (_encounter1 && _encounter1 != _encounter2)
        {
            _mismatch = 1;
            sdm(_rm_name + ": " + "_Enc_Type" + " Data Mismatch.  " + "_encounter1=" + string(_encounter1) + ", " + "_encounter2=" + string(_encounter2));
        }
        var _view_data1 = val(ds_map_find_value(_dm_rm_data_COPY, _rm_name + "_View" + "_Data"));
        var _view_data2 = val(ds_map_find_value(g.dm_rm, _rm_name + "_View" + "_Data"));
        if (_view_data1 && _view_data1 != _view_data2)
        {
            _mismatch = 1;
            sdm(_rm_name + ": " + "_View" + "_Data" + " Data Mismatch.  " + "_view_data1=" + string(_view_data1) + ", " + "_view_data2=" + string(_view_data2));
        }
        var _town_num1 = val(ds_map_find_value(_dm_rm_data_COPY, _rm_name + "_Town" + "_Num"));
        var _town_num2 = val(ds_map_find_value(g.dm_rm, _rm_name + "_Town" + "_Num"));
        if (_town_num1 && _town_num1 != _town_num2)
        {
            _mismatch = 1;
            sdm(_rm_name + ": " + "_Town" + "_Num" + " Data Mismatch.  " + "_town_num1=" + string(_town_num1) + ", " + "_town_num2=" + string(_town_num2));
        }
        var _town_name1 = val(ds_map_find_value(_dm_rm_data_COPY, _rm_name + "_Town" + "_Name"), "undefined");
        var _town_name2 = val(ds_map_find_value(g.dm_rm, _rm_name + "_Town" + "_Name"), "undefined");
        if (_town_name1 != _town_name2)
        {
            _mismatch = 1;
            sdm(_rm_name + ": " + "_Town" + "_Name" + " Data Mismatch.  " + "_town_name1=" + string(_town_name1) + ", " + "_town_name2=" + string(_town_name2));
        }
        var _dungeon_num1 = val(ds_map_find_value(_dm_rm_data_COPY, _rm_name + "_Dungeon" + "_Num"));
        var _dungeon_num2 = val(ds_map_find_value(g.dm_rm, _rm_name + "_Dungeon" + "_Num"));
        if (_dungeon_num1 && _dungeon_num1 != _dungeon_num2)
        {
            _mismatch = 1;
            sdm(_rm_name + ": " + "_Dungeon" + "_Num" + " Data Mismatch.  " + "_dungeon_num1=" + string(_dungeon_num1) + ", " + "_dungeon_num2=" + string(_dungeon_num2));
        }
        for (var _k = 0; _k < 2; _k++)
        {
            var _datakey;
            if (!_k)
            {
                _datakey = "_PRXM";
            }
            else
            {
                _datakey = "_PRIO";
            }
            var _count = val(ds_map_find_value(g.dm_spawn, _rm_name + _datakey + "_Count"));
            for (var _m = 0; _m < _count; _m++)
            {
                var _spawn_datakey = _rm_name + _datakey + hex_str(_m);
                var _obj_name1 = val(ds_map_find_value(g.dm_spawn, _spawn_datakey + "_Obj_Name"), "undefined");
                var _obj_name2 = val(ds_map_find_value(g.dm_spawn, _spawn_datakey + "_Obj_Name"), "undefined");
                if (_obj_name1 != _obj_name2)
                {
                    _mismatch = 1;
                    sdm(_spawn_datakey + ": " + "_Obj_Name" + " Data Mismatch.  " + "_obj_name1=" + string(_obj_name1) + ", " + "_obj_name2=" + string(_obj_name2));
                }
                var _obj1 = val(ds_map_find_value(g.dm_spawn, _spawn_datakey + "_obj_idx"), "undefined");
                var _obj2 = val(ds_map_find_value(g.dm_spawn, _spawn_datakey + "_obj_idx"), "undefined");
                if (_obj1 != _obj2)
                {
                    _mismatch = 1;
                    sdm(_spawn_datakey + ": " + "_obj_idx" + " Data Mismatch.  " + "_obj1=" + string(_obj1) + ", " + "_obj2=" + string(_obj2));
                }
                var _ver1 = val(ds_map_find_value(g.dm_spawn, _spawn_datakey + "_Version"), "undefined");
                var _ver2 = val(ds_map_find_value(g.dm_spawn, _spawn_datakey + "_Version"), "undefined");
                if (_ver1 != _ver2)
                {
                    _mismatch = 1;
                    sdm(_spawn_datakey + ": " + "_Version" + " Data Mismatch.  " + "_ver1=" + string(_ver1) + ", " + "_ver2=" + string(_ver2));
                }
                var _objver1 = val(ds_map_find_value(g.dm_spawn, _spawn_datakey + "_OBJVER"), "undefined");
                var _objver2 = val(ds_map_find_value(g.dm_spawn, _spawn_datakey + "_OBJVER"), "undefined");
                if (_objver1 != _objver2)
                {
                    _mismatch = 1;
                    sdm(_spawn_datakey + ": " + "_OBJVER" + " Data Mismatch.  " + "_objver1=" + string(_objver1) + ", " + "_objver2=" + string(_objver2));
                }
                var _xl1 = val(ds_map_find_value(g.dm_spawn, _spawn_datakey + "_x"), "undefined");
                var _xl2 = val(ds_map_find_value(g.dm_spawn, _spawn_datakey + "_x"), "undefined");
                if (_xl1 != _xl2)
                {
                    _mismatch = 1;
                    sdm(_spawn_datakey + ": " + "_x" + " Data Mismatch.  " + "_xl1=" + string(_xl1) + ", " + "_xl2=" + string(_xl2));
                }
                var _yt1 = val(ds_map_find_value(g.dm_spawn, _spawn_datakey + "_y"), "undefined");
                var _yt2 = val(ds_map_find_value(g.dm_spawn, _spawn_datakey + "_y"), "undefined");
                if (_yt1 != _yt2)
                {
                    _mismatch = 1;
                    sdm(_spawn_datakey + ": " + "_y" + " Data Mismatch.  " + "_yt1=" + string(_yt1) + ", " + "_yt2=" + string(_yt2));
                }
                var _pi1 = val(ds_map_find_value(g.dm_spawn, _spawn_datakey + "_pal_idx"), "undefined");
                var _pi2 = val(ds_map_find_value(g.dm_spawn, _spawn_datakey + "_pal_idx"), "undefined");
                if (_pi1 != _pi2)
                {
                    _mismatch = 1;
                    sdm(_spawn_datakey + ": " + "_pal_idx" + " Data Mismatch.  " + "_pi1=" + string(_pi1) + ", " + "_pi2=" + string(_pi2));
                }
            }
        }
        for (var _k = 0; _k < 5; _k++)
        {
            for (var _m = 0; _m < 16; _m++)
            {
                var _exit_num = 0;
                if (_k)
                {
                    _exit_num = 1 << (_k - 1);
                }
                _exit_num = _exit_num << 4;
                _exit_num |= _m;
                var _exit_name = _rm_name + hex_str(_exit_num);
                var _reen1 = val(ds_map_find_value(g.dm_rm, _exit_name + "_goto_reen"), "undefined");
                var _reen2 = val(ds_map_find_value(g.dm_rm, _exit_name + "_goto_reen"), "undefined");
                if (_reen1 != _reen2)
                {
                    _mismatch = 1;
                    sdm(_exit_name + ": " + "_goto_reen" + " Data Mismatch.  " + "_reen1=" + string(_reen1) + ", " + "_reen2=" + string(_reen2));
                }
                var _page1 = val(ds_map_find_value(g.dm_rm, _exit_name + "_Page"), "undefined");
                var _page2 = val(ds_map_find_value(g.dm_rm, _exit_name + "_Page"), "undefined");
                if (_page1 != _page2)
                {
                    _mismatch = 1;
                    sdm(_exit_name + ": " + "_Page" + " Data Mismatch.  " + "_page1=" + string(_page1) + ", " + "_page2=" + string(_page2));
                }
                _page1 = val(ds_map_find_value(g.dm_rm, _exit_name + "_Page" + "_x"), "undefined");
                _page2 = val(ds_map_find_value(g.dm_rm, _exit_name + "_Page" + "_x"), "undefined");
                if (_page1 != _page2)
                {
                    _mismatch = 1;
                    sdm(_exit_name + ": " + "_Page" + "_x" + " Data Mismatch.  " + "_page1=" + string(_page1) + ", " + "_page2=" + string(_page2));
                }
                _page1 = val(ds_map_find_value(g.dm_rm, _exit_name + "_Page" + "_y"), "undefined");
                _page2 = val(ds_map_find_value(g.dm_rm, _exit_name + "_Page" + "_y"), "undefined");
                if (_page1 != _page2)
                {
                    _mismatch = 1;
                    sdm(_exit_name + ": " + "_Page" + "_y" + " Data Mismatch.  " + "_page1=" + string(_page1) + ", " + "_page2=" + string(_page2));
                }
                var _type1 = val(ds_map_find_value(g.dm_rm, _exit_name + "_Type"), "undefined");
                var _type2 = val(ds_map_find_value(g.dm_rm, _exit_name + "_Type"), "undefined");
                if (_type1 != _type2)
                {
                    _mismatch = 1;
                    sdm(_exit_name + ": " + "_Type" + " Data Mismatch.  " + "_type1=" + string(_type1) + ", " + "_type2=" + string(_type2));
                }
                var _open1 = val(ds_map_find_value(g.dm_rm, _exit_name + "_Open"), "undefined");
                var _open2 = val(ds_map_find_value(g.dm_rm, _exit_name + "_Open"), "undefined");
                if (_open1 != _open2)
                {
                    _mismatch = 1;
                    sdm(_exit_name + ": " + "_Open" + " Data Mismatch.  " + "_open1=" + string(_open1) + ", " + "_open2=" + string(_open2));
                }
                var _clm1 = val(ds_map_find_value(g.dm_rm, _exit_name + "_Exit_x"), "undefined");
                var _clm2 = val(ds_map_find_value(g.dm_rm, _exit_name + "_Exit_x"), "undefined");
                if (_clm1 != _clm2)
                {
                    _mismatch = 1;
                    sdm(_exit_name + ": " + "_Exit_x" + " Data Mismatch.  " + "_clm1=" + string(_clm1) + ", " + "_clm2=" + string(_clm2));
                }
                var _row1 = val(ds_map_find_value(g.dm_rm, _exit_name + "_Exit_y"), "undefined");
                var _row2 = val(ds_map_find_value(g.dm_rm, _exit_name + "_Exit_y"), "undefined");
                if (_row1 != _row2)
                {
                    _mismatch = 1;
                    sdm(_exit_name + ": " + "_Exit_y" + " Data Mismatch.  " + "_row1=" + string(_row1) + ", " + "_row2=" + string(_row2));
                }
                var _w1 = val(ds_map_find_value(g.dm_rm, _exit_name + "_Width"), "undefined");
                var _w2 = val(ds_map_find_value(g.dm_rm, _exit_name + "_Width"), "undefined");
                if (_w1 != _w2)
                {
                    _mismatch = 1;
                    sdm(_exit_name + ": " + "_Width" + " Data Mismatch.  " + "_w1=" + string(_w1) + ", " + "_w2=" + string(_w2));
                }
                var _h1 = val(ds_map_find_value(g.dm_rm, _exit_name + "_Height"), "undefined");
                var _h2 = val(ds_map_find_value(g.dm_rm, _exit_name + "_Height"), "undefined");
                if (_h1 != _h2)
                {
                    _mismatch = 1;
                    sdm(_exit_name + ": " + "_Height" + " Data Mismatch.  " + "_h1=" + string(_h1) + ", " + "_h2=" + string(_h2));
                }
                _clm1 = val(ds_map_find_value(g.dm_rm, _exit_name + "_Spawn_x"), "undefined");
                _clm2 = val(ds_map_find_value(g.dm_rm, _exit_name + "_Spawn_x"), "undefined");
                if (_clm1 != _clm2)
                {
                    _mismatch = 1;
                    sdm(_exit_name + ": " + "_Spawn_x" + " Data Mismatch.  " + "_clm1=" + string(_clm1) + ", " + "_clm2=" + string(_clm2));
                }
                _row1 = val(ds_map_find_value(g.dm_rm, _exit_name + "_Spawn_y"), "undefined");
                _row2 = val(ds_map_find_value(g.dm_rm, _exit_name + "_Spawn_y"), "undefined");
                if (_row1 != _row2)
                {
                    _mismatch = 1;
                    sdm(_exit_name + ": " + "_Spawn_y" + " Data Mismatch.  " + "_row1=" + string(_row1) + ", " + "_row2=" + string(_row2));
                }
            }
        }
    }
    sdm("");
    sdm("");
    sdm("");
    sdm("");
}
ds_map_copy(g.dm_rm, _dm_rm_data_COPY);
ds_map_copy(g.dm_spawn, _dm_spawn_COPY);
ds_map_copy(f.dm_keys_DEFAULT, _dm_keys_DEFAULT_COPY);
ds_map_copy(f.dm_1up_doll_DEFAULT, _dm_1up_doll_DEFAULT_COPY);
ds_map_copy(f.dm_PBags_DEFAULT, _dm_PBags_DEFAULT_COPY);
ds_map_copy(f.dm_jars_DEFAULT, _dm_Jars_DEFAULT_COPY);
ds_map_destroy(_dm_rm_data_COPY);
_dm_rm_data_COPY = undefined;
ds_map_destroy(_dm_spawn_COPY);
_dm_spawn_COPY = undefined;
ds_map_destroy(_dm_keys_DEFAULT_COPY);
_dm_keys_DEFAULT_COPY = undefined;
