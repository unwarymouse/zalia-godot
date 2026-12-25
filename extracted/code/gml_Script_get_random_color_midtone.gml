if (argument0)
{
    return ds_list_find_value(p.dl_colors_m, irandom(ds_list_size(p.dl_colors_m) - 1));
}
else
{
    return irandom(16777215);
}
