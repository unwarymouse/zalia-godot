can_draw_self = 1;
xScale = 1;
switch (Eye_state)
{
    default:
        GO_set_sprite(id, sprite_OPEN_FULL);
        break;
    case Eye_state_OPEN_HALF:
        GO_set_sprite(id, sprite_OPEN_HALF);
        break;
    case Eye_state_CLOSED:
        GO_set_sprite(id, sprite_CLOSED);
        break;
}
Pupil_can_draw = 0;
switch (sprite)
{
    case sprite_OPEN_FULL:
        Pupil_can_draw = 1;
        Pupil_xl = drawX - 1;
        Pupil_yt = drawY - 1;
        Pupil_h = 2;
        break;
    case sprite_OPEN_HALF:
        Pupil_can_draw = 1;
        Pupil_xl = drawX - 1;
        Pupil_yt = drawY - 0;
        Pupil_h = 1;
        if (global.pc.x < (x - 8))
        {
            Pupil_xl--;
        }
        else if (global.pc.x > (x + 7))
        {
            Pupil_xl++;
        }
        break;
}
