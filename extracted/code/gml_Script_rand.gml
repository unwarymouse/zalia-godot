if (update_idx >= 0 && update_idx < (g.dl_RandomOG_SIZE - 1))
{
    return ds_list_find_value(g.dl_RandomOG, 1 + update_idx);
}
return irandom(255);
