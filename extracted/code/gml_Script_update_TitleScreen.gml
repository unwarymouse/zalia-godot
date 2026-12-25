if (Input.Pause_pressed)
{
    room_goto_(4);
    g.MaskWideView_w = 0;
    g.MaskWideView = 0;
}
var _RESET = Audio.timing_sound_position_curr == 0 || Audio.timing_sound_position_curr < Audio.timing_sound_position_prev;
_RESET &= audio_is_playing(snd_Default_Title_no_volume);
if (_RESET)
{
    cycle_num++;
}
if (_RESET)
{
    counter = COUNTER_START;
}
counter++;
var _count = counter >> 8;
if (!(counter & 3))
{
    if (_RESET)
    {
        title_y = TITLE_Y_RESET;
    }
    if (_count >= SCROLL2_DELAY || title_y > 0)
    {
        title_y--;
    }
}
story_y = title_y + STORY_YOFF;
if (g.counter1 >= 4)
{
    cover_can_draw = 0;
}
if (cover_can_draw)
{
    g.surf.draw_clear_color = p.C_BLK1;
}
if (cycle_num > 1 && counter == SSTAR_VISIBLE_DELAY)
{
    sstar_moveNum = 0;
}
sstar_can_draw = sstar_moveNum < SSTAR_MAX_MOVES;
if (_count == 2 && !(counter & 3) && sstar_moveNum < SSTAR_MAX_MOVES)
{
    sstar_moveNum++;
}
