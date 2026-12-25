var _a = 0;
var _OBJ = argument[_a++];
var _VER = argument[_a++];
var _DIFFICULTY = argument[_a++];
var _DIFFICULTY_ENIGMA = 0;
if (argument_count > _a)
{
    _DIFFICULTY_ENIGMA = argument[_a++];
}
var _DIFFICULTY_DRIPPER = 0;
if (argument_count > _a)
{
    _DIFFICULTY_DRIPPER = argument[_a++];
}
var _OBJVER = object_get_name(_OBJ) + hex_str(_VER);
var _difficulty = 0;
for (var _i = 0; _i < 3; _i++)
{
    var _datakey2, _datakey1;
    switch (_i)
    {
        default:
            _difficulty = _DIFFICULTY;
            _datakey1 = "_Difficulty" + hex_str(_difficulty);
            _datakey2 = _OBJVER + "_Difficulty";
            break;
        case 1:
            if (_DIFFICULTY_ENIGMA)
            {
                _difficulty = _DIFFICULTY_ENIGMA;
                _datakey1 = "_ENIGMA_Difficulty" + hex_str(_difficulty);
                _datakey2 = "_ENIGMA" + _OBJVER + "_Difficulty";
            }
            break;
        case 2:
            if (_DIFFICULTY_DRIPPER)
            {
                _difficulty = _DIFFICULTY_DRIPPER;
                _datakey1 = "_Dripper_Difficulty" + hex_str(_difficulty);
                _datakey2 = "_Dripper" + _OBJVER + "_Difficulty";
            }
            break;
    }
    if (is_undefined(ds_map_find_value(dm_RandoEnemy, _datakey2)))
    {
        ds_map_set(dm_RandoEnemy, _datakey2, _difficulty);
        var _count = val(ds_map_find_value(dm_RandoEnemy, _datakey1 + "_Count")) + 1;
        ds_map_set(dm_RandoEnemy, _datakey1 + "_Count", _count);
        var _datakey3 = _datakey1 + hex_str(_count - 1);
        ds_map_set(dm_RandoEnemy, _datakey3 + "_Object", _OBJ);
        ds_map_set(dm_RandoEnemy, _datakey3 + "_Version", _VER);
        ds_map_set(dm_RandoEnemy, _datakey3 + "_OBJVER", _OBJVER);
        RandoEnemy_difficulty_MAX = max(RandoEnemy_difficulty_MAX, _difficulty);
    }
}
