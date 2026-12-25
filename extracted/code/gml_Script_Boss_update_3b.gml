if (counter & 127)
{
    if (counter & 128)
    {
        hspd = (8 * -argument0) & 255;
    }
    else
    {
        hspd = (8 * argument0) & 255;
    }
    counter = (counter - (g.counter1 & 1)) & 255;
    return 1;
}
return 0;
