var _arg = 0;
var _FILE_NUM = argument[_arg++];
var _QUEST_NUM = argument[_arg++];
var _DEFAULT = 0;
if (argument_count > _arg)
{
    _DEFAULT = argument[_arg++];
}
with (FileSelect)
{
    return val(ds_map_find_value(dm_RandoSeeds, get_file_seed_dk(_FILE_NUM, _QUEST_NUM)), _DEFAULT);
}
return _DEFAULT;
