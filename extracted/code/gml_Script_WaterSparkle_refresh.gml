ds_grid_clear(dg_WaterSparkle, -1);
WaterSparkle_timer = 0;
if (!(f.items & 8))
{
    exit;
}
var _PCRC = argument[0];
var _dl1 = ds_list_create();
ds_list_copy(_dl1, dl_WaterSparkle_RC);
var _dl2 = ds_list_create();
ds_list_add(_dl2, 0, 8, 128, 136);
var _i = ds_grid_width(dg_WaterSparkle) - 1;
while (_i >= 0)
{
    var _owrc;
    switch (_i)
    {
        default:
            _owrc = _PCRC;
            break;
        case 1:
            _owrc = _PCRC + 1;
            break;
        case 2:
            _owrc = _PCRC - 1;
            break;
        case 3:
            _owrc = _PCRC + OW_CLMS;
            break;
        case 4:
            _owrc = _PCRC - OW_CLMS;
            break;
    }
    if (_owrc >= 0 && _owrc < (OW_CLMS * OW_ROWS))
    {
        var _ow_clm = (_owrc >> 0) & 255;
        var _ow_row = (_owrc >> 8) & 255;
        var _tsrc = ds_grid_get(dg_tsrc, _ow_clm, _ow_row) & 255;
        if (_tsrc == TSRC_WATER01 && !ds_grid_get(dg_solid, _ow_clm, _ow_row))
        {
            ds_list_shuffle(_dl1);
            ds_list_shuffle(_dl2);
            ds_grid_set(dg_WaterSparkle, _i, 0, _owrc);
            ds_grid_set(dg_WaterSparkle, _i, 1, ds_list_find_value(_dl1, 0) + ds_list_find_value(_dl2, 0));
            ds_grid_set(dg_WaterSparkle, _i, 2, ds_list_find_value(_dl1, 1) + ds_list_find_value(_dl2, 1));
            ds_grid_set(dg_WaterSparkle, _i, 3, ds_list_find_value(_dl1, 2) + ds_list_find_value(_dl2, 2));
            ds_grid_set(dg_WaterSparkle, _i, 4, ds_list_find_value(_dl1, 3) + ds_list_find_value(_dl2, 3));
            WaterSparkle_timer = WaterSparkle_DURATION0;
        }
    }
    _i--;
}
ds_list_destroy(_dl1);
_dl1 = undefined;
ds_list_destroy(_dl2);
_dl2 = undefined;
