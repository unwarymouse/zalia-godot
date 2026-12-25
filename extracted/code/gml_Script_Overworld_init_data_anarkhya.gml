var _file_name = "ow_tile_data/anarkhya_OvrwA_00.json";
if (!file_exists(_file_name))
{
    show_debug_message("!!!! WARNING! Overworld_init_data_anarkhya(). file '" + _file_name + "' does not exist !!!!");
    exit;
}
var _dm_file_data = -1;
var _file = file_text_open_read(working_directory + _file_name);
var _data = "";
while (!file_text_eof(_file))
{
    _data += file_text_readln(_file);
}
file_text_close(_file);
_dm_file_data = json_decode(_data);
if (_dm_file_data == -1)
{
    show_debug_message("!!!! WARNING! Overworld_init_data_anarkhya(). `dm_file_data` failed to get data from '" + _file_name + "' !!!!");
    exit;
}
var _ts_idx = 0;
var _dl_layer_data = ds_list_create();
var _dm_layer_data = ds_map_create();
var _dl_data = ds_list_create();
ds_grid_resize(dg_anarkhya_tsrc_def, OW_CLMS, OW_ROWS);
ds_grid_clear(dg_anarkhya_tsrc_def, 0);
ds_grid_resize(dg_anarkhya_tsrc, OW_CLMS, OW_ROWS);
ds_grid_clear(dg_anarkhya_tsrc, 0);
ds_grid_resize(dg_anarkhya_tsrc_detail_def, OW_CLMS, OW_ROWS);
ds_grid_clear(dg_anarkhya_tsrc_detail_def, 0);
ds_grid_resize(dg_anarkhya_tsrc_detail, OW_CLMS, OW_ROWS);
ds_grid_clear(dg_anarkhya_tsrc_detail, 0);
_dl_layer_data = ds_map_find_value(_dm_file_data, "layers");
var _dl_tsidx = ds_list_create();
var _layer_count = ds_list_size(_dl_layer_data);
for (_i = 0; _i < _layer_count; _i++)
{
    _dm_layer_data = ds_list_find_value(_dl_layer_data, _i);
    var _layer_name = ds_map_find_value(_dm_layer_data, "name");
    _dl_data = ds_map_find_value(_dm_layer_data, "data");
    var _count_j = ds_list_size(_dl_data);
    for (var _j = 0; _j < _count_j; _j++)
    {
        var _str_j = hex_str(_j);
        var _ow_clm = _j % OW_CLMS;
        var _ow_row = _j div OW_CLMS;
        var _owrc = (_ow_row << 8) | _ow_clm;
        var _tile_data = ds_list_find_value(_dl_data, _j);
        if (_tile_data != 0)
        {
            if (string_pos("BOOTS", _layer_name))
            {
                var _idx = ds_grid_width(dg_anarkhya_tsrc_boots);
                ds_grid_resize(dg_anarkhya_tsrc_boots, _idx + 1, ds_grid_height(dg_anarkhya_tsrc_boots));
                ds_grid_set(dg_anarkhya_tsrc_boots, _idx, 0, _owrc);
                ds_grid_set(dg_anarkhya_tsrc_boots, _idx, 1, _tile_data);
            }
            else if (string_pos("DETAIL", _layer_name))
            {
                ds_grid_set(dg_anarkhya_tsrc_detail_def, _ow_clm, _ow_row, _tile_data);
            }
            else
            {
                ds_grid_set(dg_anarkhya_tsrc_def, _ow_clm, _ow_row, _tile_data);
            }
        }
    }
}
var _i = ds_grid_width(dg_boulders) - 1;
while (_i >= 0)
{
    var _owrc = ds_grid_get(dg_boulders, _i, 0);
    var _clm = (_owrc >> 0) & 255;
    var _row = (_owrc >> 8) & 255;
    ds_grid_set(dg_anarkhya_tsrc_detail_def, _clm, _row, anarkhya_TSRC_BOULDER);
    _i--;
}
ds_grid_copy(dg_anarkhya_tsrc, dg_anarkhya_tsrc_def);
ds_grid_copy(dg_anarkhya_tsrc_detail, dg_anarkhya_tsrc_detail_def);
ds_list_destroy(_dl_tsidx);
_dl_tsidx = undefined;
ds_map_destroy(_dm_file_data);
_dm_file_data = undefined;
ds_list_destroy(_dl_layer_data);
_dl_layer_data = undefined;
ds_map_destroy(_dm_layer_data);
_dm_layer_data = undefined;
ds_list_destroy(_dl_data);
_dl_data = undefined;
