if (!can_draw)
{
    exit;
}
can_draw = 0;
pal_swap_set(global.palette_image, FIRE_PI);
var _i = ds_grid_width(dg_Burnable) - 1;
while (_i >= 0)
{
    if (!ds_grid_get(dg_Burnable, _i, 4))
    {
    }
    else
    {
        ds_grid_set(dg_Burnable, _i, 4, 0);
        depth = ds_grid_get(dg_Burnable, _i, 1) - 1;
        var _spr;
        if (ds_grid_get(dg_Burnable, _i, 2) >= SMALL_SPR_CUE)
        {
            _spr = ds_grid_get(dg_Burnable, _i, 7);
        }
        else
        {
            _spr = FIRE_SPR3;
        }
        var _x = ds_grid_get(dg_Burnable, _i, 5);
        var _y = ds_grid_get(dg_Burnable, _i, 6) - ((sprite_get_height(_spr) - 8) >> 1);
        draw_sprite_(_spr, 0, _x, _y, FIRE_PI, sign_(ds_grid_get(dg_Burnable, _i, 2) & 4));
    }
    _i--;
}
pal_swap_reset();
