if (!can_draw_self)
{
    exit;
}
var i = ds_grid_width(dg_arrows) - 1;
while (i >= 0)
{
    var _spr;
    if ((i % (ARROW_CNT >> 2)) == arrow_lit_idx)
    {
        _spr = ARROW_SPR_A2;
    }
    else
    {
        _spr = ARROW_SPR_A1;
    }
    var _x = ds_grid_get(dg_arrows, i, 1);
    var _y = ds_grid_get(dg_arrows, i, 2);
    var _rot = ((i div (ARROW_CNT >> 2)) & 3) * 90;
    if (path_dir)
    {
        _rot = (_rot + 180) % 360;
    }
    draw_sprite_(_spr, 0, _x, _y, palidx, 1, 1, 16777215, 1, _rot);
    i--;
}
i = ds_grid_width(dg_arrows) - 1;
while (i >= 0)
{
    i--;
}
if (!g.DevTools_state)
{
    exit;
}
if (!g.can_draw_cs)
{
    exit;
}
depth = -264;
i = ds_grid_width(dg_a) - 1;
while (i >= 0)
{
    drawPointCross(ds_grid_get(dg_a, i, 1), ds_grid_get(dg_a, i, 2), 65280, 8388736);
    i--;
}
drawPointCross(elev.x, elev.y, 16777215, 4235519);
