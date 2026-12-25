if (!Boss_update_1())
{
    update_EF11();
    exit;
}
Boss_HPBar_udp();
if (!Boss_update_4())
{
    update_EF11();
    exit;
}
if (start_timer)
{
    start_timer--;
    update_EF11();
    exit;
}
Boss_update_2();
if (!pending_death)
{
    if (attack_state)
    {
        GOB_sword_collision_1a();
    }
    if (attack_state && !timer)
    {
        switch (attack_state)
        {
            default:
                attack_state = attack_state_IDLE;
                break;
            case attack_state_DRAWBACK:
                attack_state = attack_state_SWING;
                break;
            case attack_state_SWING:
                attack_state = attack_state_IDLE;
                break;
        }
        timer = DURATION1;
    }
    if (f.quest_num > 1)
    {
        switch (attack_state)
        {
            case attack_state_IDLE:
                if (abs(x - global.pc.x) >= DISTANCE2)
                {
                    if (ProjAttack_timer1)
                    {
                        ProjAttack_timer1--;
                    }
                    if (!ProjAttack_timer1 && is_facing_pc_(id))
                    {
                        attack_state = attack_state_DRAWBACK;
                        timer = DURATION1;
                    }
                }
                break;
            case attack_state_SWING:
                if (projectile && timer == (DURATION1 - 1))
                {
                    if (is_facing_pc_(id) && abs(x - global.pc.x) >= DISTANCE2)
                    {
                        with (GOC1_create(x, y, facing_dir, projectile, projectile_ver, id, palidx_def))
                        {
                            set_xy(id, other.x + (10 * facing_dir), other.yb - 22);
                        }
                    }
                    ProjAttack_timer1 = DURATION2;
                    ProjAttack_timer1 += (irandom(32) * sign_(irandom(1)));
                    ProjAttack_timer1 += timer;
                    ProjAttack_timer1 = max(ProjAttack_timer1, DURATION3);
                }
                break;
        }
    }
    Boss_update_3();
    Boss_Roar_update();
}
