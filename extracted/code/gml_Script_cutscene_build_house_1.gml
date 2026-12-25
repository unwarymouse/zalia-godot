if (g.cutscene_house_built || g.ChangeRoom_timer > 0 || g.EnterRoom_SpawnGO_timer)
{
    exit;
}
var _DIR = sign_(argument[0]);
var _SPEED = clamp(bit1st(argument[1]), 1, 8);
var _TIMING = (1 << _SPEED) - 1;
if (!g.cutscene)
{
    g.cutscene_ctr = (g.counter1 & _TIMING) + 1;
}
else
{
    g.cutscene_ctr++;
}
g.cutscene = g.CUTSCENE_BUILD_HOUSE1;
if (g.cutscene_ctr & _TIMING)
{
    exit;
}
var _BUILD_ROWS = (g.cutscene_ctr >> _SPEED) - 1;
if (!_BUILD_ROWS)
{
    exit;
}
var _arg = 2;
var _ARGS = argument_count;
var _RM_CLM = argument[_arg++];
var _RM_ROW = argument[_arg++];
var _DEPTH = 160;
if (_ARGS > _arg && argument[_arg++] != -1)
{
    _DEPTH = argument[_arg - 1];
}
var _TSRC_DATA = g.MKH_TSRC_DATA;
if (_ARGS > _arg && argument[_arg++] != -1)
{
    _TSRC_DATA = argument[_arg - 1];
}
var _CHAR_PER_TILE = 4;
for (var _i = 0; _i < _BUILD_ROWS; _i++)
{
    for (var _j = 0; _j < g.MKH_CLMS; _j++)
    {
        var _x = _RM_CLM + _j;
        _x = _x << 3;
        var _y = _RM_ROW + (_BUILD_ROWS * _DIR) + (_i * -_DIR);
        _y = _y << 3;
        var _idx = g.MKH_CLMS * _CHAR_PER_TILE * _i;
        _idx += (_j * _CHAR_PER_TILE);
        var _tile_data = string_copy(_TSRC_DATA, _idx + 1, _CHAR_PER_TILE);
        var _tsrc = str_hex(string_copy(_tile_data, 3, 2));
        _idx = str_hex(string_copy(_tile_data, 1, 2));
        var _ts;
        if (!_idx)
        {
            _ts = 0;
        }
        else
        {
            _ts = ds_list_find_value(g.dl_tileset, _idx);
        }
        tile_change_1a(_DEPTH, _x, _y, _ts, _tsrc);
    }
}
aud_play_sound(get_audio_theme_track("_BridgeCrumble"));
if (_BUILD_ROWS == g.MKH_ROWS)
{
    g.cutscene_house_built = 1;
    g.cutscene = 0;
    g.cutscene_ctr = 0;
    g.pc_lock = 0;
}
