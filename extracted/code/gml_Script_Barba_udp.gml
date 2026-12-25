can_draw_self = 1;
if (sub_state == sub_state_ATTACK && ((timer - 48) & 255) < 48)
{
    if (((timer & 48) >> 4) & 1)
    {
        Head_sprite = Head_SPRITE2;
    }
    else
    {
        Head_sprite = Head_SPRITE3;
    }
}
else
{
    Head_sprite = Head_SPRITE1;
}
var _i = Segment_COUNT - 1;
while (_i >= 0)
{
    var _val = ((g.counter1 >> 3) & 7) + _i;
    if (_val & 1)
    {
        ds_list_set(dl_xoff, _i, (_val & 1) * -sign_(_val & 4));
    }
    else
    {
        ds_list_set(dl_xoff, _i, (_val & 2) * -sign_(_val & 4));
    }
    _i--;
}
