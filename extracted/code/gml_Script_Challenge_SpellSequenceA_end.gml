var _exists = 0;
_exists = variable_instance_exists(id, "dl_spell_seq");
if (_exists)
{
    _exists = !is_undefined(dl_spell_seq);
}
if (_exists)
{
    _exists = ds_exists(dl_spell_seq, ds_type_list);
}
if (_exists)
{
    ds_list_destroy(dl_spell_seq);
}
if (_exists)
{
    dl_spell_seq = undefined;
}
