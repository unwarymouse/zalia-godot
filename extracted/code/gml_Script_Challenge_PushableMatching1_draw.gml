if (Door_state)
{
    pal_swap_set(global.palette_image, Blocks_PI);
    var _C1 = Door_state == 1 || Door_timer >= DRAW_CUE1;
    for (var _i = 0; _i < Door_Blocks_COUNT; _i++)
    {
        var _x = Door_XL;
        var _y = Door_YT + (_i << 4);
        _x += 8;
        _y += 8;
        if (_C1)
        {
            draw_sprite_(Blocks_SPR, 0, _x, _y);
        }
        if (Door_state == 2)
        {
            var _spr;
            if (inRange(Door_timer, 8, 23))
            {
                _spr = 380;
            }
            else
            {
                _spr = 378;
            }
            draw_sprite_(_spr, 0, _x, _y, global.PI_MOB_ORG);
        }
    }
    pal_swap_reset();
}
if (g.can_draw_hb)
{
    var _SIZE = 16;
    var _i = ds_grid_width(dg_Switches) - 1;
    while (_i >= 0)
    {
        var _x = ds_grid_get(dg_Switches, _i, 0);
        var _y = ds_grid_get(dg_Switches, _i, 1) - _SIZE;
        draw_rect_(4235519, _x, _y, _SIZE, _SIZE, 1, 1);
        _i--;
    }
}
