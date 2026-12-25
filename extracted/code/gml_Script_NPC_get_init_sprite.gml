with (argument0)
{
    if (!is_undefined(dk_spawn))
    {
        sprite_datakey = ds_map_find_value(g.dm_spawn, dk_spawn + "_Sprite" + "_Datakey");
    }
    if (!is_undefined(sprite_datakey))
    {
        return val(ds_map_find_value(g.dm_NPC, "_Sprite" + sprite_datakey + "01"), 0);
    }
}
return 0;
