if (is_talking)
{
    if (g.dialogue_source == id)
    {
        if (f.items & 1024 && !is_undefined(dk_spawn) && !val(ds_map_find_value(f.dm_quests, dk_spawn + "_Translated")))
        {
            ds_map_set(f.dm_quests, dk_spawn + "_Translated", 1);
        }
        exit;
    }
    else
    {
        is_talking = 0;
    }
}
if (!is_talking)
{
    HylianText_read = 0;
}
var _qual = 1;
if (ver == 3)
{
    with (Kakusu)
    {
        if (sub_state != SUB_STATE_SEQU)
        {
            _qual = 0;
        }
    }
}
if (_qual)
{
    NPC_update_2();
}
switch (sub_state)
{
    case SUB_STATE_SEQ:
        if (timer)
        {
            break;
        }
        if (is_talking)
        {
            break;
        }
        if (spell_sequence_is_complete(SPELL_SEQ))
        {
            ds_map_set(f.dm_quests, dk_spawn + "_Complete", 1);
            timer = p.SpellFlash_PC_timer + 4;
            sub_state = SUB_STATE_CMPL1;
        }
        break;
    case SUB_STATE_CMPL1:
        if (timer)
        {
            break;
        }
        if (ver == 3)
        {
            with (Kakusu)
            {
                timer = 0;
                sub_state = SUB_STATE_CMPL1;
            }
            timer = 0;
            sub_state = SUB_STATE_DONE;
            if (instance_exists(Kakusu))
            {
                aud_play_sound(get_audio_theme_track("_Secret"));
            }
        }
        else
        {
            aud_play_sound(get_audio_theme_track("_Open_LockedDoor"));
            aud_play_sound(get_audio_theme_track("_BlockBreak"));
            timer = 0;
            sub_state = SUB_STATE_CMPL2;
        }
        break;
    case SUB_STATE_CMPL2:
        if (timer)
        {
            break;
        }
        aud_play_sound(get_audio_theme_track("_Secret"));
        timer = 0;
        sub_state = SUB_STATE_CMPL3;
        break;
    case SUB_STATE_CMPL3:
        if (timer)
        {
            break;
        }
        for (var _i = 0; _i < 4; _i++)
        {
            var _xl = Block_XL + ((_i & 1) << 3);
            var _yt = Block_YT + ((_i > 1) << 3);
            tile_change_1a(0, _xl, _yt, -1, 0, 0);
        }
        timer = 0;
        sub_state = SUB_STATE_DONE;
        break;
    case SUB_STATE_DONE:
        if (timer)
        {
            break;
        }
        break;
}
