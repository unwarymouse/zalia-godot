if (!can_draw_self)
{
    exit;
}
var _IDX = (g.counter1 >> 2) & 3;
var _c1 = 0;
var _Y = spawn_yt;
var _rows = 0;
pal_swap_set(global.palette_image, ds_grid_get(p.dg_PI_SEQ, dg_PI_SEQ_IDX, _IDX));
for (var _i = 0; _i < BARRIER_COUNT; _i++)
{
    if (!ds_grid_get(dg_barrier, _i + 1, 3))
    {
        continue;
    }
    if (ds_grid_get(dg_barrier, _i + 1, 0) == 3)
    {
        continue;
    }
    ds_grid_set(dg_barrier, _i + 1, 3, 0);
    _c1 = Anim_VER && ds_grid_get(dg_barrier, _i + 1, 0) < 2;
    var _x1 = spawn_xl + ((BARRIER_W + BARRIER_PAD) * _i);
    _rows = ds_grid_get(dg_barrier, _i + 1, 2);
    _rows += _c1;
    var _j = _rows - 1;
    while (_j >= 0)
    {
        var _k = (BARRIER_W >> 3) - 1;
        while (_k >= 0)
        {
            var _x = _x1;
            _x += (_k << 3);
            if (Anim_VER)
            {
            }
            var _y = _Y + (_j << 3);
            if (_c1)
            {
                var _dir;
                if (Anim_VER == 2)
                {
                    _dir = sign_(_k & 1);
                }
                else
                {
                    _dir = -1;
                }
                _y += -((_dir == 1) << 3);
                _y += (Anim_yoff * _dir);
            }
            draw_sprite_(ds_list_find_value(dl_sprites, _j & 1), 0, _x, _y, -1, xScale, yScale);
            _k--;
        }
        _j--;
    }
}
pal_swap_reset();
var _Y1 = spawn_yt - 8;
var _Y2 = _Y1 + ((ROWS_DEF + 2) << 3);
var _pi = global.PI_BGR2;
for (var _i = 0; _i < BARRIER_COUNT; _i++)
{
    var _x = spawn_xl + ((BARRIER_W + BARRIER_PAD) * _i);
    _x += 8;
    draw_sprite_(g.Block2_SPR1, 0, _x, _Y1, _pi);
    draw_sprite_(g.Block2_SPR1, 0, _x, _Y2, _pi);
}
_Y = spawn_yt - 8;
var _spr = CRYSTAL_SPR_1B;
for (var _i = 0; _i < BARRIER_COUNT; _i++)
{
    if (ds_grid_get(dg_barrier, _i + 1, 0) && f.crystals & (1 << _i))
    {
        _spr = CRYSTAL_SPR_1A;
    }
    else
    {
        _spr = CRYSTAL_SPR_1B;
    }
    if (_spr == CRYSTAL_SPR_1A)
    {
        _pi = ds_grid_get(p.dg_PI_SEQ, 0, (g.counter1 >> 1) & 3);
    }
    else
    {
        _pi = global.PI_GUI1;
    }
    var _x = spawn_xl + ((BARRIER_W + BARRIER_PAD) * _i);
    _x += 8;
    var _y = _Y;
    draw_sprite_(_spr, 0, _x, _y, _pi);
}
