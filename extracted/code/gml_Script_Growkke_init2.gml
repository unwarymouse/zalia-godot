GROUND_Y = spawn_yt + hh;
GROUND_Y = get_ground_y(x, GROUND_Y - hh, 1, GROUND_Y);
spawn_yt = GROUND_Y - hh;
set_xlyt(id, xl, spawn_yt);
var _spawn_datakey = dk_spawn;
if (!is_undefined(dk_spawn))
{
    _spawn_datakey = val(ds_map_find_value(f.dm_rando, "_Randomize_Enemy_Spawn" + dk_spawn + "_Spawn" + "_Datakey" + "_Randomized"), dk_spawn);
}
if (!is_undefined(_spawn_datakey) && !is_undefined(ds_map_find_value(g.dm_spawn, _spawn_datakey + "_Length")))
{
    SEGMENT_CNT = val(ds_map_find_value(g.dm_spawn, _spawn_datakey + "_Length"));
}
SEGMENT_CNT = clamp(SEGMENT_CNT, SEGMENT_MIN, SEGMENT_MAX);
Segment_CanDraw_cnt = SEGMENT_CNT;
var _a = 0;
IDX_STATE = _a++;
IDX_SPR = _a++;
IDX_XSCALE = _a++;
IDX_TMR = _a++;
dg_segments = ds_grid_create(SEGMENT_CNT, _a);
ds_grid_set(dg_segments, 0, IDX_STATE, 1);
ds_grid_set(dg_segments, SEGMENT_CNT - 1, IDX_STATE, 1);
ds_grid_set(dg_segments, 0, IDX_SPR, Segment_SPR1);
ds_grid_set(dg_segments, SEGMENT_CNT - 1, IDX_SPR, ds_grid_get(dg_segments, 0, IDX_SPR));
ds_grid_set(dg_segments, 0, IDX_XSCALE, sign_(irandom(1)));
for (var _i = 1; _i < (SEGMENT_CNT - 1); _i++)
{
    ds_grid_set(dg_segments, _i, IDX_STATE, 1);
    ds_grid_set(dg_segments, _i, IDX_SPR, choose(Segment_SPR1, Segment_SPR2));
    ds_grid_set(dg_segments, _i, IDX_XSCALE, -sign_(ds_grid_get(dg_segments, _i - 1, IDX_XSCALE)));
    ds_grid_set(dg_segments, _i, IDX_TMR, (32 << (_i & 1)) + irandom(FLIP_DELAY1 >> 1));
}
