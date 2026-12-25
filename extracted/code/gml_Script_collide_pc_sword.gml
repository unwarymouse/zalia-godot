with (global.pc)
{
    if (!SwordHB_collidable)
    {
        return 0;
    }
    PC_update_sword_hb();
    if (argument_count > 4 && argument[4])
    {
        return rectInCirc(argument[0], argument[1], argument[4], SwordHB_x, SwordHB_y, SwordHB_w, SwordHB_h);
    }
    else
    {
        return rectInRect(argument[0], argument[1], argument[2], argument[3], SwordHB_x, SwordHB_y, SwordHB_w, SwordHB_h);
    }
}
return 0;
