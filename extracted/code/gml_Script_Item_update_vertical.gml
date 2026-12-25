if (ITEM_TYPE != "_RFAIRY")
{
    if (cs & 4)
    {
        solid_clip_correction(vspd && vspd < 128);
        if (ITEM_TYPE != "_PBAG" && vspd >= 14)
        {
            if (vspd >= 48)
            {
                vspd = 240;
            }
            else
            {
                vspd = 247;
            }
            set_xy(id, x, y - 1);
        }
        else
        {
            vspd = 255;
        }
    }
    vspd = (vspd + 1) & 255;
}
updateY();
