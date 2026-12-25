switch (g.menu_state)
{
    case 0:
        g.menu_state++;
        break;
    case 1:
        g._074F = 192;
        aud_play_sound(get_audio_theme_track("_OpenGUI"));
        g.menu_state++;
        break;
    case 2:
        g.level_up_idx = OPTION_CANCEL;
        if (get_xp_next(0) == f.xpNext)
        {
            g.level_up_idx = 0;
        }
        else if (get_xp_next(1) == f.xpNext)
        {
            g.level_up_idx = 1;
        }
        else if (get_xp_next(2) == f.xpNext)
        {
            g.level_up_idx = 2;
        }
        var _i = min(0, 1, 2);
        while (_i <= max(0, 1, 2))
        {
            ds_grid_set(dg_DATA, _i, IDX_CAN_LVL, get_xp_next(_i) <= f.xp);
            _i++;
        }
        g.menu_state++;
        break;
    case 3:
        g.menu_state++;
        break;
    case 4:
        g.menu_built_count = (g.menu_built_count + 1) & 255;
        usd_LevelUpMenu();
        if (g.menu_built_count >= (ROWS >> 1))
        {
            g.menu_state++;
        }
        break;
    case 5:
        if (gui_tmr_cursor_v())
        {
            for (var _i = 0; _i < 4; _i++)
            {
                g.level_up_idx = (g.level_up_idx + sign_(Input.Down_held)) & 3;
                if (g.level_up_idx == OPTION_CANCEL)
                {
                    for (var _j = 0; _j < 3; _j++)
                    {
                        if (get_xp_next(_j) > f.xpNext)
                        {
                            _i = 4;
                            break;
                        }
                    }
                }
                else if (f.xp >= get_xp_next(g.level_up_idx))
                {
                    break;
                }
            }
            aud_play_sound(get_audio_theme_track("_CursorSpellMenu"));
        }
        usd_LevelUpMenu();
        if (Input.Pause_pressed)
        {
            update_LevelUp_1a();
            g.menu_state++;
        }
        break;
    case 6:
        usd_LevelUpMenu();
        if (g.level_up_idx == OPTION_CANCEL)
        {
            g.gui_timer1 = 96;
        }
        else
        {
            g.gui_timer1 = 32;
        }
        g._074F |= 192;
        g.menu_state++;
        break;
    case 7:
        if (!g.level_up_timer)
        {
            g.level_up_timer = 154;
        }
        if (g.level_up_timer)
        {
            g.level_up_timer--;
        }
        if (g.level_up_idx != OPTION_CANCEL)
        {
            var _DIFF = get_xp_next(g.level_up_idx) - ds_list_find_value(dl_xp_next_stat, g.level_up_idx);
            if (_DIFF)
            {
                if (_DIFF >= 10)
                {
                    ds_list_set(dl_xp_next_stat, g.level_up_idx, ds_list_find_value(dl_xp_next_stat, g.level_up_idx) + 10);
                }
                else
                {
                    ds_list_set(dl_xp_next_stat, g.level_up_idx, ds_list_find_value(dl_xp_next_stat, g.level_up_idx) + 1);
                }
                if (!g.level_up_timer)
                {
                    g.level_up_timer = 1;
                }
            }
        }
        if (g.level_up_idx == OPTION_CANCEL)
        {
            g.level_up_timer = 0;
        }
        g.gui_timer1 = (g.gui_timer1 - 1) & 255;
        if (!g.level_up_timer)
        {
            g.menu_state++;
        }
        usd_LevelUpMenu();
        break;
    case 8:
        usd_LevelUpMenu();
        g.menu_state++;
        break;
    case 9:
        g.menu_built_count--;
        if (g.menu_built_count < 0)
        {
            g.menu_state++;
        }
        else
        {
            usd_LevelUpMenu();
        }
        break;
    case 10:
        g.gui_state = g.gui_state_NONE;
        g.menu_built_count = 0;
        g.menu_state = 0;
        break;
}
if (g.gui_state != g.gui_state_NONE && g.menu_state > 5)
{
    update_stat_restore();
}
