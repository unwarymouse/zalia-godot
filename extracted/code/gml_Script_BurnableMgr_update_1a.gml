with (g.burnable_mgr)
{
    var _CLM = argument[0];
    var _ROW = argument[1];
    var _DATA = ds_grid_get(dg_RmTile_Burnable, _CLM, _ROW);
    if (!_DATA)
    {
        return 0;
    }
    ds_grid_set(dg_RmTile_Burnable, _CLM, _ROW, 0);
    var _USE_BIG_SPRITE = 0;
    if (argument_count > 2)
    {
        _USE_BIG_SPRITE = argument[2];
    }
    var _IDX = ds_grid_width(dg_Burnable);
    ds_grid_resize(dg_Burnable, _IDX + 1, ds_grid_height(dg_Burnable));
    ds_grid_set(dg_Burnable, _IDX, 0, _DATA & 255);
    ds_grid_set(dg_Burnable, _IDX, 1, ds_list_find_value(g.dl_TILE_DEPTHS, (_DATA >> 8) & 255));
    ds_grid_set(dg_Burnable, _IDX, 2, Burnable_DUR1);
    ds_grid_set(dg_Burnable, _IDX, 2, ds_grid_get(dg_Burnable, _IDX, 2) + (irandom(Burnable_DUR2) * sign_(irandom(1))));
    ds_grid_set(dg_Burnable, _IDX, 3, irandom(Burnable_DUR3) + Burnable_DUR2);
    ds_grid_set(dg_Burnable, _IDX, 4, 0);
    ds_grid_set(dg_Burnable, _IDX, 5, (_CLM << 3) + 4);
    ds_grid_set(dg_Burnable, _IDX, 5, ds_grid_get(dg_Burnable, _IDX, 5) + (irandom(1) * sign_(irandom(1))));
    ds_grid_set(dg_Burnable, _IDX, 6, (_ROW << 3) + 4);
    ds_grid_set(dg_Burnable, _IDX, 6, ds_grid_get(dg_Burnable, _IDX, 6) + (irandom(1) * sign_(irandom(1))));
    if (!irandom(3) || _USE_BIG_SPRITE)
    {
        ds_grid_set(dg_Burnable, _IDX, 7, FIRE_SPR1);
    }
    else
    {
        ds_grid_set(dg_Burnable, _IDX, 7, FIRE_SPR2);
    }
    aud_play_fire(1);
}
return 1;
