var _dl_options = ds_list_create();
var _dl_1 = ds_list_create();
var _dl_2 = ds_list_create();
var _dl_town_spell = ds_list_create();
var _dl_town_name = ds_list_create();
var _dl_QUALIFIED_TOWNS = ds_list_create();
ds_list_add(_dl_QUALIFIED_TOWNS, "_Ruto", "_Saria", "_Mido", "_Darunia", "_Old_Kasuto");
var _town_name = "_Rauru";
var _Town1_NAME = val(ds_map_find_value(dm_save_data, "_Town_Rando" + _town_name + "B"), _town_name);
var _Town1_SPELL = val(ds_map_find_value(dm_save_data, _Town1_NAME + "_Spell"), "_PROTECT");
_town_name = "_Ruto";
var _Town2_NAME = val(ds_map_find_value(dm_save_data, "_Town_Rando" + _town_name + "B"), _town_name);
var _Town2_SPELL = val(ds_map_find_value(dm_save_data, _Town2_NAME + "_Spell"), "_JUMP");
_town_name = "_Saria";
var _Town3_NAME = val(ds_map_find_value(dm_save_data, "_Town_Rando" + _town_name + "B"), _town_name);
var _Town3_SPELL = val(ds_map_find_value(dm_save_data, _Town3_NAME + "_Spell"), "_HEAL");
if (!Rando_is_qual_location("_Mido") && !Rando_is_qual_location("_Saria") && !isVal(_Town1_SPELL, "_JUMP", "_FAIRY", "_FIRE") && !isVal(_Town2_SPELL, "_JUMP", "_FAIRY", "_FIRE") && !isVal(_Town3_SPELL, "_JUMP", "_FAIRY", "_FIRE"))
{
    ds_list_clear(_dl_1);
    if (!Rando_is_attainable("_RAFT"))
    {
        ds_list_add(_dl_1, "_RAFT");
    }
    if (!Rando_is_attainable("_HAMMER"))
    {
        ds_list_add(_dl_1, "_HAMMER");
    }
    if (ds_list_size(_dl_1) && !irandom(63))
    {
        var _i = ds_list_size(_dl_1) - 1;
        while (_i >= 0)
        {
            var _item_id = ds_list_find_value(_dl_1, _i);
            Rando_randomize_items_1a_1(_item_id);
            _i--;
        }
    }
}
if (!Rando_is_qual_location("_Mido") && !Rando_is_qual_location("_Saria"))
{
    ds_list_clear(_dl_options);
    switch (global.Rando_RauruPass_VER)
    {
        case 1:
            ds_list_add(_dl_options, "_GLOVE");
            ds_list_add(_dl_options, "_BRACELET");
            ds_list_add(_dl_options, "_HAMMER");
            break;
        case 2:
            ds_list_add(_dl_options, "_GLOVE");
            ds_list_add(_dl_options, "_BRACELET");
            ds_list_add(_dl_options, "_FLUTE");
            break;
        case 3:
            ds_list_add(_dl_options, "_GLOVE");
            ds_list_add(_dl_options, "_BRACELET");
            break;
    }
    ds_list_clear(_dl_town_name);
    ds_list_add(_dl_town_name, _Town1_NAME, _Town2_NAME);
    ds_list_clear(_dl_town_spell);
    ds_list_add(_dl_town_spell, _Town1_SPELL, _Town2_SPELL);
    var _i = ds_list_size(_dl_town_name) - 1;
    while (_i >= 0)
    {
        _town_name = ds_list_find_value(_dl_town_name, _i);
        var _town_spell = ds_list_find_value(_dl_town_spell, _i);
        if (isVal(_town_spell, "_JUMP", "_FIRE") && ds_list_find_index(_dl_QUALIFIED_TOWNS, _town_name) != -1)
        {
            if (_town_spell != "_JUMP" || ItemLocations_DARKROOM_DIFFICULTY >= 1)
            {
                switch (_town_name)
                {
                    case "_Ruto":
                        ds_list_add(_dl_options, "_TROPHY");
                        break;
                    case "_Saria":
                        ds_list_add(_dl_options, "_MIRROR");
                        break;
                    case "_Mido":
                        ds_list_add(_dl_options, "_FLOWER");
                        break;
                    case "_Darunia":
                        ds_list_add(_dl_options, "_CHILD");
                        break;
                    case "_Old_Kasuto":
                        ds_list_add(_dl_options, "_CROSS");
                        break;
                }
            }
        }
        _i--;
    }
    if (ds_list_size(_dl_options))
    {
        ds_list_shuffle(_dl_options);
        var _item_id = ds_list_find_value(_dl_options, 0);
        Rando_randomize_items_1a_1(_item_id);
    }
}
if (!Rando_is_qual_location("_Mido") && Rando_is_qual_location("_Saria"))
{
    ds_list_clear(_dl_town_name);
    ds_list_add(_dl_town_name, _Town1_NAME, _Town2_NAME, _Town3_NAME);
    ds_list_clear(_dl_town_spell);
    ds_list_add(_dl_town_spell, _Town1_SPELL, _Town2_SPELL, _Town3_SPELL);
    ds_list_clear(_dl_options);
    ds_list_add(_dl_options, "_HAMMER");
    if (_Town3_NAME == "_Old_Kasuto" && _Town3_SPELL == "_FIRE")
    {
        ds_list_add(_dl_options, "_CROSS");
    }
    else
    {
        if (_Town3_SPELL == "_FIRE")
        {
            _town_name = _Town3_NAME;
            switch (_town_name)
            {
                case "_Ruto":
                    ds_list_add(_dl_options, "_TROPHY");
                    break;
                case "_Saria":
                    ds_list_add(_dl_options, "_MIRROR");
                    break;
                case "_Mido":
                    ds_list_add(_dl_options, "_FLOWER");
                    break;
                case "_Darunia":
                    ds_list_add(_dl_options, "_CHILD");
                    break;
            }
        }
        ds_list_add(_dl_options, "_NOTE");
        ds_list_clear(_dl_1);
        if (!Rando_are_attainable("_JUMP", "_FAIRY"))
        {
            var _i = ds_list_size(_dl_town_name) - 1;
            while (_i >= 0)
            {
                _town_name = ds_list_find_value(_dl_town_name, _i);
                var _town_spell = ds_list_find_value(_dl_town_spell, _i);
                if (isVal(_town_spell, "_JUMP", "_FAIRY"))
                {
                    switch (_town_name)
                    {
                        case "_Ruto":
                            if (!Rando_is_attainable("_TROPHY"))
                            {
                                ds_list_add(_dl_1, "_TROPHY");
                            }
                            break;
                        case "_Saria":
                            if (!Rando_is_attainable("_MIRROR"))
                            {
                                ds_list_add(_dl_1, "_MIRROR");
                            }
                            break;
                        case "_Mido":
                            if (!Rando_is_attainable("_FLOWER"))
                            {
                                ds_list_add(_dl_1, "_FLOWER");
                            }
                            break;
                        case "_Darunia":
                            if (!Rando_is_attainable("_CHILD"))
                            {
                                ds_list_add(_dl_1, "_CHILD");
                            }
                            break;
                        case "_Old_Kasuto":
                            if (!Rando_is_attainable("_CROSS"))
                            {
                                ds_list_add(_dl_1, "_CROSS");
                            }
                            break;
                    }
                }
                _i--;
            }
        }
        if (ds_list_size(_dl_1) == 2 || Rando_are_attainable("_JUMP", "_FAIRY"))
        {
            ds_list_add(_dl_options, "_JUMP_FAIRY");
        }
    }
    if (ds_list_size(_dl_options))
    {
        ds_list_shuffle(_dl_options);
        var _item_id = ds_list_find_value(_dl_options, 0);
        if (isVal(_item_id, "_NOTE", "_JUMP_FAIRY"))
        {
            if (ItemLocations_DARKROOM_DIFFICULTY < 2 && !Rando_is_attainable("_CANDLE", "_FIRE"))
            {
                _item_id = "_CANDLE";
                Rando_randomize_items_1a_1(_item_id);
            }
            if (_item_id == "_JUMP_FAIRY")
            {
                var _i = ds_list_size(_dl_1) - 1;
                while (_i >= 0)
                {
                    _item_id = ds_list_find_value(_dl_1, _i);
                    Rando_randomize_items_1a_1(_item_id);
                    _i--;
                }
            }
            else
            {
                _item_id = "_NOTE";
                Rando_randomize_items_1a_1(_item_id);
            }
            if (_Town3_NAME == "_Old_Kasuto" && !Rando_is_attainable("_CROSS"))
            {
                _item_id = "_CROSS";
                Rando_randomize_items_1a_1(_item_id);
            }
        }
        else
        {
            Rando_randomize_items_1a_1(_item_id);
        }
    }
}
if (Rando_is_qual_location("_Mido"))
{
    if (!Rando_is_attainable("_RAFT"))
    {
        var _item_id = "_RAFT";
        Rando_randomize_items_1a_1(_item_id);
    }
}
else
{
    show_debug_message("");
    show_debug_message("!!!! WARNING! Rando phase 1 failed to make a path to Mido Harbor. !!!!");
    show_debug_message("");
}
ds_list_destroy(_dl_options);
_dl_options = undefined;
ds_list_destroy(_dl_1);
_dl_1 = undefined;
ds_list_destroy(_dl_2);
_dl_2 = undefined;
ds_list_destroy(_dl_town_name);
_dl_town_name = undefined;
ds_list_destroy(_dl_town_spell);
_dl_town_spell = undefined;
ds_list_destroy(_dl_QUALIFIED_TOWNS);
_dl_QUALIFIED_TOWNS = undefined;
