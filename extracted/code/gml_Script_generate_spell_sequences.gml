var _arg = 0;
var _CAST_SPELL_COUNT = clamp(argument[_arg++], 1, 4);
var _dl_group1 = ds_list_create();
ds_list_add(_dl_group1, 1, 2, 16);
var _dl_group2 = ds_list_create();
ds_list_add(_dl_group2, 4, 8);
var _dl_group3 = ds_list_create();
ds_list_add(_dl_group3, 32, 64);
var _dl_seq = ds_list_create();
var _dm_1 = ds_map_create();
var _dk2 = "_Spell_Sequence";
var _i;
for (_i = 0; 1; _i++)
{
    var _dk_dialogue = ds_map_find_value(g.DIALOGUE_WINDOW.dm_dialogue, _dk2 + "_Dialogue" + "_Datakey" + hex_str(_i + 1));
    if (is_undefined(_dk_dialogue))
    {
        break;
    }
}
var _SPELL_SEQUENCE_COUNT = _i;
show_debug_message("");
for (_i = 0; _i < _SPELL_SEQUENCE_COUNT; _i++)
{
    var _dk_dialogue = ds_map_find_value(g.DIALOGUE_WINDOW.dm_dialogue, _dk2 + "_Dialogue" + "_Datakey" + hex_str(_i + 1));
    if (!is_undefined(_dk_dialogue))
    {
        var _dk3 = _dk2 + hex_str(_i + 1);
        ds_list_shuffle(_dl_group1);
        ds_list_shuffle(_dl_group2);
        ds_list_shuffle(_dl_group3);
        ds_list_clear(_dl_seq);
        switch (_i)
        {
            case 0:
                ds_list_add(_dl_seq, 32);
                break;
            case 1:
                ds_list_add(_dl_seq, 64);
                break;
            case 2:
                ds_list_add(_dl_seq, 64);
                break;
        }
        if (_CAST_SPELL_COUNT > 1)
        {
            ds_list_add(_dl_seq, ds_list_find_value(_dl_group1, 0));
        }
        if (_CAST_SPELL_COUNT > 2)
        {
            ds_list_add(_dl_seq, ds_list_find_value(_dl_group2, 0));
        }
        if (_CAST_SPELL_COUNT > 3)
        {
            switch (_i)
            {
                case 0:
                    ds_list_add(_dl_seq, ds_list_find_value(_dl_group1, 1));
                    break;
                case 1:
                    ds_list_add(_dl_seq, ds_list_find_value(_dl_group1, 1));
                    break;
                case 2:
                    ds_list_add(_dl_seq, ds_list_find_value(_dl_group3, 0));
                    break;
            }
        }
        ds_list_shuffle(_dl_seq);
        var _count = ds_list_size(_dl_seq);
        var _str = "";
        var _str2 = "";
        for (var _j = 0; _j < _count; _j++)
        {
            _str1 = hex_str(ds_list_find_value(_dl_seq, _j));
            _str2 += _str1;
            _str += string_letters(val(ds_map_find_value(g.dm_Spell, _str1 + "_Name"), "_THUNDER"));
            if (_j == (_count - 1))
            {
                break;
            }
            _str += g.CHAR_END_LINE1;
        }
        var _str1 = get_random_lorem_dlg(_count, 1);
        var _dk4 = _dk2 + "_Dialogue" + "_Count";
        ds_map_set(_dm_1, _dk4, val(ds_map_find_value(_dm_1, _dk4)) + 1);
        ds_map_set(_dm_1, _dk3 + "_Dialogue" + "_Datakey", _dk_dialogue);
        ds_map_set(_dm_1, _dk_dialogue + "A", _str1);
        ds_map_set(_dm_1, _dk_dialogue + "B", _str);
        ds_map_set(_dm_1, _dk_dialogue + _dk2, _str2);
        ds_map_set(f.dm_quests, _dk4, val(ds_map_find_value(f.dm_quests, _dk4)) + 1);
        ds_map_set(f.dm_quests, _dk3 + "_Dialogue" + "_Hylian", _str1);
        ds_map_set(f.dm_quests, _dk3 + "_Dialogue", _str);
        ds_map_set(f.dm_quests, _dk3, _str2);
        ds_map_set(g.DIALOGUE_WINDOW.dm_dialogue, _dk_dialogue + "A", _str1);
        ds_map_set(g.DIALOGUE_WINDOW.dm_dialogue, _dk_dialogue + "B", _str);
        ds_map_set(g.DIALOGUE_WINDOW.dm_dialogue, _dk_dialogue + _dk2, _str2);
        var _dbstr = _dk_dialogue + "A: " + _str1 + ", ";
        _dbstr += (_dk_dialogue + "B: " + _str + ", ");
        _dbstr += (_dk_dialogue + _dk2 + ": " + _str2);
        show_debug_message(_dbstr);
    }
}
show_debug_message("");
ds_list_destroy(_dl_group1);
_dl_group1 = undefined;
ds_list_destroy(_dl_group2);
_dl_group2 = undefined;
ds_list_destroy(_dl_group3);
_dl_group3 = undefined;
ds_list_destroy(_dl_seq);
_dl_seq = undefined;
var _return = undefined;
if (ds_map_size(_dm_1))
{
    _return = json_encode(_dm_1);
}
ds_map_destroy(_dm_1);
_dm_1 = undefined;
return _return;
