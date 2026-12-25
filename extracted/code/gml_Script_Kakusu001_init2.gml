var _a = 1;
SUB_STATE_CHLG_1A = _a++;
SUB_STATE_CHLG_1B = _a++;
SUB_STATE_ACTV = _a++;
sub_state = SUB_STATE_CHLG_1A;
abilities |= 2;
abilities |= 8;
abilities |= 4;
VSPD_REVEAL = vspd_jump;
var _CLM = global.dg_solid_w;
var _ROW = global.dg_solid_h;
var _clm = 0;
var _row = 0;
Platform_COUNT = 5;
PLATFORM_DEPTH = 144;
PLATFORM_PI = global.PI_BGR2;
PLATFORM_PI = val(ds_map_find_value(p.dm_depth_pi, hex_str(abs(PLATFORM_DEPTH))), PLATFORM_PI);
PLATFORM_DEPTH--;
PLATFORM_TS = 15;
PlatformNext_idx = 0;
TSRC_IDX = Platform_COUNT - 1;
SURF_IDX = TSRC_IDX - 1;
SPR_IDX = TSRC_IDX - 1;
USE_SURF = 1;
dg_platform = ds_grid_create(Platform_COUNT, 5);
if (USE_SURF)
{
    for (_i = 0; _i < Platform_COUNT; _i++)
    {
        ds_grid_set(dg_platform, _i, SURF_IDX, surface_create(16, 16));
        surface_free(ds_grid_get(dg_platform, _i, SURF_IDX));
    }
}
var _dl_TSRC = ds_list_create();
ds_list_add(_dl_TSRC, 4113);
ds_list_add(_dl_TSRC, 4881);
ds_list_add(_dl_TSRC, 17);
ds_list_add(_dl_TSRC, 257);
ds_list_add(_dl_TSRC, 12304);
ds_list_add(_dl_TSRC, 8465);
ds_list_add(_dl_TSRC, 4368);
ds_list_add(_dl_TSRC, 4097);
ds_list_add(_dl_TSRC, 12544);
ds_list_add(_dl_TSRC, 4112);
var _i = ds_list_size(_dl_TSRC) - 1;
while (_i >= 0)
{
    var _data = ds_list_find_value(_dl_TSRC, _i);
    _row = (_data >> 12) & 15;
    ds_list_set(_dl_TSRC, _i, ((_row << 4) | 0) << 0);
    _row = (_data >> 8) & 15;
    ds_list_set(_dl_TSRC, _i, ds_list_find_value(_dl_TSRC, _i) | (((_row << 4) | 1) << 8));
    _row = (_data >> 4) & 15;
    ds_list_set(_dl_TSRC, _i, ds_list_find_value(_dl_TSRC, _i) | (((_row << 4) | 4) << 16));
    _row = (_data >> 0) & 15;
    ds_list_set(_dl_TSRC, _i, ds_list_find_value(_dl_TSRC, _i) | (((_row << 4) | 5) << 24));
    _i--;
}
ds_grid_set(dg_platform, 0, TSRC_IDX, ds_list_find_value(_dl_TSRC, 5));
ds_grid_set(dg_platform, 1, TSRC_IDX, ds_list_find_value(_dl_TSRC, 9));
ds_grid_set(dg_platform, 2, TSRC_IDX, ds_list_find_value(_dl_TSRC, 1));
ds_grid_set(dg_platform, 3, TSRC_IDX, ds_list_find_value(_dl_TSRC, 7));
ds_grid_set(dg_platform, 4, TSRC_IDX, ds_list_find_value(_dl_TSRC, 8));
ds_list_destroy(_dl_TSRC);
_dl_TSRC = undefined;
for (_i = 0; _i < Platform_COUNT; _i++)
{
    _idx = max(0, _i - 1);
    _clm = ds_grid_get(dg_platform, _idx, 1) + 3;
    for (var _j = _clm; _j < _CLM; _j++)
    {
        var _k = _ROW - 1;
        while (_k >= 0)
        {
            if (ds_grid_get(global.dg_solid, _j, _k) & 2)
            {
                ds_grid_set(dg_platform, _i, 1, _j);
                ds_grid_set(dg_platform, _i, 2, _k);
                _j = _CLM;
                break;
            }
            _k--;
        }
    }
}
var _idx = Platform_COUNT - 3;
var _x = (ds_grid_get(dg_platform, _idx, 1) << 3) + ww_;
var _y = (ds_grid_get(dg_platform, _idx, 2) << 3) - hh_;
set_xy(id, _x, _y);
Kakusu_init2();
