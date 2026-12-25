if (stun_timer)
{
    GOB_update_2();
    Bagin_update_1();
    exit;
}
if (cs & 16)
{
    enemy_collide_pc_body();
}
switch (sub_state)
{
    case ST_SUB1_IDLE:
        counter = (counter + 1) & 127;
        var _DIR = -1;
        if (counter & 64)
        {
            _DIR = 1;
        }
        y_off_float = _DIR;
        if ((counter & 63) >= 32)
        {
            y_off_float += -_DIR;
        }
        if ((counter & 63) >= 48)
        {
            y_off_float += -_DIR;
        }
        set_xlyt(id, xl, y_idle + y_off_float);
        if (atk_cooldown_timer)
        {
            atk_cooldown_timer--;
        }
        if (!atk_cooldown_timer)
        {
            facing_dir = dir_to_pc(id);
        }
        if (!atk_cooldown_timer && abs(global.pc.x - x) <= DIST_ATK)
        {
            y_off_float = 0;
            set_xy(id, x, y - 1);
            vspd = VSPD1;
            sub_state = ST_SUB1_JUMP;
        }
        break;
    case ST_SUB1_JUMP:
        if (yt < y_dive)
        {
            updateY();
            vspd = (vspd + 1) & 255;
            if (projectile && vspd == 0 && avail_uidx_goc(32) != -1)
            {
                GOC1_create(x - 4, yt, facing_dir, projectile, projectile_ver);
            }
        }
        else
        {
            set_xlyt(id, xl, y_dive);
            vspd = 0;
            sub_state = ST_SUB1_RESF;
        }
        break;
    case ST_SUB1_RESF:
        if (timer)
        {
            break;
        }
        if (!(g.counter1 & 1))
        {
            set_xy(id, x, y - 1);
        }
        if (yt <= y_idle)
        {
            set_xlyt(id, xl, y_idle);
            atk_cooldown_timer = DUR_COOLDOWN_ATK;
            counter = 96;
            sub_state = ST_SUB1_IDLE;
        }
        break;
}
GO_update_cs();
GOB_update_2();
Bagin_update_1();
