var _exists = 0;
if (object_index == Kakusu003)
{
    _exists = variable_instance_exists(id, "dg_sequence");
    if (_exists)
    {
        _exists = !is_undefined(dg_sequence);
    }
    if (_exists)
    {
        _exists = ds_exists(dg_sequence, ds_type_grid);
    }
    if (_exists)
    {
        ds_grid_destroy(dg_sequence);
    }
    if (_exists)
    {
        dg_sequence = undefined;
    }
}
switch (object_index)
{
    case Kakusu005:
        _exists = variable_instance_exists(id, "dl_BreakTile_rc");
        if (_exists)
        {
            _exists = !is_undefined(dl_BreakTile_rc);
        }
        if (_exists)
        {
            _exists = ds_exists(dl_BreakTile_rc, ds_type_list);
        }
        if (_exists)
        {
            ds_list_destroy(dl_BreakTile_rc);
        }
        if (_exists)
        {
            dl_BreakTile_rc = undefined;
        }
        break;
    case Kakusu011:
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
        break;
}
