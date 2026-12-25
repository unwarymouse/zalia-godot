switch (sub_state)
{
    case 0:
        if (wINw(xl, BodyHB_w, viewXL(), viewW()))
        {
            var _REMAINING = global.DungeonCrystals_COUNT - bitCount(f.crystals);
            if (!_REMAINING)
            {
                var _DIST = abs((xl + (BodyHB_w >> 1)) - global.pc.x);
                if (_DIST < ((BodyHB_w >> 1) + 64))
                {
                    g.pc_lock = 16777215;
                    PC_set_behavior(global.pc.behavior_IDLE);
                    counter = 0;
                    sub_state = 1;
                    aud_play_sound(get_audio_theme_track("_RaiseBarrier"));
                }
            }
            if (!global.pc.is_dead)
            {
                GOB_body_collide_pc_body_1a();
                if (cs & 16)
                {
                    global.pc.iframes_timer = 0;
                }
                if (cs & 16)
                {
                    enemy_collide_pc_body();
                }
                if (cs & 16 && (pc_is_fairy() || pc_is_cucco()))
                {
                    global.pc.is_dead = 1;
                }
            }
        }
        Barrier_udp();
        break;
    case 1:
        if (!rows)
        {
            g.pc_lock = 0;
            exit;
        }
        counter = (counter + 1) & 255;
        if (!(counter & 3))
        {
            rows--;
            Barrier_udp();
        }
        break;
}
