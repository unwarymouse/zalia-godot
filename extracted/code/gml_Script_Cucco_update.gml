if (cs & 32)
{
    struck_counter++;
    if (!stun_timer)
    {
        vspd = global.pc.VSPD_DAMAGE;
        if ((cs & 1 && x > global.pc.x) || (cs & 2 && x <= global.pc.x))
        {
            hspd = 0;
        }
        else
        {
            hspd = (13 * sign_(x > global.pc.x)) & 255;
        }
        stun_timer = global.pc.DamageFlash_DURATION;
    }
    facing_dir_timer = 0;
    timer = PANIC_DUR;
    sub_state = SUB_STATE_PANIC;
}
if (cs & 4)
{
    solid_clip_correction(0);
    vspd = 0;
}
if (facing_dir_timer)
{
    facing_dir_timer--;
    if (!facing_dir_timer)
    {
        facing_dir = sign_(irandom(1));
        facing_dir_timer = 48 + irandom(63);
    }
}
if (abilities & 8 && !(g.counter1 & 127) && !irandom(63))
{
    vspd = 232 | irandom(7);
    if (!hspd && irandom(7))
    {
        hspd = (HSPD1 * facing_dir) & 255;
    }
}
updateY();
vspd = (vspd + 1) & 255;
updateX();
GO_update_cs();
GOB_update_2();
switch (sub_state)
{
    case SUB_STATE_IDLE:
        if (cs & 4)
        {
            hspd = 0;
            Cucco_update_1();
        }
        break;
    case SUB_STATE_WALK1:
        if (cs & 4)
        {
            if (abilities & 2)
            {
                hspd = (HSPD1 * facing_dir) & 255;
            }
            else
            {
                hspd = 0;
            }
            Cucco_update_1();
        }
        break;
    case SUB_STATE_HOP1:
        Cucco_update_1();
        break;
    case SUB_STATE_PECK1:
        if (cs & 4)
        {
            hspd = 0;
            Cucco_update_1();
        }
        break;
    case SUB_STATE_AGRO:
        break;
    case SUB_STATE_PANIC:
        if (cs & 4)
        {
            hspd = (32 * sign_(x > global.pc.x)) & 255;
            Cucco_update_1();
            if (sub_state != SUB_STATE_PANIC)
            {
                facing_dir_timer = 1;
            }
        }
        break;
    case SUB_STATE_FURY:
        break;
}
