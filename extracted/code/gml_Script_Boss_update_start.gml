if (g.view_lock_boss)
{
    exit;
}
if ((viewXC() >> 3) != ((arena_x >> 3) - !g.view_dir_x))
{
    exit;
}
set_camera_xy(arena_x - viewW_(), viewYT());
g.view_lock_boss = 3;
g.view_lock |= g.view_lock_boss;
start_timer = 0;
switch (object_index)
{
    case Rebonack01A:
        start_timer = 255;
        break;
    case Carock01:
        start_timer = 64;
        break;
    case Barba01:
        start_timer = 255;
        break;
    case Thunderbird01:
        start_timer = 144;
        break;
}
if (object_index != Thunderbird01 && object_index != ShadowLonk01 && object_index != Ganon)
{
    with (ArenaGate)
    {
        var _clm = 0;
        var _row = 0;
        sub_state = SUB_STATE_TRIG;
        g.pc_lock = 16777215;
        if (global.pc.RescueDropOff_rc < 0)
        {
            _clm = other.arena_x >> 3;
            _row = viewYC() >> 3;
        }
        else
        {
            _clm = (global.pc.RescueDropOff_rc >> 0) & 255;
            _row = (global.pc.RescueDropOff_rc >> 8) & 255;
        }
        _clm = clamp(_clm, ((other.arena_xl + global.pc.ww_) >> 3) + 1, ((other.arena_xr - global.pc.ww_) >> 3) - 1);
        _clm = clamp(_clm, ((cam_xl_min() + global.pc.ww_) >> 3) + 1, ((cam_xr_max() - global.pc.ww_) >> 3) - 1);
        _row = clamp(_row, ((cam_yt_min() + global.pc.hh) >> 3) + 0, (cam_yb_max() >> 3) - 1);
        global.pc.RescueDropOff_rc = (_row << 8) | _clm;
    }
}
Boss_play_battle_music();
