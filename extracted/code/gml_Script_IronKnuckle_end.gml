var _exists = 0;
_exists = variable_instance_exists(id, "dl_Arm_SPRITES");
if (_exists)
{
    _exists = !is_undefined(dl_Arm_SPRITES);
}
if (_exists)
{
    _exists = ds_exists(dl_Arm_SPRITES, ds_type_list);
}
if (_exists)
{
    ds_list_destroy(dl_Arm_SPRITES);
}
if (_exists)
{
    dl_Arm_SPRITES = undefined;
}
_exists = variable_instance_exists(id, "dg_Arm_XOFF");
if (_exists)
{
    _exists = !is_undefined(dg_Arm_XOFF);
}
if (_exists)
{
    _exists = ds_exists(dg_Arm_XOFF, ds_type_grid);
}
if (_exists)
{
    ds_grid_destroy(dg_Arm_XOFF);
}
if (_exists)
{
    dg_Arm_XOFF = undefined;
}
