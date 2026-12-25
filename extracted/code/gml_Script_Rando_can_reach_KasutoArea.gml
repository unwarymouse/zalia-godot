if (Rando_can_reach_East())
{
    if (Rando_is_attainable("_FLUTE"))
    {
        return 1;
    }
    if (Rando_are_attainable("_BRACELET", "_BOOTS"))
    {
        return 1;
    }
}
return 0;
