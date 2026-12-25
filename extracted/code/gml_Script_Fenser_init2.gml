GO_init_palidx(global.PI_MOB_BLU);
var _DIST = 96;
GROUND_Y = get_ground_y(x, spawn_yt, 1, spawn_yt);
if (GROUND_Y)
{
    Rise_YT = GROUND_Y - _DIST;
}
else
{
    Rise_YT = ((viewYB() >> 3) << 3) - 24 - _DIST;
}
Rise_yt = Rise_YT;
