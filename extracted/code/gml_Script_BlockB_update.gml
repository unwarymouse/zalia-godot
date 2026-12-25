var _CS4 = cs & 4;
GO_update_cs();
if (Chain_hang)
{
    if (Chain_connected_prev && !Chain_connected)
    {
        Fall_delay_timer = Fall_delay_DURATION;
    }
}
else if (_CS4 && !(cs & 4))
{
    Fall_delay_timer = Fall_delay_DURATION;
}
if (Fall_delay_timer)
{
    Fall_delay_timer--;
    if (!Fall_delay_timer && !Chain_hang)
    {
        for (var _i = 0; _i < 4; _i++)
        {
            var _x = xl + ((_i & 1) << 3);
            var _y = yt + ((_i > 1) << 3);
            tile_change_1a(0, _x, _y, -1, 0, 0);
        }
    }
}
BodyHB_idx = BODY_HB_IDX2;
if (!Fall_delay_timer && !(cs & 4))
{
    if (!Chain_hang || !Chain_connected)
    {
        updateY();
        if (vspd < 128 && vspd > VSPD_MAX)
        {
            vspd = VSPD_MAX;
        }
        GO_update_cs();
        BodyHB_idx = BODY_HB_IDX1;
        if (cs & 4)
        {
            Chain_hang = 0;
            BodyHB_idx = BODY_HB_IDX2;
            solid_clip_correction(0);
            vspd = 0;
            for (var _i = 0; _i < 4; _i++)
            {
                var _x = xl + ((_i & 1) << 3);
                var _y = yt + ((_i > 1) << 3);
                tile_change_1a(0, _x, _y, -1, 0, 1);
            }
            aud_play_sound(get_audio_theme_track("_BridgeCrumble"));
        }
        else if (vspd >= 16)
        {
            GOB_body_collide_pc_body_1a();
            if (cs & 16 && (global.pc.yt + global.pc.hh) >= (yt + 8))
            {
                enemy_collide_pc_body();
            }
        }
    }
}
if (yt >= (cam_yb_max() + 24))
{
    GOB_despawn(id);
    exit;
}
update_EF11();
update_body_hb_1a();
Chain_connected_prev = Chain_connected;
