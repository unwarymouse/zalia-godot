can_draw_self = 1;
Segment_CanDraw_cnt = 0;
var _i = ds_grid_width(dg_segments) - 1;
while (_i >= 0)
{
    Segment_CanDraw_cnt += !!ds_grid_get(dg_segments, _i, IDX_STATE);
    if (ds_grid_get(dg_segments, _i, IDX_TMR))
    {
        ds_grid_set_post(dg_segments, _i, IDX_TMR, ds_grid_get(dg_segments, _i, IDX_TMR) - 1);
    }
    else
    {
        var _val = FLIP_DELAY1;
        _val -= ((FLIP_DELAY1 >> 2) * irandom(2));
        ds_grid_set(dg_segments, _i, IDX_TMR, _val + irandom(FLIP_DELAY2));
        ds_grid_set(dg_segments, _i, IDX_XSCALE, -ds_grid_get(dg_segments, _i, IDX_XSCALE));
    }
    _i--;
}
if (state == state_EXPLODE)
{
    explosion_count = 2;
    explosion_count = 1 + (((GROUND_Y - yt) >> 4) >= 2);
    explosion_y = GROUND_Y - (explosion_count << 4);
    explosion_y += 8;
    if (timer == 1)
    {
        set_xlyt(id, xl, explosion_y - 8);
    }
}
