Item_SPAWN_DATAKEY = undefined;
Item_OBJ = -4;
Item_VER = 1;
Item_ITEM_ID = undefined;
with (Item)
{
    if (!state)
    {
        break;
    }
    other.Item_SPAWN_DATAKEY = dk_spawn;
    other.Item_OBJ = object_index;
    other.Item_VER = ver;
    other.Item_ITEM_ID = ITEM_ID;
    state = 0;
    break;
}
