GO_update_cs();
if (hspd & 128)
{
    if (csRgtColliding() & 1)
    {
        cs |= 1;
    }
}
else if (csLftColliding() & 1)
{
    cs |= 2;
}
