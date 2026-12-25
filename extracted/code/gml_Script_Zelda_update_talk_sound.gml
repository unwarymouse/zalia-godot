with (g.DIALOGUE_WINDOW)
{
    if (writ_char_pos < string_length(dialogue))
    {
        if (writ_char_pos)
        {
            var _LEN = writ_char_pos - string_count(" ", writ_dlg);
            if (_LEN & 1)
            {
                aud_play_fairy1();
            }
        }
        return 1;
    }
}
return 0;
