if (g.counter1 & 64)
{
    hspd = -hspd_SWAY & 255;
}
else
{
    hspd = hspd_SWAY & 255;
}
hspd_impel = byte_dir(hspd);
