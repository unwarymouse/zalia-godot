var _idx = -1;
if (is_ancestor(object_index, 23))
{
    _idx = ds_list_find_index(g.go_mgr.dl_gob1, id);
    if (_idx != -1)
    {
        ds_list_set(g.go_mgr.dl_gob1, _idx, -4);
    }
}
else if (is_ancestor(object_index, 229))
{
    _idx = ds_list_find_index(g.go_mgr.dl_goc1, id);
    if (_idx != -1)
    {
        ds_list_set(g.go_mgr.dl_goc1, _idx, -4);
    }
}
else if (is_ancestor(object_index, 116))
{
    _idx = ds_list_find_index(g.go_mgr.dl_gob2, id);
    if (_idx != -1)
    {
        ds_list_delete(g.go_mgr.dl_gob2, _idx);
    }
}
if (!is_undefined(SpawnByStab_inst) && instance_exists(SpawnByStab_inst) && is_ancestor(object_index, 22) && !is_ancestor(object_index, 134))
{
    with (SpawnByStab_inst)
    {
        state = 0;
        if (g.mod_destroy_go_on_death)
        {
            GO_destroy_1a();
        }
    }
}
instance_destroy();
