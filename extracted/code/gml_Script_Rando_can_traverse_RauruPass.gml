switch (global.Rando_RauruPass_VER)
{
    case 1:
        if (Rando_is_attainable("_HAMMER"))
        {
            return 1;
        }
        break;
    case 2:
        if (Rando_is_attainable("_FLUTE"))
        {
            return 1;
        }
        break;
    case 3:
        if (Rando_is_attainable("_GLOVE", "_BRACELET"))
        {
            return 1;
        }
        break;
}
return 0;
