with (global.pc)
{
    if (!argument1)
    {
        exit;
    }
    if (argument0 < x && cs & 1)
    {
        exit;
    }
    if (argument0 >= x && cs & 2)
    {
        exit;
    }
    hspd = abs8b(argument1) * sign_(x - argument0);
    hspd &= 255;
}
