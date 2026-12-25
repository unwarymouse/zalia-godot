var _REINITIALIZING = 0;
var _FILE_NAME0 = "PaletteData01.txt";
if (!_REINITIALIZING && file_exists(_FILE_NAME0) && global.LAST_APP_SESSION_APP_VER == "1.7.12.0")
{
    var _file = file_text_open_read(working_directory + _FILE_NAME0);
    var _file_data = file_text_read_string(_file);
    file_text_close(_file);
    var _dm = json_decode(_file_data);
    if (_dm != -1)
    {
        ds_map_copy(dm_scene_palette, _dm);
        ds_map_destroy(_dm);
        _dm = undefined;
    }
    exit;
}
var _SINGLE_SCENE = undefined;
var _dl_area = ds_list_create();
ds_list_copy(_dl_area, g.dl_AREA_NAME);
if (ds_list_find_index(_dl_area, "_Title_") == -1)
{
    ds_list_insert(_dl_area, 0, "_Title_");
}
var _val = build_pal(C_RED3, C_GRY4, C_BLK1, C_BLK1, -2, -2, -2, -2);
var _palette1 = "";
repeat (val(ds_map_find_value(global.dm_pi, "BGR_Count")))
{
    _palette1 += _val;
}
var _DEFAULT_PAL = _palette1;
var _AREA_COUNT = ds_list_size(_dl_area);
for (var _i = 0; _i < _AREA_COUNT; _i++)
{
    var _area = ds_list_find_value(_dl_area, _i);
    for (var _j = 0; _j < 256; _j++)
    {
        var _area_file_num_ = string_repeat("0", 3 - string_length(string(_j)));
        _area_file_num_ += string(_j);
        if (!is_undefined(_SINGLE_SCENE))
        {
            _area_file_num_ = string_copy(_SINGLE_SCENE, string_length(_SINGLE_SCENE) - 2, 3);
            _area = string_copy(_SINGLE_SCENE, 1, string_length("_WestA_"));
        }
        var _file_name = string_letters(_area);
        _file_name += "_";
        _file_name += _area_file_num_;
        var _file_name1 = "rm_tile_data/" + string_copy(_file_name, 1, 5) + "/" + _file_name + ".json";
        if (file_exists(_file_name1))
        {
            var _file_data = "";
            var _file = file_text_open_read(_file_name1);
            while (!file_text_eof(_file))
            {
                _file_data += file_text_readln(_file);
            }
            file_text_close(_file);
            _palette1 = get_palette_via_file_data(_file_data);
            if (is_undefined(_palette1))
            {
                _palette1 = _DEFAULT_PAL;
            }
            ds_map_set(dm_scene_palette, _file_name + "_BGR", _palette1);
        }
        if (!is_undefined(_SINGLE_SCENE))
        {
            _i = _AREA_COUNT;
            break;
        }
    }
}
if (ds_map_size(dm_scene_palette))
{
    var _file_data = json_encode(dm_scene_palette);
    var _file = file_text_open_write(working_directory + _FILE_NAME0);
    file_text_write_string(_file, _file_data);
    file_text_close(_file);
}
ds_list_destroy(_dl_area);
_dl_area = undefined;
