var _can_reach_Midoro_area = 0;
switch (global.Rando_RauruPass_VER)
{
    case 1:
        if (Rando_can_traverse_RauruPass() || Rando_can_traverse_RauruToMidoroCave() || Rando_can_traverse_JUMPCave())
        {
            _can_reach_Midoro_area = 1;
        }
        break;
    case 2:
        if (Rando_can_traverse_RauruPass() || Rando_can_traverse_RauruToMidoroCave() || Rando_can_traverse_JUMPCave())
        {
            _can_reach_Midoro_area = 1;
        }
        break;
    case 3:
        if (Rando_can_traverse_RauruPass() || Rando_can_traverse_JUMPCave())
        {
            _can_reach_Midoro_area = 1;
        }
        break;
}
if (_can_reach_Midoro_area)
{
    if (Rando_can_traverse_Saria_town() && Rando_can_cross_SariaBridge())
    {
        return 1;
    }
    if (Rando_is_attainable("_HAMMER") && Rando_can_get_from_RoyalCemeteryToZ1Area() && Rando_can_traverse_DeathMtn())
    {
        return 1;
    }
}
if (Rando_is_attainable("_FIRE") || (Rando_is_attainable("_RAFT") && Rando_can_traverse_NIslMtnPass()))
{
    if (Rando_is_attainable("_HAMMER") && Rando_can_traverse_Saria_town() && Rando_can_cross_SariaBridge())
    {
        return 1;
    }
    if (Rando_can_traverse_Mido_town() && Rando_can_fast_travel_MidoToSaria() && Rando_can_traverse_Saria_town() && Rando_can_cross_SariaBridge())
    {
        return 1;
    }
    if (Rando_can_get_from_RoyalCemeteryToZ1Area() && Rando_can_traverse_DeathMtn())
    {
        return 1;
    }
}
return 0;
