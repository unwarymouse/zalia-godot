var _exists = 0;
_exists = variable_instance_exists(id, "dg_Positions");
if (_exists)
{
    _exists = !is_undefined(dg_Positions);
}
if (_exists)
{
    _exists = ds_exists(dg_Positions, ds_type_grid);
}
if (_exists)
{
    ds_grid_destroy(dg_Positions);
}
if (_exists)
{
    dg_Positions = undefined;
}
_exists = variable_instance_exists(id, "dg_Form3_SPRITES");
if (_exists)
{
    _exists = !is_undefined(dg_Form3_SPRITES);
}
if (_exists)
{
    _exists = ds_exists(dg_Form3_SPRITES, ds_type_grid);
}
if (_exists)
{
    ds_grid_destroy(dg_Form3_SPRITES);
}
if (_exists)
{
    dg_Form3_SPRITES = undefined;
}
