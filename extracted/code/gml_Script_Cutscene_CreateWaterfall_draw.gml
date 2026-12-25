if (sub_state == SUB_STATE_ACTV1)
{
    depth = Block_DEPTH - 3;
    pal_swap_set(global.palette_image, global.PI_BGR2);
    Cutscene_CreateWaterfall_draw_1a(Blocks1_CLM << 3, Blocks1_ROW << 3, Blocks1_CLMS, Blocks1_ROWS, Blocks1_COUNT);
    pal_swap_reset();
}
if (sub_state != SUB_STATE_ACTV2 || !rows_added || rows_added >= ROWS)
{
    exit;
}
depth = Waterfall_DRAW_DEPTH;
var _pi;
if (rm_pal_qual_lit())
{
    _pi = WaterfallPI_LIT;
}
else
{
    _pi = WaterfallPI_DARK;
}
pal_swap_set(global.palette_image, _pi);
var _X = xl;
var _Y = yt + (g.counter1 & 7);
var _COUNT = CLMS * rows_added;
for (var _i = 0; _i < _COUNT; _i++)
{
    var _x = _X + ((_i % CLMS) << 3);
    _y = _Y + ((_i div CLMS) << 3);
    draw_background_part(Waterfall_TS, ((Waterfall_TSRC1 >> 0) & 15) << 3, ((Waterfall_TSRC1 >> 4) & 15) << 3, 8, 8, _x, _y);
}
var _y = yt + (rows_added << 3) + (g.counter1 & 7);
_y += 8;
for (var _i = 0; _i < CLMS; _i++)
{
    var _x = _X + (_i << 3);
    draw_background_part_ext(Waterfall_TS, ((Waterfall_TSRC2 >> 0) & 15) << 3, ((Waterfall_TSRC2 >> 4) & 15) << 3, 8, 8, _x, _y, 1, -1, c_white, 1);
}
pal_swap_reset();
