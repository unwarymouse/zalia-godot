with (Zelda)
{
    other.depth = depth - 1;
}
var _i = ds_grid_width(dg_triforce) - 1;
while (_i >= 0)
{
    draw_sprite_(ds_grid_get(dg_triforce, _i, 0), 0, ds_grid_get(dg_triforce, _i, 1), ds_grid_get(dg_triforce, _i, 2), p.triforce_pi);
    _i--;
}
