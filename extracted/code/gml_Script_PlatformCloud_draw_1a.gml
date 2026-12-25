if (Cloud_SPR1 && sprite_exists(Cloud_SPR1))
{
    exit;
}
var _TSRC0 = 192;
var _TSRC0_ = hex_str(_TSRC0);
var _TL0 = _TSRC0;
var _TL1 = _TSRC0 + 13;
var _BL0 = _TSRC0 + 4;
var _TR0 = _TSRC0 + 3;
var _TR1 = _TSRC0 + 2;
var _BR0 = _TSRC0 + 7;
var _TM0 = _TSRC0 + 1;
var _TM1 = _TSRC0 + 14;
var _a = 8;
var _MT0 = _TSRC0 + _a++;
var _MT1 = _TSRC0 + _a++;
var _MT2 = _TSRC0 + _a++;
var _MT3 = _TSRC0 + _a + 3;
_a = 11;
var _MB0 = _TSRC0 + _a++;
var _MB1 = _TSRC0 + _a++;
_a = 5;
var _BM0 = _TSRC0 + _a++;
var _BM1 = _TSRC0 + _a++;
var _BM_00 = 0 + (_MB0 << 16) + (_BM0 << 24);
var _BM_11 = 0 + (_MB1 << 16) + (_BM1 << 24);
var _TM_00 = (_TM0 << 0) + (_MT0 << 8) + 0 + 0;
var _TM_01 = (_TM0 << 0) + (_MT1 << 8) + 0 + 0;
var _TM_02 = (_TM0 << 0) + (_MT2 << 8) + 0 + 0;
var _TM_10 = (_TM1 << 0) + (_MT0 << 8) + 0 + 0;
var _TM_11 = (_TM1 << 0) + (_MT1 << 8) + 0 + 0;
var _TM_12 = (_TM1 << 0) + (_MT2 << 8) + 0 + 0;
var _dl_tsrc = ds_list_create();
var _idx = CLMS - 1;
ds_list_set(_dl_tsrc, _idx--, 0 + (_TR0 << 8) + (_BR0 << 16) + 0);
ds_list_set(_dl_tsrc, _idx--, (_TR0 << 0) + (_TR1 << 8) + (_BM0 << 16) + (_BR0 << 24));
ds_list_set(_dl_tsrc, _idx--, (_TM0 << 0) + (_MT1 << 8) + (_MB0 << 16) + (_BM0 << 24));
_idx = 0;
ds_list_set(_dl_tsrc, _idx++, 0 + (_TL0 << 8) + (_BL0 << 16) + 0);
ds_list_set(_dl_tsrc, _idx++, (_TL0 << 0) + (_TL1 << 8) + (_MB0 << 16) + (_BL0 << 24));
ds_list_set(_dl_tsrc, _idx++, (_TM0 << 0) + (_MT1 << 8) + (_MB0 << 16) + (_BM0 << 24));
var _dl_mid = ds_list_create();
ds_list_add(_dl_mid, _TM_02 + _BM_00);
ds_list_add(_dl_mid, _TM_10 + _BM_11);
ds_list_add(_dl_mid, _TM_01 + _BM_00);
ds_list_add(_dl_mid, _TM_02 + _BM_11);
ds_list_add(_dl_mid, _TM_00 + _BM_00);
ds_list_add(_dl_mid, _TM_12 + _BM_11);
ds_list_add(_dl_mid, _TM_00 + _BM_00);
ds_list_add(_dl_mid, _TM_02 + _BM_11);
ds_list_add(_dl_mid, _TM_10 + _BM_00);
ds_list_add(_dl_mid, _TM_01 + _BM_11);
ds_list_add(_dl_mid, _TM_00 + _BM_00);
ds_list_add(_dl_mid, _TM_12 + _BM_11);
var _COUNT1 = ds_list_size(_dl_mid);
var _COUNT2 = CLMS_MIN >> 1;
var _COUNT3 = CLMS - CLMS_MIN;
for (var _i = 0; _i < _COUNT3; _i++)
{
    _idx = _i % _COUNT1;
    ds_list_set(_dl_tsrc, _i + _COUNT2, ds_list_find_value(_dl_mid, _idx));
}
CLMS = ds_list_size(_dl_tsrc);
CLMS = clamp(CLMS, CLMS_MIN, CLMS_MAX);
var _ROWS = 4;
var _SURF_W = CLMS << 3;
var _SURF_H = _ROWS << 3;
var _SURF = surface_create(_SURF_W, _SURF_H);
surface_set_target(_SURF);
draw_clear_alpha(c_white, 0);
for (var _i = 0; _i < CLMS; _i++)
{
    var _tsrc_clm = ds_list_find_value(_dl_tsrc, _i);
    for (var _j = 0; _j < _ROWS; _j++)
    {
        var _tsrc = (_tsrc_clm >> (_j << 3)) & 255;
        if (!_tsrc)
        {
            continue;
        }
        var _ts_x = ((_tsrc >> 0) & 15) << 3;
        var _ts_y = ((_tsrc >> 4) & 15) << 3;
        _x = _i << 3;
        _y = _j << 3;
        draw_background_part(g.ts_Natural1_HMS, _ts_x, _ts_y, 8, 8, _x, _y);
    }
}
Cloud_SPR1 = sprite_create_from_surface(_SURF, 0, 0, _SURF_W, _SURF_H, false, false, _SURF_W >> 1, _SURF_H >> 1);
sprite_set_offset(Cloud_SPR1, sprite_get_width(Cloud_SPR1) >> 1, sprite_get_height(Cloud_SPR1) >> 1);
GO_sprite_init(Cloud_SPR1);
set_xy(id, xl + (_SURF_W >> 1), y);
BODY_W = (CLMS << 3) - (abs(BODY_XOFF) << 1);
draw_clear_alpha(c_white, 0);
surface_reset_target();
surface_free(_SURF);
ds_list_destroy(_dl_tsrc);
_dl_tsrc = undefined;
ds_list_destroy(_dl_mid);
_dl_mid = undefined;
