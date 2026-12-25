random_set_seed(Rando_SEED);
var _dl_BOSS_NAMES = ds_list_create();
ds_list_add(_dl_BOSS_NAMES, "HORSEHEAD", "HELMETHEAD", "REBONACK", "CAROCK", "GOOMA", "BARBA");
var _dl_dialogue_options = ds_list_create();
for (_i = 1; _i <= Location_COUNT; _i++)
{
    ds_list_clear(_dl_dialogue_options);
    var _j = 1;
    while (1)
    {
        var _dialogue = ds_map_find_value(dm_LOCATIONS, hex_str(_i) + "_Hint" + hex_str(_j++));
        if (is_undefined(_dialogue))
        {
            break;
        }
        ds_list_add(_dl_dialogue_options, _dialogue);
    }
    if (ds_list_size(_dl_dialogue_options))
    {
        ds_list_shuffle(_dl_dialogue_options);
        var _dialogue = ds_list_find_value(_dl_dialogue_options, 0);
        if (DungeonBoss_WILL_RANDOMIZE && ds_list_size(_dl_dialogue_options) > 1)
        {
            _j = ds_list_size(_dl_BOSS_NAMES) - 1;
            while (_j >= 0)
            {
                if (string_pos(ds_list_find_value(_dl_BOSS_NAMES, _j), _dialogue))
                {
                    _dialogue = ds_list_find_value(_dl_dialogue_options, 1);
                    break;
                }
                _j--;
            }
        }
        ds_map_set(dm_LOCATIONS, hex_str(_i) + "_ChosenHintDialogue", _dialogue);
    }
}
ds_list_destroy(_dl_dialogue_options);
_dl_dialogue_options = undefined;
ds_list_destroy(_dl_BOSS_NAMES);
_dl_BOSS_NAMES = undefined;
dl_hint_loc_nums_shuffled = ds_list_create();
var _i = val(ds_map_find_value(g.dm_RandoHints, "_Hint_Count"));
while (_i >= 1)
{
    ds_list_add(dl_hint_loc_nums_shuffled, _i);
    _i--;
}
ds_list_shuffle(dl_hint_loc_nums_shuffled);
dl_hint_items = ds_list_create();
ds_list_add(dl_hint_items, "_CANDLE", "_GLOVE", "_RAFT", "_BOOTS", "_FLUTE", "_CROSS", "_HAMMER", "_BRACELET", "_BOOK", "_RFAIRY", "_NOTE", "_ALLKEY");
ds_list_add(dl_hint_items, "_TROPHY", "_MIRROR", "_FLOWER", "_CHILD", "_MASK");
ds_list_add(dl_hint_items, "_MEAT", "_SHIELD", "_RING", "_PENDANT", "_SWORD");
