if (!g.rm_brightness && HIDDEN_TYPE == 1)
{
    exit;
}
var _pi;
if (rm_pal_qual_lit())
{
    _pi = palidx + p.PI_LIT1;
}
else
{
    _pi = palidx + p.PI_DRK1;
}
for (var _i = 0; _i < PLATFORMS; _i++)
{
    var _x = ds_grid_get(dg_platform, _i, 2) << 3;
    var _y = ds_grid_get(dg_platform, _i, 3) << 3;
    var _w = ds_grid_get(dg_platform, _i, 4) << 3;
    var _h = ds_grid_get(dg_platform, _i, 5) << 3;
    if (!rectInView(_x, _y, _w, _h))
    {
        continue;
    }
    switch (ds_grid_get(dg_platform, _i, 0))
    {
        case State_SLEEP:
            break;
        case State_TELL:
            if (!(ds_grid_get(dg_platform, _i, 1) & 4))
            {
                break;
            }
            if (isVal(ds_grid_get(dg_platform, _i, 1), 5, 6))
            {
                var _spr = SPR_PLAT_1B;
            }
            else
            {
                var _spr = SPR_PLAT_1C;
            }
            break;
        case State_ANIM_IN:
            var _spr = 0;
            if (ds_grid_get(dg_platform, _i, 1) < 12)
            {
                _spr = SPR_PLAT_1C;
            }
            if (ds_grid_get(dg_platform, _i, 1) < 9)
            {
                _spr = SPR_PLAT_1B;
            }
            if (ds_grid_get(dg_platform, _i, 1) < 4)
            {
                _spr = SPR_PLAT_1A;
            }
            if (_spr)
            {
                var _count = ds_grid_get(dg_platform, _i, 4) >> 1;
                for (var _j = 0; _j < _count; _j++)
                {
                    draw_sprite_(_spr, 0, _x + (_j << 4), _y, _pi);
                }
            }
            break;
        case State_FULL:
            var _spr;
            if (ds_grid_get(dg_platform, _i, 1) >= 64 || ds_grid_get(dg_platform, _i, 1) & 8)
            {
                _spr = SPR_PLAT_1A;
            }
            else
            {
                _spr = SPR_PLAT_1B;
            }
            var _count = ds_grid_get(dg_platform, _i, 4) >> 1;
            for (var _j = 0; _j < _count; _j++)
            {
                draw_sprite_(_spr, 0, _x + (_j << 4), _y, _pi);
            }
            break;
        case State_ANIM_OUT:
            var _spr = 0;
            if (ds_grid_get(dg_platform, _i, 1) > (DUR_ANIM - 14))
            {
                _spr = SPR_PLAT_1C;
            }
            if (ds_grid_get(dg_platform, _i, 1) > (DUR_ANIM - 12))
            {
                _spr = SPR_PLAT_1B;
            }
            if (ds_grid_get(dg_platform, _i, 1) > (DUR_ANIM - 6))
            {
                _spr = SPR_PLAT_1A;
            }
            if (_spr)
            {
                var _count = ds_grid_get(dg_platform, _i, 4) >> 1;
                for (var _j = 0; _j < _count; _j++)
                {
                    draw_sprite_(_spr, 0, _x + (_j << 4), _y, _pi);
                }
            }
            break;
    }
}
