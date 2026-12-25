if (!ROTATION_USE)
{
    exit;
}
if (hspd && rotation & 1)
{
    rotation += (byte_dir(hspd) * sign_(ds_grid_get(dg_cling, 0, 0) & 8));
    exit;
}
if (vspd && !(rotation & 1))
{
    rotation += (byte_dir(vspd) * sign_(ds_grid_get(dg_cling, 0, 0) & 1));
    exit;
}
