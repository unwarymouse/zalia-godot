if (!can_draw_self)
{
    exit;
}
depth = depth_def;
GameObject_draw_1a(sprite, palidx);
if (ver == 3 && Minigame_display_timer_can_draw)
{
    depth = -264;
    var _TIME = 0;
    if (Minigame_timer)
    {
        _TIME = (Minigame_timer + 60) div 60;
    }
    var _TEXT = string(_TIME);
    _TEXT = string_repeat("0", 3 - string_length(_TEXT)) + _TEXT;
    draw_text_(272, viewYT() + 64, _TEXT);
}
