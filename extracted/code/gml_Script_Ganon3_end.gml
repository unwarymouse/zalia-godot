var _exists = 0;
_exists = variable_instance_exists(id, "dg_SPRITES");
if (_exists)
{
    _exists = !is_undefined(dg_SPRITES);
}
if (_exists)
{
    _exists = ds_exists(dg_SPRITES, ds_type_grid);
}
if (_exists)
{
    ds_grid_destroy(dg_SPRITES);
}
if (_exists)
{
    dg_SPRITES = undefined;
}
_exists = variable_instance_exists(id, "dg_Skull_SPEED");
if (_exists)
{
    _exists = !is_undefined(dg_Skull_SPEED);
}
if (_exists)
{
    _exists = ds_exists(dg_Skull_SPEED, ds_type_grid);
}
if (_exists)
{
    ds_grid_destroy(dg_Skull_SPEED);
}
if (_exists)
{
    dg_Skull_SPEED = undefined;
}
_exists = variable_instance_exists(id, "dg_fire");
if (_exists)
{
    _exists = !is_undefined(dg_fire);
}
if (_exists)
{
    _exists = ds_exists(dg_fire, ds_type_grid);
}
if (_exists)
{
    ds_grid_destroy(dg_fire);
}
if (_exists)
{
    dg_fire = undefined;
}
_exists = variable_instance_exists(id, "dg_ProjRain");
if (_exists)
{
    _exists = !is_undefined(dg_ProjRain);
}
if (_exists)
{
    _exists = ds_exists(dg_ProjRain, ds_type_grid);
}
if (_exists)
{
    ds_grid_destroy(dg_ProjRain);
}
if (_exists)
{
    dg_ProjRain = undefined;
}
_exists = variable_instance_exists(id, "dg_AttackChoices");
if (_exists)
{
    _exists = !is_undefined(dg_AttackChoices);
}
if (_exists)
{
    _exists = ds_exists(dg_AttackChoices, ds_type_grid);
}
if (_exists)
{
    ds_grid_destroy(dg_AttackChoices);
}
if (_exists)
{
    dg_AttackChoices = undefined;
}
_exists = variable_instance_exists(id, "dg_AttackRounds");
if (_exists)
{
    _exists = !is_undefined(dg_AttackRounds);
}
if (_exists)
{
    _exists = ds_exists(dg_AttackRounds, ds_type_grid);
}
if (_exists)
{
    ds_grid_destroy(dg_AttackRounds);
}
if (_exists)
{
    dg_AttackRounds = undefined;
}
