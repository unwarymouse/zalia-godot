switch (argument0)
{
    case "_Rauru_Spell":
        return 1;
        break;
    case "_Ruto_Spell":
        if (f.items & 262144)
        {
            return 1;
        }
        break;
    case "_Saria_Spell":
        if (f.items & 131072)
        {
            return 1;
        }
        break;
    case "_Mido_Spell":
        if (f.items & 524288)
        {
            return 1;
        }
        break;
    case "_Nabooru_Spell":
        var _TOWN_NAME = val(ds_map_find_value(g.dm_town, "_Town_Name" + hex_str(argument0)), "_Nabooru");
        return val(ds_map_find_value(f.dm_quests, _TOWN_NAME + "_Quest" + "_Complete"));
        break;
    case "_Darunia_Spell":
        if (f.items & 1048576)
        {
            return 1;
        }
        break;
    case "_NewKasuto_Spell":
        return 1;
        break;
    case "_OldKasuto_Spell":
        return 1;
        break;
    case "_Bulblin_Spell":
        return 1;
        break;
    case "_Saria_Bridge":
        if (f.items & 65536)
        {
            return 1;
        }
        break;
    case "_NewKasuto_Container":
        switch (g.mod_QuestNewKasuto)
        {
            case 0:
                return cont_cnt_mp() >= (f.CONT_MAX_MP - 1);
                break;
            case 1:
                return 1;
                break;
        }
        break;
}
return 0;
