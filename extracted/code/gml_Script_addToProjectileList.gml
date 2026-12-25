var _uIdx = -1;
if (g.go_mgr.uIdxSwap_goc + 1 && g.go_mgr.uIdxSwap_goc < 32)
{
    _uIdx = g.go_mgr.uIdxSwap_goc;
    if (ds_list_find_value(g.go_mgr.dl_goc1, _uIdx) != -4 && ds_list_find_value(g.go_mgr.dl_goc1, _uIdx) > 0 && !instance_exists(ds_list_find_value(g.go_mgr.dl_goc1, _i)) && is_ancestor(ds_list_find_value(g.go_mgr.dl_goc1, _uIdx).object_index, 229))
    {
        ds_list_find_value(g.go_mgr.dl_goc1, _uIdx).update_idx = -1;
    }
}
else
{
    _uIdx = avail_uidx_goc(32);
}
if (_uIdx + 1 && _uIdx < 32)
{
    ds_list_set(g.go_mgr.dl_goc1, _uIdx, argument0);
}
g.go_mgr.uIdxSwap_goc = -1;
return _uIdx;
