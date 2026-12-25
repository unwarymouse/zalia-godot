stun_timer = 0;
if (counter)
{
    set_xlyt(id, xl, yt + 1);
    counter++;
    if (counter < 17)
    {
        update_EF11();
    }
    else
    {
        state = 0;
    }
    exit;
}
updateY();
GO_update_cs();
if (yt >= (cam_yb_max() + 24))
{
    GOB_despawn(id);
    exit;
}
GOB_body_collide_pc_sword();
if (pc_sword_collided_solid_body)
{
    exit;
}
GOB_body_collide_pc_body_1a();
if (cs & 48)
{
    if (cs & 16)
    {
        enemy_collide_pc_body();
    }
    aud_play_sound(get_audio_theme_track("_BlockBreak"));
    counter = 1;
}
if (!(cs & 4))
{
    update_EF11();
}
else
{
    var _DEPTH_IDX = ds_list_find_index(g.dl_TILE_DEPTHS, LAND_DEPTH);
    var _CLM = xl >> 3;
    var _ROW = yt >> 3;
    var _TS = 7;
    var _TS_DATA = "90919293";
    for (var _i = 0; _i < 4; _i++)
    {
        var _x = (_CLM + (_i & 1)) << 3;
        var _y = (_ROW + (_i > 1)) << 3;
        var _tsrc = str_hex(_TS_DATA, _i);
        tile_change_1a(LAND_DEPTH, _x, _y, _TS, _tsrc, 1, 160 + (_DEPTH_IDX << 8), 1);
    }
    aud_play_sound(get_audio_theme_track("_BridgeCrumble"));
    state = 0;
}
