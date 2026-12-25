if (surface_exists(ds_grid_get(dg_terrain_surf, current_terrain_surf_idx, 0)))
{
    var _SURF = ds_grid_get(dg_terrain_surf, current_terrain_surf_idx, 0);
    var _XL = ds_grid_get(dg_terrain_surf, current_terrain_surf_idx, 1);
    var _YT = ds_grid_get(dg_terrain_surf, current_terrain_surf_idx, 2);
    var _W = ds_grid_get(dg_terrain_surf, current_terrain_surf_idx, 3);
    var _H = ds_grid_get(dg_terrain_surf, current_terrain_surf_idx, 4);
    var _SURF_XL = ds_grid_get(dg_terrain_surf, current_terrain_surf_idx, 5);
    var _SURF_YT = ds_grid_get(dg_terrain_surf, current_terrain_surf_idx, 6);
    draw_surface_part(_SURF, _SURF_XL, _SURF_YT, _W, _H, _XL, _YT);
}
