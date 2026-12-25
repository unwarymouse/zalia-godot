var _arg = 0;
var _OBJVER = argument[_arg++];
var _PALIDX = -1;
if (argument_count > _arg)
{
    _PALIDX = argument[_arg++];
}
var _BODY_HB = -1;
if (argument_count > _arg)
{
    _BODY_HB = argument[_arg++];
}
var _CS_OFF = -1;
if (argument_count > _arg)
{
    _CS_OFF = argument[_arg++];
}
var _HP_IDX = -1;
if (argument_count > _arg)
{
    _HP_IDX = argument[_arg++];
}
var _ATK_LVL = -1;
if (argument_count > _arg)
{
    _ATK_LVL = argument[_arg++];
}
var _XP_IDX = -1;
if (argument_count > _arg)
{
    _XP_IDX = argument[_arg++];
}
var _RESPAWN = -1;
if (argument_count > _arg)
{
    _RESPAWN = argument[_arg++];
}
var _DROP_ID = -1;
if (argument_count > _arg)
{
    _DROP_ID = argument[_arg++];
}
var _REACT_SW = -1;
if (argument_count > _arg)
{
    _REACT_SW = argument[_arg++];
}
var _REACT_PR = -1;
if (argument_count > _arg)
{
    _REACT_PR = argument[_arg++];
}
var _REACT_TH = -1;
if (argument_count > _arg)
{
    _REACT_TH = argument[_arg++];
}
var _REACT_SP = -1;
if (argument_count > _arg)
{
    _REACT_SP = argument[_arg++];
}
var _XPDRAIN = -1;
if (argument_count > _arg)
{
    _XPDRAIN = argument[_arg++];
}
var _BRIGHT = -1;
if (argument_count > _arg)
{
    _BRIGHT = argument[_arg++];
}
if (_PALIDX >= 0)
{
    ds_map_set(g.dm_go_prop, _OBJVER + "_pal_idx", _PALIDX);
}
if (_BODY_HB >= 0)
{
    ds_map_set(g.dm_go_prop, _OBJVER + "_BodyHB", _BODY_HB);
}
if (_CS_OFF >= 0)
{
    ds_map_set(g.dm_go_prop, _OBJVER + "_CS_Off", _CS_OFF);
}
if (_HP_IDX >= 0)
{
    ds_map_set(g.dm_go_prop, _OBJVER + "_HP", _HP_IDX);
}
if (_ATK_LVL >= 0)
{
    ds_map_set(g.dm_go_prop, _OBJVER + "_AttackLevel", _ATK_LVL);
}
if (_XP_IDX >= 0)
{
    ds_map_set(g.dm_go_prop, _OBJVER + "_XP", _XP_IDX);
}
if (_RESPAWN >= 0)
{
    ds_map_set(g.dm_go_prop, _OBJVER + "_Respawn", _RESPAWN);
}
if (_DROP_ID >= 0)
{
    ds_map_set(g.dm_go_prop, _OBJVER + "_Drop", _DROP_ID);
}
if (_REACT_SW >= 0)
{
    ds_map_set(g.dm_go_prop, _OBJVER + "_ReactSword", _REACT_SW);
}
if (_REACT_PR >= 0)
{
    ds_map_set(g.dm_go_prop, _OBJVER + "_ReactProj", _REACT_PR);
}
if (_REACT_TH >= 0)
{
    ds_map_set(g.dm_go_prop, _OBJVER + "_ReactThun", _REACT_TH);
}
if (_REACT_SP >= 0)
{
    ds_map_set(g.dm_go_prop, _OBJVER + "_ReactEnigma", _REACT_SP);
}
if (_XPDRAIN >= 0)
{
    ds_map_set(g.dm_go_prop, _OBJVER + "_XP_Drain", _XPDRAIN);
}
if (_BRIGHT >= 0)
{
    ds_map_set(g.dm_go_prop, _OBJVER + "_Brightness", _BRIGHT);
}
var _OBJ = val(ds_map_find_value(g.dm_go_prop, _OBJVER + "_Object" + "_Idx"), -4);
if (_OBJ && is_ancestor(_OBJ, 24) && !is_ancestor(_OBJ, 25) && !is_ancestor(_OBJ, 98) && ds_list_find_index(g.dl_Enemy_OBJVER, _OBJVER) == -1)
{
    ds_list_add(g.dl_Enemy_OBJVER, _OBJVER);
}
