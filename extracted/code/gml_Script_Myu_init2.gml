init_vars_Bot();
ds_list_set(dl_sprites, 1, 231);
ds_list_set(dl_sprites, 0, 230);
GO_init_palidx(global.PI_MOB_BLU);
abilities |= 2;
if (g.area_name == "_PalcC_" || g.area_name == "_PalcD_" || g.area_name == "_PalcE_" || g.area_name == "_PalcF_")
{
    XP_IDX = 5;
    xp = ds_list_find_value(g.dl_XP, XP_IDX);
}
if (g.area_name == "_PalcG_" || g.area_name == "_PalcH_")
{
    ATTACK_LEVEL = 4;
    attack_level = ATTACK_LEVEL;
    HP_IDX = 13;
    hp = ds_list_find_value(g.dl_HP, HP_IDX);
    XP_IDX = 10;
    xp = ds_list_find_value(g.dl_XP, XP_IDX);
}
if (global.EnemyRando_enabled && val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Enemy_Method")) && !is_undefined(dk_spawn) && !is_undefined(ds_map_find_value(g.dm_spawn, dk_spawn + "_obj_idx")) && !is_undefined(ds_map_find_value(g.dm_spawn, dk_spawn + "_Version")) && (object_get_name(object_index) + hex_str(ver)) != (object_get_name(ds_map_find_value(g.dm_spawn, dk_spawn + "_obj_idx")) + hex_str(ds_map_find_value(g.dm_spawn, dk_spawn + "_Version"))) && x >= 0 && x < g.rm_w && y >= 0 && y < g.rm_h)
{
    var _CLM = x >> 3;
    var _ROW = find_row_solid(1, _CLM, y >> 3, 1, 255, y >> 3) - 1;
    if (ds_grid_get(g.dg_RmTile_Liquid, _CLM, _ROW))
    {
        state = 0;
    }
}
