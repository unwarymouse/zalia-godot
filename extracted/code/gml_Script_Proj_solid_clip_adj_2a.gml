set_xy(id, x, ((yt >> 3) << 3) + hh_);
var _Y_OFF = hh_ - 1;
if (collisionProjCS(0, _Y_OFF))
{
    if (argument0)
    {
        set_xy(id, x, y - 8);
    }
    else if (is_in_grid(x >> 3, (y + _Y_OFF) >> 3, ds_grid_width(g.dg_RmTile_Break), ds_grid_height(g.dg_RmTile_Break)) && !isVal(ds_grid_get(g.dg_RmTile_Break, x >> 3, (y + _Y_OFF) >> 3) & 255, 160, 168))
    {
        set_xy(id, x, y - 8);
    }
}
