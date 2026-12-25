if (ds_list_find_value(g.dl_RandomOG, 2) & 3)
{
    if (x >= arena_x)
    {
        hspd = 232;
    }
    else
    {
        hspd = 24;
    }
}
else
{
    hspd = 0;
}
vspd = 252;
ogr = 1;
down_held = 0;
