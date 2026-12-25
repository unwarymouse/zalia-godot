if (!hspd_pushback)
{
    exit;
}
hspd = hspd_pushback;
if (argument0)
{
    if (hspd_pushback & 128)
    {
        hspd_pushback = (hspd_pushback + 1) & 255;
    }
    else
    {
        hspd_pushback = (hspd_pushback - 1) & 255;
    }
}
