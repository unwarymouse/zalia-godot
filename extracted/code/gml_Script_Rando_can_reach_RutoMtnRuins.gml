if (Rando_is_qual_location("_Ruto"))
{
    if (Rando_can_traverse_Ruto_town() && Rando_is_attainable("_JUMP") && Rando_is_attainable("_STABDOWN", "_FAIRY"))
    {
        if (ItemLocations_DARKROOM_DIFFICULTY >= 1 || Rando_is_attainable("_CANDLE", "_FIRE"))
        {
            return 1;
        }
    }
}
return 0;
