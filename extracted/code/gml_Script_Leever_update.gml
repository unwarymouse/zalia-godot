var _RAND = rand();
GOB_update_2();
if (stun_timer)
{
    exit;
}
if (cs & 16)
{
    enemy_collide_pc_body();
}
switch (sub_state)
{
    case SUB_STATE_NEWXY:
        if (timer)
        {
            break;
        }
        var _X = g.view_xl_og + _RAND;
        _X += ww_;
        var _Y = Leever_in_ground_y(_X >> 3, IN_GROUND_ROW_MIN);
        _Y += hh_;
        if (!ds_grid_get(global.dg_solid, (_X - ww_) >> 3, _Y >> 3))
        {
            _X += 8;
        }
        if (!ds_grid_get(global.dg_solid, (_X + ww_) >> 3, _Y >> 3))
        {
            _X -= 8;
        }
        _X = (_X >> 3) << 3;
        set_xy(id, _X, _Y);
        facing_dir = dir_to_pc(id);
        hspd_dir = facing_dir;
        hspd = (16 * hspd_dir) & 255;
        timer = 80;
        sub_state = SUB_STATE_SURFC;
        break;
    case SUB_STATE_SURFC:
        if (timer)
        {
            if (timer < 26 && !(timer & 1))
            {
                set_xy(id, x, y - 1);
            }
            break;
        }
        timer = 48 | (_RAND >> 1);
        sub_state = SUB_STATE_MOVEX;
        break;
    case SUB_STATE_MOVEX:
        var _X = x + (ww_ * hspd_dir) + hspd_dir;
        var _Y = y + hh_ + 1;
        if (!ds_grid_get(global.dg_solid, _X >> 3, _Y >> 3))
        {
            timer = 0;
        }
        else
        {
            updateX();
        }
        if (timer)
        {
            break;
        }
        timer = 32;
        sub_state = SUB_STATE_SBMRG;
        break;
    case SUB_STATE_SBMRG:
        if (timer)
        {
            if (timer & 1)
            {
                set_xy(id, x, y + 1);
            }
            break;
        }
        timer = 48 | (_RAND >> 1);
        sub_state = SUB_STATE_NEWXY;
        break;
}
