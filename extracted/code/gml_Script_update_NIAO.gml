var _i = ds_list_size(g.dl_niao) - 1;
while (_i >= 0)
{
    if (ds_list_find_value(g.dl_niao, _i))
    {
        with (ds_list_find_value(g.dl_niao, _i))
        {
            if (!state)
            {
                break;
            }
            if (!is_undefined(scr_update))
            {
                script_execute(scr_update);
            }
            if (!is_undefined(scr_udp))
            {
                script_execute(scr_udp);
            }
        }
    }
    _i--;
}
if (global.Rain_is_active)
{
    global.Rain_pi = global.PI_MOB_BLU;
    global.Rain_xoff %= global.Rain1_LOOP_SIZE;
    global.Rain_xoff += (global.Rain_speed_x * global.Rain_direction_x);
    global.Rain_yoff %= global.Rain1_LOOP_SIZE;
    global.Rain_yoff += (global.Rain_speed_y * global.Rain_direction_y);
    global.Rain_xl = abs(viewXC()) div global.Rain1_LOOP_SIZE_;
    global.Rain_xl += (global.Rain_xl & 1);
    global.Rain_xl *= global.Rain1_LOOP_SIZE_;
    global.Rain_xl *= sign_(viewXC());
    global.Rain_xl -= (surface_get_width(global.Rain1_srf) >> 1);
    global.Rain_xl += floor(global.Rain_xoff);
    global.Rain_yt = abs(viewYC()) div global.Rain1_LOOP_SIZE_;
    global.Rain_yt += (global.Rain_yt & 1);
    global.Rain_yt *= global.Rain1_LOOP_SIZE_;
    global.Rain_yt *= sign_(viewYC());
    global.Rain_yt -= (surface_get_height(global.Rain1_srf) >> 1);
    global.Rain_yt += floor(global.Rain_yoff);
}
