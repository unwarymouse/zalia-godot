if (!global.pc.ogr)
{
    if (global.pc.xr >= Goal_XL && global.pc.yb <= Goal_YB)
    {
        prize_num = 1;
        timer = 0;
        sub_state = sub_state_POST_GAME1;
        exit;
    }
    if (!Minigame_timer)
    {
        timer = 0;
        sub_state = sub_state_POST_GAME1;
        exit;
    }
}
