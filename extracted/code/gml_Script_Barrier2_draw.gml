if (!can_draw_self)
{
    exit;
}
draw_sprite_(TriforceSymbol_SPR, 0, TriforceSymbol_XC, TriforceSymbol_YC, global.PI_BGR2);
if (sub_state == sub_state_IDLE2)
{
    exit;
}
if (global.pc.behavior == PC_HOLD_BEHAVIOR)
{
    draw_sprite_(479, 0, global.pc.x, global.pc.yt - 8, Triforce_pi);
}
var _PI = global.PI_MOB_ORG;
var _Y_SCALE = sign_(g.counter1 & 4);
for (var _i = 0; _i < Blocks_COUNT; _i++)
{
    if (!ds_grid_get(dg_Blocks, _i, 0))
    {
        continue;
    }
    var _x = ds_grid_get(dg_Blocks, _i, 2);
    var _y = ds_grid_get(dg_Blocks, _i, 3);
    if (ds_grid_get(dg_Blocks, _i, 0) == 1 || (ds_grid_get(dg_Blocks, _i, 0) == 2 && ds_grid_get(dg_Blocks, _i, 1) >= Blocks_CUE1))
    {
        draw_sprite_(Blocks_SPR, 0, _x, _y, palidx);
    }
    if (ds_grid_get(dg_Blocks, _i, 0) == 2 && ds_grid_get(dg_Blocks, _i, 1))
    {
        var _spr;
        if (inRange(ds_grid_get(dg_Blocks, _i, 1), 8, 23))
        {
            _spr = 379;
        }
        else
        {
            _spr = 377;
        }
        draw_sprite_(_spr, 0, _x, _y, _PI, 1, _Y_SCALE);
        draw_sprite_(_spr, 0, _x, _y, _PI, -1, _Y_SCALE);
    }
}
