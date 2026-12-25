BodyHB_can_draw = 1;
update_body_hb_1a();
var _DIFF_X = x - x_prev;
var _DIFF_Y = y - y_prev;
if (_DIFF_X == 0 && _DIFF_Y == 0)
{
    exit;
}
update_go_xy_on_moving_platform(_DIFF_X, _DIFF_Y);
