if (ds_list_find_index(g.dl_solid_inst, argument0))
{
    exit;
}
var _COUNT = ds_list_size(g.dl_solid_inst);
for (var _i = 0; _i < _COUNT; _i++)
{
    if (is_undefined(ds_list_find_value(g.dl_solid_inst, _i)) || !instance_exists(ds_list_find_value(g.dl_solid_inst, _i)) || !ds_list_find_value(g.dl_solid_inst, _i).state)
    {
        ds_list_set(g.dl_solid_inst, _i, argument0);
        exit;
    }
}
ds_list_add(g.dl_solid_inst, argument0);
