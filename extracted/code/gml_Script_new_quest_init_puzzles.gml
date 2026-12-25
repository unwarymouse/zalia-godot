var _arg = 0;
var _DEBUG1 = 0;
_arg = 0;
var _SPELL_SEQUENCE_SPELL_COUNT = clamp(argument[_arg++], 1, 4);
var _dl_order = ds_list_create();
ds_list_add(_dl_order, "NORTH");
ds_list_add(_dl_order, "NORTH EAST");
ds_list_add(_dl_order, "EAST");
ds_list_add(_dl_order, "SOUTH EAST");
ds_list_add(_dl_order, "SOUTH");
ds_list_add(_dl_order, "SOUTH WEST");
ds_list_add(_dl_order, "WEST");
ds_list_add(_dl_order, "NORTH WEST");
var _dl_rand = ds_list_create();
ds_list_copy(_dl_rand, _dl_order);
ds_list_shuffle(_dl_rand);
var _datakey = "_Boulder_Circle_Order";
var _count = ds_list_size(_dl_rand);
ds_map_set(f.dm_quests, _datakey + "_Count", _count);
var _i = _count - 1;
while (_i >= 0)
{
    var _dk = _datakey + hex_str(_i + 1);
    var _val = ds_list_find_value(_dl_rand, _i);
    ds_map_set(f.dm_quests, _dk + "_Dialogue", _val);
    var _idx = ds_list_find_index(_dl_order, _val);
    ds_map_set(f.dm_quests, _dk, _idx + 1);
    if (_DEBUG1)
    {
        show_debug_message(_dk + " num $" + hex_str(_idx + 1) + ",  " + _dk + "_Dialogue" + ": " + string(_val));
    }
    _i--;
}
if (_DEBUG1)
{
    show_debug_message("");
}
generate_spell_sequences(_SPELL_SEQUENCE_SPELL_COUNT);
if (_DEBUG1)
{
    show_debug_message("--------------------------------------------------------");
}
ds_list_destroy(_dl_rand);
_dl_rand = undefined;
ds_list_destroy(_dl_order);
_dl_order = undefined;
