var _arg = 0;
var _FILE_NUM = clamp(argument[_arg++], 1, 3);
set_save_props_def();
if (argument_count > _arg)
{
    f.quest_num = argument[_arg++];
}
ds_map_set(f.dm_quests, "_Quest_Started", 0);
file_save(_FILE_NUM, 0);
set_saved_value(_FILE_NUM, "_Quest" + hex_str(f.quest_num) + "_Duration", 0);
