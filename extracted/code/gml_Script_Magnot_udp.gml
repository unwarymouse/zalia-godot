can_draw_self = 1;
spikes_spr = SPR_SPIKES_A;
if (point_distance(x, y, global.pc.x, global.pc.y) <= 192)
{
    var _val = point_direction(x, y, global.pc.x, global.pc.y);
    _val += 22.5;
    _val = _val % 360;
    _val = _val div 45;
    switch (_val)
    {
        case 0:
            pupil_xoff = 1;
            pupil_yoff = 0;
            break;
        case 1:
            pupil_xoff = 1;
            pupil_yoff = -1;
            break;
        case 2:
            pupil_xoff = 0;
            pupil_yoff = -1;
            break;
        case 3:
            pupil_xoff = -1;
            pupil_yoff = -1;
            break;
        case 4:
            pupil_xoff = -1;
            pupil_yoff = 0;
            break;
        case 5:
            pupil_xoff = -1;
            pupil_yoff = 1;
            break;
        case 6:
            pupil_xoff = 0;
            pupil_yoff = 1;
            break;
        case 7:
            pupil_xoff = 1;
            pupil_yoff = 1;
            break;
    }
}
else
{
    pupil_xoff = 0;
}
pupil_yoff = 0;
