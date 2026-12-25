if (!is_talking && hspd && !(g.counter1 & (8 << (abs8b(hspd) < 16))))
{
    return 1;
}
return 0;
