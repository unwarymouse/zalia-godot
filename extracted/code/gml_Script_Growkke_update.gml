var _PAD = 3;
BodyHB_w = 8;
BodyHB_h = (Segment_CanDraw_cnt << 3) - (_PAD << 1);
BodyHB_xl = x - (BodyHB_w >> 1);
BodyHB_xr = BodyHB_xl + BodyHB_w;
BodyHB_yt = (GROUND_Y - _PAD - BodyHB_h) + draw_yoff;
BodyHB_yb = BodyHB_yt + BodyHB_h;
GOB_update_2();
if (cs & 96)
{
    var _idx = -1;
    var _val = irandom(Segment_CanDraw_cnt - 2 - 1) + 1;
    var _i = ds_grid_width(dg_segments) - 2;
    while (_i >= 1)
    {
        if (ds_grid_get(dg_segments, _i, IDX_STATE))
        {
            _val--;
            if (!_val)
            {
                ds_grid_set(dg_segments, _i, IDX_STATE, 0);
                _idx = _i;
                aud_play_combo1(LoseSegmentSound_NUM);
                break;
            }
        }
        _i--;
    }
    if (Segment_CanDraw_cnt == SEGMENT_MIN || _idx == -1)
    {
        hp = 0;
        state = state_EXPLODE;
    }
    exit;
}
if (cs & 16)
{
    enemy_collide_pc_body();
}
