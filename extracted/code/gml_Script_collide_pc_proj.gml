for (var _i = 5; _i >= 0; _i--)
{
    with (ds_list_find_value(g.go_mgr.dl_goc2, _i))
    {
        if (state != state_NORMAL)
        {
            continue;
        }
        if (argument_count > 4 && argument[4])
        {
            if (rectInCirc(argument[0], argument[1], argument[4], BodyHB_xl, BodyHB_yt, BodyHB_w, BodyHB_h))
            {
                return id;
            }
        }
        else if (rectInRect(argument[0], argument[1], argument[2], argument[3], BodyHB_xl, BodyHB_yt, BodyHB_w, BodyHB_h))
        {
            return id;
        }
    }
}
return 0;
