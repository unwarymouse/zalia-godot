var _exists = 0;
_exists = variable_instance_exists(id, "dl_sprites");
if (_exists)
{
    _exists = !is_undefined(dl_sprites);
}
if (_exists)
{
    _exists = ds_exists(dl_sprites, ds_type_list);
}
if (_exists)
{
    ds_list_destroy(dl_sprites);
}
if (_exists)
{
    dl_sprites = undefined;
}
_exists = variable_instance_exists(id, "dl_ATTACK_DAMAGE");
if (_exists)
{
    _exists = !is_undefined(dl_ATTACK_DAMAGE);
}
if (_exists)
{
    _exists = ds_exists(dl_ATTACK_DAMAGE, ds_type_list);
}
if (_exists)
{
    ds_list_destroy(dl_ATTACK_DAMAGE);
}
if (_exists)
{
    dl_ATTACK_DAMAGE = undefined;
}
_exists = variable_instance_exists(id, "dl_UwU_");
if (_exists)
{
    _exists = !is_undefined(dl_UwU_);
}
if (_exists)
{
    _exists = ds_exists(dl_UwU_, ds_type_list);
}
if (_exists)
{
    ds_list_destroy(dl_UwU_);
}
if (_exists)
{
    dl_UwU_ = undefined;
}
_exists = variable_instance_exists(id, "Disguise_dl_behaviors");
if (_exists)
{
    _exists = !is_undefined(Disguise_dl_behaviors);
}
if (_exists)
{
    _exists = ds_exists(Disguise_dl_behaviors, ds_type_list);
}
if (_exists)
{
    ds_list_destroy(Disguise_dl_behaviors);
}
if (_exists)
{
    Disguise_dl_behaviors = undefined;
}
_exists = variable_instance_exists(id, "dm_skins");
if (_exists)
{
    _exists = !is_undefined(dm_skins);
}
if (_exists)
{
    _exists = ds_exists(dm_skins, ds_type_map);
}
if (_exists)
{
    ds_map_destroy(dm_skins);
}
if (_exists)
{
    dm_skins = undefined;
}
_exists = variable_instance_exists(id, "dg_Cucco_rage");
if (_exists)
{
    _exists = !is_undefined(dg_Cucco_rage);
}
if (_exists)
{
    _exists = ds_exists(dg_Cucco_rage, ds_type_grid);
}
if (_exists)
{
    ds_grid_destroy(dg_Cucco_rage);
}
if (_exists)
{
    dg_Cucco_rage = undefined;
}
_exists = variable_instance_exists(id, "dg_ShieldHB");
if (_exists)
{
    _exists = !is_undefined(dg_ShieldHB);
}
if (_exists)
{
    _exists = ds_exists(dg_ShieldHB, ds_type_grid);
}
if (_exists)
{
    ds_grid_destroy(dg_ShieldHB);
}
if (_exists)
{
    dg_ShieldHB = undefined;
}
_exists = variable_instance_exists(id, "dg_Cucco_DISGUISE_SPRITES");
if (_exists)
{
    _exists = !is_undefined(dg_Cucco_DISGUISE_SPRITES);
}
if (_exists)
{
    _exists = ds_exists(dg_Cucco_DISGUISE_SPRITES, ds_type_grid);
}
if (_exists)
{
    ds_grid_destroy(dg_Cucco_DISGUISE_SPRITES);
}
if (_exists)
{
    dg_Cucco_DISGUISE_SPRITES = undefined;
}
_exists = variable_instance_exists(id, "dg_UwU_");
if (_exists)
{
    _exists = !is_undefined(dg_UwU_);
}
if (_exists)
{
    _exists = ds_exists(dg_UwU_, ds_type_grid);
}
if (_exists)
{
    ds_grid_destroy(dg_UwU_);
}
if (_exists)
{
    dg_UwU_ = undefined;
}
