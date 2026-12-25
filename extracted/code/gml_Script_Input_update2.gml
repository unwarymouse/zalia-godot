heldPrev = held;
Input_update2a();
Input_update2b();
Input_update2c();
Input_update2d();
if (pressedHV && !heldHV_first)
{
    if (pressedHV & 3)
    {
        heldHV_first = pressedHV & 3;
    }
    else
    {
        heldHV_first = pressedHV & 12;
    }
}
else if (!heldHV)
{
    heldHV_first = 0;
}
if (g.ChangeRoom_timer > 0)
{
    held_0 = 0;
}
else if (held_0)
{
    held_0 = held;
}
if (g.room_type == "C" && g.ChangeRoom_timer <= 0 && g.gui_state == g.gui_state_NONE)
{
    if (Pause_pressed)
    {
        g.overworld_paused = !g.overworld_paused;
        if (g.overworld_paused)
        {
            aud_play_sound(global.OVERWORLD.Pause_SOUND1);
        }
        else
        {
            aud_play_sound(global.OVERWORLD.Pause_SOUND2);
        }
    }
}
else
{
    g.overworld_paused = 0;
}
