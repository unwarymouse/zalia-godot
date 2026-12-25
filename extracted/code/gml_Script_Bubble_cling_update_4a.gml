if (!ROTATION_USE)
{
    exit;
}
if (hspd)
{
    rotation += ((rotation & 1) * -byte_dir(hspd));
}
else
{
    rotation += (!(rotation & 1) * -byte_dir(vspd));
}
rotation &= 3;
