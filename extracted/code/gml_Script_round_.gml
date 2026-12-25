if (abs(argument0 % 1) == 0.5)
{
    if (argument0 > 0)
    {
        return ceil(argument0);
    }
    else
    {
        return floor(argument0);
    }
}
return round(argument0);
