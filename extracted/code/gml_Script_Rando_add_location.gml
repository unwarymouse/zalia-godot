var _a = 0;
var _RM_NAME = argument[_a++];
var _RM_LOCATION_NUM = argument[_a++];
var _CATEGORY = argument[_a++];
var _OBSCURITY = argument[_a++];
var _DESCRIPTION = argument[_a++];
var _ITEM_TYPE = argument[_a++];
var _RM_ITEM_TYPE_NUM = argument[_a++];
var _IS_SAFE_LOCATION = 0;
if (argument_count > _a)
{
    _IS_SAFE_LOCATION = argument[_a++];
}
var _LOCATION_NUM = ds_list_size(dl_location_NUMS) + 1;
ds_list_add(dl_location_NUMS, _LOCATION_NUM);
ds_map_set(dm_LOCATIONS, "_Total_Location_Count", ds_list_size(dl_location_NUMS));
var _LOCATION_NUM_ = hex_str(_LOCATION_NUM);
switch (_ITEM_TYPE)
{
    default:
        if (_ITEM_TYPE == "_ALLKEY")
        {
            ds_map_set(dm_LOCATIONS, "_ALLKEY_Location_Num", _LOCATION_NUM);
        }
        ds_list_add(dl_item_location_NUMS, _LOCATION_NUM);
        ds_map_set(dm_LOCATIONS, "_Item_Location_Count", ds_list_size(dl_item_location_NUMS));
        if (_IS_SAFE_LOCATION && ItemLocations_WILL_RANDOMIZE)
        {
            ds_list_add(dl_SAFE_LOCATION_NUMS, _LOCATION_NUM);
        }
        break;
    case "_PBAG":
        ds_list_add(dl_pbag_location_NUMS, _LOCATION_NUM);
        ds_map_set(dm_LOCATIONS, "_PBAG_Location_Count", ds_list_size(dl_pbag_location_NUMS));
        if (_IS_SAFE_LOCATION && ItemLocations_INCLUDE_PBAG)
        {
            ds_list_add(dl_SAFE_LOCATION_NUMS, _LOCATION_NUM);
        }
        break;
    case "_KEY":
        ds_list_add(dl_key_location_NUMS, _LOCATION_NUM);
        ds_map_set(dm_LOCATIONS, "_Key_Location_Count", ds_list_size(dl_key_location_NUMS));
        var _ITEM_ID = val(ds_map_find_value(g.dm_spawn, _RM_NAME + "_Key" + "_ID"), "_Key_Num" + hex_str(ds_list_size(dl_key_location_NUMS)));
        ds_map_set(dm_LOCATIONS, "_Location_Num" + _LOCATION_NUM_ + "_Key" + "_ID", _ITEM_ID);
        ds_map_set(dm_LOCATIONS, _ITEM_ID + "_Location" + "_Num", _LOCATION_NUM);
        if (FallingKey_RM_NAME == _RM_NAME)
        {
            FallingKey_ITEM_ID = _ITEM_ID;
        }
        if (_IS_SAFE_LOCATION && KeyLocations_WILL_RANDOMIZE)
        {
            ds_list_add(dl_SAFE_LOCATION_NUMS, _LOCATION_NUM);
        }
        break;
    case "_Spell":
        ds_list_add(dl_spell_location_NUMS, _LOCATION_NUM);
        ds_map_set(dm_LOCATIONS, "_Spell_Location_Count", ds_list_size(dl_spell_location_NUMS));
        var _TOWN_NAME = val(ds_map_find_value(g.dm_rm, _RM_NAME + "_Town" + "_Name"), "undefined");
        if (1 && _TOWN_NAME == "undefined")
        {
            sdm("Rando_add_location(): Spell Location Num $" + _LOCATION_NUM_ + " could not find a town name for rm '" + _RM_NAME + "'");
        }
        ds_map_set(dm_LOCATIONS, _TOWN_NAME + "_Spell" + "_Location" + "_Num", _LOCATION_NUM);
        break;
}
ds_map_set(dm_LOCATIONS, _LOCATION_NUM_ + "_Rm" + "_Name", _RM_NAME);
ds_map_set(dm_LOCATIONS, _LOCATION_NUM_ + "_Rm" + "_Location" + "_Num", _RM_LOCATION_NUM);
ds_map_set(dm_LOCATIONS, _LOCATION_NUM_ + "_Location" + "_ID", _RM_NAME + hex_str(_RM_LOCATION_NUM));
ds_map_set(dm_LOCATIONS, _LOCATION_NUM_ + "_Category", _CATEGORY);
ds_map_set(dm_LOCATIONS, _LOCATION_NUM_ + "_Obscure", _OBSCURITY);
ds_map_set(dm_LOCATIONS, _LOCATION_NUM_ + "_Description", _DESCRIPTION);
ds_map_set(dm_LOCATIONS, _LOCATION_NUM_ + "_Item" + "_Base" + "_Key", _ITEM_TYPE);
ds_map_set(dm_LOCATIONS, _LOCATION_NUM_ + "_Rm" + "_Item" + "_Base" + "_Key" + "_Num", _RM_ITEM_TYPE_NUM);
ds_map_set(dm_LOCATIONS, _LOCATION_NUM_ + "_Item" + "_Type", _ITEM_TYPE);
ds_map_set(dm_LOCATIONS, _LOCATION_NUM_ + "_Rm" + "_Item" + "_Type" + "_Num", _RM_ITEM_TYPE_NUM);
return _LOCATION_NUM;
