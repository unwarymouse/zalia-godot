argument0 = 1 << clamp(argument0, 0, 5);
if (!(g.counter1 & (argument0 - 1)))
{
    return sign_(g.counter1 & (argument0 << 2));
}
return 0;
