can_draw_self = 1;
xScale = 1;
smal_xoff = 0;
smal_yoff = -2;
var _state = 1;
if (is_idle)
{
    if (g.counter1 & 4)
    {
        _state = 1;
    }
    else
    {
        _state = 2;
    }
}
else if (counter & 12)
{
    _state = 1;
}
else
{
    _state = 3;
}
switch (_state)
{
    case 1:
        body_spr = BODY1_SPR_NORM;
        smal_spr = SMAL1_SPR_NORM;
        eyes_spr = EYES1_SPR_A;
        eyes_xoff = 0;
        eyes_yoff = 0;
        mouth_xoff = -1;
        mouth_yoff = 3;
        break;
    case 2:
        body_spr = BODY1_SPR_SQSH;
        smal_spr = SMAL1_SPR_SQSH;
        eyes_spr = EYES1_SPR_B;
        eyes_xoff = 0;
        eyes_yoff = 0;
        mouth_xoff = -1;
        mouth_yoff = 3;
        break;
    case 3:
        body_spr = BODY1_SPR_BALL;
        smal_spr = SMAL1_SPR_BALL;
        eyes_spr = EYES1_SPR_A;
        eyes_xoff = 0;
        eyes_yoff = -2;
        mouth_xoff = -1;
        mouth_yoff = 1;
        break;
}
pupil_state = 0;
if (body_type == 2)
{
    eyes_spr = 0;
}
else if (eyes_type == 2)
{
    if (!(cs & 4) && (object_index == Kakusu009 && stun_timer))
    {
        eyes_spr = EYES2_SPR_OPEN_A;
        eyes_xoff = 0;
        eyes_yoff = 2;
        pupil_xoff = -1;
        pupil_yoff = 1;
        pupil_state = 2;
    }
    else if (!is_idle)
    {
        eyes_spr = EYES2_SPR_OPEN_B;
        eyes_xoff = 0;
        eyes_yoff = 2;
        pupil_xoff = -1;
        pupil_yoff = 1;
        pupil_state = 1;
    }
    else
    {
        eyes_spr = EYES2_SPR_CLOS_A;
        eyes_xoff = 0;
        eyes_yoff = 2;
        pupil_state = 0;
    }
}
mouth_state = 0;
if (body_type != 2 && eyes_type == 1)
{
    if (!(cs & 4))
    {
        mouth_state = 2;
    }
    else
    {
        mouth_state = 1;
    }
}
smal_xoff *= xScale;
eyes_xoff *= xScale;
pupil_xoff *= xScale;
mouth_xoff *= xScale;
smal_yoff *= yScale;
eyes_yoff *= yScale;
pupil_yoff *= yScale;
mouth_yoff *= yScale;
mouth_color = get_pal_color(p.pal_rm_curr, palidx, "B");
pupil_color = get_pal_color(p.pal_rm_curr, palidx, "B");
