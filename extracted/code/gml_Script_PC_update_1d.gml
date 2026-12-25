if (hspd & 128)
{
    hspd_dir = -1;
}
else if (hspd)
{
    hspd_dir = 1;
}
if (vspd & 128)
{
    vspd_dir = -1;
}
else if (vspd)
{
    vspd_dir = 1;
}
PC_update_1c();
if (cs & 3)
{
    hspd = 0;
}
