if (!val(ds_map_find_value(f.dm_quests, BUILD_QUAL_DK)) || g.ChangeRoom_timer > 0 || g.EnterRoom_SpawnGO_timer)
{
    exit;
}
if (g.mod_BuildBridge_COND == 2 && !g.cutscene && val(ds_map_find_value(f.dm_quests, BUILD_QUAL_DK)))
{
    var _CLMS = 8;
    _XL = (CLM_L - _CLMS) << 3;
    var _DIST = (CLMS + (_CLMS << 1)) << 3;
    if (!inRange(global.pc.x, _XL, _XL + _DIST))
    {
        exit;
    }
}
var _arg = 0;
var _ARGS = argument_count;
var _DIR = sign(argument[_arg++]);
var _SPEED = clamp(argument[_arg++], 1, 8);
var _TIMING = (1 << _SPEED) - 1;
var _x = (argument[_arg++] >> 3) << 3;
var _Y = (argument[_arg++] >> 3) << 3;
var _CLM_LIMIT = 16;
if (_ARGS > _arg && argument[_arg++])
{
    _CLM_LIMIT = argument[_arg - 1];
}
if (!g.cutscene)
{
    g.cutscene_ctr = (g.counter1 & _TIMING) + 1;
}
else
{
    g.cutscene_ctr++;
}
g.cutscene = 1;
if (g.cutscene_ctr & _TIMING)
{
    exit;
}
var _DEPTH = -160;
if (_ARGS > _arg && argument[_arg++] != -1)
{
    _DEPTH = argument[_arg - 1];
}
var _TS = 7;
if (_ARGS > _arg && argument[_arg++])
{
    _TS = argument[_arg - 1];
}
var _TSRC_TOP = 176;
if (_ARGS > _arg && argument[_arg++] + 1)
{
    _TSRC_TOP = argument[_arg - 1];
}
var _TSRC_BTM = 160;
if (_ARGS > _arg && argument[_arg++] + 1)
{
    _TSRC_BTM = argument[_arg - 1];
}
var _COUNT1 = g.cutscene_ctr >> _SPEED;
var _COUNT2 = _DIR == 0 && (!(_CLM_LIMIT & 1) || _COUNT1 < (_CLM_LIMIT >> 1));
_COUNT2++;
var _XL = (CLM_L + (_COUNT1 - 1)) << 3;
var _XR = (CLM_R - (_COUNT1 - 1)) << 3;
if (_DIR + 1)
{
    _x = _XL;
}
else
{
    _x = _XR;
}
for (var _i = 0; _i < _COUNT2; _i++)
{
    tile_change_1a(_DEPTH, _x, _Y - 8, _TS, _TSRC_TOP, 0);
    tile_change_1a(_DEPTH, _x, _Y, _TS, _TSRC_BTM, 2);
    _x = _XR;
}
aud_play_sound(get_audio_theme_track("_BridgeCrumble"));
if ((_DIR == 0 && _COUNT1 >= (_CLM_LIMIT >> 1)) || (_DIR != 0 && _COUNT1 >= _CLM_LIMIT))
{
    g.cutscene = 0;
    g.pc_lock = 0;
}
