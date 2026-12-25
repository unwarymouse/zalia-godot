var _update_idx = -1;
with (g.go_mgr)
{
    if (uIdxSwap_gob + 1 && uIdxSwap_gob < 32)
    {
        _update_idx = uIdxSwap_gob;
        if (ds_list_find_value(dl_gob1, _update_idx) != -4 && instance_exists(ds_list_find_value(dl_gob1, _update_idx)))
        {
            ds_list_find_value(dl_gob1, _update_idx).update_idx = -1;
        }
    }
    else
    {
        _update_idx = available_update_idx_gob(32);
    }
}
if (_update_idx + 1 && _update_idx < 32)
{
    ds_list_set(g.go_mgr.dl_gob1, _update_idx, argument0);
}
else
{
    sdm("!!! WARNING. " + object_get_name(argument0.object_index) + " was NOT added to g.go_mgr.dl_gob1.");
}
g.go_mgr.uIdxSwap_gob = -1;
return _update_idx;
