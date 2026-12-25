if (!argument0 && !argument1 && !argument2)
{
    argument0 = 1;
    argument1 = 1;
    argument2 = 1;
}
f.xpNext = 9999;
if (argument2 && f.xpNext >= get_xp_next(2))
{
    f.xpNext = get_xp_next(2);
}
if (argument1 && f.xpNext >= get_xp_next(1))
{
    f.xpNext = get_xp_next(1);
}
if (argument0 && f.xpNext >= get_xp_next(0))
{
    f.xpNext = get_xp_next(0);
}
