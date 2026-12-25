if (!is_undefined(sprite_datakey))
{
    var _SUB = hex_str(argument[0] + 1);
    var _SPRITE = val(ds_map_find_value(g.dm_NPC, "_Sprite" + sprite_datakey + _SUB), sprite);
    GO_set_sprite(id, _SPRITE);
}
