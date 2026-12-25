if (timer)
{
    timer--;
    if (!timer)
    {
        state = mapDelay1_state_Backup;
        state_dir = mapDelay1_state_dir_Backup;
        mapDelay1_state_Backup = 0;
        mapDelay1_state_dir_Backup = 0;
        g.menu_state--;
    }
    PauseMenu_udp();
    exit;
}
PauseMenu_udp();
if (Input.Pause_pressed)
{
    g.menu_state++;
    exit;
}
var _can_update_state_change = 0;
switch (state & 3)
{
    case state_SPELL:
        if (f.spells && gui_tmr_cursor_v())
        {
            for (var _i = 0; _i < g.SPELL_COUNT; _i++)
            {
                g.spell_selected = bitNum(g.spell_selected) - 1;
                g.spell_selected = g.spell_selected + g.SPELL_COUNT + sign_(Input.Down_held);
                g.spell_selected %= g.SPELL_COUNT;
                g.spell_selected = 1 << g.spell_selected;
                if (f.spells & g.spell_selected)
                {
                    break;
                }
            }
            aud_play_sound(get_audio_theme_track("_CursorSpellMenu"));
        }
        else
        {
            _can_update_state_change = 1;
        }
        if (f.spells & g.spell_selected)
        {
            g.spell_ready = g.spell_selected;
        }
        p.SpellReady_flash_timer = 0;
        break;
    case state_ITEM:
        _can_update_state_change = 1;
        if (g.mod_SPELL_CANCEL)
        {
            g.spell_ready = 0;
        }
        break;
    case state_MAP:
        if (g.mod_SPELL_CANCEL)
        {
            g.spell_ready = 0;
        }
        if (g.dungeon_num)
        {
            var _CAN_MOVE_X = dungeon_clms_visited >= MapDungeon_CLMS;
            var _CAN_MOVE_Y = dungeon_rows_visited >= MapDungeon_ROWS;
            if (_CAN_MOVE_X || _CAN_MOVE_Y)
            {
                var _MOVE_X = -bit_dir(gui_tmr_cursor_h());
                var _MOVE_Y = -bit_dir(gui_tmr_cursor_v());
                if (abs(_MOVE_X) || abs(_MOVE_Y))
                {
                    if (_CAN_MOVE_X)
                    {
                        map_clm_off += _MOVE_X;
                        var _low = MapDungeon_CLMS - (dungeon_clms + MapDungeon_PAD1);
                        var _high = MapDungeon_PAD1;
                        map_clm_off = clamp(map_clm_off, _low, _high);
                    }
                    if (_CAN_MOVE_Y)
                    {
                        map_row_off += _MOVE_Y;
                        var _low = MapDungeon_ROWS - (dungeon_rows + MapDungeon_PAD1);
                        var _high = MapDungeon_PAD1;
                        map_row_off = clamp(map_row_off, _low, _high);
                    }
                    aud_play_sound(get_audio_theme_track("_CursorSpellMenu"));
                    break;
                }
            }
        }
        _can_update_state_change = 1;
        break;
}
if (_can_update_state_change)
{
    if (Input.pressed & SCB_R || Input.pressed & SCB_L)
    {
        if (Input.pressed & SCB_R)
        {
            state_dir = DUR_ARROW_BLINK;
        }
        else
        {
            state_dir = -DUR_ARROW_BLINK;
        }
        var _STATE = state;
        state &= 3;
        state += sign(state_dir);
        state &= 3;
        state += (sign(state_dir) * !state);
        state &= 3;
        state |= ((_STATE & 3) << 4);
        aud_play_sound(get_audio_theme_track("_CursorSpellMenu"));
        if (((state >> 0) & 3) == state_MAP || ((state >> 4) & 3) == state_MAP)
        {
            mapDelay1_state_Backup = state;
            mapDelay1_state_dir_Backup = state_dir;
            timer = 2;
            state_dir = 0;
            state = _STATE;
        }
        else
        {
            g.menu_state--;
        }
    }
}
