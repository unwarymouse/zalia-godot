var _i = CloudLayers_COUNT - 1;
while (_i >= 0)
{
    pal_swap_set(global.palette_image, ds_grid_get(dg_CloudLayers, _i, 7));
    var _x0 = ds_grid_get(dg_CloudLayers, _i, 2);
    var _y = ds_grid_get(dg_CloudLayers, _i, 3) + DRAW_YOFF;
    for (var _j = 0; _j < CloudSpr1_COUNT_X; _j++)
    {
        var _x = _x0 + (CloudSpr1_W * _j);
        if (wINw(_x - CloudSpr1_W_, CloudSpr1_W, viewXL(), viewW()))
        {
            draw_sprite_(CloudSpr1, 0, _x, _y);
        }
    }
    _i--;
}
pal_swap_reset();
