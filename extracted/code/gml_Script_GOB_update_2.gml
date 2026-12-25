GO_update_cam_vars();
if (GOB_is_out_of_bounds_y(id))
{
    if (is_ancestor(object_index, 151))
    {
        state = 0;
    }
    else
    {
        GOB_despawn(id);
    }
}
else if (ocsHV1(id))
{
    update_EF11();
    GOB_update_2a();
}
else
{
    cs &= 15;
    GOB_update_2b();
}
