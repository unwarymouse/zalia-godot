if (complete)
{
    pressed = 1;
}
update_EF11();
if (complete)
{
    exit;
}
update_body_hb_2a();
var _qualifies = 0;
if ((ds_grid_get(global.dg_solid, xl >> 3, yt >> 3) & 255) == 1 || (ds_grid_get(global.dg_solid, (xl >> 3) + 1, yt >> 3) & 255) == 1 || collide_solid_inst(x, y - 1) || (global.pc.cs & 4 && pointInRect(global.pc.cp1X, global.pc.cp1Y, BodyHB_xl, BodyHB_yt, BodyHB_w, BodyHB_h)))
{
    _qualifies = 1;
}
else if (other_objects_can_press)
{
    with (GameObjectB)
    {
        if (cs & 4 && pointInRect(x, yb, other.BodyHB_xl, other.BodyHB_yt, other.BodyHB_w, other.BodyHB_h))
        {
            _qualifies = 1;
            break;
        }
    }
}
if (_qualifies)
{
    if (!pressed)
    {
        pressed_count++;
        aud_play_sound(snd_press);
    }
    pressed = 1;
}
else
{
    if (pressed)
    {
        aud_play_sound(snd_press);
    }
    pressed = 0;
}
