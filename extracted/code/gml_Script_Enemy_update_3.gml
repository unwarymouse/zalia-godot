if (vspd < 128 && cs & 4)
{
    solid_clip_correction(vspd && vspd < 128);
    vspd = 0;
    exit;
}
if (vspd & 128 || !(cs & 4))
{
    if (vspd & 128 && cs & 8)
    {
        vspd = 0;
    }
    updateY();
}
