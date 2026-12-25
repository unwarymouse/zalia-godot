var _exists = 0;
_exists = variable_instance_exists(id, "dl_BottleLiquid_SPRITES");
if (_exists)
{
    _exists = !is_undefined(dl_BottleLiquid_SPRITES);
}
if (_exists)
{
    _exists = ds_exists(dl_BottleLiquid_SPRITES, ds_type_list);
}
if (_exists)
{
    ds_list_destroy(dl_BottleLiquid_SPRITES);
}
if (_exists)
{
    dl_BottleLiquid_SPRITES = undefined;
}
_exists = variable_instance_exists(id, "dg_Ground");
if (_exists)
{
    _exists = !is_undefined(dg_Ground);
}
if (_exists)
{
    _exists = ds_exists(dg_Ground, ds_type_grid);
}
if (_exists)
{
    ds_grid_destroy(dg_Ground);
}
if (_exists)
{
    dg_Ground = undefined;
}
_exists = variable_instance_exists(id, "dl_ONEWAY_RC");
if (_exists)
{
    _exists = !is_undefined(dl_ONEWAY_RC);
}
if (_exists)
{
    _exists = ds_exists(dl_ONEWAY_RC, ds_type_list);
}
if (_exists)
{
    ds_list_destroy(dl_ONEWAY_RC);
}
if (_exists)
{
    dl_ONEWAY_RC = undefined;
}
