BVR_STBD = 1;
BVR_AFTR = 2;
BVR_CFRM = 3;
behavior = 0;
spawned_inst = -4;
var _CLM = xl >> 3;
var _ROW = yt >> 3;
IS_BREAK_BLOCK = is_in_grid(_CLM, _ROW, ds_grid_width(g.dg_RmTile_Break), ds_grid_height(g.dg_RmTile_Break)) && isVal(ds_grid_get(g.dg_RmTile_Break, _CLM, _ROW) & 255, 160, 168);
