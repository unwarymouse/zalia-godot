with (argument0)
{
    show_debug_message("");
    var _str = object_get_name(object_index) + " ver $" + hex_str(ver);
    _str += " created. ";
    if (!is_undefined(dk_spawn))
    {
        _str += (dk_spawn + ", ");
    }
    _str += ("xl $" + hex_str(xl) + " yt $" + hex_str(yt) + ", ");
    _str += ("update_idx $" + hex_str(update_idx) + ", " + "spawn_idx " + string(spawn_idx) + ", ");
    if (is_ancestor(object_index, 151))
    {
        _str += ("ITEM_BIT $" + hex_str(ITEM_BIT) + ", ");
    }
    show_debug_message(_str);
    if (is_ancestor(object_index, 23))
    {
        _str = "g.go_mgr.dl_gob1:  ";
        var _COUNT = ds_list_size(g.go_mgr.dl_gob1);
        for (var _i = 0; _i < _COUNT; _i++)
        {
            var _gob = ds_list_find_value(g.go_mgr.dl_gob1, _i);
            var _val = !is_undefined(_gob) && (_gob + 1) > 0 && instance_exists(_gob) && _gob.state;
            _str += ("[" + string(_val) + "] ");
        }
        show_debug_message(_str);
    }
}
show_debug_message("");
